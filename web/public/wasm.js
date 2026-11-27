// The page's binding to the compiler. The compiler runs in a worker (see `workers/compiler.js`),
// so every call that reaches it is asynchronous and the page stays responsive while a line runs.
// `stop` ends whatever the compiler is doing by replacing its worker, which starts an empty
// session; the same replacement follows a crash. A compiled program runs in a worker of its own
// (see `workers/program.js`), which `stopProgram` ends.
//
// The environment's files live here, in a WASI tree the page reads synchronously, and every change
// is passed on to the compiler's worker, which compiles from its own copy.

import { Wasi } from "./wasi.js";
import { ConnectionQueue } from "./ConnectionQueue.js";
import * as http from "./http.js";

/** @typedef {import("./http.js").HttpRequest} HttpRequest */
/** @typedef {import("./http.js").HttpResponse} HttpResponse */

/**
 * A node in the syntax tree, keyed by its `Ast` node index. `children` nest.
 * @typedef {object} AstNode
 * @property {number} id
 * @property {string} label
 * @property {number} lo - start byte offset into the source.
 * @property {number} hi - end byte offset into the source.
 * @property {Array<AstNode>} children
 */

/**
 * A ZIR instruction: its index, its tag, the line the compiler's ZIR printer gives it, whether it
 * only tells the debugger something, and the source range it came from, when it has one in the
 * snippet.
 * @typedef {object} ZirNode
 * @property {number} id
 * @property {string} tag
 * @property {string} text
 * @property {boolean} debug
 * @property {number} [lo]
 * @property {number} [hi]
 */

/**
 * Structured lowering of one input: the source plus the syntax tree and the ZIR instructions
 * that index into it. `error` names why they are empty, when they are.
 * @typedef {object} Outline
 * @property {string} source
 * @property {Array<AstNode>} ast
 * @property {Array<ZirNode>} zir
 * @property {string} [error]
 */

/**
 * The shared line editor's state.
 * @typedef {object} InputState
 * @property {string} buffer - the current input line (may span multiple lines).
 * @property {number} cursor - byte offset of the cursor within `buffer`.
 */

/**
 * A range of the snippet's bytes.
 * @typedef {object} Span
 * @property {number} lo
 * @property {number} hi
 */

/**
 * An AIR instruction, or, with a null `id`, the name of a branch of the instruction above it.
 * `zir` is the ZIR instruction it came from (see `ZirNode.id`).
 * `debug` is whether it only tells the debugger something.
 * @typedef {object} AirRow
 * @property {number | null} id
 * @property {number} depth
 * @property {string | null} tag
 * @property {string} text
 * @property {boolean} debug
 * @property {number | null} zir
 * @property {Span | null} span
 */

/**
 * A MIR instruction and the AIR instruction it was generated from, null for code the backend adds
 * around the function's body. `debug` is whether it encodes to nothing.
 * @typedef {object} MirRow
 * @property {number} id
 * @property {number | null} air
 * @property {string} text
 * @property {boolean} debug
 * @property {Span | null} span
 */

/**
 * An assembly instruction and the MIR instruction it was lowered from, null for a label.
 * @typedef {object} AssemblyRow
 * @property {number | null} mir
 * @property {string | null} mnemonic
 * @property {string} text
 * @property {Span | null} span
 */

/**
 * A function of the explorer's snippet at each stage the backend lowers it through.
 * @typedef {object} LoweredFunction
 * @property {string} name
 * @property {Array<AirRow>} air
 * @property {Array<MirRow>} mir
 * @property {Array<AssemblyRow>} assembly
 */

/**
 * The functions of the explorer's snippet as the backend lowers them, or the compile error that
 * stopped it.
 * @typedef {{ ok: true, functions: Array<LoweredFunction> } | { ok: false, text: string }} Lowering
 */

/**
 * The interpreter, line in / text out. `evalLine` runs against the persistent session;
 * `preview` and `outline` leave it untouched. `feed`/`inputState`/`takeSubmitted` drive the
 * shared line editor from raw key bytes. `run` compiles a file of the environment and runs the
 * program (see `RunHooks`); the returned promise settles when the program ends or `stopProgram`
 * ends it.
 * @typedef {object} Binding
 * @property {(line: string) => Promise<string>} evalLine
 * @property {(line: string) => Promise<string>} preview
 * @property {(line: string) => Promise<Outline>} outline
 * @property {(bytes: Uint8Array) => Promise<InputState>} feed
 * @property {() => Promise<InputState>} inputState
 * @property {() => Promise<string | null>} takeSubmitted
 * @property {() => Array<Theme>} themes
 * @property {Fs} fs
 * @property {(path: string, hooks?: RunHooks) => Promise<string>} run
 * @property {(request: HttpRequest) => Promise<HttpResponse>} serve
 * @property {() => void} stopProgram
 * @property {() => boolean} programRunning
 * @property {(source: string) => Promise<Lowering>} lower
 * @property {() => Promise<void>} stop
 */

/**
 * What a caller of `run` hears while the program runs: `onStart` once the program is compiled
 * and starting, `onListen` once it first waits for a connection on its listening socket, and
 * `onOutput` with what it prints as it prints it. With `onOutput`, the settled promise carries
 * only how the program ended; without it, everything the program printed too.
 * @typedef {object} RunHooks
 * @property {() => void} [onStart]
 * @property {() => void} [onListen]
 * @property {(text: string) => void} [onOutput]
 */

/** @typedef {import("./wasi.js").FsEntry} FsEntry */

/**
 * The environment's files, which `run` compiles and resolves `@import` against. Paths are
 * relative to the environment's root, with `/` between components.
 * @typedef {object} Fs
 * @property {() => Array<FsEntry>} list
 * @property {(path: string) => string} read
 * @property {(path: string, data: string) => void} write
 * @property {(path: string) => void} mkdir
 * @property {(path: string) => void} remove
 * @property {(from: string, to: string) => void} rename
 */

/**
 * An RGB color, each channel 0-255.
 * @typedef {object} Rgb
 * @property {number} r
 * @property {number} g
 * @property {number} b
 */

/**
 * A prompt theme: its name, its accent (the terminal prompt color), and the
 * scheme's surface palette keyed by role. A non-terminal frontend paints its
 * background and body from `palette` and its prompt from `accent`.
 * @typedef {object} Theme
 * @property {string} name
 * @property {Rgb} accent
 * @property {Record<string, Rgb>} palette
 */

/**
 * A reply from the compiler's worker: the operation's value, or the error that stopped it.
 * @typedef {{ ok: true, value: unknown } | { ok: false, error: string }} Reply
 */

/** Where the environment's files live in the page's tree. */
const PROJECT_ROOT = "/project";

/**
 * Whether `path` names a place in the environment: one or more `/`-separated components, none
 * of them empty, `.` or `..`.
 * @param {string} path
 * @returns {boolean}
 */
function projectPathValid(path) {
    const names = path.split("/");
    return names.every((name) => name !== "" && name !== "." && name !== "..");
}

/**
 * The message of a worker's `error` event; a worker whose script failed to load raises a bare
 * event with an empty message.
 * @param {Event} event
 * @returns {string}
 */
function workerError(event) {
    const message = event instanceof ErrorEvent ? event.message : "";
    return message === "" ? "its script failed to load" : message;
}

/**
 * What the page hears from the binding: `onClear` runs for `:clear`; `onRestart` runs when the
 * compiler's worker is replaced, with the reason; `onBusy` runs when the compiler starts working
 * on requests and when it has answered them all.
 * @typedef {object} Hooks
 * @property {() => void} [onClear]
 * @property {(reason: string) => void} [onRestart]
 * @property {(busy: boolean) => void} [onBusy]
 */

/**
 * Compiles the compiler, starts its worker, and binds it.
 * @param {Hooks} [hooks]
 * @returns {Promise<Binding>}
 */
export async function loadRepl(hooks = {}) {
    const module = await WebAssembly.compileStreaming(fetch("./zig_repl.wasm"));
    const encoder = new TextEncoder();
    const decoder = new TextDecoder();

    const store = new Wasi();
    store.mkdir(PROJECT_ROOT);

    /** @type {Worker} */
    let worker;
    /** @type {Map<number, (reply: Reply) => void>} */
    const pending = new Map();
    let requestNext = 1;

    /**
     * Sends a request to the compiler's worker.
     * @param {string} op
     * @param {Array<unknown>} args
     * @returns {Promise<Reply>}
     */
    function request(op, args) {
        const id = requestNext;
        requestNext += 1;
        return new Promise((resolve) => {
            pending.set(id, resolve);
            if (pending.size === 1) hooks.onBusy?.(true);
            worker.postMessage({ id, op, args });
        });
    }

    /**
     * Hands `reply` to the request `id` waits on.
     * @param {number} id
     * @param {Reply} reply
     */
    function answer(id, reply) {
        const resolve = pending.get(id);
        if (resolve === undefined) return;
        pending.delete(id);
        if (pending.size === 0) hooks.onBusy?.(false);
        resolve(reply);
    }

    /**
     * @returns {[Array<[string, Uint8Array]>, Array<string>]} the environment's files and
     * directories.
     */
    function snapshot() {
        /** @type {Array<[string, Uint8Array]>} */
        const files = [];
        /** @type {Array<string>} */
        const directories = [];
        for (const entry of store.list(PROJECT_ROOT)) {
            if (entry.kind === "directory") {
                directories.push(entry.path);
                continue;
            }
            const node = store.lookup(`${PROJECT_ROOT}/${entry.path}`);
            if (node !== null && node.type === "file") files.push([entry.path, node.data.slice()]);
        }
        return [files, directories];
    }

    /**
     * Starts a compiler worker and boots it with the environment's files.
     * @returns {Promise<Reply>}
     */
    function start() {
        worker = new Worker(new URL("./workers/compiler.js", import.meta.url), { type: "module" });
        worker.addEventListener("message", (event) => {
            const { data } = event;
            if (data.event === "clear") {
                hooks.onClear?.();
                return;
            }
            const { id, ok, value, error } = data;
            answer(id, ok ? { ok: true, value } : { ok: false, error });
        });
        worker.addEventListener("error", (event) => {
            void restart(`the compiler crashed: ${workerError(event)}`);
        });
        const [files, directories] = snapshot();
        return request("boot", [module, files, directories]);
    }

    /**
     * Replaces the compiler's worker with a fresh one. Requests still waiting get `reason`.
     * @param {string} reason
     */
    async function restart(reason) {
        worker.terminate();
        for (const id of [...pending.keys()]) answer(id, { ok: false, error: reason });
        hooks.onRestart?.(reason);
        const booted = await start();
        if (!booted.ok) throw new Error(booted.error);
    }

    const booted = await start();
    if (!booted.ok) throw new Error(booted.error);

    /**
     * Runs a request whose failure means the worker's instance can't be trusted, and replaces the
     * worker after one.
     * @param {string} op
     * @param {Array<unknown>} args
     * @returns {Promise<Reply>}
     */
    async function guarded(op, args) {
        const workerAsked = worker;
        const reply = await request(op, args);
        // ? A failure from the worker this request went to means its instance can't be trusted;
        // a failure handed out by `restart` means that worker is already gone.
        if (!reply.ok && worker === workerAsked) {
            await restart(`the compiler stopped: ${reply.error}`);
        }
        return reply;
    }

    /**
     * @param {string} op
     * @param {string} line
     * @returns {Promise<string>} the result text, or why the compiler stopped.
     */
    async function text(op, line) {
        const reply = await guarded(op, [line]);
        return reply.ok ? String(reply.value) : `${reply.error}; the session was restarted\n`;
    }

    /** @type {InputState} */
    const emptyInput = { buffer: "", cursor: 0 };

    /** @type {Array<Theme>} */
    let themeList = [];
    const themesReply = await request("themes", []);
    if (themesReply.ok) {
        try {
            themeList = /** @type {Array<Theme>} */ (JSON.parse(String(themesReply.value)));
        } catch {
            themeList = [];
        }
    }

    /** @type {Fs} */
    const fs = {
        list: () => store.list(PROJECT_ROOT),
        read(path) {
            if (!projectPathValid(path)) return "";
            const node = store.lookup(`${PROJECT_ROOT}/${path}`);
            return node !== null && node.type === "file" ? decoder.decode(node.data) : "";
        },
        write(path, data) {
            if (!projectPathValid(path)) return;
            const bytes = encoder.encode(data);
            if (store.write(`${PROJECT_ROOT}/${path}`, bytes)) void request("write", [path, bytes]);
        },
        mkdir(path) {
            if (!projectPathValid(path)) return;
            if (store.mkdir(`${PROJECT_ROOT}/${path}`)) void request("mkdir", [path]);
        },
        remove(path) {
            if (!projectPathValid(path)) return;
            if (store.remove(`${PROJECT_ROOT}/${path}`)) void request("remove", [path]);
        },
        rename(from, to) {
            if (!projectPathValid(from) || !projectPathValid(to)) return;
            const moved = store.rename(`${PROJECT_ROOT}/${from}`, `${PROJECT_ROOT}/${to}`);
            if (moved) void request("rename", [from, to]);
        },
    };

    /**
     * A connection waiting on the program's response: the bytes the program wrote on it so far,
     * and how to hand over the parsed response once the program closes it.
     * @typedef {object} PendingConnection
     * @property {Array<Uint8Array>} chunks
     * @property {(response: HttpResponse) => void} resolve
     */

    /**
     * The running program: its worker, how to finish its `run`, and, on an isolated page, the
     * queue its connections go through and the connections it hasn't closed yet.
     * @typedef {object} Program
     * @property {Worker} worker
     * @property {(status: string) => void} finish
     * @property {ConnectionQueue | null} connectionQueue
     * @property {Map<number, PendingConnection>} connections
     */

    /** @type {Program | null} */
    let program = null;
    let connectionNext = 1;

    /**
     * Hands `request` to the running program as a new connection on its listening socket.
     * @param {HttpRequest} request
     * @returns {Promise<HttpResponse>} the program's response, once it closes the connection.
     */
    function serve(request) {
        if (program === null) {
            return Promise.resolve(http.responseText(503, "no program is running\n"));
        }
        if (program.connectionQueue === null) {
            const message = "serving needs a cross-origin isolated page\n";
            return Promise.resolve(http.responseText(503, message));
        }
        const id = connectionNext;
        connectionNext += 1;
        const { connections, connectionQueue } = program;
        return new Promise((resolve) => {
            connections.set(id, { chunks: [], resolve });
            void connectionQueue.push(id, http.requestBytes(request));
        });
    }

    /**
     * Ends connection `id` with what the program wrote on it.
     * @param {Program} owner
     * @param {number} id
     */
    function connectionClose(owner, id) {
        const connection = owner.connections.get(id);
        if (connection === undefined) return;
        owner.connections.delete(id);
        let length = 0;
        for (const chunk of connection.chunks) length += chunk.length;
        const bytes = new Uint8Array(length);
        let at = 0;
        for (const chunk of connection.chunks) {
            bytes.set(chunk, at);
            at += chunk.length;
        }
        connection.resolve(http.responseParse(bytes));
    }

    function stopProgram() {
        if (program === null) return;
        program.worker.terminate();
        program.finish("[stopped]");
    }

    /**
     * @param {string} path
     * @param {RunHooks} [runHooks]
     * @returns {Promise<string>}
     */
    async function run(path, runHooks = {}) {
        const { onStart, onListen, onOutput } = runHooks;
        stopProgram();
        if (!projectPathValid(path)) return `not a file path: ${path}\n`;
        const reply = await guarded("compile", [path]);
        if (!reply.ok) return `${reply.error}; the session was restarted\n`;
        const compiled = /** @type {{ program: Uint8Array | null, text: string }} */ (reply.value);
        if (compiled.program === null) return compiled.text;
        const bytes = compiled.program;

        return new Promise((resolve) => {
            const programUrl = new URL("./workers/program.js", import.meta.url);
            const programWorker = new Worker(programUrl, { type: "module" });
            const stream = new TextDecoder();
            let output = "";
            /** @param {string} piece */
            function emit(piece) {
                if (onOutput === undefined) output += piece;
                else onOutput(piece);
            }
            const sharing = typeof SharedArrayBuffer === "function";
            const queueMemory = sharing && crossOriginIsolated ? ConnectionQueue.allocate() : null;
            /** @type {Program} */
            const owner = {
                worker: programWorker,
                finish,
                connectionQueue: queueMemory === null ? null : new ConnectionQueue(queueMemory),
                connections: new Map(),
            };

            /** @param {string} status */
            function finish(status) {
                if (program !== owner) return;
                program = null;
                programWorker.terminate();
                for (const connection of owner.connections.values()) {
                    const message = "the program ended before it answered\n";
                    connection.resolve(http.responseText(502, message));
                }
                owner.connections.clear();
                emit(stream.decode());
                const separator = output.length === 0 || output.endsWith("\n") ? "" : "\n";
                resolve(status.length === 0 ? output : `${output}${separator}${status}\n`);
            }

            program = owner;
            programWorker.addEventListener("message", (event) => {
                const { data } = event;
                switch (data.event) {
                    case "output":
                        emit(stream.decode(data.chunk, { stream: true }));
                        break;
                    case "listening":
                        onListen?.();
                        break;
                    case "send":
                        owner.connections.get(data.id)?.chunks.push(data.chunk);
                        break;
                    case "close":
                        connectionClose(owner, data.id);
                        break;
                    case "exit":
                        finish(data.status);
                        break;
                }
            });
            programWorker.addEventListener("error", (event) => {
                finish(`[the program crashed: ${workerError(event)}]`);
            });
            programWorker.postMessage({ program: bytes, queueMemory }, [bytes.buffer]);
            onStart?.();
        });
    }

    return {
        evalLine: (line) => text("evalLine", line),
        preview: (line) => text("preview", line),
        async outline(line) {
            const reply = await guarded("outline", [line]);
            try {
                if (reply.ok) return /** @type {Outline} */ (JSON.parse(String(reply.value)));
            } catch {
                return { source: "", ast: [], zir: [], error: "the outline was cut off" };
            }
            return { source: "", ast: [], zir: [], error: reply.ok ? "" : reply.error };
        },
        async feed(bytes) {
            const reply = await guarded("feed", [bytes]);
            return reply.ok ? /** @type {InputState} */ (reply.value) : emptyInput;
        },
        async inputState() {
            const reply = await guarded("inputState", []);
            return reply.ok ? /** @type {InputState} */ (reply.value) : emptyInput;
        },
        async takeSubmitted() {
            const reply = await guarded("takeSubmitted", []);
            return reply.ok ? /** @type {string | null} */ (reply.value) : null;
        },
        themes: () => themeList,
        fs,
        run,
        serve,
        stopProgram,
        programRunning: () => program !== null,
        async lower(source) {
            const reply = await guarded("lower", [source]);
            if (!reply.ok) return { ok: false, text: reply.error };
            const { ok, text } = /** @type {{ ok: boolean, text: string }} */ (reply.value);
            if (!ok) return { ok: false, text };
            const { functions } = /** @type {{ functions: Array<LoweredFunction> }} */ (
                JSON.parse(text)
            );
            return { ok: true, functions };
        },
        stop: () => restart("stopped"),
    };
}
