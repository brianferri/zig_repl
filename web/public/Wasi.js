// A `wasi_snapshot_preview1` host for the browser: the system interface that the Zig compiler,
// compiled to wasm32-wasi, and the programs it emits run against. Files live in memory, in one
// tree whose top contains `lib` (the standard library) and `cache` (the compiler's session state).
// The guest sees standard input, output and error on descriptors 0, 1 and 2, and three
// preopened directories on 3, 4 and 5: `/lib`, `/cache`, and `.`, the whole tree.
//
// Every function of the interface is provided. Each one checks its arguments the way the
// specification describes and returns an error number for anything the guest got wrong. A failed
// assertion means the host itself is broken, and traps the guest. A call on a descriptor that lacks
// one of the rights the specification ties to the call returns `NOTCAPABLE`.
//
// Each file and directory carries an inode number and access, modification and change times. The
// compiler compares a file's size, inode and modification time to decide whether it changed since
// it last read it (see `Zcu.PerThread.updateFile`), so every change to a file's contents moves its
// modification time strictly forward, even two changes within the same clock tick.
//
// Linear memory can grow during any call into the guest, which detaches the old `ArrayBuffer`, so
// every view into it is taken fresh at the point of use.
//
// Preview 1 can only accept connections on a socket the host opened. A program opens, binds and
// listens on its own through four calls of WASIX, an extension that the vendored standard library
// uses to listen on WASI.
//
// @see https://github.com/WebAssembly/WASI/blob/main/legacy/preview1/docs.md
// @see https://wasix.org/docs/api-reference

/** The error numbers the functions return, named as in the specification's `errno` type. */
const ERRNO = Object.freeze({
    SUCCESS: 0,
    ADDRINUSE: 3,
    ADDRNOTAVAIL: 4,
    AFNOSUPPORT: 5,
    BADF: 8,
    EXIST: 20,
    FAULT: 21,
    FBIG: 22,
    ILSEQ: 25,
    INVAL: 28,
    ISDIR: 31,
    MFILE: 33,
    NAMETOOLONG: 37,
    NETDOWN: 38,
    NODEV: 43,
    NOENT: 44,
    NOSYS: 52,
    NOTDIR: 54,
    NOTEMPTY: 55,
    NOTCONN: 53,
    NOTSOCK: 57,
    NOTSUP: 58,
    PIPE: 64,
    PROTONOSUPPORT: 66,
    PERM: 63,
    SPIPE: 70,
    NOTCAPABLE: 76,
});

const FILETYPE = Object.freeze({
    CHARACTER_DEVICE: 2,
    DIRECTORY: 3,
    REGULAR_FILE: 4,
    SOCKET_STREAM: 6,
});

/** WASIX's address families, socket types and protocols, the values `sock_open` takes. */
const ADDRESS_FAMILY = Object.freeze({ INET4: 1, INET6: 2 });
const SOCK_TYPE = Object.freeze({ STREAM: 1 });
const SOCK_PROTO = Object.freeze({ IP: 0, TCP: 6 });

/**
 * The size of WASIX's `addr_port`: a family tag, a padding byte, and then the port, native endian,
 * and the address, in network order.
 */
const ADDR_PORT_SIZE = 110;
/** The ports a listener bound to port 0 gets one of, the range IANA leaves for dynamic use. */
const PORT_DYNAMIC_MIN = 49152;
export const PORT_MAX = 65535;
/** The most connections one socket queues, Linux's default `net.core.somaxconn`. */
const BACKLOG_MAX = 4096;

const RIFLAGS = Object.freeze({ RECV_PEEK: 1, ALL: 0x3 });
const SDFLAGS = Object.freeze({ WR: 2, ALL: 0x3 });

const OFLAGS = Object.freeze({ CREAT: 1, DIRECTORY: 2, EXCL: 4, TRUNC: 8, ALL: 0xf });
const FDFLAGS = Object.freeze({ APPEND: 1, ALL: 0x1f });
const FSTFLAGS = Object.freeze({ ATIM: 1, ATIM_NOW: 2, MTIM: 4, MTIM_NOW: 8, ALL: 0xf });
const LOOKUPFLAGS = Object.freeze({ ALL: 0x1 });
const WHENCE = Object.freeze({ SET: 0, CUR: 1, END: 2 });
const CLOCKID = Object.freeze({ REALTIME: 0, MONOTONIC: 1 });
const EVENTTYPE = Object.freeze({ CLOCK: 0, FD_READ: 1, FD_WRITE: 2 });
const SUBCLOCKFLAGS = Object.freeze({ ABSTIME: 1 });
const ADVICE_MAX = 5;

/** The rights a descriptor carries, named as in the specification's `rights` type. */
const RIGHTS = Object.freeze({
    FD_DATASYNC: 1n << 0n,
    FD_READ: 1n << 1n,
    FD_SEEK: 1n << 2n,
    FD_FDSTAT_SET_FLAGS: 1n << 3n,
    FD_SYNC: 1n << 4n,
    FD_TELL: 1n << 5n,
    FD_WRITE: 1n << 6n,
    FD_ADVISE: 1n << 7n,
    FD_ALLOCATE: 1n << 8n,
    PATH_CREATE_DIRECTORY: 1n << 9n,
    PATH_CREATE_FILE: 1n << 10n,
    PATH_LINK_SOURCE: 1n << 11n,
    PATH_LINK_TARGET: 1n << 12n,
    PATH_OPEN: 1n << 13n,
    FD_READDIR: 1n << 14n,
    PATH_READLINK: 1n << 15n,
    PATH_RENAME_SOURCE: 1n << 16n,
    PATH_RENAME_TARGET: 1n << 17n,
    PATH_FILESTAT_GET: 1n << 18n,
    PATH_FILESTAT_SET_SIZE: 1n << 19n,
    PATH_FILESTAT_SET_TIMES: 1n << 20n,
    FD_FILESTAT_GET: 1n << 21n,
    FD_FILESTAT_SET_SIZE: 1n << 22n,
    FD_FILESTAT_SET_TIMES: 1n << 23n,
    PATH_SYMLINK: 1n << 24n,
    PATH_REMOVE_DIRECTORY: 1n << 25n,
    PATH_UNLINK_FILE: 1n << 26n,
    POLL_FD_READWRITE: 1n << 27n,
    SOCK_SHUTDOWN: 1n << 28n,
    SOCK_ACCEPT: 1n << 29n,
    ALL: (1n << 30n) - 1n,
});

const IOVEC_SIZE = 8;
const FILESTAT_SIZE = 64;
const FDSTAT_SIZE = 24;
const PRESTAT_SIZE = 8;
const DIRENT_SIZE = 24;
const SUBSCRIPTION_SIZE = 48;
const EVENT_SIZE = 32;

/** The most descriptors open at once. */
const DESCRIPTOR_COUNT_MAX = 1024;
/** The most buffers one vectored read or write takes, POSIX `IOV_MAX`. */
const IOVS_LEN_MAX = 1024;
/** The longest path in bytes, Linux `PATH_MAX`. */
const PATH_LEN_MAX = 4096;
/** The longest name of one directory entry in bytes, Linux `NAME_MAX`. */
const NAME_LEN_MAX = 255;
/** The largest file in bytes: the size of the whole wasm32 address space. */
const FILE_SIZE_MAX = 2 ** 32;
/**
 * The most bytes one `crypto.getRandomValues` call fills.
 * @see https://developer.mozilla.org/en-US/docs/Web/API/Crypto/getRandomValues#exceptions
 */
const RANDOM_LEN_MAX = 65536;
/** How many distinct readings measuring the clocks' resolution looks for. */
const CLOCK_STEPS = 8;

/** The most readings measuring the clocks' resolution takes before it settles for what it saw. */
const CLOCK_READINGS_MAX = 10_000_000;

/**
 * The resolution of both clocks, in nanoseconds, once `clockResolution` has measured it.
 * @type {bigint | null}
 */
let clockResolutionMeasured = null;

const PREOPENS = ["/lib", "/cache", "."];

const textEncoder = new TextEncoder();
/** Decodes UTF-8, throwing on an invalid sequence: a path must be valid UTF-8. */
const textDecoderStrict = new TextDecoder("utf-8", { fatal: true });

/**
 * What every node stores about itself: its inode number, how many directory entries name it, and
 * its access, modification and change times in nanoseconds since the Unix epoch.
 * @typedef {object} Inode
 * @property {bigint} ino
 * @property {bigint} nlink
 * @property {bigint} atim
 * @property {bigint} mtim
 * @property {bigint} ctim
 */

/**
 * A regular file. `data` views the file's bytes, which start the `ArrayBuffer` behind it; the
 * buffer may be longer, which leaves room for the file to grow in place.
 * @typedef {Inode & { type: "file", data: Uint8Array }} File
 */

/**
 * A directory: its entries by name, and the cookie its next entry gets.
 * @typedef {Inode & {
 *   type: "directory",
 *   children: Map<string, Entry>,
 *   cookieNext: bigint,
 * }} Directory
 */

/**
 * A terminal stream. Bytes written to it go to `sink`, or are discarded when `sink` is null.
 * Reading it returns end of file.
 * @typedef {Inode & { type: "char", sink: ((chunk: Uint8Array) => void) | null }} CharacterDevice
 */

/**
 * A connection the host hands the program through one of its listening sockets: the id the host
 * matches the program's writes by, and the bytes of the request it carries.
 * @typedef {object} Connection
 * @property {number} id
 * @property {Uint8Array} request
 */

/**
 * The host's side of the program's listening sockets, which it tells apart by port. `listen`
 * starts queueing the connections sent to a port, up to `backlog` of them, and `stopListening`
 * stops and refuses the ones still queued. `accept` blocks until a connection sent to the port
 * arrives and returns it; `send` and `close` carry the program's writes on a connection, and its
 * end, back to the host.
 * @typedef {object} ListenerHost
 * @property {(port: number, backlog: number) => void} listen
 * @property {(port: number) => void} stopListening
 * @property {(port: number) => Connection} accept
 * @property {(port: number) => boolean} pending - whether a connection sent to the port waits, so
 *   `accept` returns at once.
 * @property {(timeout: number) => void} waitPending - blocks until a connection arrives for any
 *   port, or for `timeout` milliseconds (`Infinity` for no limit).
 * @property {(id: number, chunk: Uint8Array) => void} send
 * @property {(id: number) => void} close
 */

/**
 * A socket the program opened with `sock_open`: its address family, and once bound, its address
 * and port. Once listening, `sock_accept` takes the connections sent to its port.
 * @typedef {Inode & {
 *   type: "listener",
 *   family: number,
 *   address: Uint8Array | null,
 *   port: number | null,
 *   listening: boolean,
 * }} Listener
 */

/**
 * An accepted connection. Reading returns the request's bytes from `received` on, then end of
 * file; writing sends to the host until the connection is closed.
 * @typedef {Inode & {
 *   type: "socket",
 *   id: number,
 *   request: Uint8Array,
 *   received: number,
 *   closed: boolean,
 *   host: ListenerHost,
 * }} Socket
 */

/** @typedef {File | Directory | CharacterDevice | Listener | Socket} Node */

/**
 * One name in a directory. `cookie` orders the entry among its siblings: it grows with each entry
 * added, so `fd_readdir` resumes after the last entry it returned even when others were removed.
 * @typedef {object} Entry
 * @property {Node} node
 * @property {bigint} cookie
 */

/**
 * An open descriptor: the node it refers to, the offset the next read or write of a file starts
 * at, its `fdflags`, its rights, and for a preopen, the path the guest knows it by.
 * @typedef {object} Descriptor
 * @property {Node} node
 * @property {number} offset
 * @property {number} fdflags
 * @property {bigint} rightsBase
 * @property {bigint} rightsInheriting
 * @property {string | null} preopen
 */

/**
 * The outcome of resolving a path against a directory: the last component's name, the directory
 * holding it, and the node it names, or null when nothing has that name yet. `parent` is null
 * when the path ends in `.` or `..`. `directoryRequired` is set when the path ends in `/`.
 * @typedef {object} Resolved
 * @property {Directory | null} parent
 * @property {string} name
 * @property {Node | null} node
 * @property {boolean} directoryRequired
 */

/**
 * One file or directory `list` reports, by its path relative to the listed directory.
 * @typedef {object} FsEntry
 * @property {string} path
 * @property {"file" | "directory"} kind
 */

/**
 * One buffer of a vectored read or write, as an address and length in linear memory.
 * @typedef {object} Iovec
 * @property {number} buf
 * @property {number} bufLen
 */

/**
 * One event `poll_oneoff` reports.
 * @typedef {object} Event
 * @property {bigint} userdata
 * @property {number} error
 * @property {number} type
 * @property {bigint} nbytes
 */

/**
 * @param {string} path - an absolute path in the tree.
 * @returns {Array<string>} the path's components, leaving out empty ones and `.`.
 */
function components(path) {
    return path.split("/").filter((name) => name !== "" && name !== ".");
}

/**
 * Throws when `condition` is false. A failure is a bug in this host.
 * @param {boolean} condition
 * @returns {asserts condition}
 */
function assert(condition) {
    if (!condition) throw new Error("wasi: assertion failed");
}

/** @returns {bigint} the nanoseconds since the page started, from a monotonic clock. */
function monotonicNow() {
    return BigInt(Math.round(performance.now() * 1e6));
}

/**
 * The resolution of both clocks, which read `performance.now()`, in nanoseconds: the smallest step
 * between its distinct readings, measured on first use and stored. High Resolution Time coarsens
 * a reading to 100 microseconds, or 5 in a cross-origin isolated context, "or a higher
 * implementation-defined value", and lets a browser jitter it, so a step can come out finer than
 * the resolution; where the context exposes `crossOriginIsolated`, the resolution is at least that
 * coarsening. A clock that doesn't step within `CLOCK_READINGS_MAX` readings reports the coarsening
 * alone, or a millisecond where there isn't one.
 * @see https://w3c.github.io/hr-time/#dfn-coarsen-time
 * @returns {bigint}
 */
function clockResolution() {
    if (clockResolutionMeasured !== null) return clockResolutionMeasured;

    let previous = performance.now();
    let step = Infinity;
    let steps = 0;
    for (let reading = 0; reading < CLOCK_READINGS_MAX && steps < CLOCK_STEPS; reading += 1) {
        const now = performance.now();
        if (now === previous) continue;
        step = Math.min(step, now - previous);
        previous = now;
        steps += 1;
    }
    const isolated = /** @type {unknown} */ (globalThis.crossOriginIsolated);
    const coarsening = typeof isolated !== "boolean" ? 0 : isolated ? 0.005 : 0.1;
    const measured = step === Infinity ? 0 : step;
    const milliseconds = Math.max(measured, coarsening) || 1;
    clockResolutionMeasured = BigInt(Math.ceil(milliseconds * 1e6));
    return clockResolutionMeasured;
}

/** @returns {bigint} the nanoseconds since the Unix epoch. */
function realtimeNow() {
    // ? Nanoseconds since the epoch exceed 2^53, so the whole milliseconds of the origin are
    // scaled as an integer and only the fraction goes through floating point.
    const origin = performance.timeOrigin;
    const originWhole = Math.floor(origin);
    const fraction = origin - originWhole + performance.now();
    return BigInt(originWhole) * 1000000n + BigInt(Math.round(fraction * 1e6));
}

/**
 * @param {number} clockId
 * @returns {bigint | null} the clock's time in nanoseconds, or null for a clock the browser
 *   doesn't have (the CPU-time clocks).
 */
function clockNow(clockId) {
    switch (clockId) {
        case CLOCKID.REALTIME:
            return realtimeNow();
        case CLOCKID.MONOTONIC:
            return monotonicNow();
        default:
            return null;
    }
}

/**
 * A word to wait on in `block`, or null where `Atomics.wait` is unavailable.
 * @type {Int32Array | null}
 */
let waitCell = typeof SharedArrayBuffer === "function"
    ? new Int32Array(new SharedArrayBuffer(4))
    : null;

/**
 * Returns once the monotonic clock reaches `deadline`, in nanoseconds. The guest is synchronous,
 * so the host thread blocks: it waits on `waitCell` where `Atomics.wait` works, a worker of a
 * cross-origin isolated page, and spins on the clock everywhere else, the one way left to block.
 * @param {bigint} deadline
 */
function block(deadline) {
    for (;;) {
        const remaining = deadline - monotonicNow();
        if (remaining <= 0n) return;

        if (waitCell !== null) {
            try {
                Atomics.wait(waitCell, 0, 0, Number(remaining) / 1e6);
            } catch (error) {
                if (!(error instanceof TypeError)) throw error;
                waitCell = null;
            }
        }
    }
}

/** The program's exit through `proc_exit`, thrown out of the guest to the host that started it. */
export class ProcExit extends Error {
    /** @param {number} code - the exit code. */
    constructor(code) {
        super(`the program exited with code ${code}`);
        this.name = "ProcExit";
        /** @readonly */
        this.code = code;
    }
}

export class Wasi {
    /**
     * @param {{ onOutput?: (chunk: Uint8Array) => void, listener?: ListenerHost }} [options] -
     *   `onOutput` receives each write to standard output and error as it happens; when it is
     *   absent, the writes are discarded. With `listener`, the program can listen on sockets,
     *   whose connections the host supplies. Otherwise `sock_open` fails with `NETDOWN`.
     */
    constructor(options = {}) {
        /** @type {WebAssembly.Memory | null} */
        this.memory = null;
        /** The inode number of the most recently created node. */
        this.inodeCount = 0n;
        /** The most recent modification time handed out, so the next is strictly later. */
        this.timestampLast = 0n;

        const sink = options.onOutput ?? null;

        this.root = this.createDirectory();
        this.link(this.root, "lib", this.createDirectory());
        this.link(this.root, "cache", this.createDirectory());

        /** @type {Map<number, Descriptor>} */
        this.descriptors = new Map();
        this.open(0, this.createCharacterDevice(null), 0, null, RIGHTS.ALL);
        this.open(1, this.createCharacterDevice(sink), 0, null, RIGHTS.ALL);
        this.open(2, this.createCharacterDevice(sink), 0, null, RIGHTS.ALL);
        for (const [index, preopen] of PREOPENS.entries()) {
            const node = this.lookup(preopen);
            assert(node !== null && node.type === "directory");
            this.open(3 + index, node, 0, preopen, RIGHTS.ALL);
        }

        this.listenerHost = options.listener ?? null;
        /**
         * The ports the program's sockets are bound to. A port is free again as soon as its
         * socket closes.
         * @type {Set<number>}
         */
        this.ports = new Set();
    }

    /** @param {WebAssembly.Memory} memory - the guest's exported linear memory. */
    setMemory(memory) {
        assert(memory instanceof WebAssembly.Memory);
        this.memory = memory;
    }

    /**
     * Fills `/lib` with the standard library, compiler_rt, and the other sources the compiler
     * reads from there.
     * @param {Map<string, Uint8Array>} files - each file's bytes by its path under `/lib`.
     */
    populateLib(files) {
        for (const [path, data] of files) assert(this.write(`/lib/${path}`, data));
    }

    // --- the host's view of the tree, by absolute path ---

    /**
     * @param {string} path - an absolute path in the tree.
     * @returns {Node | null} the node at `path`, or null when nothing is there.
     */
    lookup(path) {
        /** @type {Node} */
        let node = this.root;
        for (const name of components(path)) {
            if (node.type !== "directory") return null;

            const entry = node.children.get(name);
            if (entry === undefined) return null;
            node = entry.node;
        }
        return node;
    }

    /**
     * Creates or replaces the file at `path`, with a copy of `data`, creating its parent
     * directories as needed.
     * @param {string} path - an absolute path in the tree.
     * @param {Uint8Array} data
     * @returns {boolean} whether the file was written; a directory at `path` or on the way to it
     *   stays as it is.
     */
    write(path, data) {
        const names = components(path);
        assert(names.length > 0);
        const directory = this.parentOf(names, true);
        if (directory === null) return false;

        const name = names[names.length - 1];
        const existing = directory.children.get(name);
        if (existing !== undefined) {
            if (existing.node.type !== "file") return false;
            this.unlink(directory, name);
        }

        const file = this.createFile();
        this.resize(file, data.length);
        file.data.set(data);
        this.link(directory, name, file);
        return true;
    }

    /**
     * Creates the directory at `path`, and its parent directories as needed.
     * @param {string} path - an absolute path in the tree.
     * @returns {boolean} whether the directory was created; it fails when something is already
     *   at `path`, or a file is on the way to it.
     */
    mkdir(path) {
        const names = components(path);
        assert(names.length > 0);
        const directory = this.parentOf(names, true);
        if (directory === null) return false;

        const name = names[names.length - 1];
        if (directory.children.has(name)) return false;
        this.link(directory, name, this.createDirectory());
        return true;
    }

    /**
     * Removes the file, or the whole directory, at `path`.
     * @param {string} path - an absolute path in the tree.
     * @returns {boolean} whether something was there to remove.
     */
    remove(path) {
        const names = components(path);
        assert(names.length > 0);
        const directory = this.parentOf(names, false);
        const name = names[names.length - 1];
        if (directory === null || !directory.children.has(name)) return false;

        // ? Each directory empties before its own entry goes, so every node below is unlinked;
        // the stack has one directory entry per level of the subtree.
        /** @type {Array<[Directory, string]>} */
        const pending = [[directory, name]];
        for (let top = pending.at(-1); top !== undefined; top = pending.at(-1)) {
            const [parent, child] = top;
            const entry = parent.children.get(child);
            assert(entry !== undefined);

            const { node } = entry;
            if (node.type === "directory" && node.children.size > 0) {
                const [first] = node.children.keys();
                pending.push([node, first]);
                continue;
            }
            this.unlink(parent, child);
            pending.pop();
        }
        return true;
    }

    /**
     * Moves the file or directory at `from` to `to`, creating the parent directories of `to`.
     * @param {string} from - an absolute path in the tree.
     * @param {string} to - an absolute path in the tree.
     * @returns {boolean} whether it moved; it fails when nothing is at `from`, something is
     *   already at `to`, or `to` is inside the directory at `from`.
     */
    rename(from, to) {
        const fromNames = components(from);
        const toNames = components(to);
        assert(fromNames.length > 0 && toNames.length > 0);
        const source = this.parentOf(fromNames, false);
        const fromName = fromNames[fromNames.length - 1];
        const entry = source === null ? undefined : source.children.get(fromName);
        if (source === null || entry === undefined) return false;
        if (this.lookup(to) !== null) return false;
        const deeper = toNames.length > fromNames.length;
        if (deeper && fromNames.every((name, index) => toNames[index] === name)) return false;

        const target = this.parentOf(toNames, true);
        if (target === null) return false;
        this.unlink(source, fromName);
        this.link(target, toNames[toNames.length - 1], entry.node);
        return true;
    }

    /**
     * @param {string} path - an absolute path in the tree.
     * @returns {Array<FsEntry>} every file and directory below the directory at `path`, each
     *   before its contents, by its path relative to `path`; empty when no directory is there.
     */
    list(path) {
        const directory = this.lookup(path);
        if (directory === null || directory.type !== "directory") return [];

        /** @type {Array<FsEntry>} */
        const entries = [];
        const stack = [{ prefix: "", iterator: directory.children.entries() }];
        for (let top = stack.at(-1); top !== undefined; top = stack.at(-1)) {
            const step = top.iterator.next();
            if (step.done === true) {
                stack.pop();
                continue;
            }

            const [name, { node }] = step.value;
            const entryPath = top.prefix === "" ? name : `${top.prefix}/${name}`;
            const kind = node.type === "directory" ? "directory" : "file";
            entries.push({ path: entryPath, kind });
            if (node.type !== "directory") continue;
            stack.push({ prefix: entryPath, iterator: node.children.entries() });
        }
        return entries;
    }

    /**
     * The directory that contains the last of `names`, walking from the root and creating the
     * directories on the way when `create` is set.
     * @param {Array<string>} names - the components of an absolute path.
     * @param {boolean} create
     * @returns {Directory | null} the directory, or null when one on the way is missing or a file.
     */
    parentOf(names, create) {
        let directory = this.root;
        for (const name of names.slice(0, -1)) {
            const entry = directory.children.get(name);
            if (entry === undefined) {
                if (!create) return null;
                const created = this.createDirectory();
                this.link(directory, name, created);
                directory = created;
                continue;
            }
            if (entry.node.type !== "directory") return null;
            directory = entry.node;
        }
        return directory;
    }

    // --- nodes and the tree ---

    /** @returns {Inode} */
    createInode() {
        this.inodeCount += 1n;
        const now = this.stamp();
        return { ino: this.inodeCount, nlink: 0n, atim: now, mtim: now, ctim: now };
    }

    /** @returns {File} an empty file. */
    createFile() {
        return { ...this.createInode(), type: "file", data: new Uint8Array(0) };
    }

    /** @returns {Directory} an empty directory. */
    createDirectory() {
        return { ...this.createInode(), type: "directory", children: new Map(), cookieNext: 0n };
    }

    /**
     * @param {((chunk: Uint8Array) => void) | null} sink
     * @returns {CharacterDevice}
     */
    createCharacterDevice(sink) {
        return { ...this.createInode(), type: "char", sink };
    }

    /**
     * @returns {bigint} a time in nanoseconds since the Unix epoch, strictly later than any
     *   returned before.
     */
    stamp() {
        const now = realtimeNow();
        this.timestampLast = now > this.timestampLast ? now : this.timestampLast + 1n;
        return this.timestampLast;
    }

    /**
     * Records a change to `node`'s contents.
     * @param {Node} node
     */
    touch(node) {
        node.mtim = this.stamp();
        node.ctim = node.mtim;
    }

    /**
     * Adds an entry `name` for `node` to `directory`, after every entry already there.
     * @param {Directory} directory
     * @param {string} name - one path component.
     * @param {Node} node
     */
    link(directory, name, node) {
        assert(name.length > 0 && !name.includes("/"));
        assert(!directory.children.has(name));

        directory.children.set(name, { node, cookie: directory.cookieNext });
        directory.cookieNext += 1n;
        node.nlink += 1n;
        node.ctim = this.stamp();
        this.touch(directory);
    }

    /**
     * Removes the entry `name` from `directory`.
     * @param {Directory} directory
     * @param {string} name
     */
    unlink(directory, name) {
        const entry = directory.children.get(name);
        assert(entry !== undefined);
        assert(entry.node.nlink > 0n);

        directory.children.delete(name);
        entry.node.nlink -= 1n;
        entry.node.ctim = this.stamp();
        this.touch(directory);
    }

    /**
     * Sets `file`'s size to `size` bytes. Bytes past the old size read as zero.
     * @param {File} file
     * @param {number} size
     */
    resize(file, size) {
        assert(Number.isSafeInteger(size) && size >= 0 && size <= FILE_SIZE_MAX);
        // ? Every file owns the buffer behind its view from the first byte, so its capacity is
        // the buffer's length.
        assert(file.data.byteOffset === 0);

        const sizeOld = file.data.length;
        const capacity = file.data.buffer.byteLength;
        if (size <= capacity) {
            file.data = new Uint8Array(file.data.buffer, 0, size);
            if (size > sizeOld) file.data.fill(0, sizeOld, size);
            return;
        }

        // ? Doubling the capacity makes a run of appends cost linear time in the bytes written.
        const grown = new Uint8Array(Math.min(Math.max(size, capacity * 2), FILE_SIZE_MAX));
        grown.set(file.data);
        file.data = grown.subarray(0, size);
    }

    /**
     * @param {Directory} directory
     * @param {Directory} target
     * @returns {boolean} whether `target` is `directory` or a directory below it.
     */
    subtreeContains(directory, target) {
        const pending = [directory];
        for (let next = pending.pop(); next !== undefined; next = pending.pop()) {
            if (next === target) return true;
            for (const { node } of next.children.values()) {
                if (node.type === "directory") pending.push(node);
            }
        }
        return false;
    }

    // --- descriptors ---

    /**
     * Opens descriptor `fd` on `node`, with `rights` as both its base and inheriting rights.
     * @param {number} fd
     * @param {Node} node
     * @param {number} fdflags
     * @param {string | null} preopen
     * @param {bigint} rights
     */
    open(fd, node, fdflags, preopen, rights) {
        assert(!this.descriptors.has(fd));
        assert(this.descriptors.size < DESCRIPTOR_COUNT_MAX);
        assert((fdflags & ~FDFLAGS.ALL) === 0);
        assert((rights & ~RIGHTS.ALL) === 0n);

        this.descriptors.set(fd, {
            node,
            offset: 0,
            fdflags,
            rightsBase: rights,
            rightsInheriting: rights,
            preopen,
        });
    }

    /**
     * @param {number} fd
     * @param {bigint} rights - the rights the call needs.
     * @returns {Descriptor | number} the descriptor open as `fd`, `BADF` when none is, or
     *   `NOTCAPABLE` when it lacks one of `rights`.
     */
    descriptorAt(fd, rights) {
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if ((descriptor.rightsBase & rights) !== rights) return ERRNO.NOTCAPABLE;
        return descriptor;
    }

    /** @returns {number | null} the lowest free descriptor, or null when every one is open. */
    descriptorFree() {
        for (let fd = 0; fd < DESCRIPTOR_COUNT_MAX; fd += 1) {
            if (!this.descriptors.has(fd)) return fd;
        }
        return null;
    }

    // --- linear memory ---

    get view() {
        assert(this.memory !== null);
        return new DataView(this.memory.buffer);
    }

    get bytes() {
        assert(this.memory !== null);
        return new Uint8Array(this.memory.buffer);
    }

    /**
     * @param {number} address
     * @param {number} length
     * @returns {boolean} whether linear memory contains the `length` bytes starting at `address`.
     */
    memoryContains(address, length) {
        assert(this.memory !== null);
        return address >= 0 && length >= 0 && address + length <= this.memory.buffer.byteLength;
    }

    /**
     * @param {number} iovs - the address of the `iovec` array.
     * @param {number} iovsLen - the number of `iovec`s in it.
     * @returns {Array<Iovec> | number} the buffers, or the error number for an invalid array.
     */
    iovecs(iovs, iovsLen) {
        if (iovsLen > IOVS_LEN_MAX) return ERRNO.INVAL;
        if (!this.memoryContains(iovs, iovsLen * IOVEC_SIZE)) return ERRNO.FAULT;

        const view = this.view;
        const vectors = [];
        for (let index = 0; index < iovsLen; index += 1) {
            const buf = view.getUint32(iovs + index * IOVEC_SIZE, true);
            const bufLen = view.getUint32(iovs + index * IOVEC_SIZE + 4, true);
            if (!this.memoryContains(buf, bufLen)) return ERRNO.FAULT;
            vectors.push({ buf, bufLen });
        }
        return vectors;
    }

    /**
     * Resolves the path at `path` against the directory open as `fd`. The path stays inside that
     * directory: an absolute path, or a `..` above it, returns `NOTCAPABLE`.
     * @param {number} fd
     * @param {bigint} rights - the rights the call needs on the directory.
     * @param {number} path - the address of the path's bytes.
     * @param {number} pathLen
     * @returns {Resolved | number} the resolved path, or the error number for an invalid one.
     */
    resolve(fd, rights, path, pathLen) {
        const descriptor = this.descriptorAt(fd, rights);
        if (typeof descriptor === "number") return descriptor;
        if (descriptor.node.type !== "directory") return ERRNO.NOTDIR;
        if (pathLen > PATH_LEN_MAX) return ERRNO.NAMETOOLONG;
        if (!this.memoryContains(path, pathLen)) return ERRNO.FAULT;

        let text;
        try {
            text = textDecoderStrict.decode(this.bytes.subarray(path, path + pathLen));
        } catch {
            return ERRNO.ILSEQ;
        }
        if (text.length === 0) return ERRNO.NOENT;
        if (text.includes("\0")) return ERRNO.INVAL;
        if (text.startsWith("/")) return ERRNO.NOTCAPABLE;

        const directoryRequired = text.endsWith("/");
        // ? A `.` before the last name steps nowhere, and a last `.` names the directory itself,
        // which calls on an entry reject as the kernel does for `rmdir("dir/.")`.
        const components = text.split("/").filter((name) => name !== "");
        const names = components.filter(
            (name, index) => name !== "." || index === components.length - 1,
        );
        for (const name of names) {
            if (textEncoder.encode(name).length > NAME_LEN_MAX) return ERRNO.NAMETOOLONG;
        }

        // ? `..` steps back to the directory before, so the directories walked through are
        // stored in order; stepping back past the first leaves the descriptor's directory.
        /** @type {Array<Directory>} */
        const walked = [descriptor.node];
        for (const name of names.slice(0, -1)) {
            if (name === "..") {
                if (walked.length === 1) return ERRNO.NOTCAPABLE;
                walked.pop();
                continue;
            }
            const entry = walked[walked.length - 1].children.get(name);
            if (entry === undefined) return ERRNO.NOENT;
            if (entry.node.type !== "directory") return ERRNO.NOTDIR;
            walked.push(entry.node);
        }

        const name = names.length === 0 ? "." : names[names.length - 1];
        if (name === "." || name === "..") {
            if (name === "..") {
                if (walked.length === 1) return ERRNO.NOTCAPABLE;
                walked.pop();
            }
            return { parent: null, name, node: walked[walked.length - 1], directoryRequired };
        }

        const parent = walked[walked.length - 1];
        const entry = parent.children.get(name);
        const node = entry === undefined ? null : entry.node;
        if (directoryRequired && node !== null && node.type !== "directory") return ERRNO.NOTDIR;
        return { parent, name, node, directoryRequired };
    }

    // --- reads and writes ---

    /**
     * Copies `source`'s bytes from `offset` into the buffers, stopping at the end of `source`.
     * @param {Uint8Array} source
     * @param {number} offset
     * @param {Array<Iovec>} vectors
     * @returns {number} the number of bytes copied.
     */
    readInto(source, offset, vectors) {
        const bytes = this.bytes;
        let read = 0;
        for (const { buf, bufLen } of vectors) {
            const chunk = source.subarray(offset + read, offset + read + bufLen);
            bytes.set(chunk, buf);
            read += chunk.length;
            if (chunk.length < bufLen) break;
        }
        return read;
    }

    /**
     * Copies the buffers into `target` from `offset`. `target` has room for all of them.
     * @param {Uint8Array} target
     * @param {number} offset
     * @param {Array<Iovec>} vectors
     * @returns {number} the number of bytes written.
     */
    writeFrom(target, offset, vectors) {
        const total = vectorsLength(vectors);
        assert(offset + total <= target.length);

        const bytes = this.bytes;
        let at = offset;
        for (const { buf, bufLen } of vectors) {
            target.set(bytes.subarray(buf, buf + bufLen), at);
            at += bufLen;
        }
        return total;
    }

    /**
     * Copies the buffers into `file` from `offset`, growing it as needed. The file must stay
     * within `FILE_SIZE_MAX` bytes.
     * @param {File} file
     * @param {number} offset
     * @param {Array<Iovec>} vectors
     * @returns {number} the number of bytes written.
     */
    writeFile(file, offset, vectors) {
        const total = vectorsLength(vectors);
        assert(offset + total <= FILE_SIZE_MAX);

        if (offset + total > file.data.length) this.resize(file, offset + total);
        const written = this.writeFrom(file.data, offset, vectors);
        if (written > 0) this.touch(file);
        return written;
    }

    /**
     * Passes each nonempty buffer to `device`'s sink, as a copy the sink owns.
     * @param {CharacterDevice} device
     * @param {Array<Iovec>} vectors
     * @returns {number} the number of bytes written.
     */
    writeDevice(device, vectors) {
        const bytes = this.bytes;
        let total = 0;
        for (const { buf, bufLen } of vectors) {
            if (device.sink !== null && bufLen > 0) device.sink(bytes.slice(buf, buf + bufLen));
            total += bufLen;
        }
        return total;
    }

    /**
     * Writes `node`'s `filestat` at `buf`.
     * @param {number} buf
     * @param {Node} node
     */
    writeFilestat(buf, node) {
        const view = this.view;
        view.setBigUint64(buf, 0n, true); // dev
        view.setBigUint64(buf + 8, node.ino, true);
        view.setUint8(buf + 16, filetype(node));
        view.setBigUint64(buf + 24, node.nlink, true);
        view.setBigUint64(buf + 32, BigInt(node.type === "file" ? node.data.length : 0), true);
        view.setBigUint64(buf + 40, node.atim, true);
        view.setBigUint64(buf + 48, node.mtim, true);
        view.setBigUint64(buf + 56, node.ctim, true);
    }

    /**
     * Sets `node`'s access and modification times as `fstflags` asks.
     * @param {Node} node
     * @param {bigint} stAtim
     * @param {bigint} stMtim
     * @param {number} fstflags
     * @returns {number} the error number.
     */
    setTimes(node, stAtim, stMtim, fstflags) {
        const atim = (fstflags & FSTFLAGS.ATIM) !== 0;
        const atimNow = (fstflags & FSTFLAGS.ATIM_NOW) !== 0;
        const mtim = (fstflags & FSTFLAGS.MTIM) !== 0;
        const mtimNow = (fstflags & FSTFLAGS.MTIM_NOW) !== 0;
        if ((fstflags & ~FSTFLAGS.ALL) !== 0) return ERRNO.INVAL;
        if ((atim && atimNow) || (mtim && mtimNow)) return ERRNO.INVAL;

        const now = this.stamp();
        if (atim) node.atim = BigInt.asUintN(64, stAtim);
        if (atimNow) node.atim = now;
        if (mtim) node.mtim = BigInt.asUintN(64, stMtim);
        if (mtimNow) node.mtim = now;
        node.ctim = now;
        return ERRNO.SUCCESS;
    }

    // --- the interface: arguments and environment ---

    /**
     * @param {number} _argv
     * @param {number} _argvBuf
     */
    args_get(_argv, _argvBuf) {
        return ERRNO.SUCCESS;
    }

    /**
     * Reports an empty argument list.
     * @param {number} argc
     * @param {number} argvBufSize
     */
    args_sizes_get(argc, argvBufSize) {
        return this.sizesEmpty(argc >>> 0, argvBufSize >>> 0);
    }

    /**
     * @param {number} _environ
     * @param {number} _environBuf
     */
    environ_get(_environ, _environBuf) {
        return ERRNO.SUCCESS;
    }

    /**
     * Reports an empty environment.
     * @param {number} environCount
     * @param {number} environBufSize
     */
    environ_sizes_get(environCount, environBufSize) {
        return this.sizesEmpty(environCount >>> 0, environBufSize >>> 0);
    }

    /**
     * @param {number} count
     * @param {number} size
     */
    sizesEmpty(count, size) {
        if (!this.memoryContains(count, 4) || !this.memoryContains(size, 4)) return ERRNO.FAULT;

        this.view.setUint32(count, 0, true);
        this.view.setUint32(size, 0, true);
        return ERRNO.SUCCESS;
    }

    // --- the interface: clocks, randomness, scheduling ---

    /**
     * @param {number} id
     * @param {number} resolution
     */
    clock_res_get(id, resolution) {
        const address = resolution >>> 0;
        if (clockNow(id) === null) return ERRNO.INVAL;
        if (!this.memoryContains(address, 8)) return ERRNO.FAULT;

        this.view.setBigUint64(address, clockResolution(), true);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} id
     * @param {bigint} _precision
     * @param {number} time
     */
    clock_time_get(id, _precision, time) {
        const address = time >>> 0;
        const now = clockNow(id);
        if (now === null) return ERRNO.INVAL;
        if (!this.memoryContains(address, 8)) return ERRNO.FAULT;

        this.view.setBigUint64(address, now, true);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} buf
     * @param {number} bufLen
     */
    random_get(buf, bufLen) {
        const address = buf >>> 0;
        const length = bufLen >>> 0;
        if (!this.memoryContains(address, length)) return ERRNO.FAULT;

        for (let at = 0; at < length; at += RANDOM_LEN_MAX) {
            const end = Math.min(at + RANDOM_LEN_MAX, length);
            crypto.getRandomValues(this.bytes.subarray(address + at, address + end));
        }
        return ERRNO.SUCCESS;
    }

    sched_yield() {
        return ERRNO.SUCCESS;
    }

    /**
     * Reports the subscriptions that are ready: a read or write of a file or a socket at once,
     * since their bytes live in memory, a listener's read once a connection waits, and a clock
     * once its timeout passes. When none is ready, blocks until the earliest clock fires or a
     * connection arrives (see `block` and `ListenerHost.waitPending`).
     * @param {number} subscriptions - the address of the `subscription` array.
     * @param {number} events - the address the `event`s are written to.
     * @param {number} nsubscriptions
     * @param {number} nevents - the address the number of events is written to.
     */
    poll_oneoff(subscriptions, events, nsubscriptions, nevents) {
        const subscriptionsAddress = subscriptions >>> 0;
        const eventsAddress = events >>> 0;
        const count = nsubscriptions >>> 0;
        const neventsAddress = nevents >>> 0;
        if (count === 0) return ERRNO.INVAL;
        const subscriptionsSize = count * SUBSCRIPTION_SIZE;
        if (!this.memoryContains(subscriptionsAddress, subscriptionsSize)) return ERRNO.FAULT;
        if (!this.memoryContains(eventsAddress, count * EVENT_SIZE)) return ERRNO.FAULT;
        if (!this.memoryContains(neventsAddress, 4)) return ERRNO.FAULT;

        const view = this.view;
        /** @type {Array<Event>} */
        const ready = [];
        /** @type {Array<{ userdata: bigint, deadline: bigint }>} */
        const clocks = [];
        /** @type {Array<{ userdata: bigint, port: number }>} */
        const listeners = [];
        for (let index = 0; index < count; index += 1) {
            const subscription = subscriptionsAddress + index * SUBSCRIPTION_SIZE;
            const userdata = view.getBigUint64(subscription, true);
            const type = view.getUint8(subscription + 8);
            switch (type) {
                case EVENTTYPE.CLOCK: {
                    const now = clockNow(view.getUint32(subscription + 16, true));
                    if (now === null) {
                        ready.push({ userdata, error: ERRNO.INVAL, type, nbytes: 0n });
                        break;
                    }
                    const timeout = view.getBigUint64(subscription + 24, true);
                    const flags = view.getUint16(subscription + 40, true);
                    const absolute = (flags & SUBCLOCKFLAGS.ABSTIME) !== 0;
                    const remaining = absolute ? timeout - now : timeout;
                    clocks.push({ userdata, deadline: monotonicNow() + remaining });
                    break;
                }
                case EVENTTYPE.FD_READ:
                case EVENTTYPE.FD_WRITE: {
                    const access = type === EVENTTYPE.FD_READ ? RIGHTS.FD_READ : RIGHTS.FD_WRITE;
                    const fd = view.getInt32(subscription + 16, true);
                    const descriptor = this.descriptorAt(fd, access | RIGHTS.POLL_FD_READWRITE);
                    if (typeof descriptor === "number") {
                        ready.push({ userdata, error: descriptor, type, nbytes: 0n });
                        break;
                    }
                    const { node, offset } = descriptor;
                    // ? A listening socket is readable once a connection waits, so `sock_accept`
                    // returns at once; until then the wait below takes it. A socket that isn't
                    // listening is ready at once, as `sock_accept` fails on it at once.
                    if (node.type === "listener" && type === EVENTTYPE.FD_READ) {
                        const port = node.port;
                        if (!node.listening || port === null) {
                            ready.push({ userdata, error: ERRNO.SUCCESS, type, nbytes: 0n });
                            break;
                        }
                        assert(this.listenerHost !== null);
                        if (this.listenerHost.pending(port)) {
                            ready.push({ userdata, error: ERRNO.SUCCESS, type, nbytes: 0n });
                        } else {
                            listeners.push({ userdata, port });
                        }
                        break;
                    }
                    // ? A socket has its connection's whole request, so reading it returns at
                    // once: the bytes left, or end of file.
                    let unread = 0;
                    if (node.type === "file") unread = Math.max(node.data.length - offset, 0);
                    if (node.type === "socket") unread = node.request.length - node.received;
                    const nbytes = type === EVENTTYPE.FD_READ ? BigInt(unread) : 0n;
                    ready.push({ userdata, error: ERRNO.SUCCESS, type, nbytes });
                    break;
                }
                default:
                    return ERRNO.INVAL;
            }
        }

        if (ready.length === 0) {
            // ? Only clocks and listeners waiting for a connection are subscribed, and `count` is
            // above zero, so there is one to wait for.
            assert(clocks.length + listeners.length > 0);
            /** @type {bigint | null} */
            let earliest = null;
            for (const { deadline } of clocks) {
                if (earliest === null || deadline < earliest) earliest = deadline;
            }
            if (listeners.length === 0) {
                assert(earliest !== null);
                block(earliest);
            } else {
                const host = this.listenerHost;
                assert(host !== null);
                // ? A connection sent to a port none of these listeners is bound to also ends the
                // wait, so it repeats until one of them has a connection or the earliest clock
                // fires.
                for (;;) {
                    const timeout = earliest === null
                        ? Infinity
                        : Number(earliest - monotonicNow()) / 1e6;
                    if (timeout <= 0) break;
                    host.waitPending(timeout);
                    for (const { userdata, port } of listeners) {
                        if (!host.pending(port)) continue;
                        const type = EVENTTYPE.FD_READ;
                        ready.push({ userdata, error: ERRNO.SUCCESS, type, nbytes: 0n });
                    }
                    if (ready.length > 0) break;
                }
            }
        }

        const now = monotonicNow();
        for (const { userdata, deadline } of clocks) {
            if (deadline > now) continue;
            ready.push({ userdata, error: ERRNO.SUCCESS, type: EVENTTYPE.CLOCK, nbytes: 0n });
        }

        assert(ready.length > 0 && ready.length <= count);
        for (const [index, event] of ready.entries()) {
            const address = eventsAddress + index * EVENT_SIZE;
            view.setBigUint64(address, event.userdata, true);
            view.setUint16(address + 8, event.error, true);
            view.setUint8(address + 10, event.type);
            view.setBigUint64(address + 16, event.nbytes, true);
            view.setUint16(address + 24, 0, true); // flags
        }
        view.setUint32(neventsAddress, ready.length, true);
        return ERRNO.SUCCESS;
    }

    /**
     * Ends the program by throwing a `ProcExit`, which unwinds the guest back to the host.
     * @param {number} rval - the exit code.
     * @returns {never}
     */
    proc_exit(rval) {
        throw new ProcExit(rval >>> 0);
    }

    /** @param {number} _sig */
    proc_raise(_sig) {
        return ERRNO.NOSYS;
    }

    // --- the interface: descriptors ---

    /**
     * @param {number} fd
     * @param {bigint} _offset
     * @param {bigint} _len
     * @param {number} advice
     */
    fd_advise(fd, _offset, _len, advice) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_ADVISE);
        if (typeof descriptor === "number") return descriptor;
        if (advice > ADVICE_MAX) return ERRNO.INVAL;
        const { type } = descriptor.node;
        if (type !== "file" && type !== "directory") return ERRNO.SPIPE;
        return ERRNO.SUCCESS;
    }

    /**
     * Grows the file to at least `offset + len` bytes.
     * @param {number} fd
     * @param {bigint} offset
     * @param {bigint} len
     */
    fd_allocate(fd, offset, len) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_ALLOCATE);
        if (typeof descriptor === "number") return descriptor;
        if (descriptor.node.type !== "file") return ERRNO.NODEV;

        const end = BigInt.asUintN(64, offset) + BigInt.asUintN(64, len);
        if (BigInt.asUintN(64, len) === 0n) return ERRNO.INVAL;
        if (end > BigInt(FILE_SIZE_MAX)) return ERRNO.FBIG;

        if (Number(end) > descriptor.node.data.length) {
            this.resize(descriptor.node, Number(end));
            this.touch(descriptor.node);
        }
        return ERRNO.SUCCESS;
    }

    /** @param {number} fd */
    fd_close(fd) {
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;

        this.descriptors.delete(fd);
        if (descriptor.node.type === "socket") this.closeSocket(descriptor.node);
        if (descriptor.node.type === "listener") this.closeListener(descriptor.node);
        return ERRNO.SUCCESS;
    }

    /** @param {number} fd */
    fd_datasync(fd) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_DATASYNC);
        if (typeof descriptor === "number") return descriptor;
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} buf
     */
    fd_fdstat_get(fd, buf) {
        const address = buf >>> 0;
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (!this.memoryContains(address, FDSTAT_SIZE)) return ERRNO.FAULT;

        const view = this.view;
        view.setUint8(address, filetype(descriptor.node));
        view.setUint16(address + 2, descriptor.fdflags, true);
        view.setBigUint64(address + 8, descriptor.rightsBase, true);
        view.setBigUint64(address + 16, descriptor.rightsInheriting, true);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} flags
     */
    fd_fdstat_set_flags(fd, flags) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_FDSTAT_SET_FLAGS);
        if (typeof descriptor === "number") return descriptor;
        if ((flags & ~FDFLAGS.ALL) !== 0) return ERRNO.INVAL;

        descriptor.fdflags = flags;
        return ERRNO.SUCCESS;
    }

    /**
     * Narrows the descriptor's rights. Rights can only be dropped.
     * @param {number} fd
     * @param {bigint} fsRightsBase
     * @param {bigint} fsRightsInheriting
     */
    fd_fdstat_set_rights(fd, fsRightsBase, fsRightsInheriting) {
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;

        const base = BigInt.asUintN(64, fsRightsBase);
        const inheriting = BigInt.asUintN(64, fsRightsInheriting);
        if ((base & ~descriptor.rightsBase) !== 0n) return ERRNO.NOTCAPABLE;
        if ((inheriting & ~descriptor.rightsInheriting) !== 0n) return ERRNO.NOTCAPABLE;

        descriptor.rightsBase = base;
        descriptor.rightsInheriting = inheriting;
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} buf
     */
    fd_filestat_get(fd, buf) {
        const address = buf >>> 0;
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_FILESTAT_GET);
        if (typeof descriptor === "number") return descriptor;
        if (!this.memoryContains(address, FILESTAT_SIZE)) return ERRNO.FAULT;

        this.writeFilestat(address, descriptor.node);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {bigint} size
     */
    fd_filestat_set_size(fd, size) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_FILESTAT_SET_SIZE);
        if (typeof descriptor === "number") return descriptor;
        if (descriptor.node.type !== "file") return ERRNO.INVAL;

        const sizeNew = BigInt.asUintN(64, size);
        if (sizeNew > BigInt(FILE_SIZE_MAX)) return ERRNO.FBIG;

        this.resize(descriptor.node, Number(sizeNew));
        this.touch(descriptor.node);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {bigint} stAtim
     * @param {bigint} stMtim
     * @param {number} fstflags
     */
    fd_filestat_set_times(fd, stAtim, stMtim, fstflags) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_FILESTAT_SET_TIMES);
        if (typeof descriptor === "number") return descriptor;
        return this.setTimes(descriptor.node, stAtim, stMtim, fstflags);
    }

    /**
     * @param {number} fd
     * @param {number} iovs
     * @param {number} iovsLen
     * @param {bigint} offset
     * @param {number} nread
     */
    fd_pread(fd, iovs, iovsLen, offset, nread) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_READ | RIGHTS.FD_SEEK);
        if (typeof descriptor === "number") return descriptor;
        if (descriptor.node.type === "directory") return ERRNO.ISDIR;
        if (descriptor.node.type !== "file") return ERRNO.SPIPE;
        if (!this.memoryContains(nread >>> 0, 4)) return ERRNO.FAULT;

        const vectors = this.iovecs(iovs >>> 0, iovsLen >>> 0);
        if (typeof vectors === "number") return vectors;

        // ? A file has at most `FILE_SIZE_MAX` bytes, so a read from there or past it is empty.
        const start = BigInt.asUintN(64, offset);
        const startClamped = Number(start < BigInt(FILE_SIZE_MAX) ? start : BigInt(FILE_SIZE_MAX));
        const read = this.readInto(descriptor.node.data, startClamped, vectors);
        this.view.setUint32(nread >>> 0, read, true);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} buf
     */
    fd_prestat_get(fd, buf) {
        const address = buf >>> 0;
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined || descriptor.preopen === null) return ERRNO.BADF;
        if (!this.memoryContains(address, PRESTAT_SIZE)) return ERRNO.FAULT;

        this.view.setUint8(address, 0); // preopentype: dir
        this.view.setUint32(address + 4, textEncoder.encode(descriptor.preopen).length, true);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} path
     * @param {number} pathLen
     */
    fd_prestat_dir_name(fd, path, pathLen) {
        const address = path >>> 0;
        const length = pathLen >>> 0;
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined || descriptor.preopen === null) return ERRNO.BADF;

        const name = textEncoder.encode(descriptor.preopen);
        if (length < name.length) return ERRNO.NAMETOOLONG;
        if (!this.memoryContains(address, name.length)) return ERRNO.FAULT;

        this.bytes.set(name, address);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} iovs
     * @param {number} iovsLen
     * @param {bigint} offset
     * @param {number} nwritten
     */
    fd_pwrite(fd, iovs, iovsLen, offset, nwritten) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_WRITE | RIGHTS.FD_SEEK);
        if (typeof descriptor === "number") return descriptor;
        if (descriptor.node.type === "directory") return ERRNO.BADF;
        if (descriptor.node.type !== "file") return ERRNO.SPIPE;
        if (!this.memoryContains(nwritten >>> 0, 4)) return ERRNO.FAULT;

        const vectors = this.iovecs(iovs >>> 0, iovsLen >>> 0);
        if (typeof vectors === "number") return vectors;

        const start = BigInt.asUintN(64, offset);
        if (start + BigInt(vectorsLength(vectors)) > BigInt(FILE_SIZE_MAX)) return ERRNO.FBIG;

        const written = this.writeFile(descriptor.node, Number(start), vectors);
        this.view.setUint32(nwritten >>> 0, written, true);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} iovs
     * @param {number} iovsLen
     * @param {number} nread
     */
    fd_read(fd, iovs, iovsLen, nread) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_READ);
        if (typeof descriptor === "number") return descriptor;
        if (!this.memoryContains(nread >>> 0, 4)) return ERRNO.FAULT;

        const vectors = this.iovecs(iovs >>> 0, iovsLen >>> 0);
        if (typeof vectors === "number") return vectors;

        const { node } = descriptor;
        switch (node.type) {
            case "directory":
                return ERRNO.ISDIR;
            case "listener":
                return ERRNO.NOTCONN;
            case "char":
                this.view.setUint32(nread >>> 0, 0, true);
                return ERRNO.SUCCESS;
            case "socket":
                this.view.setUint32(nread >>> 0, this.readSocket(node, vectors, true), true);
                return ERRNO.SUCCESS;
            case "file": {
                const read = this.readInto(node.data, descriptor.offset, vectors);
                descriptor.offset += read;
                this.view.setUint32(nread >>> 0, read, true);
                return ERRNO.SUCCESS;
            }
        }
    }

    /**
     * Writes the directory's entries from `cookie` on as `dirent`s followed by their names. When
     * the buffer runs out, the last entry is cut off at its end, so `bufused` equals `bufLen`;
     * the caller reads again from that entry's cookie.
     * @param {number} fd
     * @param {number} buf
     * @param {number} bufLen
     * @param {bigint} cookie
     * @param {number} bufused
     */
    fd_readdir(fd, buf, bufLen, cookie, bufused) {
        const address = buf >>> 0;
        const length = bufLen >>> 0;
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_READDIR);
        if (typeof descriptor === "number") return descriptor;
        if (descriptor.node.type !== "directory") return ERRNO.NOTDIR;
        if (!this.memoryContains(address, length)) return ERRNO.FAULT;
        if (!this.memoryContains(bufused >>> 0, 4)) return ERRNO.FAULT;

        const start = BigInt.asUintN(64, cookie);
        const bytes = this.bytes;
        const header = new DataView(new ArrayBuffer(DIRENT_SIZE));
        let used = 0;
        for (const [name, entry] of descriptor.node.children) {
            if (used === length) break;
            if (entry.cookie < start) continue;

            const nameBytes = textEncoder.encode(name);
            header.setBigUint64(0, entry.cookie + 1n, true); // d_next
            header.setBigUint64(8, entry.node.ino, true);
            header.setUint32(16, nameBytes.length, true);
            header.setUint8(20, filetype(entry.node));

            const record = new Uint8Array(DIRENT_SIZE + nameBytes.length);
            record.set(new Uint8Array(header.buffer), 0);
            record.set(nameBytes, DIRENT_SIZE);
            const fits = Math.min(record.length, length - used);
            bytes.set(record.subarray(0, fits), address + used);
            used += fits;
        }

        assert(used <= length);
        this.view.setUint32(bufused >>> 0, used, true);
        return ERRNO.SUCCESS;
    }

    /**
     * Moves descriptor `from` to `to`, closing what `to` referred to.
     * @param {number} from
     * @param {number} to
     */
    fd_renumber(from, to) {
        const descriptor = this.descriptors.get(from);
        if (descriptor === undefined || !this.descriptors.has(to)) return ERRNO.BADF;
        if (from === to) return ERRNO.SUCCESS;

        // ? The descriptor `to` names is closed first, as `dup2` closes it.
        const replaced = this.fd_close(to);
        assert(replaced === ERRNO.SUCCESS);
        this.descriptors.set(to, descriptor);
        this.descriptors.delete(from);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {bigint} offset
     * @param {number} whence
     * @param {number} newoffset
     */
    fd_seek(fd, offset, whence, newoffset) {
        // ? A seek that leaves the offset where it is only tells it.
        const telling = whence === WHENCE.CUR && BigInt.asIntN(64, offset) === 0n;
        const rights = telling ? RIGHTS.FD_TELL : RIGHTS.FD_SEEK | RIGHTS.FD_TELL;
        const descriptor = this.descriptorAt(fd, rights);
        if (typeof descriptor === "number") return descriptor;
        if (descriptor.node.type === "directory") return ERRNO.BADF;
        if (descriptor.node.type !== "file") return ERRNO.SPIPE;
        if (!this.memoryContains(newoffset >>> 0, 8)) return ERRNO.FAULT;

        let base;
        switch (whence) {
            case WHENCE.SET:
                base = 0n;
                break;
            case WHENCE.CUR:
                base = BigInt(descriptor.offset);
                break;
            case WHENCE.END:
                base = BigInt(descriptor.node.data.length);
                break;
            default:
                return ERRNO.INVAL;
        }
        const target = base + BigInt.asIntN(64, offset);
        if (target < 0n || target > BigInt(FILE_SIZE_MAX)) return ERRNO.INVAL;

        descriptor.offset = Number(target);
        this.view.setBigUint64(newoffset >>> 0, target, true);
        return ERRNO.SUCCESS;
    }

    /** @param {number} fd */
    fd_sync(fd) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_SYNC);
        if (typeof descriptor === "number") return descriptor;
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} offset
     */
    fd_tell(fd, offset) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_TELL);
        if (typeof descriptor === "number") return descriptor;
        const { type } = descriptor.node;
        if (type !== "file" && type !== "directory") return ERRNO.SPIPE;
        if (!this.memoryContains(offset >>> 0, 8)) return ERRNO.FAULT;

        this.view.setBigUint64(offset >>> 0, BigInt(descriptor.offset), true);
        return ERRNO.SUCCESS;
    }

    /**
     * Writes at the descriptor's offset, or at the end of the file when it was opened to append.
     * Writing standard input succeeds and discards the bytes.
     * @param {number} fd
     * @param {number} iovs
     * @param {number} iovsLen
     * @param {number} nwritten
     */
    fd_write(fd, iovs, iovsLen, nwritten) {
        const descriptor = this.descriptorAt(fd, RIGHTS.FD_WRITE);
        if (typeof descriptor === "number") return descriptor;
        if (!this.memoryContains(nwritten >>> 0, 4)) return ERRNO.FAULT;

        const vectors = this.iovecs(iovs >>> 0, iovsLen >>> 0);
        if (typeof vectors === "number") return vectors;

        const { node } = descriptor;
        switch (node.type) {
            case "directory":
                return ERRNO.BADF;
            case "listener":
                return ERRNO.NOTCONN;
            case "char":
                this.view.setUint32(nwritten >>> 0, this.writeDevice(node, vectors), true);
                return ERRNO.SUCCESS;
            case "socket": {
                if (node.closed) return ERRNO.PIPE;
                this.view.setUint32(nwritten >>> 0, this.writeSocket(node, vectors), true);
                return ERRNO.SUCCESS;
            }
            case "file": {
                const append = (descriptor.fdflags & FDFLAGS.APPEND) !== 0;
                const start = append ? node.data.length : descriptor.offset;
                if (start + vectorsLength(vectors) > FILE_SIZE_MAX) return ERRNO.FBIG;

                const written = this.writeFile(node, start, vectors);
                descriptor.offset = start + written;
                this.view.setUint32(nwritten >>> 0, written, true);
                return ERRNO.SUCCESS;
            }
        }
    }

    // --- the interface: paths ---

    /**
     * @param {number} fd
     * @param {number} path
     * @param {number} pathLen
     */
    path_create_directory(fd, path, pathLen) {
        const rights = RIGHTS.PATH_CREATE_DIRECTORY;
        const resolved = this.resolve(fd, rights, path >>> 0, pathLen >>> 0);
        if (typeof resolved === "number") return resolved;
        if (resolved.node !== null) return ERRNO.EXIST;
        assert(resolved.parent !== null);

        this.link(resolved.parent, resolved.name, this.createDirectory());
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} flags
     * @param {number} path
     * @param {number} pathLen
     * @param {number} buf
     */
    path_filestat_get(fd, flags, path, pathLen, buf) {
        if ((flags & ~LOOKUPFLAGS.ALL) !== 0) return ERRNO.INVAL;
        const resolved = this.resolve(fd, RIGHTS.PATH_FILESTAT_GET, path >>> 0, pathLen >>> 0);
        if (typeof resolved === "number") return resolved;
        if (resolved.node === null) return ERRNO.NOENT;
        if (!this.memoryContains(buf >>> 0, FILESTAT_SIZE)) return ERRNO.FAULT;

        this.writeFilestat(buf >>> 0, resolved.node);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} flags
     * @param {number} path
     * @param {number} pathLen
     * @param {bigint} stAtim
     * @param {bigint} stMtim
     * @param {number} fstflags
     */
    path_filestat_set_times(fd, flags, path, pathLen, stAtim, stMtim, fstflags) {
        if ((flags & ~LOOKUPFLAGS.ALL) !== 0) return ERRNO.INVAL;
        const rights = RIGHTS.PATH_FILESTAT_SET_TIMES;
        const resolved = this.resolve(fd, rights, path >>> 0, pathLen >>> 0);
        if (typeof resolved === "number") return resolved;
        if (resolved.node === null) return ERRNO.NOENT;

        return this.setTimes(resolved.node, stAtim, stMtim, fstflags);
    }

    /**
     * Adds a second name for a file. Directories can't be linked.
     * @param {number} oldFd
     * @param {number} oldFlags
     * @param {number} oldPath
     * @param {number} oldPathLen
     * @param {number} newFd
     * @param {number} newPath
     * @param {number} newPathLen
     */
    path_link(oldFd, oldFlags, oldPath, oldPathLen, newFd, newPath, newPathLen) {
        if ((oldFlags & ~LOOKUPFLAGS.ALL) !== 0) return ERRNO.INVAL;
        const from = this.resolve(oldFd, RIGHTS.PATH_LINK_SOURCE, oldPath >>> 0, oldPathLen >>> 0);
        if (typeof from === "number") return from;
        const to = this.resolve(newFd, RIGHTS.PATH_LINK_TARGET, newPath >>> 0, newPathLen >>> 0);
        if (typeof to === "number") return to;
        if (from.node === null) return ERRNO.NOENT;
        if (from.node.type === "directory") return ERRNO.PERM;
        if (to.node !== null) return ERRNO.EXIST;
        assert(to.parent !== null);

        this.link(to.parent, to.name, from.node);
        return ERRNO.SUCCESS;
    }

    /**
     * Opens the node at `path`, creating a file there when `oflags` asks. The rights asked for
     * must be among the directory's inheriting rights, and the descriptor gets all of those: the
     * standard library asks for fewer rights than it later checks for (see
     * https://github.com/ziglang/zig/issues/18882).
     * @param {number} fd
     * @param {number} dirflags
     * @param {number} path
     * @param {number} pathLen
     * @param {number} oflags
     * @param {bigint} fsRightsBase
     * @param {bigint} fsRightsInheriting
     * @param {number} fdflags
     * @param {number} opened - the address the new descriptor is written to.
     */
    path_open(
        fd,
        dirflags,
        path,
        pathLen,
        oflags,
        fsRightsBase,
        fsRightsInheriting,
        fdflags,
        opened,
    ) {
        if ((dirflags & ~LOOKUPFLAGS.ALL) !== 0) return ERRNO.INVAL;
        if ((oflags & ~OFLAGS.ALL) !== 0) return ERRNO.INVAL;
        if ((fdflags & ~FDFLAGS.ALL) !== 0) return ERRNO.INVAL;
        const create = (oflags & OFLAGS.CREAT) !== 0;
        const directory = (oflags & OFLAGS.DIRECTORY) !== 0;
        if (create && directory) return ERRNO.INVAL;

        let rights = RIGHTS.PATH_OPEN;
        if (create) rights |= RIGHTS.PATH_CREATE_FILE;
        if ((oflags & OFLAGS.TRUNC) !== 0) rights |= RIGHTS.PATH_FILESTAT_SET_SIZE;
        const resolved = this.resolve(fd, rights, path >>> 0, pathLen >>> 0);
        if (typeof resolved === "number") return resolved;
        const parent = this.descriptors.get(fd);
        assert(parent !== undefined);
        const asked = BigInt.asUintN(64, fsRightsBase) | BigInt.asUintN(64, fsRightsInheriting);
        if ((asked & ~parent.rightsInheriting) !== 0n) return ERRNO.NOTCAPABLE;
        if (!this.memoryContains(opened >>> 0, 4)) return ERRNO.FAULT;

        let { node } = resolved;
        if (node === null) {
            if (!create) return ERRNO.NOENT;
            if (resolved.directoryRequired) return ERRNO.ISDIR;
            assert(resolved.parent !== null);
            node = this.createFile();
            this.link(resolved.parent, resolved.name, node);
        } else {
            if (create && (oflags & OFLAGS.EXCL) !== 0) return ERRNO.EXIST;
            if (directory && node.type !== "directory") return ERRNO.NOTDIR;
            if ((oflags & OFLAGS.TRUNC) !== 0) {
                if (node.type === "directory") return ERRNO.ISDIR;
                if (node.type === "file") {
                    this.resize(node, 0);
                    this.touch(node);
                }
            }
        }

        const descriptorNew = this.descriptorFree();
        if (descriptorNew === null) return ERRNO.MFILE;
        this.open(descriptorNew, node, fdflags, null, parent.rightsInheriting);

        this.view.setUint32(opened >>> 0, descriptorNew, true);
        return ERRNO.SUCCESS;
    }

    /**
     * The tree contains only files and directories, so this returns `INVAL` for every path that
     * exists: the error POSIX `readlink` returns for a path that isn't a symbolic link.
     * @param {number} fd
     * @param {number} path
     * @param {number} pathLen
     * @param {number} _buf
     * @param {number} _bufLen
     * @param {number} _bufused
     */
    path_readlink(fd, path, pathLen, _buf, _bufLen, _bufused) {
        const resolved = this.resolve(fd, RIGHTS.PATH_READLINK, path >>> 0, pathLen >>> 0);
        if (typeof resolved === "number") return resolved;
        if (resolved.node === null) return ERRNO.NOENT;
        return ERRNO.INVAL;
    }

    /**
     * @param {number} fd
     * @param {number} path
     * @param {number} pathLen
     */
    path_remove_directory(fd, path, pathLen) {
        const rights = RIGHTS.PATH_REMOVE_DIRECTORY;
        const resolved = this.resolve(fd, rights, path >>> 0, pathLen >>> 0);
        if (typeof resolved === "number") return resolved;
        if (resolved.node === null) return ERRNO.NOENT;
        if (resolved.node.type !== "directory") return ERRNO.NOTDIR;
        if (resolved.parent === null) return ERRNO.INVAL;
        if (resolved.node.children.size > 0) return ERRNO.NOTEMPTY;

        this.unlink(resolved.parent, resolved.name);
        return ERRNO.SUCCESS;
    }

    /**
     * Moves the node at the old path to the new one, replacing what was there: a file replaces a
     * file, and a directory replaces an empty directory.
     * @param {number} oldFd
     * @param {number} oldPath
     * @param {number} oldPathLen
     * @param {number} newFd
     * @param {number} newPath
     * @param {number} newPathLen
     */
    path_rename(oldFd, oldPath, oldPathLen, newFd, newPath, newPathLen) {
        const source = RIGHTS.PATH_RENAME_SOURCE;
        const target = RIGHTS.PATH_RENAME_TARGET;
        const from = this.resolve(oldFd, source, oldPath >>> 0, oldPathLen >>> 0);
        if (typeof from === "number") return from;
        const to = this.resolve(newFd, target, newPath >>> 0, newPathLen >>> 0);
        if (typeof to === "number") return to;
        if (from.node === null) return ERRNO.NOENT;
        if (from.parent === null || to.parent === null) return ERRNO.INVAL;
        if (from.node === to.node) return ERRNO.SUCCESS;

        if (from.node.type === "directory") {
            if (to.node !== null && to.node.type !== "directory") return ERRNO.NOTDIR;
            if (to.node !== null && to.node.type === "directory" && to.node.children.size > 0) {
                return ERRNO.NOTEMPTY;
            }
            if (this.subtreeContains(from.node, to.parent)) return ERRNO.INVAL;
        } else {
            if (to.node !== null && to.node.type === "directory") return ERRNO.ISDIR;
            if (to.directoryRequired) return ERRNO.NOTDIR;
        }

        const { node } = from;
        if (to.node !== null) this.unlink(to.parent, to.name);
        this.unlink(from.parent, from.name);
        this.link(to.parent, to.name, node);
        return ERRNO.SUCCESS;
    }

    /**
     * Returns `PERM`, the error POSIX `symlink` returns where the filesystem has only files and
     * directories.
     * @param {number} _oldPath
     * @param {number} _oldPathLen
     * @param {number} fd
     * @param {number} _newPath
     * @param {number} _newPathLen
     */
    path_symlink(_oldPath, _oldPathLen, fd, _newPath, _newPathLen) {
        const descriptor = this.descriptorAt(fd, RIGHTS.PATH_SYMLINK);
        if (typeof descriptor === "number") return descriptor;
        return ERRNO.PERM;
    }

    /**
     * @param {number} fd
     * @param {number} path
     * @param {number} pathLen
     */
    path_unlink_file(fd, path, pathLen) {
        const resolved = this.resolve(fd, RIGHTS.PATH_UNLINK_FILE, path >>> 0, pathLen >>> 0);
        if (typeof resolved === "number") return resolved;
        if (resolved.node === null) return ERRNO.NOENT;
        if (resolved.node.type === "directory") return ERRNO.ISDIR;
        assert(resolved.parent !== null);

        this.unlink(resolved.parent, resolved.name);
        return ERRNO.SUCCESS;
    }

    // --- the interface: sockets ---

    /**
     * @param {number} fd
     * @param {bigint} rights - the rights the call needs.
     * @returns {Socket | number} the accepted socket open on `fd`, or the error number for a
     *   descriptor that isn't one or lacks one of `rights`.
     */
    acceptedSocket(fd, rights) {
        const descriptor = this.descriptorAt(fd, rights);
        if (typeof descriptor === "number") return descriptor;
        if (descriptor.node.type === "listener") return ERRNO.NOTCONN;
        if (descriptor.node.type !== "socket") return ERRNO.NOTSOCK;
        return descriptor.node;
    }

    /**
     * Copies the request's bytes from where reading stopped into the buffers; `consume` moves
     * past them. Past the request's end, a read returns end of file.
     * @param {Socket} socket
     * @param {Array<Iovec>} vectors
     * @param {boolean} consume
     * @returns {number} the number of bytes copied.
     */
    readSocket(socket, vectors, consume) {
        const read = this.readInto(socket.request, socket.received, vectors);
        if (consume) socket.received += read;
        return read;
    }

    /**
     * Sends the buffers to the host, as one copy it owns and may transfer.
     * @param {Socket} socket
     * @param {Array<Iovec>} vectors
     * @returns {number} the number of bytes sent.
     */
    writeSocket(socket, vectors) {
        assert(!socket.closed);
        const chunk = new Uint8Array(vectorsLength(vectors));
        const length = this.writeFrom(chunk, 0, vectors);
        // ? The length was taken first: a host that transfers the chunk detaches its buffer.
        if (length > 0) socket.host.send(socket.id, chunk);
        return length;
    }

    /**
     * Ends the connection's writing side and tells the host, once.
     * @param {Socket} socket
     */
    closeSocket(socket) {
        if (socket.closed) return;
        socket.closed = true;
        socket.host.close(socket.id);
    }

    /**
     * Frees the listener's port and refuses the connections still queued on it.
     * @param {Listener} listener
     */
    closeListener(listener) {
        if (listener.port === null) return;
        this.ports.delete(listener.port);
        if (!listener.listening) return;
        assert(this.listenerHost !== null);
        this.listenerHost.stopListening(listener.port);
    }

    /**
     * @param {number} fd
     * @param {bigint} rights - the rights the call needs; WASIX's own calls need none.
     * @returns {Listener | number} the socket opened with `sock_open` on `fd`, or the error number
     *   for a descriptor that isn't one or lacks one of `rights`.
     */
    listenerAt(fd, rights) {
        const descriptor = this.descriptorAt(fd, rights);
        if (typeof descriptor === "number") return descriptor;
        if (descriptor.node.type !== "listener") return ERRNO.NOTSOCK;
        return descriptor.node;
    }

    /** @returns {number | null} the lowest dynamic port no socket is bound to, if one is left. */
    portFree() {
        for (let port = PORT_DYNAMIC_MIN; port <= PORT_MAX; port += 1) {
            if (!this.ports.has(port)) return port;
        }
        return null;
    }

    /**
     * Opens a TCP socket, which can then be bound and listen.
     * @param {number} af
     * @param {number} socktype
     * @param {number} sockProto
     * @param {number} roSock - the address the new descriptor is written to.
     */
    sock_open(af, socktype, sockProto, roSock) {
        if (this.listenerHost === null) return ERRNO.NETDOWN;
        if (af !== ADDRESS_FAMILY.INET4 && af !== ADDRESS_FAMILY.INET6) return ERRNO.AFNOSUPPORT;
        if (socktype !== SOCK_TYPE.STREAM) return ERRNO.NOTSUP;
        if (sockProto !== SOCK_PROTO.IP && sockProto !== SOCK_PROTO.TCP) {
            return ERRNO.PROTONOSUPPORT;
        }
        if (!this.memoryContains(roSock >>> 0, 4)) return ERRNO.FAULT;
        const fd = this.descriptorFree();
        if (fd === null) return ERRNO.MFILE;

        /** @type {Listener} */
        const listener = {
            ...this.createInode(),
            type: "listener",
            family: af,
            address: null,
            port: null,
            listening: false,
        };
        this.open(fd, listener, 0, null, RIGHTS.ALL);
        this.view.setUint32(roSock >>> 0, fd, true);
        return ERRNO.SUCCESS;
    }

    /**
     * Binds the socket to a local address: the unspecified address or a loopback one. Port 0
     * takes the lowest free dynamic port.
     * @param {number} fd
     * @param {number} addr - the address of an `addr_port`.
     */
    sock_bind(fd, addr) {
        const listener = this.listenerAt(fd, 0n);
        if (typeof listener === "number") return listener;
        if (listener.port !== null) return ERRNO.INVAL;
        const address = addr >>> 0;
        if (!this.memoryContains(address, ADDR_PORT_SIZE)) return ERRNO.FAULT;

        const view = this.view;
        if (view.getUint8(address) !== listener.family) return ERRNO.AFNOSUPPORT;
        const length = addressLength(listener.family);
        const bytes = this.bytes.slice(address + 4, address + 4 + length);
        if (!isLocalAddress(bytes)) return ERRNO.ADDRNOTAVAIL;
        return this.bindListener(listener, bytes, view.getUint16(address + 2, true));
    }

    /**
     * Binds `listener` to `address` and `port`. Port 0 takes the lowest free dynamic port.
     * @param {Listener} listener
     * @param {Uint8Array} address
     * @param {number} port
     * @returns {number} the error number.
     */
    bindListener(listener, address, port) {
        assert(listener.port === null);
        assert(address.length === addressLength(listener.family));

        const bound = port === 0 ? this.portFree() : port;
        if (bound === null || this.ports.has(bound)) return ERRNO.ADDRINUSE;

        this.ports.add(bound);
        listener.address = address;
        listener.port = bound;
        return ERRNO.SUCCESS;
    }

    /**
     * Starts queueing the connections sent to the socket's port. A socket that isn't bound yet is
     * bound to the unspecified address and the lowest free dynamic port, as Linux does.
     * @param {number} fd
     * @param {number} backlog - how many connections may wait to be accepted, from 1 to
     *   `BACKLOG_MAX`.
     */
    sock_listen(fd, backlog) {
        const listener = this.listenerAt(fd, 0n);
        if (typeof listener === "number") return listener;
        if (listener.listening) return ERRNO.SUCCESS;
        if (listener.port === null) {
            const unspecified = new Uint8Array(addressLength(listener.family));
            const bound = this.bindListener(listener, unspecified, 0);
            if (bound !== ERRNO.SUCCESS) return bound;
        }

        assert(listener.port !== null);
        assert(this.listenerHost !== null);
        const queued = Math.min(Math.max(backlog >>> 0, 1), BACKLOG_MAX);
        this.listenerHost.listen(listener.port, queued);
        listener.listening = true;
        return ERRNO.SUCCESS;
    }

    /**
     * Writes the address the socket is bound to, or the unspecified address and port 0 before it
     * is bound.
     * @param {number} fd
     * @param {number} retAddr - the address the `addr_port` is written to.
     */
    sock_addr_local(fd, retAddr) {
        const listener = this.listenerAt(fd, 0n);
        if (typeof listener === "number") return listener;
        const address = retAddr >>> 0;
        if (!this.memoryContains(address, ADDR_PORT_SIZE)) return ERRNO.FAULT;

        this.bytes.fill(0, address, address + ADDR_PORT_SIZE);
        this.view.setUint8(address, listener.family);
        this.view.setUint16(address + 2, listener.port ?? 0, true);
        if (listener.address !== null) this.bytes.set(listener.address, address + 4);
        return ERRNO.SUCCESS;
    }

    /**
     * Waits for the next connection sent to the listening socket's port and opens it on a new
     * descriptor. The host blocks until one arrives (see `ListenerHost`).
     * @param {number} sock
     * @param {number} flags
     * @param {number} resultFd
     */
    sock_accept(sock, flags, resultFd) {
        const listener = this.listenerAt(sock, RIGHTS.SOCK_ACCEPT);
        if (typeof listener === "number") return listener;
        if (!listener.listening || listener.port === null) return ERRNO.INVAL;
        if ((flags & ~FDFLAGS.ALL) !== 0) return ERRNO.INVAL;
        if (!this.memoryContains(resultFd >>> 0, 4)) return ERRNO.FAULT;
        const fd = this.descriptorFree();
        if (fd === null) return ERRNO.MFILE;

        const host = this.listenerHost;
        assert(host !== null);
        const connection = host.accept(listener.port);
        /** @type {Socket} */
        const socket = {
            ...this.createInode(),
            type: "socket",
            id: connection.id,
            request: connection.request,
            received: 0,
            closed: false,
            host,
        };
        const parent = this.descriptors.get(sock);
        assert(parent !== undefined);
        this.open(fd, socket, flags, null, parent.rightsInheriting);
        this.view.setUint32(resultFd >>> 0, fd, true);
        return ERRNO.SUCCESS;
    }

    /**
     * Reads from an accepted connection; `RECV_PEEK` leaves the bytes to be read again.
     * @param {number} sock
     * @param {number} riData
     * @param {number} riDataLen
     * @param {number} riFlags
     * @param {number} roDatalen
     * @param {number} roFlags
     */
    sock_recv(sock, riData, riDataLen, riFlags, roDatalen, roFlags) {
        const socket = this.acceptedSocket(sock, RIGHTS.FD_READ);
        if (typeof socket === "number") return socket;
        if ((riFlags & ~RIFLAGS.ALL) !== 0) return ERRNO.INVAL;
        if (!this.memoryContains(roDatalen >>> 0, 4) || !this.memoryContains(roFlags >>> 0, 2)) {
            return ERRNO.FAULT;
        }
        const vectors = this.iovecs(riData >>> 0, riDataLen >>> 0);
        if (typeof vectors === "number") return vectors;

        const consume = (riFlags & RIFLAGS.RECV_PEEK) === 0;
        this.view.setUint32(roDatalen >>> 0, this.readSocket(socket, vectors, consume), true);
        this.view.setUint16(roFlags >>> 0, 0, true);
        return ERRNO.SUCCESS;
    }

    /**
     * Writes to an accepted connection.
     * @param {number} sock
     * @param {number} siData
     * @param {number} siDataLen
     * @param {number} _siFlags
     * @param {number} soDatalen
     */
    sock_send(sock, siData, siDataLen, _siFlags, soDatalen) {
        const socket = this.acceptedSocket(sock, RIGHTS.FD_WRITE);
        if (typeof socket === "number") return socket;
        if (socket.closed) return ERRNO.PIPE;
        if (!this.memoryContains(soDatalen >>> 0, 4)) return ERRNO.FAULT;
        const vectors = this.iovecs(siData >>> 0, siDataLen >>> 0);
        if (typeof vectors === "number") return vectors;

        this.view.setUint32(soDatalen >>> 0, this.writeSocket(socket, vectors), true);
        return ERRNO.SUCCESS;
    }

    /**
     * Shuts down an accepted connection's reading or writing side. Shutting the writing side ends
     * the response the host is waiting on.
     * @param {number} sock
     * @param {number} how
     */
    sock_shutdown(sock, how) {
        const socket = this.acceptedSocket(sock, RIGHTS.SOCK_SHUTDOWN);
        if (typeof socket === "number") return socket;
        if (how === 0 || (how & ~SDFLAGS.ALL) !== 0) return ERRNO.INVAL;

        if ((how & SDFLAGS.WR) !== 0) this.closeSocket(socket);
        return ERRNO.SUCCESS;
    }

    /** @returns {WebAssembly.ModuleImports} the `wasi_snapshot_preview1` import object. */
    imports() {
        return this.importObject(PREVIEW1_FUNCTIONS);
    }

    /** @returns {WebAssembly.ModuleImports} the `wasix_32v1` import object. */
    wasixImports() {
        return this.importObject(WASIX_FUNCTIONS);
    }

    /**
     * @param {ReadonlyArray<WasiFunction>} names
     * @returns {WebAssembly.ModuleImports} each of `names` as a function bound to this instance.
     */
    importObject(names) {
        return Object.fromEntries(names.map((name) => [name, this[name].bind(this)]));
    }
}

/** The `wasi_snapshot_preview1` functions `Wasi` implements, by their WASI names. */
const PREVIEW1_FUNCTIONS = /** @type {const} */ ([
    "args_get",
    "args_sizes_get",
    "environ_get",
    "environ_sizes_get",
    "clock_res_get",
    "clock_time_get",
    "fd_advise",
    "fd_allocate",
    "fd_close",
    "fd_datasync",
    "fd_fdstat_get",
    "fd_fdstat_set_flags",
    "fd_fdstat_set_rights",
    "fd_filestat_get",
    "fd_filestat_set_size",
    "fd_filestat_set_times",
    "fd_pread",
    "fd_prestat_get",
    "fd_prestat_dir_name",
    "fd_pwrite",
    "fd_read",
    "fd_readdir",
    "fd_renumber",
    "fd_seek",
    "fd_sync",
    "fd_tell",
    "fd_write",
    "path_create_directory",
    "path_filestat_get",
    "path_filestat_set_times",
    "path_link",
    "path_open",
    "path_readlink",
    "path_remove_directory",
    "path_rename",
    "path_symlink",
    "path_unlink_file",
    "poll_oneoff",
    "proc_exit",
    "proc_raise",
    "random_get",
    "sched_yield",
    "sock_accept",
    "sock_recv",
    "sock_send",
    "sock_shutdown",
]);

/** The `wasix_32v1` functions `Wasi` implements, by their WASIX names. */
const WASIX_FUNCTIONS = /** @type {const} */ ([
    "sock_open",
    "sock_bind",
    "sock_listen",
    "sock_addr_local",
]);

/**
 * A function `Wasi` implements, by its WASI or WASIX name.
 * @typedef {(typeof PREVIEW1_FUNCTIONS)[number] | (typeof WASIX_FUNCTIONS)[number]} WasiFunction
 */

/**
 * Whether a socket can be bound to the address: the unspecified address, or a loopback one
 * (127.0.0.0/8 or ::1).
 * @param {Uint8Array} bytes - 4 bytes for IPv4, 16 for IPv6, in network order.
 * @returns {boolean}
 */
function isLocalAddress(bytes) {
    if (bytes.every((byte) => byte === 0)) return true;
    if (bytes.length === 4) return bytes[0] === 127;
    return bytes.subarray(0, 15).every((byte) => byte === 0) && bytes[15] === 1;
}

/**
 * @param {number} family - an address family `sock_open` takes.
 * @returns {number} the length in bytes of an address of `family`.
 */
function addressLength(family) {
    return family === ADDRESS_FAMILY.INET4 ? 4 : 16;
}

/**
 * @param {Array<Iovec>} vectors
 * @returns {number} the buffers' total length in bytes.
 */
function vectorsLength(vectors) {
    let total = 0;
    for (const { bufLen } of vectors) total += bufLen;
    return total;
}

/**
 * @param {Node} node
 * @returns {number} the node's `filetype`.
 */
function filetype(node) {
    switch (node.type) {
        case "file":
            return FILETYPE.REGULAR_FILE;
        case "directory":
            return FILETYPE.DIRECTORY;
        case "char":
            return FILETYPE.CHARACTER_DEVICE;
        case "listener":
        case "socket":
            return FILETYPE.SOCKET_STREAM;
    }
}
