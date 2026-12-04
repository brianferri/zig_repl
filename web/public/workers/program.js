// The worker that runs one compiled program: it instantiates the program against a WASI host of
// its own, posts each write to standard output and error to the page as it happens, and posts how
// the program ended. A program runs here for as long as it takes, so the page stays responsive,
// and the page stops it by terminating this worker.

import { ProcExit, Wasi } from "../Wasi.js";
import { ConnectionQueue } from "../ConnectionQueue.js";

/**
 * The page's request: the compiled program's bytes, and, on a cross-origin isolated page, the
 * memory of the queue its listening sockets' connections arrive through (see `ConnectionQueue`).
 * @typedef {object} Request
 * @property {Uint8Array<ArrayBuffer>} program
 * @property {SharedArrayBuffer | null} queueMemory
 */

/**
 * The part of the worker's global scope this script uses; the page's DOM typing declares `self`
 * as a window.
 * @typedef {object} Scope
 * @property {(message: unknown, transfer?: Array<Transferable>) => void} postMessage
 * @property {(type: "message", listener: RequestListener) => void} addEventListener
 */

/** @typedef {(event: MessageEvent<Request>) => void} RequestListener */

const scope = /** @type {Scope} */ (/** @type {unknown} */ (self));

scope.addEventListener("message", async (event) => {
    const { queueMemory } = event.data;
    const connectionQueue = queueMemory === null ? null : new ConnectionQueue(queueMemory);
    /**
     * The connections taken from the queue and not accepted yet, by the port they were sent to,
     * and how many each port may queue. A port is here while the program listens on it.
     * @type {Map<number, { connections: Array<import("../Wasi.js").Connection>, max: number }>}
     */
    const backlogs = new Map();

    /** @param {number} id */
    function refuse(id) {
        scope.postMessage({ event: "refused", id });
    }

    /**
     * Takes the queue's next connection, blocking until a whole one arrives, and queues it on its
     * port's backlog, or refuses it when nothing listens there or the backlog is full.
     * @param {ConnectionQueue} queue
     */
    function take(queue) {
        const { id, port, request } = queue.pop(() => scope.postMessage({ event: "emptied" }));
        const backlog = backlogs.get(port);
        if (backlog === undefined || backlog.connections.length >= backlog.max) {
            refuse(id);
            return;
        }
        backlog.connections.push({ id, request });
    }

    /**
     * Takes every connection waiting in the queue.
     * @param {ConnectionQueue} queue
     * @returns {boolean} whether one was waiting.
     */
    function drain(queue) {
        let taken = false;
        while (queue.pending()) {
            take(queue);
            taken = true;
        }
        return taken;
    }

    /** @type {import("../Wasi.js").ListenerHost | undefined} */
    const listener = connectionQueue === null ? undefined : {
        listen(port, backlog) {
            backlogs.set(port, { connections: [], max: backlog });
            scope.postMessage({ event: "listening", port });
        },
        stopListening(port) {
            for (const { id } of backlogs.get(port)?.connections ?? []) refuse(id);
            backlogs.delete(port);
            scope.postMessage({ event: "stopped-listening", port });
        },
        accept(port) {
            for (;;) {
                const backlog = backlogs.get(port);
                if (backlog === undefined) throw new Error("program: accepting on an unbound port");
                const connection = backlog.connections.shift();
                if (connection !== undefined) return connection;
                take(connectionQueue);
            }
        },
        pending(port) {
            drain(connectionQueue);
            return (backlogs.get(port)?.connections.length ?? 0) > 0;
        },
        waitPending(timeout) {
            if (drain(connectionQueue)) return;
            connectionQueue.waitPending(timeout);
            drain(connectionQueue);
        },
        send(id, chunk) {
            scope.postMessage({ event: "send", id, chunk }, [chunk.buffer]);
        },
        close(id) {
            scope.postMessage({ event: "close", id });
        },
    };
    const wasi = new Wasi({
        onOutput(chunk) {
            scope.postMessage({ event: "output", chunk }, [chunk.buffer]);
        },
        listener,
    });

    let instance;
    try {
        const source = /** @type {BufferSource} */ (event.data.program);
        ({ instance } = await WebAssembly.instantiate(source, {
            wasi_snapshot_preview1: wasi.imports(),
            wasix_32v1: wasi.wasixImports(),
        }));
    } catch (error) {
        const status = `[the program failed to load: ${String(error)}]`;
        scope.postMessage({ event: "exit", status });
        return;
    }

    const { memory, _start: start } = instance.exports;
    if (!(memory instanceof WebAssembly.Memory) || typeof start !== "function") {
        const status = "[the program doesn't export a memory and `_start`]";
        scope.postMessage({ event: "exit", status });
        return;
    }
    wasi.setMemory(memory);

    let status = "";
    try {
        /** @type {() => void} */ (start)();
    } catch (error) {
        if (!(error instanceof ProcExit)) status = `[trap: ${String(error)}]`;
        else if (error.code !== 0) status = `[exit ${error.code}]`;
    }
    scope.postMessage({ event: "exit", status });
});
