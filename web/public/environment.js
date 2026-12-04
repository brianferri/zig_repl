// The environment's files: the tree a program compiles from and resolves `@import` against. The
// page's copy lives in a WASI tree it reads synchronously, and every change is passed on to the
// compiler's worker, which compiles from its own copy (see `repl.js`). Paths are relative to the
// environment's root, with `/` between components.

import { Wasi } from "./Wasi.js";

/** @typedef {import("./Wasi.js").FsEntry} FsEntry */

/**
 * The environment's files, which `run` compiles and resolves `@import` against. A change the
 * page's tree refuses throws why. The compiler's worker applies each change to a copy of its own,
 * and a copy that refuses one is replaced along with its worker (see `Hooks.onRestart`): the fresh
 * worker boots with the page's tree.
 * @typedef {object} Fs
 * @property {() => Array<FsEntry>} list
 * @property {(path: string) => string} read
 * @property {(path: string, data: string) => void} write
 * @property {(path: string) => void} mkdir
 * @property {(path: string) => void} remove
 * @property {(from: string, to: string) => void} rename
 */

/**
 * Passes a change the page's tree took on to the compiler's worker: the operation's name and its
 * arguments, as the worker's operations take them.
 * @typedef {(op: string, args: Array<unknown>) => Promise<void>} PassOn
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
export function environmentPathValid(path) {
    const names = path.split("/");
    return names.every((name) => name !== "" && name !== "." && name !== "..");
}

/** @returns {Wasi} a page's tree with an empty environment. */
export function environmentStore() {
    const store = new Wasi();
    store.mkdir(ENVIRONMENT_ROOT);
    return store;
}

/**
 * @param {Wasi} store
 * @returns {[Array<[string, Uint8Array]>, Array<string>]} the environment's files and
 * directories in `store`.
 */
export function environmentSnapshot(store) {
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
 * @param {string} path
 * @returns {Error} why `path` can't be changed.
 */
function pathInvalid(path) {
    return new Error(`not a path in the environment: ${path}`);
}

/**
 * The environment's files in `store`, each change passed on through `passOn`.
 * @param {Wasi} store
 * @param {PassOn} passOn
 * @returns {Fs}
 */
export function environmentFs(store, passOn) {
    const encoder = new TextEncoder();
    const decoder = new TextDecoder();
    return {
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
}
