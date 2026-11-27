// The queue of connections waiting on a program's listening socket. The page pushes each request
// the service worker forwards, and the program's worker pops it inside `sock_accept`. That worker
// is blocked in a WASI call there, where its message handler can't run, so the bytes travel
// through shared memory: a SharedArrayBuffer with one slot, which the page fills one chunk at a
// time and the worker empties, each waking the other with `Atomics.notify`.
//
// The control words, in order: whether the slot is full, the chunk's connection id, the chunk's
// length, and whether it ends the connection's request.

/** The control words before the chunk, as 32-bit integers. */
const CONTROL_WORDS = 4;
/** The most bytes one chunk carries. */
const CHUNK_BYTES = 64 * 1024;

const SLOT = Object.freeze({ STATE: 0, ID: 1, LENGTH: 2, LAST: 3 });
const STATE = Object.freeze({ EMPTY: 0, FULL: 1 });

export class ConnectionQueue {
    /** @returns {SharedArrayBuffer} the memory of a new, empty queue, to share with the worker. */
    static allocate() {
        return new SharedArrayBuffer(CONTROL_WORDS * 4 + CHUNK_BYTES);
    }

    /** @param {SharedArrayBuffer} memory - from `allocate`; the page and the worker share it. */
    constructor(memory) {
        this.words = new Int32Array(memory, 0, CONTROL_WORDS);
        this.data = new Uint8Array(memory, CONTROL_WORDS * 4, CHUNK_BYTES);
        /** The page's push in progress, which the next one waits for. */
        this.pushing = Promise.resolve();
    }

    /**
     * The page's side: queues connection `id`'s whole request, after every earlier push.
     * @param {number} id
     * @param {Uint8Array} request
     * @returns {Promise<void>}
     */
    push(id, request) {
        this.pushing = this.pushing.then(async () => {
            let at = 0;
            do {
                await this.slotEmpty();
                const part = request.subarray(at, at + CHUNK_BYTES);
                this.data.set(part);
                at += part.length;
                Atomics.store(this.words, SLOT.ID, id);
                Atomics.store(this.words, SLOT.LENGTH, part.length);
                Atomics.store(this.words, SLOT.LAST, at === request.length ? 1 : 0);
                Atomics.store(this.words, SLOT.STATE, STATE.FULL);
                Atomics.notify(this.words, SLOT.STATE);
            } while (at < request.length);
        });
        return this.pushing;
    }

    /**
     * The worker's side: blocks until a whole connection's request has arrived and returns it.
     * @returns {{ id: number, request: Uint8Array }}
     */
    pop() {
        /** @type {Array<Uint8Array>} */
        const parts = [];
        let id = -1;
        for (;;) {
            while (Atomics.load(this.words, SLOT.STATE) === STATE.EMPTY) {
                Atomics.wait(this.words, SLOT.STATE, STATE.EMPTY);
            }
            const partId = Atomics.load(this.words, SLOT.ID);
            // ? The page pushes one connection's chunks back to back, so every chunk of a request
            // carries the id of its first.
            if (id === -1) id = partId;
            if (partId !== id) {
                throw new Error("connection queue: a chunk of another connection arrived");
            }
            parts.push(this.data.slice(0, Atomics.load(this.words, SLOT.LENGTH)));
            const last = Atomics.load(this.words, SLOT.LAST) === 1;
            Atomics.store(this.words, SLOT.STATE, STATE.EMPTY);
            Atomics.notify(this.words, SLOT.STATE);
            if (last) break;
        }

        let length = 0;
        for (const part of parts) length += part.length;
        const request = new Uint8Array(length);
        let at = 0;
        for (const part of parts) {
            request.set(part, at);
            at += part.length;
        }
        return { id, request };
    }

    /** Resolves once the worker has emptied the slot. */
    async slotEmpty() {
        while (Atomics.load(this.words, SLOT.STATE) !== STATE.EMPTY) {
            // ? The page's thread can't block, so it waits asynchronously, polling where
            // `Atomics.waitAsync` is missing.
            if (typeof Atomics.waitAsync === "function") {
                const waiting = Atomics.waitAsync(this.words, SLOT.STATE, STATE.FULL);
                if (waiting.async) await waiting.value;
            } else {
                await new Promise((resolve) => {
                    setTimeout(resolve, 1);
                });
            }
        }
    }
}
