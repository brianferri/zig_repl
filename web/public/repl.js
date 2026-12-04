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
 * shared line editor from raw key bytes, and reject with why the compiler stopped when it does.
 * `run` compiles a file of the environment and runs the program (see `RunHooks`); the returned
 * promise settles when the program ends or `stopProgram` ends it.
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
 * @property {(httpRequest: HttpRequest, port: number) => Promise<HttpResponse | null>} serve
 * @property {() => void} stopProgram
 * @property {(source: string) => Promise<Lowering>} lower
 * @property {() => Promise<void>} stop
 */

/**
 * What a caller of `run` hears while the program runs: `onStart` once the program is compiled
 * and starting, `onListen` with the port each time the program starts listening on one, and
 * `onOutput` with what it prints as it prints it. With `onOutput`, the settled promise carries
 * only how the program ended; without it, everything the program printed too.
 * @typedef {object} RunHooks
 * @property {() => void} [onStart]
 * @property {(port: number) => void} [onListen]
 * @property {(text: string) => void} [onOutput]
 */

/** @typedef {import("./wasi.js").FsEntry} FsEntry */

/**
 * The environment's files, which `run` compiles and resolves `@import` against. Paths are
 * relative to the environment's root, with `/` between components. A change the page's tree
 * refuses throws why. The compiler's worker applies each change to a copy of its own, and a copy
 * that refuses one is replaced along with its worker (see `Hooks.onRestart`): the fresh worker
 * boots with the page's tree.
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
const ENVIRONMENT_ROOT = "/environment";

/** @param {string} path @returns {string} the page's tree path of the environment's `path`. */
function environmentPath(path) {
    return `${ENVIRONMENT_ROOT}/${path}`;
}

/**
 * Whether `path` names a place in the environment: one or more `/`-separated components, none
 * of them empty, `.` or `..`.
 * @param {string} path
 * @returns {boolean}
 */
function environmentPathValid(path) {
    const names = path.split("/");
    return names.every((name) => name !== "" && name !== "." && name !== "..");
}

/**
 * What a worker's `error` event reports: an uncaught exception arrives as an `ErrorEvent`, and a
 * script that failed to load as a plain `Event` (see
 * https://html.spec.whatwg.org/multipage/workers.html#worker-processing-model).
 * @param {Event} event
 * @returns {string}
 */
function workerError(event) {
    if (!(event instanceof ErrorEvent)) return "its script failed to load";
    return event.message;
}

/**
 * What the page hears from the binding: `onClear` runs for `:clear`; `onRestart` runs when the
 * compiler's worker is replaced, with the reason; `onBusy` runs when the compiler starts working
 * on requests and when it has replied to them all.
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
    store.mkdir(ENVIRONMENT_ROOT);

    /** @type {Worker} */
    let worker;
    /** Whether the worker is booting, when a crash fails the boot in place of a restart. */
    let booting = false;
    /** @type {Map<number, (reply: Reply) => void>} */
    const pending = new Map();
    let requestNext = 1;
    /**
     * Why the compiler is down, once a fresh worker failed to boot. Every request fails with it
     * until `stop` restarts the worker, so a failed restart isn't repeated on each request.
     * @type {string | null}
     */
    let failure = null;

    /**
     * Sends a request to the compiler's worker.
     * @param {string} op
     * @param {Array<unknown>} args
     * @returns {Promise<Reply>}
     */
    function request(op, args) {
        if (failure !== null) return Promise.resolve({ ok: false, error: failure });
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
    function resolveReply(id, reply) {
        const resolve = pending.get(id);
        if (resolve === undefined) return;
        pending.delete(id);
        if (pending.size === 0) hooks.onBusy?.(false);
        resolve(reply);
    }

    /**
     * Fails every request still waiting with `reason`.
     * @param {string} reason
     */
    function failPending(reason) {
        for (const id of [...pending.keys()]) resolveReply(id, { ok: false, error: reason });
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
        for (const entry of store.list(ENVIRONMENT_ROOT)) {
            if (entry.kind === "directory") {
                directories.push(entry.path);
                continue;
            }
            const node = store.lookup(environmentPath(entry.path));
            if (node !== null && node.type === "file") files.push([entry.path, node.data.slice()]);
        }
        return [files, directories];
    }

    /**
     * Starts a compiler worker and boots it with the environment's files. A crash while it boots
     * fails the boot, since a fresh worker would crash the same way.
     * @returns {Promise<Reply>}
     */
    async function start() {
        worker = new Worker(new URL("./workers/compiler.js", import.meta.url), { type: "module" });
        worker.addEventListener("message", (event) => {
            const { data } = event;
            if (data.event === "clear") {
                hooks.onClear?.();
                return;
            }
            const { id, ok, value, error } = data;
            resolveReply(id, ok ? { ok: true, value } : { ok: false, error });
        });
        worker.addEventListener("error", (event) => {
            const reason = `the compiler crashed: ${workerError(event)}`;
            if (!booting) {
                void restart(reason);
                return;
            }
            worker.terminate();
            failPending(reason);
        });
        const [files, directories] = snapshot();
        booting = true;
        try {
            return await request("boot", [module, files, directories]);
        } finally {
            booting = false;
        }
    }

    /**
     * Replaces the compiler's worker with a fresh one. Requests still waiting get `reason`, and a
     * fresh worker that fails to boot is reported the same way and leaves the compiler down.
     * @param {string} reason
     */
    async function restart(reason) {
        worker.terminate();
        failPending(reason);
        hooks.onRestart?.(reason);
        failure = null;
        const booted = await start();
        if (booted.ok) return;
        worker.terminate();
        failure = `the compiler failed to restart: ${booted.error}`;
        hooks.onRestart?.(failure);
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
        // a failure handed out by `restart` means that worker is already gone, and one handed
        // out while the compiler is down means there is no worker to replace.
        if (!reply.ok && worker === workerAsked && failure === null) {
            await restart(`the compiler stopped: ${reply.error}`);
        }
        return reply;
    }

    /**
     * @param {string} error
     * @returns {string} why the compiler stopped, and that its session was restarted, unless the
     *   compiler is down.
     */
    function restartedText(error) {
        if (failure !== null) return `${error}\n`;
        return `${error}; the session was restarted\n`;
    }

    /**
     * @param {Reply} reply - a reply to a request that went through `guarded`.
     * @returns {unknown} the reply's value; a failed reply throws why the compiler stopped.
     */
    function replyValue(reply) {
        if (!reply.ok) throw new Error(restartedText(reply.error).trimEnd());
        return reply.value;
    }

    /**
     * @param {string} op
     * @param {string} line
     * @returns {Promise<string>} the result text, or why the compiler stopped.
     */
    async function text(op, line) {
        const reply = await guarded(op, [line]);
        return reply.ok ? String(reply.value) : restartedText(reply.error);
    }

    /**
     * @param {string} op
     * @param {Array<unknown>} args
     * @returns {Promise<InputState>} the shared line editor's state after `op`.
     */
    async function inputStateAfter(op, args) {
        return /** @type {InputState} */ (replyValue(await guarded(op, args)));
    }

    // ? The themes are fixed when the compiler is built, so a failure to load them is a defect, and
    // the page fails to start with it.
    const themesReply = await request("themes", []);
    if (!themesReply.ok) throw new Error(`the themes failed to load: ${themesReply.error}`);
    /** @type {Array<Theme>} */
    let themeList;
    try {
        themeList = /** @type {Array<Theme>} */ (JSON.parse(String(themesReply.value)));
    } catch (error) {
        throw new Error(`the themes aren't valid JSON: ${String(error)}`);
    }

    /**
     * Passes a change the page's tree took on to the compiler's worker, which applies it to its
     * copy, and replaces the worker when its copy refuses the change.
     * @param {string} op
     * @param {Array<unknown>} args
     */
    async function passOn(op, args) {
        const workerAsked = worker;
        const reply = await request(op, args);
        // ? A failure handed out by `restart`, or while the compiler is down, leaves the change to
        // the page's tree, which the next worker boots with.
        if (worker !== workerAsked || failure !== null) return;
        if (reply.ok && reply.value === true) return;
        const reason = reply.ok ? "it refused" : reply.error;
        await restart(`the compiler's copy of the environment failed to ${op}: ${reason}`);
    }

    /**
     * @param {string} path
     * @returns {Error} why `path` can't be changed.
     */
    function pathInvalid(path) {
        return new Error(`not a path in the environment: ${path}`);
    }

    /** @type {Fs} */
    const fs = {
        list: () => store.list(ENVIRONMENT_ROOT),
        read(path) {
            if (!environmentPathValid(path)) return "";
            const node = store.lookup(environmentPath(path));
            return node !== null && node.type === "file" ? decoder.decode(node.data) : "";
        },
        write(path, data) {
            if (!environmentPathValid(path)) throw pathInvalid(path);
            const bytes = encoder.encode(data);
            if (!store.write(environmentPath(path), bytes)) {
                throw new Error(`can't write ${path}: a folder is there or on the way to it`);
            }
            void passOn("write", [path, bytes]);
        },
        mkdir(path) {
            if (!environmentPathValid(path)) throw pathInvalid(path);
            if (!store.mkdir(environmentPath(path))) {
                throw new Error(`can't create ${path}: something is there or a file is on the way`);
            }
            void passOn("mkdir", [path]);
        },
        remove(path) {
            if (!environmentPathValid(path)) throw pathInvalid(path);
            if (!store.remove(environmentPath(path))) {
                throw new Error(`can't remove ${path}: nothing is there`);
            }
            void passOn("remove", [path]);
        },
        rename(from, to) {
            if (!environmentPathValid(from)) throw pathInvalid(from);
            if (!environmentPathValid(to)) throw pathInvalid(to);
            if (!store.rename(environmentPath(from), environmentPath(to))) {
                const reasons = `nothing is there, something is at ${to}, or ${to} is inside it`;
                throw new Error(`can't move ${from} to ${to}: ${reasons}`);
            }
            void passOn("rename", [from, to]);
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
     * queue its connections go through, the connections it hasn't closed yet and the ports it
     * listens on.
     * @typedef {object} Program
     * @property {Worker} worker
     * @property {(status: string) => void} finish
     * @property {ConnectionQueue | null} connectionQueue
     * @property {Map<number, PendingConnection>} connections
     * @property {Set<number>} ports
     */

    /** @type {Program | null} */
    let program = null;
    let connectionNext = 1;

    /**
     * Hands `httpRequest` to the running program as a new connection on the socket listening on
     * `port`.
     * @param {HttpRequest} httpRequest
     * @param {number} port
     * @returns {Promise<HttpResponse | null>} the program's response, once it closes the
     *   connection, or null when nothing listens on `port`.
     */
    function serve(httpRequest, port) {
        if (program === null || program.connectionQueue === null || !program.ports.has(port)) {
            return Promise.resolve(null);
        }
        const id = connectionNext;
        connectionNext += 1;
        const { connections, connectionQueue } = program;
        return new Promise((resolve) => {
            connections.set(id, { chunks: [], resolve });
            void connectionQueue.push(id, port, http.requestBytes(httpRequest));
        });
    }

    /**
     * Ends connection `id` with the response `respond` builds from what the program wrote on it.
     * @param {Program} owner
     * @param {number} id
     * @param {(chunks: Array<Uint8Array>) => HttpResponse} respond
     */
    function connectionEnd(owner, id, respond) {
        const connection = owner.connections.get(id);
        if (connection === undefined) return;
        owner.connections.delete(id);
        connection.resolve(respond(connection.chunks));
    }

    /**
     * Ends connection `id` with what the program wrote on it.
     * @param {Program} owner
     * @param {number} id
     */
    function connectionClose(owner, id) {
        connectionEnd(owner, id, (chunks) => http.responseParse(http.chunksJoin(chunks)));
    }

    /**
     * Ends connection `id`, which the program refused: its socket stopped listening, or its
     * backlog was full.
     * @param {Program} owner
     * @param {number} id
     */
    function connectionRefuse(owner, id) {
        const message = "the program refused the connection\n";
        connectionEnd(owner, id, () => http.responseText(502, message));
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
        if (!environmentPathValid(path)) return `not a file path: ${path}\n`;
        const reply = await guarded("compile", [path]);
        if (!reply.ok) return restartedText(reply.error);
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
                ports: new Set(),
            };

            /** @param {string} status */
            function finish(status) {
                if (program !== owner) return;
                program = null;
                programWorker.terminate();
                const message = "the program ended before it responded\n";
                for (const id of [...owner.connections.keys()]) {
                    connectionEnd(owner, id, () => http.responseText(502, message));
                }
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
                        owner.ports.add(data.port);
                        onListen?.(data.port);
                        break;
                    case "stopped-listening":
                        owner.ports.delete(data.port);
                        break;
                    case "emptied":
                        owner.connectionQueue?.emptied();
                        break;
                    case "refused":
                        connectionRefuse(owner, data.id);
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
            /** @type {(error: string) => Outline} */
            const outlineEmpty = (error) => ({ source: "", ast: [], zir: [], error });
            if (!reply.ok) return outlineEmpty(reply.error);
            // ? The compiler writes the outline as JSON, or an empty outline naming its error, so
            // text that doesn't parse is a defect worth showing.
            try {
                return /** @type {Outline} */ (JSON.parse(String(reply.value)));
            } catch (error) {
                return outlineEmpty(`the outline isn't valid JSON: ${String(error)}`);
            }
        },
        feed: (bytes) => inputStateAfter("feed", [bytes]),
        inputState: () => inputStateAfter("inputState", []),
        async takeSubmitted() {
            return /** @type {string | null} */ (replyValue(await guarded("takeSubmitted", [])));
        },
        themes: () => themeList,
        fs,
        run,
        serve,
        stopProgram,
        async lower(source) {
            const reply = await guarded("lower", [source]);
            if (!reply.ok) return { ok: false, text: reply.error };
            const { ok, text } = /** @type {{ ok: boolean, text: string }} */ (reply.value);
            if (!ok) return { ok: false, text };
            // ? As for the outline, text that doesn't parse is a defect worth showing.
            try {
                const { functions } = /** @type {{ functions: Array<LoweredFunction> }} */ (
                    JSON.parse(text)
                );
                return { ok: true, functions };
            } catch (error) {
                return { ok: false, text: `the lowering isn't valid JSON: ${String(error)}` };
            }
        },
        stop: () => restart("stopped"),
    };
}
