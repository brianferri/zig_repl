// A `wasi_snapshot_preview1` host for the browser: the system interface that the Zig compiler,
// compiled to wasm32-wasi, and the programs it emits run against. Files live in memory, in one
// tree whose top holds `lib` (the standard library) and `cache` (the compiler's session state).
// The guest sees standard input, output and error on descriptors 0, 1 and 2, and three
// preopened directories on 3, 4 and 5: `/lib`, `/cache`, and `.`, the whole tree.
//
// Every function of the interface is provided. Each one checks its arguments the way the
// specification describes and returns an error number for anything the guest got wrong. A failed
// assertion means the host itself is broken, and traps the guest.
//
// Each file and directory carries an inode number and access, modification and change times. The
// compiler compares a file's size, inode and modification time to decide whether it changed since
// it last read it (see `Zcu.PerThread.updateFile`), so every change to a file's contents moves its
// modification time strictly forward, even two changes within the same clock tick.
//
// Linear memory can grow during any call into the guest, which detaches the old `ArrayBuffer`, so
// every view into it is taken fresh at the point of use.
//
// @see https://github.com/WebAssembly/WASI/blob/main/legacy/preview1/docs.md

/** The error numbers the functions return, named as in the specification's `errno` type. */
const ERRNO = Object.freeze({
    SUCCESS: 0,
    BADF: 8,
    EXIST: 20,
    FAULT: 21,
    FBIG: 22,
    ILSEQ: 25,
    INVAL: 28,
    ISDIR: 31,
    MFILE: 33,
    NAMETOOLONG: 37,
    NODEV: 43,
    NOENT: 44,
    NOSYS: 52,
    NOTDIR: 54,
    NOTEMPTY: 55,
    NOTCONN: 53,
    NOTSOCK: 57,
    PIPE: 64,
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

/**
 * The descriptor the listening socket is open on, when the host gives the program one: the first
 * after standard input, output and error and the three preopened directories.
 */
export const LISTENER_FD = 6;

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

/** The 30 rights the specification defines, from `FD_DATASYNC` to `SOCK_ACCEPT`. */
const RIGHTS_ALL = (1n << 30n) - 1n;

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
/**
 * The resolution reported for both clocks. Browsers coarsen `performance.now()`, and a
 * millisecond is the coarsest granularity they apply.
 * @see https://developer.mozilla.org/en-US/docs/Web/API/Performance/now#security_requirements
 */
const CLOCK_RESOLUTION = 1000000n;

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
 * @typedef {Inode & { type: "dir", children: Map<string, Entry>, cookieNext: bigint }} Directory
 */

/**
 * A terminal stream. Bytes written to it go to `sink`, or are discarded when `sink` is null.
 * Reading it returns end of file.
 * @typedef {Inode & { type: "char", sink: ((chunk: Uint8Array) => void) | null }} CharacterDevice
 */

/**
 * A connection the host hands the program through its listening socket: the id the host matches
 * the program's writes by, and the bytes of the request it carries.
 * @typedef {object} Connection
 * @property {number} id
 * @property {Uint8Array} request
 */

/**
 * The host's side of the listening socket. `accept` blocks until a connection arrives and returns
 * it; `send` and `close` carry the program's writes on a connection, and its end, back to the
 * host.
 * @typedef {object} ListenerHost
 * @property {() => Connection} accept
 * @property {(id: number, chunk: Uint8Array) => void} send
 * @property {(id: number) => void} close
 */

/**
 * The listening socket the host gives the program, on `LISTENER_FD`.
 * @typedef {Inode & { type: "listener", host: ListenerHost }} Listener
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
 * so the host thread blocks: it waits on `waitCell` where it may, and spins on the clock on a
 * browser's main thread, where `Atomics.wait` throws.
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

export class Wasi {
    /**
     * @param {{ onOutput?: (chunk: Uint8Array) => void, listener?: ListenerHost }} [options] -
     *   `onOutput` receives each write to standard output and error as it happens; without it,
     *   the writes are collected for `captured`. With `listener`, the program has a listening
     *   socket on `LISTENER_FD` whose connections the host supplies.
     */
    constructor(options = {}) {
        /** @type {WebAssembly.Memory | null} */
        this.memory = null;
        /** The inode number of the most recently created node. */
        this.inodeCount = 0n;
        /** The most recent modification time handed out, so the next is strictly later. */
        this.timestampLast = 0n;

        /**
         * The bytes a program writes to standard output and error, when `onOutput` is absent.
         * @type {Array<Uint8Array>}
         */
        this.output = [];
        /** @param {Uint8Array} chunk */
        const collect = (chunk) => this.output.push(chunk);
        const sink = options.onOutput ?? collect;

        this.root = this.createDirectory();
        this.link(this.root, "lib", this.createDirectory());
        this.link(this.root, "cache", this.createDirectory());

        /** @type {Map<number, Descriptor>} */
        this.descriptors = new Map();
        this.open(0, this.createCharacterDevice(null), null);
        this.open(1, this.createCharacterDevice(sink), null);
        this.open(2, this.createCharacterDevice(sink), null);
        for (const [index, preopen] of PREOPENS.entries()) {
            const node = this.lookup(preopen);
            assert(node !== null && node.type === "dir");
            this.open(3 + index, node, preopen);
        }
        if (options.listener !== undefined) {
            assert(LISTENER_FD === 3 + PREOPENS.length);
            /** @type {Listener} */
            const listener = { ...this.createInode(), type: "listener", host: options.listener };
            this.open(LISTENER_FD, listener, null);
        }
    }

    /** @returns {string} the program's captured standard output and error, decoded as text. */
    captured() {
        let total = 0;
        for (const chunk of this.output) total += chunk.length;

        const all = new Uint8Array(total);
        let offset = 0;
        for (const chunk of this.output) {
            all.set(chunk, offset);
            offset += chunk.length;
        }
        return new TextDecoder().decode(all);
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
            if (node.type !== "dir") return null;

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
        // the stack holds one directory entry per level of the subtree.
        /** @type {Array<[Directory, string]>} */
        const pending = [[directory, name]];
        for (let top = pending.at(-1); top !== undefined; top = pending.at(-1)) {
            const [parent, child] = top;
            const entry = parent.children.get(child);
            assert(entry !== undefined);

            const { node } = entry;
            if (node.type === "dir" && node.children.size > 0) {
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
        if (directory === null || directory.type !== "dir") return [];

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
            entries.push({ path: entryPath, kind: node.type === "dir" ? "directory" : "file" });
            if (node.type !== "dir") continue;
            stack.push({ prefix: entryPath, iterator: node.children.entries() });
        }
        return entries;
    }

    /**
     * The directory that holds the last of `names`, walking from the root and creating the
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
            if (entry.node.type !== "dir") return null;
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
        return { ...this.createInode(), type: "dir", children: new Map(), cookieNext: 0n };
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
                if (node.type === "dir") pending.push(node);
            }
        }
        return false;
    }

    // --- descriptors ---

    /**
     * Opens descriptor `fd` on `node`, with every right.
     * @param {number} fd
     * @param {Node} node
     * @param {string | null} preopen
     */
    open(fd, node, preopen) {
        assert(!this.descriptors.has(fd));
        assert(this.descriptors.size < DESCRIPTOR_COUNT_MAX);

        this.descriptors.set(fd, {
            node,
            offset: 0,
            fdflags: 0,
            rightsBase: RIGHTS_ALL,
            rightsInheriting: RIGHTS_ALL,
            preopen,
        });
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
     * @returns {boolean} whether linear memory holds the `length` bytes starting at `address`.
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
     * @param {number} path - the address of the path's bytes.
     * @param {number} pathLen
     * @returns {Resolved | number} the resolved path, or the error number for an invalid one.
     */
    resolve(fd, path, pathLen) {
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (descriptor.node.type !== "dir") return ERRNO.NOTDIR;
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
        const names = text.split("/").filter((name) => name !== "" && name !== ".");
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
            if (entry.node.type !== "dir") return ERRNO.NOTDIR;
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
        if (directoryRequired && node !== null && node.type !== "dir") return ERRNO.NOTDIR;
        return { parent, name, node, directoryRequired };
    }

    // --- reads and writes ---

    /**
     * Copies `file`'s bytes from `offset` into the buffers, stopping at the end of the file.
     * @param {File} file
     * @param {number} offset
     * @param {Array<Iovec>} vectors
     * @returns {number} the number of bytes copied.
     */
    readInto(file, offset, vectors) {
        const bytes = this.bytes;
        let read = 0;
        for (const { buf, bufLen } of vectors) {
            const chunk = file.data.subarray(offset + read, offset + read + bufLen);
            bytes.set(chunk, buf);
            read += chunk.length;
            if (chunk.length < bufLen) break;
        }
        return read;
    }

    /**
     * Copies the buffers into `file` from `offset`, growing it as needed. The file must stay
     * within `FILE_SIZE_MAX` bytes.
     * @param {File} file
     * @param {number} offset
     * @param {Array<Iovec>} vectors
     * @returns {number} the number of bytes written.
     */
    writeFrom(file, offset, vectors) {
        const total = vectorsLength(vectors);
        assert(offset + total <= FILE_SIZE_MAX);

        if (offset + total > file.data.length) this.resize(file, offset + total);
        const bytes = this.bytes;
        let at = offset;
        for (const { buf, bufLen } of vectors) {
            file.data.set(bytes.subarray(buf, buf + bufLen), at);
            at += bufLen;
        }
        if (total > 0) this.touch(file);
        return total;
    }

    /**
     * Passes each nonempty buffer to `device`'s sink, as a copy the sink may keep.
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

        this.view.setBigUint64(address, CLOCK_RESOLUTION, true);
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
     * Reports the subscriptions that are ready: every descriptor read or write at once, since
     * the files live in memory, and a clock once its timeout passes. When only clocks are
     * subscribed, blocks until the earliest one fires (see `block`).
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
                    const descriptor = this.descriptors.get(view.getInt32(subscription + 16, true));
                    if (descriptor === undefined) {
                        ready.push({ userdata, error: ERRNO.BADF, type, nbytes: 0n });
                        break;
                    }
                    const { node, offset } = descriptor;
                    const size = node.type === "file" ? node.data.length : 0;
                    const unread = BigInt(Math.max(size - offset, 0));
                    const nbytes = type === EVENTTYPE.FD_READ ? unread : 0n;
                    ready.push({ userdata, error: ERRNO.SUCCESS, type, nbytes });
                    break;
                }
                default:
                    return ERRNO.INVAL;
            }
        }

        if (ready.length === 0) {
            // ? Only clocks are subscribed, and `count` is above zero, so there is one to wait for.
            assert(clocks.length > 0);
            let earliest = clocks[0].deadline;
            for (const { deadline } of clocks) if (deadline < earliest) earliest = deadline;
            block(earliest);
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
     * Ends the program by throwing, which unwinds the guest back to the host.
     * @param {number} rval - the exit code.
     * @returns {never}
     */
    proc_exit(rval) {
        throw new Error(`proc_exit(${rval >>> 0})`);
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
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (advice > ADVICE_MAX) return ERRNO.INVAL;
        if (descriptor.node.type !== "file" && descriptor.node.type !== "dir") return ERRNO.SPIPE;
        return ERRNO.SUCCESS;
    }

    /**
     * Grows the file to at least `offset + len` bytes.
     * @param {number} fd
     * @param {bigint} offset
     * @param {bigint} len
     */
    fd_allocate(fd, offset, len) {
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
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
        return ERRNO.SUCCESS;
    }

    /** @param {number} fd */
    fd_datasync(fd) {
        if (!this.descriptors.has(fd)) return ERRNO.BADF;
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
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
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
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (!this.memoryContains(address, FILESTAT_SIZE)) return ERRNO.FAULT;

        this.writeFilestat(address, descriptor.node);
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {bigint} size
     */
    fd_filestat_set_size(fd, size) {
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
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
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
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
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (descriptor.node.type === "dir") return ERRNO.ISDIR;
        if (descriptor.node.type !== "file") return ERRNO.SPIPE;
        if (!this.memoryContains(nread >>> 0, 4)) return ERRNO.FAULT;

        const vectors = this.iovecs(iovs >>> 0, iovsLen >>> 0);
        if (typeof vectors === "number") return vectors;

        // ? A file holds at most `FILE_SIZE_MAX` bytes, so a read from there or past it is empty.
        const start = BigInt.asUintN(64, offset);
        const startClamped = Number(start < BigInt(FILE_SIZE_MAX) ? start : BigInt(FILE_SIZE_MAX));
        const read = this.readInto(descriptor.node, startClamped, vectors);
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
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (descriptor.node.type === "dir") return ERRNO.BADF;
        if (descriptor.node.type !== "file") return ERRNO.SPIPE;
        if (!this.memoryContains(nwritten >>> 0, 4)) return ERRNO.FAULT;

        const vectors = this.iovecs(iovs >>> 0, iovsLen >>> 0);
        if (typeof vectors === "number") return vectors;

        const start = BigInt.asUintN(64, offset);
        if (start + BigInt(vectorsLength(vectors)) > BigInt(FILE_SIZE_MAX)) return ERRNO.FBIG;

        const written = this.writeFrom(descriptor.node, Number(start), vectors);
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
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (!this.memoryContains(nread >>> 0, 4)) return ERRNO.FAULT;

        const vectors = this.iovecs(iovs >>> 0, iovsLen >>> 0);
        if (typeof vectors === "number") return vectors;

        const { node } = descriptor;
        switch (node.type) {
            case "dir":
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
                const read = this.readInto(node, descriptor.offset, vectors);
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
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (descriptor.node.type !== "dir") return ERRNO.NOTDIR;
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
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (descriptor.node.type === "dir") return ERRNO.BADF;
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
        if (!this.descriptors.has(fd)) return ERRNO.BADF;
        return ERRNO.SUCCESS;
    }

    /**
     * @param {number} fd
     * @param {number} offset
     */
    fd_tell(fd, offset) {
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (descriptor.node.type !== "file" && descriptor.node.type !== "dir") return ERRNO.SPIPE;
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
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
        if (!this.memoryContains(nwritten >>> 0, 4)) return ERRNO.FAULT;

        const vectors = this.iovecs(iovs >>> 0, iovsLen >>> 0);
        if (typeof vectors === "number") return vectors;

        const { node } = descriptor;
        switch (node.type) {
            case "dir":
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

                const written = this.writeFrom(node, start, vectors);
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
        const resolved = this.resolve(fd, path >>> 0, pathLen >>> 0);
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
        const resolved = this.resolve(fd, path >>> 0, pathLen >>> 0);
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
        const resolved = this.resolve(fd, path >>> 0, pathLen >>> 0);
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
        const from = this.resolve(oldFd, oldPath >>> 0, oldPathLen >>> 0);
        if (typeof from === "number") return from;
        const to = this.resolve(newFd, newPath >>> 0, newPathLen >>> 0);
        if (typeof to === "number") return to;
        if (from.node === null) return ERRNO.NOENT;
        if (from.node.type === "dir") return ERRNO.PERM;
        if (to.node !== null) return ERRNO.EXIST;
        assert(to.parent !== null);

        this.link(to.parent, to.name, from.node);
        return ERRNO.SUCCESS;
    }

    /**
     * Opens the node at `path`, creating a file there when `oflags` asks. The descriptor gets
     * every right: the standard library asks for fewer rights than it later checks for (see
     * https://github.com/ziglang/zig/issues/18882), so the rights asked for are ignored.
     * @param {number} fd
     * @param {number} dirflags
     * @param {number} path
     * @param {number} pathLen
     * @param {number} oflags
     * @param {bigint} _fsRightsBase
     * @param {bigint} _fsRightsInheriting
     * @param {number} fdflags
     * @param {number} opened - the address the new descriptor is written to.
     */
    path_open(
        fd,
        dirflags,
        path,
        pathLen,
        oflags,
        _fsRightsBase,
        _fsRightsInheriting,
        fdflags,
        opened,
    ) {
        if ((dirflags & ~LOOKUPFLAGS.ALL) !== 0) return ERRNO.INVAL;
        if ((oflags & ~OFLAGS.ALL) !== 0) return ERRNO.INVAL;
        if ((fdflags & ~FDFLAGS.ALL) !== 0) return ERRNO.INVAL;
        const create = (oflags & OFLAGS.CREAT) !== 0;
        const directory = (oflags & OFLAGS.DIRECTORY) !== 0;
        if (create && directory) return ERRNO.INVAL;

        const resolved = this.resolve(fd, path >>> 0, pathLen >>> 0);
        if (typeof resolved === "number") return resolved;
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
            if (directory && node.type !== "dir") return ERRNO.NOTDIR;
            if ((oflags & OFLAGS.TRUNC) !== 0) {
                if (node.type === "dir") return ERRNO.ISDIR;
                if (node.type === "file") {
                    this.resize(node, 0);
                    this.touch(node);
                }
            }
        }

        const descriptorNew = this.descriptorFree();
        if (descriptorNew === null) return ERRNO.MFILE;
        this.open(descriptorNew, node, null);
        const descriptor = this.descriptors.get(descriptorNew);
        assert(descriptor !== undefined);
        descriptor.fdflags = fdflags;

        this.view.setUint32(opened >>> 0, descriptorNew, true);
        return ERRNO.SUCCESS;
    }

    /**
     * The tree holds only files and directories, so this returns `INVAL` for every path that
     * exists: the error POSIX `readlink` returns for a path that isn't a symbolic link.
     * @param {number} fd
     * @param {number} path
     * @param {number} pathLen
     * @param {number} _buf
     * @param {number} _bufLen
     * @param {number} _bufused
     */
    path_readlink(fd, path, pathLen, _buf, _bufLen, _bufused) {
        const resolved = this.resolve(fd, path >>> 0, pathLen >>> 0);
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
        const resolved = this.resolve(fd, path >>> 0, pathLen >>> 0);
        if (typeof resolved === "number") return resolved;
        if (resolved.node === null) return ERRNO.NOENT;
        if (resolved.node.type !== "dir") return ERRNO.NOTDIR;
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
        const from = this.resolve(oldFd, oldPath >>> 0, oldPathLen >>> 0);
        if (typeof from === "number") return from;
        const to = this.resolve(newFd, newPath >>> 0, newPathLen >>> 0);
        if (typeof to === "number") return to;
        if (from.node === null) return ERRNO.NOENT;
        if (from.parent === null || to.parent === null) return ERRNO.INVAL;
        if (from.node === to.node) return ERRNO.SUCCESS;

        if (from.node.type === "dir") {
            if (to.node !== null && to.node.type !== "dir") return ERRNO.NOTDIR;
            if (to.node !== null && to.node.type === "dir" && to.node.children.size > 0) {
                return ERRNO.NOTEMPTY;
            }
            if (this.subtreeContains(from.node, to.parent)) return ERRNO.INVAL;
        } else {
            if (to.node !== null && to.node.type === "dir") return ERRNO.ISDIR;
            if (to.directoryRequired) return ERRNO.NOTDIR;
        }

        const { node } = from;
        if (to.node !== null) this.unlink(to.parent, to.name);
        this.unlink(from.parent, from.name);
        this.link(to.parent, to.name, node);
        return ERRNO.SUCCESS;
    }

    /**
     * Returns `PERM`, the error POSIX `symlink` returns where the filesystem holds only files and
     * directories.
     * @param {number} _oldPath
     * @param {number} _oldPathLen
     * @param {number} _fd
     * @param {number} _newPath
     * @param {number} _newPathLen
     */
    path_symlink(_oldPath, _oldPathLen, _fd, _newPath, _newPathLen) {
        return ERRNO.PERM;
    }

    /**
     * @param {number} fd
     * @param {number} path
     * @param {number} pathLen
     */
    path_unlink_file(fd, path, pathLen) {
        const resolved = this.resolve(fd, path >>> 0, pathLen >>> 0);
        if (typeof resolved === "number") return resolved;
        if (resolved.node === null) return ERRNO.NOENT;
        if (resolved.node.type === "dir") return ERRNO.ISDIR;
        assert(resolved.parent !== null);

        this.unlink(resolved.parent, resolved.name);
        return ERRNO.SUCCESS;
    }

    // --- the interface: sockets, of which there are none ---

    /**
     * @param {number} fd
     * @returns {Socket | number} the accepted socket open on `fd`, or the error number for a
     *   descriptor that isn't one.
     */
    acceptedSocket(fd) {
        const descriptor = this.descriptors.get(fd);
        if (descriptor === undefined) return ERRNO.BADF;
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
        const bytes = this.bytes;
        let read = 0;
        for (const { buf, bufLen } of vectors) {
            const start = socket.received + read;
            const chunk = socket.request.subarray(start, start + bufLen);
            bytes.set(chunk, buf);
            read += chunk.length;
            if (chunk.length < bufLen) break;
        }
        if (consume) socket.received += read;
        return read;
    }

    /**
     * Sends the buffers to the host, as one copy it may keep or transfer.
     * @param {Socket} socket
     * @param {Array<Iovec>} vectors
     * @returns {number} the number of bytes sent.
     */
    writeSocket(socket, vectors) {
        assert(!socket.closed);
        const length = vectorsLength(vectors);
        const chunk = new Uint8Array(length);
        const bytes = this.bytes;
        let at = 0;
        for (const { buf, bufLen } of vectors) {
            chunk.set(bytes.subarray(buf, buf + bufLen), at);
            at += bufLen;
        }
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
     * Waits for the next connection on the listening socket and opens it on a new descriptor.
     * The host blocks until one arrives (see `ListenerHost`).
     * @param {number} sock
     * @param {number} flags
     * @param {number} resultFd
     */
    sock_accept(sock, flags, resultFd) {
        const descriptor = this.descriptors.get(sock);
        if (descriptor === undefined) return ERRNO.BADF;
        if (descriptor.node.type !== "listener") return ERRNO.NOTSOCK;
        if ((flags & ~FDFLAGS.ALL) !== 0) return ERRNO.INVAL;
        if (!this.memoryContains(resultFd >>> 0, 4)) return ERRNO.FAULT;
        const fd = this.descriptorFree();
        if (fd === null) return ERRNO.MFILE;

        const { host } = descriptor.node;
        const connection = host.accept();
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
        this.open(fd, socket, null);
        const opened = this.descriptors.get(fd);
        assert(opened !== undefined);
        opened.fdflags = flags;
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
        const socket = this.acceptedSocket(sock);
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
        const socket = this.acceptedSocket(sock);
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
        const socket = this.acceptedSocket(sock);
        if (typeof socket === "number") return socket;
        if (how === 0 || (how & ~SDFLAGS.ALL) !== 0) return ERRNO.INVAL;

        if ((how & SDFLAGS.WR) !== 0) this.closeSocket(socket);
        return ERRNO.SUCCESS;
    }

    /** @returns {WebAssembly.ModuleImports} the `wasi_snapshot_preview1` import object. */
    imports() {
        return {
            args_get: this.args_get.bind(this),
            args_sizes_get: this.args_sizes_get.bind(this),
            environ_get: this.environ_get.bind(this),
            environ_sizes_get: this.environ_sizes_get.bind(this),
            clock_res_get: this.clock_res_get.bind(this),
            clock_time_get: this.clock_time_get.bind(this),
            fd_advise: this.fd_advise.bind(this),
            fd_allocate: this.fd_allocate.bind(this),
            fd_close: this.fd_close.bind(this),
            fd_datasync: this.fd_datasync.bind(this),
            fd_fdstat_get: this.fd_fdstat_get.bind(this),
            fd_fdstat_set_flags: this.fd_fdstat_set_flags.bind(this),
            fd_fdstat_set_rights: this.fd_fdstat_set_rights.bind(this),
            fd_filestat_get: this.fd_filestat_get.bind(this),
            fd_filestat_set_size: this.fd_filestat_set_size.bind(this),
            fd_filestat_set_times: this.fd_filestat_set_times.bind(this),
            fd_pread: this.fd_pread.bind(this),
            fd_prestat_get: this.fd_prestat_get.bind(this),
            fd_prestat_dir_name: this.fd_prestat_dir_name.bind(this),
            fd_pwrite: this.fd_pwrite.bind(this),
            fd_read: this.fd_read.bind(this),
            fd_readdir: this.fd_readdir.bind(this),
            fd_renumber: this.fd_renumber.bind(this),
            fd_seek: this.fd_seek.bind(this),
            fd_sync: this.fd_sync.bind(this),
            fd_tell: this.fd_tell.bind(this),
            fd_write: this.fd_write.bind(this),
            path_create_directory: this.path_create_directory.bind(this),
            path_filestat_get: this.path_filestat_get.bind(this),
            path_filestat_set_times: this.path_filestat_set_times.bind(this),
            path_link: this.path_link.bind(this),
            path_open: this.path_open.bind(this),
            path_readlink: this.path_readlink.bind(this),
            path_remove_directory: this.path_remove_directory.bind(this),
            path_rename: this.path_rename.bind(this),
            path_symlink: this.path_symlink.bind(this),
            path_unlink_file: this.path_unlink_file.bind(this),
            poll_oneoff: this.poll_oneoff.bind(this),
            proc_exit: this.proc_exit.bind(this),
            proc_raise: this.proc_raise.bind(this),
            random_get: this.random_get.bind(this),
            sched_yield: this.sched_yield.bind(this),
            sock_accept: this.sock_accept.bind(this),
            sock_recv: this.sock_recv.bind(this),
            sock_send: this.sock_send.bind(this),
            sock_shutdown: this.sock_shutdown.bind(this),
        };
    }
}

/**
 * @param {Array<Iovec>} vectors
 * @returns {number} the bytes the buffers hold together.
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
        case "dir":
            return FILETYPE.DIRECTORY;
        case "char":
            return FILETYPE.CHARACTER_DEVICE;
        case "listener":
        case "socket":
            return FILETYPE.SOCKET_STREAM;
    }
}
