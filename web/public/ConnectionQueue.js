// The queue of connections waiting on a program's listening sockets. The page pushes each request
// the service worker forwards, with the port it was sent to, and the program's worker pops it
// inside a WASI call such as `sock_accept`. That worker is blocked there, where its message handler
// can't run, so the bytes travel through shared memory: a SharedArrayBuffer with one slot, which
// the page fills one chunk at a time and the worker empties. The page wakes the worker with
// `Atomics.notify`; the page's thread can't block, so the worker tells it the slot is empty with a
// message (see `emptied`).
//
// The control words, in order: whether the slot is full, the chunk's connection id, the port its
// connection was sent to, the chunk's length, and whether it ends the connection's request.

import { chunksJoin } from "./http.js";

/** The control words before the chunk, as 32-bit integers. */
const CONTROL_WORDS = 5;
/** The most bytes one chunk carries. */
const CHUNK_BYTES = 64 * 1024;

const SLOT = Object.freeze({ STATE: 0, ID: 1, PORT: 2, LENGTH: 3, LAST: 4 });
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
        /**
         * Resolves the page's wait for the slot to empty (see `slotEmpty`).
         * @type {(() => void) | null}
         */
        this.waiting = null;
    }

    /**
     * The page's side: queues connection `id`'s whole request, sent to `port`, after every earlier
     * push.
     * @param {number} id
     * @param {number} port
     * @param {Uint8Array} request
     * @returns {Promise<void>}
     */
    push(id, port, request) {
        this.pushing = this.pushing.then(async () => {
            let at = 0;
            do {
                await this.slotEmpty();
                const part = request.subarray(at, at + CHUNK_BYTES);
                this.data.set(part);
                at += part.length;
                Atomics.store(this.words, SLOT.ID, id);
                Atomics.store(this.words, SLOT.PORT, port);
                Atomics.store(this.words, SLOT.LENGTH, part.length);
                Atomics.store(this.words, SLOT.LAST, at === request.length ? 1 : 0);
                Atomics.store(this.words, SLOT.STATE, STATE.FULL);
                Atomics.notify(this.words, SLOT.STATE);
            } while (at < request.length);
        });
        return this.pushing;
    }

    /** The worker's side: whether a connection's first chunk waits in the slot. */
    pending() {
        return Atomics.load(this.words, SLOT.STATE) === STATE.FULL;
    }

    /**
     * The worker's side: blocks until a connection's first chunk waits in the slot, or for
     * `timeout` milliseconds.
     * @param {number} timeout - `Infinity` for no limit.
     */
    waitPending(timeout) {
        Atomics.wait(this.words, SLOT.STATE, STATE.EMPTY, timeout);
    }

    /**
     * The worker's side: blocks until a whole connection's request has arrived and returns it.
     * @param {() => void} onEmptied - tells the page the slot is empty, after each chunk is taken.
     * @returns {{ id: number, port: number, request: Uint8Array }}
     */
    pop(onEmptied) {
        /** @type {Array<Uint8Array>} */
        const parts = [];
        let id = -1;
        let port = -1;
        for (;;) {
            while (Atomics.load(this.words, SLOT.STATE) === STATE.EMPTY) {
                Atomics.wait(this.words, SLOT.STATE, STATE.EMPTY);
            }
            const partId = Atomics.load(this.words, SLOT.ID);
            // ? The page pushes one connection's chunks back to back, so every chunk of a request
            // carries the id of its first.
            if (id === -1) {
                id = partId;
                port = Atomics.load(this.words, SLOT.PORT);
            }
            if (partId !== id) {
                throw new Error("connection queue: a chunk of another connection arrived");
            }
            parts.push(this.data.slice(0, Atomics.load(this.words, SLOT.LENGTH)));
            const last = Atomics.load(this.words, SLOT.LAST) === 1;
            Atomics.store(this.words, SLOT.STATE, STATE.EMPTY);
            onEmptied();
            if (last) break;
        }

        return { id, port, request: chunksJoin(parts) };
    }

    /** Resolves once the worker has emptied the slot. */
    async slotEmpty() {
        // ? The worker's message is handled in a later task than this check, so the wait is
        // recorded before `emptied` can run.
        while (Atomics.load(this.words, SLOT.STATE) !== STATE.EMPTY) {
            await new Promise((resolve) => {
                this.waiting = () => resolve(undefined);
            });
        }
    }

    /** The page's side: the worker's message that it emptied the slot (see `pop`). */
    emptied() {
        const waiting = this.waiting;
        this.waiting = null;
        waiting?.();
    }
}
