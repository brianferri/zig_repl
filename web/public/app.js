// The browser frontend over the real Zig compiler compiled to wasm (see `wasm.js`): the repl tab
// evaluates lines in a persistent session through the shared line editor, the explorer shows each
// stage a snippet compiles through (see `explorer.js`), and the environment tab edits a tree of
// files it compiles and runs.

import { loadRepl } from "./wasm.js";
import { element } from "./dom.js";
import { startExplorer } from "./explorer.js";

/** @typedef {import("./wasm.js").FsEntry} FsEntry */

const replOutput = element("repl-output", HTMLElement);
const replInput = element("repl-input", HTMLTextAreaElement);

const compilerStop = element("compiler-stop", HTMLButtonElement);

replInput.disabled = true;
replOutput.textContent = "loading the standard library and compiler...\n";

/**
 * Registers the service worker, which makes the page cross-origin isolated and routes requests
 * under `./serve/` to a running program (see `service-worker.js`). A page loaded before the
 * worker controlled it lacks the isolation headers, so it reloads once; a session flag keeps a
 * browser that won't isolate the page from reloading forever.
 * @returns {Promise<void>}
 */
async function isolate() {
    if (!("serviceWorker" in navigator)) return;
    const reloadFlag = "zig_repl_isolating";
    try {
        await navigator.serviceWorker.register("./service-worker.js");
        await navigator.serviceWorker.ready;
        if (crossOriginIsolated || sessionStorage.getItem(reloadFlag) !== null) {
            sessionStorage.removeItem(reloadFlag);
            return;
        }
        sessionStorage.setItem(reloadFlag, "1");
        location.reload();
        // ? The reload replaces this page; nothing after it should run.
        await new Promise(() => {});
    } catch (error) {
        console.warn(`serving is unavailable: ${String(error)}`);
    }
}
await isolate();

/**
 * Shows the compiler's Stop button once the compiler has been busy for a moment, and hides it
 * when the compiler is idle again; a quick answer never flashes it.
 * @type {number | undefined}
 */
let busyTimer;

// One compiler backs every tab: the repl persists its session (replEval); the explorer
// previews in a session of its own, reset per snippet, so exploring leaves the repl unchanged.
const binding = await loadRepl({
    onClear() {
        replOutput.textContent = "";
    },
    onRestart(reason) {
        appendOutput(`[${reason}; the session is empty]\n`);
    },
    onBusy(busy) {
        clearTimeout(busyTimer);
        if (busy) busyTimer = setTimeout(() => (compilerStop.hidden = false), 300);
        else compilerStop.hidden = true;
    },
}).catch((/** @type {unknown} */ error) => {
    replOutput.textContent = `failed to start: ${String(error)}\n`;
    throw error;
});
const { evalLine, feed, inputState, takeSubmitted } = binding;
const { themes, fs, run } = binding;
compilerStop.addEventListener("click", () => void binding.stop());

// The service worker asks each open page to serve a request under `./serve/`, with a port to
// answer on; a page without a running program declines at once.
navigator.serviceWorker?.addEventListener("message", (event) => {
    if (event.data?.type !== "http-request") return;
    const [port] = event.ports;
    if (!binding.programRunning()) {
        port.postMessage({ serving: false });
        return;
    }
    const { method, target, headers, body } = event.data;
    void binding.serve({ method, target, headers, body }).then((response) => {
        port.postMessage({ serving: true, response }, [response.body.buffer]);
    });
});
// ? A page receives its service worker's messages only once it starts the queue; a listener
// added with `addEventListener` doesn't start it.
navigator.serviceWorker?.startMessages();

/** The address requests reach a running program at. */
const SERVE_URL = new URL("./serve/", location.href).href;

// Expose the interpreter binding for the console and the test harness.
window.repl = binding;

// Palette role names map 1:1 to the `--<role>` variables in style.css;
// `--accent-dim` is a darkened accent for hover/active states.
const themeSelect = element("theme-select", HTMLSelectElement);
const themeList = themes();

/** @param {import("./wasm.js").Rgb} rgb @param {number} scale @returns {string} */
function rgbCss(rgb, scale) {
    const [red, green, blue] = [rgb.r, rgb.g, rgb.b].map((channel) => Math.round(channel * scale));
    return `rgb(${red} ${green} ${blue})`;
}

/** @param {string} name */
function applyTheme(name) {
    const theme = themeList.find((t) => t.name === name) ?? themeList[0];
    if (theme === undefined) return;
    const root = document.documentElement.style;
    for (const [role, rgb] of Object.entries(theme.palette)) {
        root.setProperty(`--${role}`, rgbCss(rgb, 1));
    }
    root.setProperty("--accent", rgbCss(theme.accent, 1));
    root.setProperty("--accent-dim", rgbCss(theme.accent, 0.85));
    themeSelect.value = theme.name;
    try {
        localStorage.setItem("zig_repl_theme", theme.name);
    } catch {
        // ? Storage disabled (private mode): the choice holds for the session.
    }
}

/** @returns {string} the theme chosen on an earlier visit, or "" when there is none. */
function themeStored() {
    try {
        return localStorage.getItem("zig_repl_theme") ?? "";
    } catch {
        return "";
    }
}

for (const theme of themeList) {
    const option = document.createElement("option");
    option.value = theme.name;
    option.textContent = theme.name;
    themeSelect.appendChild(option);
}
themeSelect.addEventListener("change", () => applyTheme(themeSelect.value));
applyTheme(themeStored());

const tabs = document.querySelectorAll("nav button[data-view]");
const views = document.querySelectorAll(".view");
for (const tab of tabs) {
    if (!(tab instanceof HTMLButtonElement)) continue;
    tab.addEventListener("click", () => {
        for (const other of tabs) other.classList.toggle("active", other === tab);
        for (const view of views) {
            if (view instanceof HTMLElement) view.hidden = view.id !== tab.dataset.view;
        }
        if (tab.dataset.view === "explorer-view") {
            // ? Lowering is a whole compile, so it runs only once the explorer is on screen.
            explorer.show();
        } else if (tab.dataset.view === "repl-view") {
            replInput.focus();
        }
    });
}

/**
 * @param {HTMLElement} gutter
 * @param {(dx: number, dy: number) => void} onDrag - cumulative move since the last step.
 */
function draggable(gutter, onDrag) {
    gutter.addEventListener("pointerdown", (down) => {
        down.preventDefault();
        gutter.setPointerCapture(down.pointerId);
        let px = down.clientX;
        let py = down.clientY;
        /** @param {PointerEvent} move */
        function onMove(move) {
            onDrag(move.clientX - px, move.clientY - py);
            px = move.clientX;
            py = move.clientY;
        }
        function onUp() {
            gutter.removeEventListener("pointermove", onMove);
            gutter.removeEventListener("pointerup", onUp);
            gutter.removeEventListener("pointercancel", onUp);
        }
        gutter.addEventListener("pointermove", onMove);
        gutter.addEventListener("pointerup", onUp);
        // ? A cancelled gesture (touch interrupted, OS takeover) ends the drag too, so the move
        // listener can't leak and keep resizing.
        gutter.addEventListener("pointercancel", onUp);
    });
}

for (const gutter of document.querySelectorAll(".gutter-col")) {
    const pane = gutter.previousElementSibling;
    const view = gutter.closest(".view");
    if (!(gutter instanceof HTMLElement) || !(pane instanceof HTMLElement)) continue;
    if (!(view instanceof HTMLElement)) continue;
    draggable(gutter, (dx) => {
        const width = Math.max(0, Math.min(pane.offsetWidth + dx, view.clientWidth - 320));
        pane.style.flex = `0 0 ${width}px`;
    });
}

/** @param {string} text */
function appendEcho(text) {
    const span = document.createElement("span");
    span.className = "echo";
    span.textContent = text;
    replOutput.appendChild(span);
    replOutput.scrollTop = replOutput.scrollHeight;
}

/** @param {string} text */
function appendOutput(text) {
    replOutput.appendChild(document.createTextNode(text));
    replOutput.scrollTop = replOutput.scrollHeight;
}

replOutput.textContent = "";
appendOutput("zig_repl (wasm). try `1 + 2`, `const x = 40; x + 2`, `:help`, `:clear`.\n");

function fitInput() {
    replInput.style.height = "auto";
    replInput.style.height = `${replInput.scrollHeight}px`;
}

// The textarea is display-only: the shared Zig line editor owns the buffer,
// cursor, and history. Keystrokes are translated to the terminal byte sequences
// it parses and fed in; its state is mirrored back into the textarea.
const encoder = new TextEncoder();
/** @type {Record<string, string>} */
const keySequences = {
    Enter: "\r",
    Backspace: "\x7f",
    Delete: "\x1b[3~",
    ArrowUp: "\x1b[A",
    ArrowDown: "\x1b[B",
    ArrowRight: "\x1b[C",
    ArrowLeft: "\x1b[D",
    Home: "\x1b[H",
    End: "\x1b[F",
    Tab: "\t",
};

/** @param {KeyboardEvent} event @returns {Uint8Array | null} */
function keyToBytes(event) {
    const sequence = keySequences[event.key];
    if (sequence !== undefined) return encoder.encode(sequence);
    if (event.ctrlKey && event.key.length === 1) {
        const code = event.key.toLowerCase().charCodeAt(0);
        if (code >= 97 && code <= 122) return Uint8Array.of(code - 96); // Ctrl+A..Z -> 0x01..0x1a
    }
    if (event.key.length !== 1 || event.ctrlKey || event.metaKey) return null;
    return encoder.encode(event.key);
}

/** @param {import("./wasm.js").InputState} state */
function renderInput(state) {
    replInput.value = state.buffer;
    replInput.selectionStart = state.cursor;
    replInput.selectionEnd = state.cursor;
    fitInput();
}

// ? Each key's bytes reach the line editor after the previous key's, and a submitted line is
// evaluated before the next key is fed, so typing ahead of a slow line keeps its order.
let inputQueue = Promise.resolve();

/** @param {Uint8Array} bytes */
function input(bytes) {
    inputQueue = inputQueue.then(async () => {
        renderInput(await feed(bytes));
        const line = await takeSubmitted();
        if (line === null || line.trim().length === 0) return;
        appendEcho(`>>> ${line}\n`);
        appendOutput(await evalLine(line));
        renderInput(await inputState());
    });
}

replInput.addEventListener("keydown", (event) => {
    const bytes = keyToBytes(event);
    if (bytes === null) return;
    event.preventDefault();
    input(bytes);
});

replInput.addEventListener("paste", (event) => {
    event.preventDefault();
    const text = event.clipboardData?.getData("text") ?? "";
    if (text.length === 0) return;
    input(encoder.encode(text));
});

replInput.disabled = false;
renderInput(await inputState());
replInput.focus();

const explorer = startExplorer(binding);




// Environment tab: a file tree, editor, and runner over the environment's files,
// mirrored to OPFS when the browser grants it.
const envEditor = element("env-editor", HTMLTextAreaElement);
const fileTree = element("file-tree", HTMLElement);
const fileList = element("file-list", HTMLElement);
const envOutput = element("env-output", HTMLElement);
const envActive = element("env-active", HTMLElement);
const contextMenu = element("context-menu", HTMLElement);

/** @type {string | null} */
let activeFile = null;

/**
 * @param {number} x
 * @param {number} y
 * @param {Array<{ label: string, action: () => void }>} items
 */
function showMenu(x, y, items) {
    contextMenu.replaceChildren();
    for (const { label, action } of items) {
        const button = document.createElement("button");
        button.textContent = label;
        button.addEventListener("click", () => {
            hideMenu();
            action();
        });
        contextMenu.appendChild(button);
    }
    contextMenu.style.left = `${x}px`;
    contextMenu.style.top = `${y}px`;
    contextMenu.hidden = false;
}

function hideMenu() {
    contextMenu.hidden = true;
}

document.addEventListener("click", hideMenu);
document.addEventListener("keydown", (event) => {
    if (event.key === "Escape") hideMenu();
});

fileTree.addEventListener("contextmenu", (event) => {
    event.preventDefault();
    showMenu(event.clientX, event.clientY, [
        { label: "New File", action: () => newFile("") },
        { label: "New Folder", action: () => newFolder("") },
    ]);
});

/**
 * @typedef {FileSystemDirectoryHandle & {
 *   entries(): AsyncIterableIterator<[string, FileSystemHandle]>
 * }} OpfsDir
 */

/** @returns {Promise<OpfsDir | null>} */
async function opfsDir() {
    try {
        return /** @type {OpfsDir} */ (await navigator.storage.getDirectory());
    } catch {
        return null;
    }
}

/**
 * The parent directory handle of a `/`-separated path, and the basename within
 * it. Intermediate directories are created or navigated per `create`.
 * @param {OpfsDir} dir
 * @param {string} path
 * @param {boolean} create
 * @returns {Promise<{ parent: OpfsDir, name: string } | null>}
 */
async function opfsParent(dir, path, create) {
    const parts = path.split("/");
    if (parts.some((segment) => segment.length === 0)) return null;
    let node = dir;
    for (const part of parts.slice(0, -1)) {
        try {
            node = /** @type {OpfsDir} */ (await node.getDirectoryHandle(part, { create }));
        } catch {
            return null;
        }
    }
    return { parent: node, name: parts[parts.length - 1] };
}

/**
 * Collects every file and directory below `dir`.
 * @param {OpfsDir} dir
 * @param {Array<[string, FileSystemFileHandle]>} files
 * @param {Array<string>} dirs
 */
async function opfsWalk(dir, files, dirs) {
    /** @type {Array<[OpfsDir, string]>} */
    const pending = [[dir, ""]];
    for (let next = pending.pop(); next !== undefined; next = pending.pop()) {
        const [handle, prefix] = next;
        for await (const [name, child] of handle.entries()) {
            const path = prefix ? `${prefix}/${name}` : name;
            if (child instanceof FileSystemFileHandle) {
                files.push([path, child]);
            } else {
                dirs.push(path);
                pending.push([/** @type {OpfsDir} */ (child), path]);
            }
        }
    }
}

/** @param {OpfsDir} dir @param {string} path */
async function opfsMkdir(dir, path) {
    let node = dir;
    for (const part of path.split("/")) {
        node = /** @type {OpfsDir} */ (await node.getDirectoryHandle(part, { create: true }));
    }
}

/**
 * Every path prefix that must survive reconciliation: each file's ancestors plus
 * the explicitly-created directories and their ancestors.
 * @param {Set<string>} names
 * @param {Array<string>} explicitDirs
 * @returns {Set<string>}
 */
function liveDirs(names, explicitDirs) {
    /** @type {Set<string>} */
    const live = new Set();
    /** @param {string} path */
    function ancestors(path) {
        const parts = path.split("/");
        for (let i = 1; i < parts.length; i += 1) live.add(parts.slice(0, i).join("/"));
    }
    for (const name of names) ancestors(name);
    for (const name of explicitDirs) {
        live.add(name);
        ancestors(name);
    }
    return live;
}

/**
 * Mirrors the environment's files to OPFS: writes every file and directory, then removes what
 * OPFS holds beyond them.
 */
async function persist() {
    const dir = await opfsDir();
    if (dir === null) return;
    const entries = fs.list();
    const names = new Set(entries.filter((e) => e.kind === "file").map((e) => e.path));
    const explicitDirs = entries.filter((e) => e.kind === "directory").map((e) => e.path);
    for (const name of names) {
        const at = await opfsParent(dir, name, true);
        if (at === null) continue;
        const handle = await at.parent.getFileHandle(at.name, { create: true });
        const writable = await handle.createWritable();
        await writable.write(fs.read(name));
        await writable.close();
    }
    for (const name of explicitDirs) await opfsMkdir(dir, name);
    /** @type {Array<[string, FileSystemFileHandle]>} */
    const existing = [];
    /** @type {Array<string>} */
    const existingDirs = [];
    await opfsWalk(dir, existing, existingDirs);
    for (const [path] of existing) {
        if (names.has(path)) continue;
        const at = await opfsParent(dir, path, false);
        if (at !== null) await at.parent.removeEntry(at.name);
    }
    const live = liveDirs(names, explicitDirs);
    for (const path of existingDirs) {
        if (live.has(path)) continue;
        const at = await opfsParent(dir, path, false);
        if (at !== null) await at.parent.removeEntry(at.name, { recursive: true }).catch(() => {});
    }
}

/** @typedef {{ dirs: Map<string, TreeNode>, files: Array<string> }} TreeNode */

/** @param {TreeNode} root @param {Array<string>} segments @returns {TreeNode} */
function descend(root, segments) {
    let node = root;
    for (const segment of segments) {
        let child = node.dirs.get(segment);
        if (child === undefined) {
            child = { dirs: new Map(), files: [] };
            node.dirs.set(segment, child);
        }
        node = child;
    }
    return node;
}

/** @param {Array<FsEntry>} entries @returns {TreeNode} */
function buildTree(entries) {
    /** @type {TreeNode} */
    const root = { dirs: new Map(), files: [] };
    for (const entry of entries) {
        const parts = entry.path.split("/");
        if (entry.kind === "directory") descend(root, parts);
        else descend(root, parts.slice(0, -1)).files.push(entry.path);
    }
    return root;
}

/** @type {Set<string>} */
const collapsed = new Set();

/**
 * @param {string} path
 * @param {TreeNode} node
 * @returns {HTMLElement} the tree item for the directory at `path`.
 */
function dirItem(path, node) {
    const li = document.createElement("li");
    li.className = "tree-dir";
    const details = document.createElement("details");
    details.open = !collapsed.has(path);
    details.addEventListener("toggle", () => {
        if (details.open) collapsed.delete(path);
        else collapsed.add(path);
    });
    const summary = document.createElement("summary");
    summary.className = "dir-name";
    summary.textContent = path.split("/").pop() ?? path;
    summary.addEventListener("contextmenu", (event) => {
        event.preventDefault();
        event.stopPropagation();
        showMenu(event.clientX, event.clientY, [
            { label: "New File", action: () => newFile(`${path}/`) },
            { label: "New Folder", action: () => newFolder(`${path}/`) },
            { label: "Rename", action: () => renameDir(path) },
            { label: "Delete", action: () => deleteDir(path) },
        ]);
    });
    const sub = document.createElement("ul");
    sub.className = "tree-sub";
    renderTree(node, path, sub);
    details.append(summary, sub);
    li.appendChild(details);
    return li;
}

/**
 * @param {string} path
 * @returns {HTMLElement} the tree item for the file at `path`.
 */
function fileItem(path) {
    const li = document.createElement("li");
    li.className = "tree-file";
    li.classList.toggle("active", path === activeFile);
    li.textContent = path.split("/").pop() ?? path;
    li.addEventListener("click", () => selectFile(path));
    li.addEventListener("contextmenu", (event) => {
        event.preventDefault();
        event.stopPropagation();
        showMenu(event.clientX, event.clientY, [
            { label: "Rename", action: () => renameFile(path) },
            { label: "Delete", action: () => deleteFile(path) },
        ]);
    });
    return li;
}

/** @param {TreeNode} node @param {string} prefix @param {HTMLElement} container */
function renderTree(node, prefix, container) {
    for (const name of [...node.dirs.keys()].sort()) {
        const child = node.dirs.get(name);
        if (child === undefined) continue;
        container.appendChild(dirItem(prefix ? `${prefix}/${name}` : name, child));
    }
    for (const path of [...node.files].sort()) container.appendChild(fileItem(path));
}

function renderFileTree() {
    fileList.replaceChildren();
    renderTree(buildTree(fs.list()), "", fileList);
}

/** @param {string} path */
function selectFile(path) {
    activeFile = path;
    envEditor.value = fs.read(path);
    envActive.textContent = path;
    renderFileTree();
}

/** @param {string} path */
function renameFile(path) {
    const to = window.prompt("Rename to (a path moves it)", path);
    if (to === null) return;
    const clean = to.trim();
    if (!validPath(clean) || clean === path) return;
    fs.rename(path, clean);
    if (activeFile === path) selectFile(clean);
    else renderFileTree();
    void persist();
}

/** @param {string} path */
function deleteFile(path) {
    fs.remove(path);
    if (activeFile === path) {
        activeFile = null;
        envEditor.value = "";
        envActive.textContent = "";
    }
    renderFileTree();
    void persist();
}

/**
 * Whether `path` names a file: one or more `/`-separated components, none of them empty, `.` or
 * `..`.
 * @param {string} path
 * @returns {boolean}
 */
function validPath(path) {
    const segments = path.split("/");
    return segments.every((segment) => segment !== "" && segment !== "." && segment !== "..");
}

/** @param {string} prefix */
function newFile(prefix) {
    const path = window.prompt("File path (use / for a directory)", `${prefix}new.zig`);
    if (path === null) return;
    const clean = path.trim();
    if (!validPath(clean)) return;
    fs.write(clean, "");
    selectFile(clean);
    void persist();
}

/** @param {string} prefix */
function newFolder(prefix) {
    const path = window.prompt("Folder path", `${prefix}new`);
    if (path === null) return;
    const clean = path.trim().replace(/\/+$/, "");
    if (!validPath(clean)) return;
    fs.mkdir(clean);
    collapsed.delete(clean);
    renderFileTree();
    void persist();
}

/** @param {string} path @param {string} dir @returns {boolean} */
function isUnder(path, dir) {
    return path === dir || path.startsWith(`${dir}/`);
}

/** @param {string} dir */
function renameDir(dir) {
    const to = window.prompt("Rename folder to", dir);
    if (to === null) return;
    const clean = to.trim().replace(/\/+$/, "");
    if (!validPath(clean) || clean === dir) return;
    fs.rename(dir, clean);
    if (activeFile !== null && isUnder(activeFile, dir)) {
        activeFile = clean + activeFile.slice(dir.length);
        envActive.textContent = activeFile;
    }
    renderFileTree();
    void persist();
}

/** @param {string} dir */
function deleteDir(dir) {
    fs.remove(dir);
    if (activeFile !== null && isUnder(activeFile, dir)) {
        activeFile = null;
        envEditor.value = "";
        envActive.textContent = "";
    }
    renderFileTree();
    void persist();
}

envEditor.addEventListener("input", () => {
    if (activeFile === null) return;
    fs.write(activeFile, envEditor.value);
    void persist();
});

element("file-new", HTMLButtonElement).addEventListener("click", () => newFile(""));

/**
 * Compiles and runs the environment's file at `path`, showing what it prints as it runs.
 * @param {string} path
 */
async function runFile(path) {
    envOutput.textContent = "compiling...";
    let started = false;
    const status = await run(path, {
        onStart() {
            envOutput.textContent = "";
            runStop.disabled = false;
            started = true;
        },
        onListen() {
            appendRunOutput(`[requests this browser makes to ${SERVE_URL} reach this program]\n`);
        },
        onOutput: appendRunOutput,
    });
    runStop.disabled = true;
    if (started) appendRunOutput(status);
    else envOutput.textContent = status;
}

/**
 * The most characters of a program's output the pane shows; older output scrolls out, so a
 * program that prints for as long as it runs, such as a server's log, keeps the page's memory
 * steady.
 */
const RUN_OUTPUT_CHARS_MAX = 1 << 20;

/** @param {string} text */
function appendRunOutput(text) {
    const output = (envOutput.textContent ?? "") + text;
    const overflow = output.length > RUN_OUTPUT_CHARS_MAX;
    envOutput.textContent = overflow ? output.slice(-RUN_OUTPUT_CHARS_MAX) : output;
    envOutput.scrollTop = envOutput.scrollHeight;
}

const runStop = element("run-stop", HTMLButtonElement);
runStop.addEventListener("click", () => binding.stopProgram());

element("run-active", HTMLButtonElement).addEventListener("click", () => {
    if (activeFile !== null) void runFile(activeFile);
});

element("run-main", HTMLButtonElement).addEventListener("click", () => {
    void runFile("main.zig");
});

async function initEnvironment() {
    const dir = await opfsDir();
    if (dir !== null) {
        /** @type {Array<[string, FileSystemFileHandle]>} */
        const stored = [];
        /** @type {Array<string>} */
        const storedDirs = [];
        await opfsWalk(dir, stored, storedDirs);
        for (const [path, handle] of stored) fs.write(path, await (await handle.getFile()).text());
        for (const storedDir of storedDirs) {
            if (!stored.some(([path]) => path.startsWith(`${storedDir}/`))) fs.mkdir(storedDir);
        }
    }
    if (fs.list().length === 0) {
        fs.write("main.zig", [
            "pub fn main() void {",
            '    @import("std").debug.print("Hello, World!\\n", .{});',
            "}",
            "",
        ].join("\n"));
        fs.write("serve.zig", [
            "//! Serves HTTP to this browser. Run it, then open the address the output prints",
            "//! (this page's address followed by `serve/`) in a new tab of the same browser.",
            "//! The page hands the program a listening socket on descriptor 6, since WASI",
            "//! can't open one, and passes it each request the browser sends there.",
            "",
            'const std = @import("std");',
            "",
            "pub fn main(init: std.process.Init) !void {",
            "    const io = init.io;",
            "    var server: std.Io.net.Server = .{",
            "        .socket = .{ .handle = 6, .address = .{ .ip4 = .unspecified(0) } },",
            "        .options = {},",
            "    };",
            "    while (true) {",
            "        const stream = try server.accept(io);",
            "        defer stream.close(io);",
            "",
            "        var read_buffer: [4096]u8 = undefined;",
            "        var write_buffer: [4096]u8 = undefined;",
            "        var reader = stream.reader(io, &read_buffer);",
            "        var writer = stream.writer(io, &write_buffer);",
            "        var http: std.http.Server = .init(&reader.interface, &writer.interface);",
            "",
            "        var request = try http.receiveHead();",
            '        std.debug.print("{t} {s}\\n", .{ request.head.method, request.head.target });',
            '        try request.respond("Hello from Zig!\\n", .{});',
            "    }",
            "}",
            "",
        ].join("\n"));
    }
    const files = fs.list().filter((e) => e.kind === "file").map((e) => e.path);
    if (files.length > 0) selectFile(files[0]);
    else renderFileTree();
}
await initEnvironment();

// Readiness signal for automated harnesses: handlers attach only after the
// wasm has instantiated, so a test must wait for this before interacting.
document.body.dataset.ready = "true";
