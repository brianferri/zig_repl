// The worker that runs the compiler: it owns the WASI tree and the compiler's wasm instance, and
// handles the page's requests one at a time, in the order they arrive (see `repl.js`). A line
// runs here for as long as it takes, so the page stays responsive, and the page stops a runaway
// line by terminating this worker and starting another.
//
// Memory-growth trap: any export that allocates can grow linear memory, detaching the old
// `memory.buffer`, so every view into it is taken after the call that produced the bytes.

import { Wasi } from "../Wasi.js";
import * as tar from "../tar.js";

/** Where the environment's files live in the WASI tree, which the compiler compiles from. */
const ENVIRONMENT_ROOT = "/cache/environment";

/** @param {string} path @returns {string} the WASI tree path of the environment's `path`. */
function environmentPath(path) {
    return `${ENVIRONMENT_ROOT}/${path}`;
}

/**
 * @typedef {object} Exports
 * @property {WebAssembly.Memory} memory
 * @property {() => number} replInit
 * @property {() => number} replInputPtr
 * @property {() => number} replInputBytesMax
 * @property {() => number} replResultPtr
 * @property {() => number} replResultLen
 * @property {(len: number) => void} replEvalLine
 * @property {(len: number) => void} replPreview
 * @property {(len: number) => void} replOutline
 * @property {(len: number) => number} replInputFeed
 * @property {() => number} replInputBufferPtr
 * @property {() => number} replInputBufferLen
 * @property {() => number} replInputCursor
 * @property {() => number} replInputTakeSubmitted
 * @property {() => number} replInputSubmittedPtr
 * @property {() => void} replThemes
 * @property {(len: number) => number} replCompile
 * @property {(len: number) => number} replLower
 */

/**
 * A request from the page: `op` names the operation, `args` its arguments.
 * @typedef {object} Request
 * @property {number} id
 * @property {string} op
 * @property {Array<unknown>} args
 */

/**
 * The part of the worker's global scope this script uses; the page's DOM typing declares `self`
 * as a window.
 * @typedef {object} Scope
 * @property {(message: unknown) => void} postMessage
 * @property {(type: "message", listener: RequestListener) => void} addEventListener
 */

/** @typedef {(event: MessageEvent<Request>) => void} RequestListener */

const scope = /** @type {Scope} */ (/** @type {unknown} */ (self));
const encoder = new TextEncoder();
const decoder = new TextDecoder();

const wasi = new Wasi();
/** @type {Exports | null} */
let wasm = null;

/** @returns {Exports} the instance's exports, once `boot` has run. */
function exports() {
    if (wasm === null) throw new Error("the compiler hasn't booted");
    return wasm;
}

/**
 * Puts `bytes` in the input buffer and returns their length. Bytes that don't fit stay out, and
 * the export the length is passed to reports the input as too long.
 * @param {Uint8Array} bytes
 * @returns {number}
 */
function input(bytes) {
    const instance = exports();
    if (bytes.length > instance.replInputBytesMax()) return bytes.length;
    new Uint8Array(instance.memory.buffer).set(bytes, instance.replInputPtr());
    return bytes.length;
}

/**
 * @param {number} ptr
 * @param {number} len
 * @returns {string}
 */
function readString(ptr, len) {
    return decoder.decode(new Uint8Array(exports().memory.buffer, ptr, len));
}

/** @returns {string} the result buffer's contents. */
function result() {
    const instance = exports();
    return readString(instance.replResultPtr(), instance.replResultLen());
}

/**
 * Runs an export over `text` in the input buffer and returns the result buffer's contents.
 * @param {(len: number) => unknown} wasmFn
 * @param {string} text
 * @returns {string}
 */
function call(wasmFn, text) {
    wasmFn(input(encoder.encode(text)));
    return result();
}

/**
 * @returns {{ buffer: string, cursor: number }} the shared line editor's line, and its cursor as
 *   an index into that string: the editor counts the cursor in UTF-8 bytes.
 */
function inputState() {
    const instance = exports();
    const pointer = instance.replInputBufferPtr();
    const buffer = readString(pointer, instance.replInputBufferLen());
    const cursor = readString(pointer, instance.replInputCursor()).length;
    return { buffer, cursor };
}

/**
 * Loads the standard library and the environment's files into the WASI tree, instantiates the
 * compiler, and stands up its sessions.
 * @param {WebAssembly.Module} module
 * @param {Array<[string, Uint8Array]>} files - the environment's files by path.
 * @param {Array<string>} directories - the environment's directories, empty ones included.
 */
async function boot(module, files, directories) {
    const archive = await fetch(new URL("../lib.tar.gz", import.meta.url));
    if (!archive.ok || archive.body === null) throw new Error(`lib.tar.gz: ${archive.status}`);
    const unpacked = archive.body.pipeThrough(new DecompressionStream("gzip"));
    wasi.populateLib(tar.extract(new Uint8Array(await new Response(unpacked).arrayBuffer())));
    wasi.mkdir(ENVIRONMENT_ROOT);
    for (const path of directories) wasi.mkdir(environmentPath(path));
    for (const [path, data] of files) wasi.write(environmentPath(path), data);

    const instance = await WebAssembly.instantiate(module, {
        wasi_snapshot_preview1: wasi.imports(),
        wasix_32v1: wasi.wasixImports(),
        env: {
            replClearOutput() {
                scope.postMessage({ event: "clear" });
            },
        },
    });
    wasm = /** @type {Exports} */ (/** @type {unknown} */ (instance.exports));
    wasi.setMemory(wasm.memory);
    if (wasm.replInit() === 0) throw new Error(result().trim());
}

/**
 * The operations the page requests, by name. Each runs synchronously against the instance;
 * `boot` is the one that awaits.
 * @type {Record<string, (...args: Array<any>) => unknown>}
 */
const operations = {
    boot,
    evalLine: (/** @type {string} */ line) => call(exports().replEvalLine, line),
    preview: (/** @type {string} */ line) => call(exports().replPreview, line),
    outline: (/** @type {string} */ line) => call(exports().replOutline, line),
    feed(/** @type {Uint8Array} */ bytes) {
        const instance = exports();
        const step = instance.replInputBytesMax();
        for (let at = 0; at < bytes.length; at += step) {
            const fed = instance.replInputFeed(input(bytes.subarray(at, at + step))) !== 0;
            if (!fed) throw new Error(`the line editor failed: ${result()}`);
        }
        return inputState();
    },
    inputState,
    takeSubmitted() {
        const instance = exports();
        const len = instance.replInputTakeSubmitted();
        return len < 0 ? null : readString(instance.replInputSubmittedPtr(), len);
    },
    themes() {
        exports().replThemes();
        return result();
    },
    lower(/** @type {string} */ source) {
        const ok = exports().replLower(input(encoder.encode(source))) !== 0;
        return { ok, text: result() };
    },
    compile(/** @type {string} */ path) {
        const compiled = exports().replCompile(input(encoder.encode(path))) !== 0;
        if (!compiled) return { program: null, text: result() };
        const emitted = wasi.lookup(result());
        if (emitted === null || emitted.type !== "file") {
            return { program: null, text: "the compiler didn't emit a program\n" };
        }
        return { program: emitted.data.slice(), text: "" };
    },
    write(/** @type {string} */ path, /** @type {Uint8Array} */ data) {
        return wasi.write(environmentPath(path), data);
    },
    mkdir: (/** @type {string} */ path) => wasi.mkdir(environmentPath(path)),
    remove: (/** @type {string} */ path) => wasi.remove(environmentPath(path)),
    rename: (/** @type {string} */ from, /** @type {string} */ to) => {
        return wasi.rename(environmentPath(from), environmentPath(to));
    },
};

// ? Requests run strictly in arrival order: `boot` awaits, so each request waits on the one
// before it.
let queue = Promise.resolve();

scope.addEventListener("message", (event) => {
    const { id, op, args } = event.data;
    queue = queue.then(async () => {
        const operation = operations[op];
        if (operation === undefined) {
            scope.postMessage({ id, ok: false, error: `unknown operation: ${op}` });
            return;
        }
        try {
            scope.postMessage({ id, ok: true, value: await operation(...args) });
        } catch (error) {
            // ? A trap leaves the instance mid-update, so the page replaces this worker.
            scope.postMessage({ id, ok: false, error: String(error) });
        }
    });
});
