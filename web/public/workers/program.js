// The worker that runs one compiled program: it instantiates the program against a WASI host of
// its own, posts each write to standard output and error to the page as it happens, and posts how
// the program ended. A program runs here for as long as it takes, so the page stays responsive,
// and the page stops it by terminating this worker.

import { Wasi } from "../wasi.js";
import { ConnectionQueue } from "../ConnectionQueue.js";

/**
 * The page's request: the compiled program's bytes, and, on a cross-origin isolated page, the
 * memory of the queue its listening socket's connections arrive through (see `ConnectionQueue`).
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
    /** Whether the program has asked for a connection yet. */
    let listening = false;
    /** @type {import("../wasi.js").ListenerHost | undefined} */
    const listener = connectionQueue === null ? undefined : {
        accept() {
            // ? The page tells the user requests reach the program once it waits for one.
            if (!listening) scope.postMessage({ event: "listening" });
            listening = true;
            return connectionQueue.pop();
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
        const exit = error instanceof Error ? /^proc_exit\((\d+)\)$/.exec(error.message) : null;
        if (exit === null) status = `[trap: ${String(error)}]`;
        else if (exit[1] !== "0") status = `[exit ${exit[1]}]`;
    }
    scope.postMessage({ event: "exit", status });
});
