import assert from "node:assert/strict";

import { describe, test } from "node:test";

import { Wasi } from "../public/Wasi.js";
import type { Connection, ListenerHost } from "../public/Wasi.js";

type Syscall = (...args: Array<number | bigint>) => number;

const ERRNO = {
    SUCCESS: 0,
    ADDRINUSE: 3,
    ADDRNOTAVAIL: 4,
    AFNOSUPPORT: 5,
    BADF: 8,
    EXIST: 20,
    FAULT: 21,
    INVAL: 28,
    ISDIR: 31,
    NETDOWN: 38,
    NOENT: 44,
    NOTDIR: 54,
    NOTEMPTY: 55,
    NOTCAPABLE: 76
} as const;

const OFLAGS = { CREAT: 1, DIRECTORY: 2, EXCL: 4, TRUNC: 8 } as const;
const FDFLAGS_APPEND = 1;
const RIGHTS_FD_READ = 1n << 1n;
const RIGHTS_FD_WRITE = 1n << 6n;
const RIGHTS_PATH_OPEN = 1n << 13n;
const CACHE_FD = 4;

// Fixed places in the guest's memory for results, `iovec`s, paths and data.
const RESULT = 0x100;
const IOVEC = 0x200;
const PATH = 0x1000;
const DATA = 0x2000;
const BUFFER = 0x8000;

interface Guest {
    memory: WebAssembly.Memory;
    call: (name: string, ...args: Array<number | bigint>) => number;
}

interface Directory {
    names: Array<string>;
    next: bigint;
    used: number;
}

function guestNew(listener?: ListenerHost): Guest {
    const wasi = new Wasi({ listener });
    const memory = new WebAssembly.Memory({ initial: 4 });
    wasi.setMemory(memory);
    const imports = { ...wasi.imports(), ...wasi.wasixImports() } as Record<string, Syscall>;
    return { memory, call: (name, ...args) => imports[name](...args) };
}

/** A host whose connections are queued in `queued` by port, recording what the program asks. */
interface Host extends ListenerHost {
    listened: Array<[number, number]>;
    stoppedListening: Array<number>;
    queued: Map<number, Array<Connection>>;
    closed: Array<number>;
}

function hostNew(): Host {
    const host: Host = {
        listened: [],
        stoppedListening: [],
        queued: new Map(),
        closed: [],
        listen(port, backlog) {
            host.listened.push([port, backlog]);
        },
        stopListening(port) {
            host.stoppedListening.push(port);
        },
        accept(port) {
            const connection = host.queued.get(port)?.shift();
            assert.ok(connection !== undefined);
            return connection;
        },
        pending: (port) => (host.queued.get(port)?.length ?? 0) > 0,
        waitPending() {
            assert.fail("the tests queue connections before polling");
        },
        send() {
            assert.fail("the tests don't write to connections");
        },
        close(id) {
            host.closed.push(id);
        }
    };
    return host;
}

const ADDRESS_FAMILY = { INET4: 1, INET6: 2 } as const;
const ADDR_PORT = 0x3000;

/** Opens a TCP socket of `family` and returns its descriptor. */
function socketOpen(guest: Guest, family: number = ADDRESS_FAMILY.INET4): number {
    assert.equal(guest.call("sock_open", family, 1, 0, RESULT), ERRNO.SUCCESS);
    return view(guest).getUint32(RESULT, true);
}

/** Writes an `addr_port` at `ADDR_PORT` and binds `fd` to it. */
function bind(guest: Guest, fd: number, family: number, address: Array<number>, port: number): number {
    new Uint8Array(guest.memory.buffer).fill(0, ADDR_PORT, ADDR_PORT + 110);
    view(guest).setUint8(ADDR_PORT, family);
    view(guest).setUint16(ADDR_PORT + 2, port, true);
    new Uint8Array(guest.memory.buffer).set(address, ADDR_PORT + 4);
    return guest.call("sock_bind", fd, ADDR_PORT);
}

/** The port `sock_addr_local` reports for `fd`. */
function portLocal(guest: Guest, fd: number): number {
    assert.equal(guest.call("sock_addr_local", fd, ADDR_PORT), ERRNO.SUCCESS);
    return view(guest).getUint16(ADDR_PORT + 2, true);
}

function view(guest: Guest): DataView {
    return new DataView(guest.memory.buffer);
}

/** Writes `text` at `address`, returning its address and length in bytes. */
function put(guest: Guest, address: number, text: string): [number, number] {
    const bytes = new TextEncoder().encode(text);
    new Uint8Array(guest.memory.buffer).set(bytes, address);
    return [address, bytes.length];
}

function openErrno(guest: Guest, path: string, oflags: number, fdflags = 0): number {
    const [address, length] = put(guest, PATH, path);
    return guest.call("path_open", CACHE_FD, 0, address, length, oflags, 0n, 0n, fdflags, RESULT);
}

function open(guest: Guest, path: string, oflags: number, fdflags = 0): number {
    assert.equal(openErrno(guest, path, oflags, fdflags), ERRNO.SUCCESS);
    return view(guest).getUint32(RESULT, true);
}

function create(guest: Guest, path: string): void {
    assert.equal(guest.call("fd_close", open(guest, path, OFLAGS.CREAT)), ERRNO.SUCCESS);
}

function mkdir(guest: Guest, path: string): number {
    return guest.call("path_create_directory", CACHE_FD, ...put(guest, PATH, path));
}

function unlink(guest: Guest, path: string): number {
    return guest.call("path_unlink_file", CACHE_FD, ...put(guest, PATH, path));
}

function statErrno(guest: Guest, path: string): number {
    return guest.call("path_filestat_get", CACHE_FD, 0, ...put(guest, PATH, path), BUFFER);
}

function rename(guest: Guest, from: string, to: string): number {
    const [fromAddress, fromLength] = put(guest, PATH, from);
    const [toAddress, toLength] = put(guest, DATA, to);
    const args = [CACHE_FD, fromAddress, fromLength, CACHE_FD, toAddress, toLength];
    return guest.call("path_rename", ...args);
}

function write(guest: Guest, fd: number, text: string): void {
    const [address, length] = put(guest, DATA, text);
    view(guest).setUint32(IOVEC, address, true);
    view(guest).setUint32(IOVEC + 4, length, true);
    assert.equal(guest.call("fd_write", fd, IOVEC, 1, RESULT), ERRNO.SUCCESS);
    assert.equal(view(guest).getUint32(RESULT, true), length);
}

function read(guest: Guest, path: string): string {
    const fd = open(guest, path, 0);
    view(guest).setUint32(IOVEC, BUFFER, true);
    view(guest).setUint32(IOVEC + 4, 4096, true);
    assert.equal(guest.call("fd_read", fd, IOVEC, 1, RESULT), ERRNO.SUCCESS);
    const length = view(guest).getUint32(RESULT, true);
    assert.equal(guest.call("fd_close", fd), ERRNO.SUCCESS);
    return new TextDecoder().decode(new Uint8Array(guest.memory.buffer, BUFFER, length));
}

function stat(guest: Guest, fd: number): { ino: bigint, size: bigint, mtim: bigint } {
    assert.equal(guest.call("fd_filestat_get", fd, BUFFER), ERRNO.SUCCESS);
    return {
        ino: view(guest).getBigUint64(BUFFER + 8, true),
        size: view(guest).getBigUint64(BUFFER + 32, true),
        mtim: view(guest).getBigUint64(BUFFER + 48, true)
    };
}

/**
 * Reads one `fd_readdir` buffer of `length` bytes from `cookie`, returning the names of the
 * entries that fit whole and the cookie after the last of them.
 */
function readdir(guest: Guest, fd: number, cookie: bigint, length: number): Directory {
    assert.equal(guest.call("fd_readdir", fd, BUFFER, length, cookie, RESULT), ERRNO.SUCCESS);
    const used = view(guest).getUint32(RESULT, true);
    const names: Array<string> = [];
    let next = cookie;
    let at = 0;
    while (at + 24 <= used) {
        const nameLength = view(guest).getUint32(BUFFER + at + 16, true);
        if (at + 24 + nameLength > used) break;

        const name = new Uint8Array(guest.memory.buffer, BUFFER + at + 24, nameLength);
        names.push(new TextDecoder().decode(name));
        next = view(guest).getBigUint64(BUFFER + at, true);
        at += 24 + nameLength;
    }
    return { names, next, used };
}

await describe("wasi", async () => {
    await test("a rewrite of the same length moves the modification time forward", () => {
        const guest = guestNew();
        const first = open(guest, "line.zig", OFLAGS.CREAT | OFLAGS.TRUNC);
        write(guest, first, "@as(u8, 300)");
        const before = stat(guest, first);

        const second = open(guest, "line.zig", OFLAGS.CREAT | OFLAGS.TRUNC);
        write(guest, second, "@as(u8, 200)");
        const after = stat(guest, second);

        assert.equal(after.ino, before.ino);
        assert.equal(after.size, before.size);
        assert.ok(after.mtim > before.mtim);
    });

    await test("creating a directory that exists returns EXIST", () => {
        const guest = guestNew();
        assert.equal(mkdir(guest, "o"), ERRNO.SUCCESS);
        assert.equal(mkdir(guest, "o"), ERRNO.EXIST);
    });

    await test("readdir fills a short buffer with a cut-off entry and resumes after it", () => {
        const guest = guestNew();
        for (const name of ["alpha", "beta", "gamma"]) create(guest, name);

        // ? One whole entry is 24 bytes of `dirent` plus its name, so 40 bytes fit `alpha`
        // whole and the start of `beta`.
        const first = readdir(guest, CACHE_FD, 0n, 40);
        assert.equal(first.used, 40);
        assert.deepEqual(first.names, ["alpha"]);

        const rest = readdir(guest, CACHE_FD, first.next, 4096);
        assert.deepEqual(rest.names, ["beta", "gamma"]);
        assert.deepEqual(readdir(guest, CACHE_FD, rest.next, 4096).names, []);
    });

    await test("readdir returns every entry once while entries already read are removed", () => {
        const guest = guestNew();
        const names = ["one", "two", "three"];
        for (const name of names) create(guest, name);

        const seen: Array<string> = [];
        let cookie = 0n;
        for (;;) {
            const batch = readdir(guest, CACHE_FD, cookie, 24 + 5);
            if (batch.names.length === 0) break;
            for (const name of batch.names) {
                seen.push(name);
                assert.equal(unlink(guest, name), ERRNO.SUCCESS);
            }
            cookie = batch.next;
        }
        assert.deepEqual(seen, names);
    });

    await test("paths stay inside the directory they resolve against", () => {
        const guest = guestNew();
        assert.equal(mkdir(guest, "sub"), ERRNO.SUCCESS);
        create(guest, "top.zig");

        assert.equal(statErrno(guest, "sub/../top.zig"), ERRNO.SUCCESS);
        assert.equal(statErrno(guest, "../lib"), ERRNO.NOTCAPABLE);
        assert.equal(statErrno(guest, "/cache"), ERRNO.NOTCAPABLE);
        assert.equal(statErrno(guest, "top.zig/"), ERRNO.NOTDIR);
        assert.equal(statErrno(guest, ""), ERRNO.NOENT);
    });

    await test("rename replaces a file and refuses the moves POSIX refuses", () => {
        const guest = guestNew();
        write(guest, open(guest, "source", OFLAGS.CREAT), "new");
        write(guest, open(guest, "target", OFLAGS.CREAT), "old");
        assert.equal(mkdir(guest, "full"), ERRNO.SUCCESS);
        create(guest, "full/inner");
        assert.equal(mkdir(guest, "empty"), ERRNO.SUCCESS);

        assert.equal(rename(guest, "source", "target"), ERRNO.SUCCESS);
        assert.equal(read(guest, "target"), "new");
        assert.equal(rename(guest, "target", "full"), ERRNO.ISDIR);
        assert.equal(rename(guest, "full", "target"), ERRNO.NOTDIR);
        assert.equal(rename(guest, "empty", "full"), ERRNO.NOTEMPTY);
        assert.equal(rename(guest, "full", "full/moved"), ERRNO.INVAL);
        assert.equal(rename(guest, "full", "empty"), ERRNO.SUCCESS);
        assert.equal(read(guest, "empty/inner"), "");
    });

    await test("seek rejects an unknown whence and a negative result", () => {
        const guest = guestNew();
        const fd = open(guest, "file", OFLAGS.CREAT);
        write(guest, fd, "abc");

        assert.equal(guest.call("fd_seek", fd, -1n, 2, RESULT), ERRNO.SUCCESS);
        assert.equal(view(guest).getBigUint64(RESULT, true), 2n);
        assert.equal(guest.call("fd_seek", fd, -4n, 2, RESULT), ERRNO.INVAL);
        assert.equal(guest.call("fd_seek", fd, 0n, 3, RESULT), ERRNO.INVAL);
    });

    await test("append-mode descriptors write at the end of the file", () => {
        const guest = guestNew();
        write(guest, open(guest, "log", OFLAGS.CREAT), "first ");
        write(guest, open(guest, "log", 0, FDFLAGS_APPEND), "second");
        assert.equal(read(guest, "log"), "first second");
    });

    await test("a descriptor's rights gate the calls that need them and what it opens", () => {
        const guest = guestNew();
        const file = open(guest, "file", OFLAGS.CREAT);
        const readOnly = guest.call("fd_fdstat_set_rights", file, RIGHTS_FD_READ, 0n);
        assert.equal(readOnly, ERRNO.SUCCESS);
        const [dataAddress, dataLength] = put(guest, DATA, "data");
        view(guest).setUint32(IOVEC, dataAddress, true);
        view(guest).setUint32(IOVEC + 4, dataLength, true);
        assert.equal(guest.call("fd_write", file, IOVEC, 1, RESULT), ERRNO.NOTCAPABLE);
        const widened = guest.call("fd_fdstat_set_rights", file, RIGHTS_FD_WRITE, 0n);
        assert.equal(widened, ERRNO.NOTCAPABLE);

        assert.equal(mkdir(guest, "sub"), ERRNO.SUCCESS);
        create(guest, "sub/inner");
        const directory = open(guest, "sub", OFLAGS.DIRECTORY);
        const narrowed = [RIGHTS_PATH_OPEN, RIGHTS_FD_READ] as const;
        assert.equal(guest.call("fd_fdstat_set_rights", directory, ...narrowed), ERRNO.SUCCESS);
        const path = put(guest, PATH, "inner");
        function openInner(oflags: number, rights: bigint): number {
            return guest.call("path_open", directory, 0, ...path, oflags, rights, 0n, 0, RESULT);
        }
        assert.equal(guest.call("path_unlink_file", directory, ...path), ERRNO.NOTCAPABLE);
        assert.equal(openInner(OFLAGS.CREAT, 0n), ERRNO.NOTCAPABLE);
        assert.equal(openInner(0, RIGHTS_FD_WRITE), ERRNO.NOTCAPABLE);
        assert.equal(openInner(0, RIGHTS_FD_READ), ERRNO.SUCCESS);

        const opened = view(guest).getUint32(RESULT, true);
        assert.equal(guest.call("fd_fdstat_get", opened, BUFFER), ERRNO.SUCCESS);
        assert.equal(view(guest).getBigUint64(BUFFER + 8, true), RIGHTS_FD_READ);
        assert.equal(guest.call("fd_write", opened, IOVEC, 1, RESULT), ERRNO.NOTCAPABLE);
    });

    await test("random_get fills a buffer larger than one getRandomValues call", () => {
        const guest = guestNew();
        const length = 100000;
        assert.equal(guest.call("random_get", DATA, length), ERRNO.SUCCESS);
        const tail = new Uint8Array(guest.memory.buffer, DATA + 65536, length - 65536);
        assert.ok(tail.some((byte) => byte !== 0));
    });

    await test("pointers past the end of memory return FAULT", () => {
        const guest = guestNew();
        const end = guest.memory.buffer.byteLength;
        const pathOpen = [CACHE_FD, 0, end - 2, 4, 0, 0n, 0n, 0, RESULT];
        assert.equal(guest.call("fd_filestat_get", CACHE_FD, end - 8), ERRNO.FAULT);
        assert.equal(guest.call("random_get", end - 4, 8), ERRNO.FAULT);
        assert.equal(guest.call("path_open", ...pathOpen), ERRNO.FAULT);
    });

    await test("closing frees the lowest descriptor for the next open", () => {
        const guest = guestNew();
        const first = open(guest, "a", OFLAGS.CREAT);
        open(guest, "b", OFLAGS.CREAT);
        assert.equal(guest.call("fd_close", first), ERRNO.SUCCESS);
        assert.equal(guest.call("fd_close", first), ERRNO.BADF);
        assert.equal(open(guest, "c", OFLAGS.CREAT), first);
    });

    await test("open honors CREAT, EXCL, DIRECTORY and TRUNC", () => {
        const guest = guestNew();
        write(guest, open(guest, "file", OFLAGS.CREAT), "data");

        assert.equal(openErrno(guest, "missing", 0), ERRNO.NOENT);
        assert.equal(openErrno(guest, "file", OFLAGS.CREAT | OFLAGS.EXCL), ERRNO.EXIST);
        assert.equal(openErrno(guest, "file", OFLAGS.DIRECTORY), ERRNO.NOTDIR);
        assert.equal(openErrno(guest, ".", OFLAGS.TRUNC), ERRNO.ISDIR);
        assert.equal(openErrno(guest, "file", OFLAGS.TRUNC), ERRNO.SUCCESS);
        assert.equal(read(guest, "file"), "");
    });

    await test("poll_oneoff blocks until a relative clock timeout passes", () => {
        const guest = guestNew();
        const timeout = 20_000_000n;
        view(guest).setBigUint64(DATA, 7n, true); // userdata
        view(guest).setUint8(DATA + 8, 0); // clock
        view(guest).setUint32(DATA + 16, 1, true); // monotonic
        view(guest).setBigUint64(DATA + 24, timeout, true);

        const started = process.hrtime.bigint();
        assert.equal(guest.call("poll_oneoff", DATA, BUFFER, 1, RESULT), ERRNO.SUCCESS);
        assert.ok(process.hrtime.bigint() - started >= timeout);
        assert.equal(view(guest).getUint32(RESULT, true), 1);
        assert.equal(view(guest).getBigUint64(BUFFER, true), 7n);
    });

    await test("the realtime clock reads the time since the Unix epoch", () => {
        const guest = guestNew();
        assert.equal(guest.call("clock_time_get", 0, 1n, RESULT), ERRNO.SUCCESS);
        const milliseconds = Number(view(guest).getBigUint64(RESULT, true) / 1_000_000n);
        assert.ok(Math.abs(milliseconds - Date.now()) < 1000);
        assert.equal(guest.call("clock_time_get", 2, 1n, RESULT), ERRNO.INVAL);
    });

    await test("both clocks report the step performance.now() takes as their resolution", () => {
        const guest = guestNew();
        assert.equal(guest.call("clock_res_get", 0, RESULT), ERRNO.SUCCESS);
        const realtime = view(guest).getBigUint64(RESULT, true);
        assert.equal(guest.call("clock_res_get", 1, RESULT), ERRNO.SUCCESS);
        const monotonic = view(guest).getBigUint64(RESULT, true);
        // ? Node doesn't coarsen performance.now() (it doesn't expose `crossOriginIsolated`), so
        // the measured step is finer than a millisecond.
        assert.ok(realtime > 0n && realtime < 1_000_000n);
        assert.equal(monotonic, realtime);
        assert.equal(guest.call("clock_res_get", 2, RESULT), ERRNO.INVAL);
    });

    await test("sock_open fails with NETDOWN when the host can't supply connections", () => {
        const guest = guestNew();
        assert.equal(guest.call("sock_open", ADDRESS_FAMILY.INET4, 1, 0, RESULT), ERRNO.NETDOWN);
    });

    await test("sockets bind the ports they ask for, once each, and port 0 to a dynamic one", () => {
        const host = hostNew();
        const guest = guestNew(host);
        const first = socketOpen(guest);
        const second = socketOpen(guest);
        const dynamic = socketOpen(guest, ADDRESS_FAMILY.INET6);

        assert.equal(bind(guest, first, ADDRESS_FAMILY.INET4, [0, 0, 0, 0], 8080), ERRNO.SUCCESS);
        assert.equal(bind(guest, first, ADDRESS_FAMILY.INET4, [0, 0, 0, 0], 8081), ERRNO.INVAL);
        assert.equal(bind(guest, second, ADDRESS_FAMILY.INET4, [127, 0, 0, 1], 8080), ERRNO.ADDRINUSE);
        assert.equal(bind(guest, dynamic, ADDRESS_FAMILY.INET6, [], 0), ERRNO.SUCCESS);
        assert.equal(portLocal(guest, first), 8080);
        assert.equal(portLocal(guest, dynamic), 49152);

        assert.equal(guest.call("sock_listen", first, 0), ERRNO.SUCCESS);
        assert.deepEqual(host.listened, [[8080, 1]]);
        assert.equal(guest.call("fd_close", first), ERRNO.SUCCESS);
        assert.deepEqual(host.stoppedListening, [8080]);
        assert.equal(bind(guest, second, ADDRESS_FAMILY.INET4, [127, 0, 0, 1], 8080), ERRNO.SUCCESS);
    });

    await test("sockets bind only unspecified and loopback addresses of their own family", () => {
        const guest = guestNew(hostNew());
        const fd = socketOpen(guest);
        assert.equal(bind(guest, fd, ADDRESS_FAMILY.INET4, [10, 0, 0, 1], 80), ERRNO.ADDRNOTAVAIL);
        assert.equal(bind(guest, fd, ADDRESS_FAMILY.INET6, [], 80), ERRNO.AFNOSUPPORT);
        assert.equal(bind(guest, fd, ADDRESS_FAMILY.INET4, [127, 1, 2, 3], 80), ERRNO.SUCCESS);
    });

    await test("listening binds an unbound socket, and accept takes its port's connections", () => {
        const host = hostNew();
        const guest = guestNew(host);
        const fd = socketOpen(guest);
        assert.equal(guest.call("sock_accept", fd, 0, RESULT), ERRNO.INVAL);
        assert.equal(guest.call("sock_listen", fd, 128), ERRNO.SUCCESS);
        assert.deepEqual(host.listened, [[49152, 128]]);

        const request = new TextEncoder().encode("GET / HTTP/1.1\r\n\r\n");
        host.queued.set(49152, [ { id: 1, request } ]);
        assert.equal(guest.call("sock_accept", fd, 0, RESULT), ERRNO.SUCCESS);
        const accepted = view(guest).getUint32(RESULT, true);
        view(guest).setUint32(IOVEC, BUFFER, true);
        view(guest).setUint32(IOVEC + 4, 256, true);
        assert.equal(guest.call("fd_read", accepted, IOVEC, 1, RESULT), ERRNO.SUCCESS);
        assert.equal(view(guest).getUint32(RESULT, true), request.length);
        assert.equal(guest.call("fd_close", accepted), ERRNO.SUCCESS);
        assert.deepEqual(host.closed, [1]);
    });
});
