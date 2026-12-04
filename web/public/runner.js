// The program runner: runs a program compiled from the environment in a worker of its own (see
// `workers/program.js`), streams what it prints, and hands it the HTTP requests that reach the
// ports it listens on. One program runs at a time; running another, or `stopProgram`, ends it.

import { ConnectionQueue } from "./ConnectionQueue.js";
import { environmentPathValid } from "./environment.js";
import { workerError } from "./dom.js";
import * as http from "./http.js";

/** @typedef {import("./http.js").HttpRequest} HttpRequest */
/** @typedef {import("./http.js").HttpResponse} HttpResponse */

/**
 * What a caller of `run` hears while the program runs: `onStart` once the program is compiled
 * and starting, `onListen` with the port each time the program starts listening on one, and
 * `onOutput` with what it prints as it prints it. With `onOutput`, the settled promise carries
 * only how the program ended; when it's absent, everything the program printed too.
 * @typedef {object} RunHooks
 * @property {() => void} [onStart]
 * @property {(port: number) => void} [onListen]
 * @property {(text: string) => void} [onOutput]
 */

/**
 * Compiles the environment's file at a path: the program's bytes, or null with the text that says
 * why there isn't one.
 * @typedef {(path: string) => Promise<{ program: Uint8Array | null, text: string }>} Compile
 */

/**
 * `run` compiles a file of the environment through `Compile` and runs the program (see
 * `RunHooks`); the returned promise settles when the program ends or `stopProgram` ends it.
 * `serve` hands an HTTP request to the running program.
 * @typedef {object} ProgramRunner
 * @property {(path: string, hooks?: RunHooks) => Promise<string>} run
 * @property {(httpRequest: HttpRequest, port: number) => Promise<HttpResponse | null>} serve
 * @property {() => void} stopProgram
 */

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

/**
 * @param {Compile} compile
 * @returns {ProgramRunner}
 */
export function programRunner(compile) {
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
        const compiled = await compile(path);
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

    return { run, serve, stopProgram };
}
