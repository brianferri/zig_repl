// The page's binding to the compiler. The compiler runs in a worker (see `workers/compiler.js`),
// so every call that reaches it is asynchronous and the page stays responsive while a line runs.
// `stop` ends whatever the compiler is doing by replacing its worker, which starts an empty
// session; the same replacement follows a crash. A compiled program runs in the program runner
// (see `runner.js`), and the environment's files are the page's own (see `environment.js`), each
// change passed on to the compiler's worker.

import { environmentFs, environmentSnapshot, environmentStore } from "./environment.js";
import { workerError } from "./dom.js";
import { programRunner } from "./runner.js";

/** @typedef {import("./http.js").HttpRequest} HttpRequest */
/** @typedef {import("./http.js").HttpResponse} HttpResponse */

/**
 * A node in the syntax tree, keyed by its `Ast` node index. `children` nest.
 * @typedef {object} AstNode
 * @property {number} id
 * @property {string} label
 * @property {number} lo - start index into the source.
 * @property {number} hi - end index into the source.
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
 * @property {number} cursor - the cursor's index into `buffer`.
 */

/**
 * A range of the snippet, as indices into it.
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

/** @typedef {import("./runner.js").RunHooks} RunHooks */
/** @typedef {import("./environment.js").FsEntry} FsEntry */
/** @typedef {import("./environment.js").Fs} Fs */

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
 * The compiler counts its spans in UTF-8 bytes of the text it read, and a string indexes UTF-16
 * code units.
 * @param {string} text
 * @returns {Uint32Array} the index into `text` of each byte offset into its UTF-8 encoding, up to
 *   and including its length; an offset inside a character maps to the character's start.
 */
function stringIndices(text) {
    const indices = new Uint32Array(new TextEncoder().encode(text).length + 1);
    let offset = 0;
    let index = 0;
    for (const character of text) {
        const codepoint = /** @type {number} */ (character.codePointAt(0));
        const bytes = codepoint < 0x80 ? 1 : codepoint < 0x800 ? 2 : codepoint < 0x10000 ? 3 : 4;
        indices.fill(index, offset, offset + bytes);
        offset += bytes;
        index += character.length;
    }
    indices[offset] = index;
    return indices;
}

/**
 * Converts the spans of `nodes`, and of their children, from byte offsets to indices (see
 * `stringIndices`).
 * @param {Array<{ lo?: number, hi?: number, children?: Array<AstNode> }>} nodes
 * @param {Uint32Array} indices
 */
function spanIndices(nodes, indices) {
    const pending = [...nodes];
    for (let node = pending.pop(); node !== undefined; node = pending.pop()) {
        if (node.lo !== undefined) node.lo = indices[node.lo] ?? node.lo;
        if (node.hi !== undefined) node.hi = indices[node.hi] ?? node.hi;
        pending.push(...(node.children ?? []));
    }
}

/** The whitespace the compiler trims off an input before it reads it (see `Repl.inputTrimmed`). */
const INPUT_TRIMMED = /^[ \t\r\n]+|[ \t\r\n]+$/g;

/**
 * A reply from the compiler's worker: the operation's value, or the error that stopped it.
 * @typedef {{ ok: true, value: unknown } | { ok: false, error: string }} Reply
 */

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
    const store = environmentStore();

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
        const [files, directories] = environmentSnapshot(store);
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

    const fs = environmentFs(store, passOn);

    /**
     * Compiles the environment's file at `path` for the program runner, with why the compiler
     * stopped in place of compile errors when it did.
     * @type {import("./runner.js").Compile}
     */
    async function compile(path) {
        const reply = await guarded("compile", [path]);
        if (!reply.ok) return { program: null, text: restartedText(reply.error) };
        return /** @type {{ program: Uint8Array | null, text: string }} */ (reply.value);
    }

    const { run, serve, stopProgram } = programRunner(compile);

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
            /** @type {Outline} */
            let parsed;
            try {
                parsed = /** @type {Outline} */ (JSON.parse(String(reply.value)));
            } catch (error) {
                return outlineEmpty(`the outline isn't valid JSON: ${String(error)}`);
            }
            const indices = stringIndices(parsed.source);
            spanIndices(parsed.ast, indices);
            spanIndices(parsed.zir, indices);
            return parsed;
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
            /** @type {Array<LoweredFunction>} */
            let functions;
            try {
                ({ functions } = /** @type {{ functions: Array<LoweredFunction> }} */ (
                    JSON.parse(text)
                ));
            } catch (error) {
                return { ok: false, text: `the lowering isn't valid JSON: ${String(error)}` };
            }
            const indices = stringIndices(source.replace(INPUT_TRIMMED, ""));
            for (const loweredFunction of functions) {
                const rows = [...loweredFunction.air, ...loweredFunction.mir];
                const spans = [...rows, ...loweredFunction.assembly].map((row) => row.span);
                spanIndices(spans.filter((span) => span !== null), indices);
            }
            return { ok: true, functions };
        },
        stop: () => restart("stopped"),
    };
}
