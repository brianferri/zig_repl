import assert from "node:assert/strict";

import { after, before, describe, test } from "node:test";

import { chromium, firefox, webkit } from "playwright";

import type { Browser, BrowserType, Page } from "playwright";

import type { Binding, ZirNode } from "../public/repl.js";

const BASE = process.env.BASE_URL ?? "http://localhost:3000";

const BROWSERS: Record<string, BrowserType> = { chromium, firefox, webkit };
const BROWSER_NAME = process.env.BROWSER ?? "chromium";
const BROWSER = BROWSERS[BROWSER_NAME] as BrowserType | undefined;
if (BROWSER === undefined) throw new Error(`BROWSER must be one of ${Object.keys(BROWSERS).join(", ")}`);

declare global {
    interface Window {
        repl: Binding;
    }
}

function zirTagged(nodes: Array<ZirNode>, tag: string): ZirNode | undefined {
    return nodes.find((node) => node.tag === tag);
}

await describe(`wasm repl (${BROWSER_NAME})`, async () => {
    let browser: Browser;
    let page: Page;
    const errors: Array<string> = [];

    before(async () => {
        browser = await BROWSER.launch();
        page = await browser.newPage();
        page.on("pageerror", (error) => errors.push(String(error)));
        page.on("console", (message) => {
            if (message.type() === "error")
                errors.push(message.text());
        });
        await page.goto(BASE, { waitUntil: "load" });
        await page.waitForSelector("body[data-ready]", { timeout: 120000 });
    });

    after(async () => {
        await browser.close();
    });

    await test("evaluates an expression to its value", async () => {
        const out = await page.evaluate(async () => window.repl.evalLine("1 + 2"));
        assert.match(out, /\b3\b/);
    });

    await test("persists session bindings across evaluations", async () => {
        const first = await page.evaluate(async () => window.repl.evalLine("const x = 40; x + 2"));
        assert.match(first, /\b42\b/);
        const second = await page.evaluate(async () => window.repl.evalLine("x * 2"));
        assert.match(second, /\b80\b/);
    });

    await test("emits evaluated std.debug.print output inline", async () => {
        const out = await page.evaluate(async () => {
            return window.repl.evalLine("@import(\"std\").debug.print(\"Hi {d}!\\n\", .{42})");
        });
        assert.match(out, /Hi 42!/);
    });

    await test("a function's address is its function table index, as in compiled wasm", async () => {
        const result = await page.evaluate(async () => {
            const { repl } = window;
            await repl.evalLine("fn tableEntry() u8 { return 7; }");
            const index = await repl.evalLine("@intFromPtr(&tableEntry) > 0 and @intFromPtr(&tableEntry) < 0x10000");
            const called = await repl.evalLine("@as(*const fn () u8, @ptrFromInt(@intFromPtr(&tableEntry)))()");
            const returnAddress = await repl.evalLine("@returnAddress()");
            return { index, called, returnAddress };
        });
        assert.match(result.index, /\btrue\b/);
        assert.match(result.called, /\b7\b/);
        assert.match(result.returnAddress, /^0\b/);
    });

    await test("the shared line editor drives typing, editing, submit, and history from key bytes", async () => {
        const result = await page.evaluate(async () => {
            const encoder = new TextEncoder();
            const { repl } = window;
            const typed = await repl.feed(encoder.encode("1 + 2"));
            await repl.feed(encoder.encode("\x7f")); // Backspace -> "1 + "
            const { buffer: edited } = await repl.feed(encoder.encode("3")); // -> "1 + 3"
            const { cursor } = await repl.feed(encoder.encode("\x1b[D\x1b[D")); // Left twice -> 3
            const { cursor: atEnd } = await repl.feed(encoder.encode("\x1b[F")); // End -> cursor 5
            await repl.feed(encoder.encode("\r")); // submit "1 + 3"
            const submitted = await repl.takeSubmitted();
            await repl.feed(encoder.encode("\x1b[A")); // Up recalls the submitted line
            const { buffer: recalled } = await repl.inputState();
            return { typed, edited, cursor, atEnd, submitted, recalled };
        });
        assert.equal(result.typed.buffer, "1 + 2");
        assert.equal(result.typed.cursor, 5);
        assert.equal(result.edited, "1 + 3");
        assert.equal(result.cursor, 3);
        assert.equal(result.atEnd, 5);
        assert.equal(result.submitted, "1 + 3");
        assert.equal(result.recalled, "1 + 3");
    });

    await test("the editor's cursor indexes its line as a string past non-ASCII", async () => {
        const result = await page.evaluate(async () => {
            const encoder = new TextEncoder();
            const { repl } = window;
            const clear = "\x01\x0b"; // Ctrl+A then Ctrl+K: the line an earlier test left is cut
            await repl.feed(encoder.encode(clear));
            const typed = await repl.feed(encoder.encode("é\u{1f600}x"));
            const moved = await repl.feed(encoder.encode("\x1b[D")); // Left past "x"
            await repl.feed(encoder.encode(clear));
            return { typed, moved };
        });
        assert.equal(result.typed.buffer, "é\u{1f600}x");
        assert.equal(result.typed.cursor, "é\u{1f600}x".length);
        assert.equal(result.moved.cursor, "é\u{1f600}".length);
    });

    await test("recognises :clear and reports unknown commands", async () => {
        assert.equal((await page.evaluate(async () => window.repl.evalLine(":clear"))).trim(), "");
        assert.match(await page.evaluate(async () => window.repl.evalLine(":help")), /:clear/);
        assert.match(await page.evaluate(async () => window.repl.evalLine(":bogus")), /unknown command: :bogus/);
    });

    await test("dumps the ZIR of an expression with :dump", async () => {
        const out = await page.evaluate(async () => window.repl.evalLine(":dump 1 + 2"));
        assert.match(out, /\badd\b/);
        assert.doesNotMatch(out, /error:/);
    });

    await test("previews value and type in a session apart from the repl's", async () => {
        const out = await page.evaluate(async () => window.repl.preview("40 * 3 - 1"));
        assert.match(out, /\b119\b/);
        assert.match(out, /comptime_int/);
    });

    await test("previews in a session of its own, beside the repl's bindings", async () => {
        const result = await page.evaluate(async () => {
            const { repl } = window;
            const declared = await repl.evalLine("const shared: u8 = 1;");
            const previewed = await repl.preview("const shared: u8 = 2;\nshared");
            const unchanged = await repl.evalLine("shared");
            const previewedAgain = await repl.preview("const shared: u8 = 3;\nshared");
            return { declared, previewed, unchanged, previewedAgain };
        });
        assert.equal(result.declared, "");
        assert.match(result.previewed, /[=]> 2\b/);
        assert.match(result.unchanged, /\b1\b/);
        assert.match(result.previewedAgain, /[=]> 3\b/);
    });

    await test("outlines the ast as a tree and lists zir instructions with their spans", async () => {
        const out = await page.evaluate(async () => window.repl.outline("40 * 3 - 1"));
        assert.equal(out.source, "40 * 3 - 1");

        // ? The syntax tree roots at `sub`, with `mul` and the `1` literal as its children:
        // `1` belongs to the subtraction.
        const [root] = out.ast;
        assert.equal(root.label, "sub");
        assert.equal(out.source.slice(root.lo, root.hi), "40 * 3 - 1");
        const mul = root.children.find((node) => node.label === "mul");
        assert.ok(mul);
        assert.equal(out.source.slice(mul.lo, mul.hi), "40 * 3");
        assert.equal(mul.children.length, 2);
        assert.ok(root.children.some((node) => node.label === "number_literal"));

        // ? The zir is a flat list in index order, each instruction printed as the compiler
        // prints it and carrying the span of the node it came from.
        out.zir.forEach((node, index) => {
            assert.equal(node.id, index);
            assert.ok(node.text.startsWith(`%${index} `));
        });
        const zirMul = zirTagged(out.zir, "mul");
        assert.ok(zirMul);
        assert.deepEqual([zirMul.lo, zirMul.hi], [mul.lo, mul.hi]);
        const zirSub = zirTagged(out.zir, "sub");
        assert.deepEqual([zirSub?.lo, zirSub?.hi], [root.lo, root.hi]);
    });

    await test("outlines a bare declaration and its zir as written", async () => {
        const out = await page.evaluate(async () => window.repl.outline("const x = 40;"));
        assert.equal(out.ast[0].label, "simple_var_decl");
        assert.ok(zirTagged(out.zir, "int"));
    });

    await test("outlines a function definition and lists its body zir", async () => {
        const out = await page.evaluate(async () => window.repl.outline("fn f(a: u32) u32 { return a + 1; }"));
        assert.equal(out.ast[0].label, "fn_decl");
        assert.ok(zirTagged(out.zir, "func"));
        assert.ok(zirTagged(out.zir, "add"));
    });

    await test("outlines declarations then a trailing expression as one merged view", async () => {
        const out = await page.evaluate(async () => window.repl.outline("const y = 7;\ny * 2"));
        assert.deepEqual(out.ast.map((node) => node.label), ["simple_var_decl", "mul"]);
        assert.ok(zirTagged(out.zir, "int")); // the 7 binding
        assert.ok(zirTagged(out.zir, "mul")); // y * 2
    });

    await test("outline spans index the snippet as a string after non-ASCII text", async () => {
        const source = "const s = \"é\u{1f600}\";\ns.len * 2";
        const out = await page.evaluate(async (text) => window.repl.outline(text), source);
        const mul = out.ast.find((node) => node.label === "mul");
        assert.ok(mul);
        assert.equal(source.slice(mul.lo, mul.hi), "s.len * 2");
    });

    await test("lowers each instruction from the one before it, down to the outline's zir", async () => {
        const source = [
            "export fn add(a: u32, b: u32) u32 {",
            "    return a +% b;",
            "}",
            "",
            "const c = add(40, 2);",
            "",
            "c"
        ].join("\n");
        const { lowered, outlined } = await page.evaluate(async (text) => ({
            lowered: await window.repl.lower(text),
            outlined: await window.repl.outline(text)
        }), source);
        assert.ok(lowered.ok);
        // ? The trailing expression is a function of its own, as the session runs it. Functions are
        // listed in the order the compiler analyzes them.
        const names = lowered.functions.map((fn) => fn.name);
        assert.deepEqual([...names].sort(), ["__repl_input", "add"]);
        const add = lowered.functions.find((fn) => fn.name === "add");
        assert.ok(add);

        const addWrap = add.air.find((row) => row.text.includes("add_wrap("));
        assert.ok(addWrap?.span);
        assert.equal(source.slice(addWrap.span.lo, addWrap.span.hi), "a +% b");
        assert.equal(outlined.zir[addWrap.zir ?? -1]?.tag, "addwrap");

        const mirIds = new Set(add.mir.filter((row) => row.air === addWrap.id).map((row) => row.id));
        assert.ok(mirIds.size > 0);
        assert.ok(add.assembly.some((row) => row.mir !== null && mirIds.has(row.mir)));
        assert.ok(add.assembly.some((row) => (/\bret\b/).test(row.text)));
    });

    await test("pointing at an assembly instruction picks its chain in every stage", async () => {
        await page.click("#tab-explorer");
        const colored = "#out-assembly .stage-row[class*=span-color]";
        await page.waitForSelector(colored, { timeout: 120000 });
        await page.hover(colored);
        const picked = await page.evaluate(() => ({
            assembly: document.querySelectorAll("#out-assembly .on").length,
            mir: document.querySelectorAll("#out-mir .on").length,
            air: document.querySelectorAll("#out-air .on").length,
            zir: document.querySelectorAll("#out-zir .on").length,
            ast: document.querySelectorAll("#out-ast .on").length,
            editor: document.querySelectorAll("#editor-backdrop .on").length,
            ribbons: document.querySelectorAll(".ribbons path.on").length,
            explained: document.getElementById("explain-source")?.textContent ?? ""
        }));
        const { explained, ...counts } = picked;
        assert.ok(Object.values(counts).every((count) => count > 0), JSON.stringify(picked));
        assert.ok(explained.length > 0);
    });

    await test("a picked instruction's note evaluates its live example", async () => {
        const row = page.locator("#out-air .stage-row", { hasText: "add_wrap" }).first();
        await row.hover();
        const note = page.locator("#explain-notes .note", { hasText: "Addition, Wrapping" });
        await note.waitFor({ timeout: 30000 });
        const result = note.locator(".note-result");
        await page.waitForFunction(
            (shown) => (/\b44\b/).test(shown?.textContent ?? ""),
            await result.elementHandle(),
            { timeout: 60000 }
        );
        assert.ok(await note.locator("blockquote").count() > 0);
        assert.ok(await note.locator("a[href*='Air.zig']").count() > 0);
        assert.ok(await note.locator("h3 strong").count() > 0);
    });

    await test("an assembly note embeds its manual entry and expands a related note", async () => {
        const row = page.locator("#out-assembly .stage-row", { hasText: "add edi" }).first();
        await row.hover();
        const note = page.locator("#explain-notes > .note", { hasText: "Add r32 to r/m32." });
        await note.waitFor({ timeout: 30000 });
        const embedded = note.locator(".note-embed .note", { hasText: "Intel SDM" });
        await embedded.waitFor({ timeout: 30000 });
        await note.locator("a.note-link", { hasText: "sub" }).first().click();
        await note.locator(".note h3", { hasText: "Subtract" }).first().waitFor({ timeout: 30000 });
    });

    await test("exposes the prompt theme registry with accent and surface palette", async () => {
        const list = await page.evaluate(() => window.repl.themes());
        assert.ok(list.length >= 1);
        const zig = list.find((theme) => theme.name === "zig");
        assert.ok(zig);
        assert.deepEqual(zig.accent, { r: 247, g: 164, b: 29 });
        assert.deepEqual(zig.palette.base, { r: 27, g: 26, b: 23 });
        assert.deepEqual(zig.palette.text, { r: 234, g: 230, b: 223 });
    });

    await test("applies a chosen theme's palette to the css variables and remembers it", async () => {
        const applied = await page.evaluate(() => {
            const select = document.getElementById("theme-select") as HTMLSelectElement;
            select.value = "zig";
            select.dispatchEvent(new Event("change"));
            const style = getComputedStyle(document.documentElement);
            return {
                accent: style.getPropertyValue("--accent").trim(),
                base: style.getPropertyValue("--base").trim(),
                stored: localStorage.getItem("zig_repl_theme")
            };
        });
        assert.equal(applied.accent, "rgb(247 164 29)");
        assert.equal(applied.base, "rgb(27 26 23)");
        assert.equal(applied.stored, "zig");
    });

    await test("rejects an over-long paste and evaluates the next line", async () => {
        const result = await page.evaluate(async () => {
            const huge = "1".repeat(20000); // past the 16 KiB input buffer
            const rejected = await window.repl.evalLine(huge);
            const stillAlive = await window.repl.evalLine("1 + 2"); // module survives for the next line
            return { rejected, stillAlive };
        });
        assert.match(result.rejected, /too long/);
        assert.match(result.stillAlive, /\b3\b/);
    });

    await test("stop ends a line that runs forever and starts an empty session", async () => {
        const result = await page.evaluate(async () => {
            const { repl } = window;
            await repl.evalLine("const before: u8 = 1;");
            const forever = repl.evalLine("blk: { @import(\"std\").debug.print(\".\", .{}); while (true) {} break :blk @as(u8, 0); }");
            // ? The page shows its Stop button once the compiler has been busy for a moment, here
            // on the line that runs forever.
            const stopButton = document.getElementById("compiler-stop") as HTMLButtonElement;
            await new Promise<void>((resolve) => {
                const observer = new MutationObserver(() => {
                    if (stopButton.hidden) return;
                    observer.disconnect();
                    resolve();
                });
                observer.observe(stopButton, { attributeFilter: ["hidden"] });
            });
            await repl.stop();
            const stopped = await forever;
            const fresh = await repl.evalLine("before");
            const alive = await repl.evalLine("1 + 2");
            return { stopped, fresh, alive };
        });
        assert.match(result.stopped, /stopped/);
        assert.match(result.fresh, /use of undeclared identifier 'before'/);
        assert.match(result.alive, /\b3\b/);
    });

    await test("serves HTTP requests on the ports a running program listens on", async () => {
        const errorsBefore = errors.length;
        const result = await page.evaluate(async () => {
            const { fs, run, stopProgram } = window.repl;
            // ? The program accepts on 8081 first, so the request to 8080 waits on its own port's
            // backlog meanwhile.
            fs.write("http.zig", [
                "const std = @import(\"std\");",
                "",
                "fn respond(io: std.Io, server: *std.Io.net.Server) !void {",
                "    const stream = try server.accept(io);",
                "    defer stream.close(io);",
                "    var read_buffer: [4096]u8 = undefined;",
                "    var write_buffer: [4096]u8 = undefined;",
                "    var reader = stream.reader(io, &read_buffer);",
                "    var writer = stream.writer(io, &write_buffer);",
                "    var http: std.http.Server = .init(&reader.interface, &writer.interface);",
                "    var request = try http.receiveHead();",
                "    var body: [256]u8 = undefined;",
                "    const port = server.socket.address.getPort();",
                "    const text = try std.fmt.bufPrint(&body, \"{d} {s}\\n\", .{ port, request.head.target });",
                "    try request.respond(text, .{ .keep_alive = false });",
                "    try stream.shutdown(io, .both);",
                "}",
                "",
                "pub fn main(init: std.process.Init) !void {",
                "    const io = init.io;",
                "    const first: std.Io.net.IpAddress = .{ .ip4 = .unspecified(8080) };",
                "    const second: std.Io.net.IpAddress = .{ .ip4 = .unspecified(8081) };",
                "    var first_server = try first.listen(io, .{});",
                "    defer first_server.deinit(io);",
                "    var second_server = try second.listen(io, .{});",
                "    defer second_server.deinit(io);",
                "    while (true) {",
                "        try respond(io, &second_server);",
                "        try respond(io, &first_server);",
                "    }",
                "}"
            ].join("\n"));
            let listened!: (value: unknown) => void;
            const ready = new Promise((resolve) => {
                listened = resolve;
            });
            const ports: Array<number> = [];
            const finished = run("http.zig", {
                onListen(port) {
                    ports.push(port);
                    if (ports.length === 2) listened(undefined);
                }
            });
            // ? A program that fails to compile or to listen ends; its run settles with why.
            const outcome = await Promise.race([ready.then(() => null), finished]);
            if (outcome !== null) return { isolated: crossOriginIsolated, codes: [], firstBody: outcome, secondBody: "", status: "", ports };
            const firstReply = fetch("./:8080/hello?name=zig");
            const secondReply = fetch("./:8081/again");
            const [first, second] = await Promise.all([firstReply, secondReply]);
            const firstBody = await first.text();
            const secondBody = await second.text();
            const unheard = await fetch("./:9/");
            const malformed = await fetch("./:http/");
            stopProgram();
            const status = await finished;
            fs.remove("http.zig");
            const codes = [first.status, second.status, unheard.status, malformed.status];
            return { isolated: crossOriginIsolated, codes, firstBody, secondBody, status, ports };
        });
        // ? A browser may log the requests to an unheard and a malformed port as failed loads,
        // which is what they are meant to be.
        const logged = errors.splice(errorsBefore);
        assert.ok(logged.every((text) => (/status of (400|502)/).test(text)), logged.join("\n"));
        assert.ok(result.isolated);
        assert.deepEqual(result.codes, [200, 200, 502, 400]);
        assert.deepEqual(result.ports, [8080, 8081]);
        assert.equal(result.firstBody, "8080 /hello?name=zig\n");
        assert.equal(result.secondBody, "8081 /again\n");
        assert.match(result.status, /\[stopped\]/);
    });

    await test("stopProgram ends a program that runs forever", async () => {
        const result = await page.evaluate(async () => {
            const { fs, run, stopProgram } = window.repl;
            fs.write("spin.zig", [
                "pub fn main() void {",
                "    @import(\"std\").debug.print(\"spinning\\n\", .{});",
                "    while (true) {}",
                "}"
            ].join("\n"));
            let streamed = "";
            let listens = 0;
            // ? tsx compiles this file with esbuild's `keepNames`, which wraps each function
            // expression bound to a name in a call to `__name`, a helper defined in this module
            // and missing in the page; a method isn't wrapped, so the hooks are methods.
            // @see https://esbuild.github.io/api/#keep-names
            const finished = run("spin.zig", {
                onListen() {
                    listens += 1;
                },
                onOutput(text) {
                    streamed += text;
                    // ? The program spins once it has printed its line.
                    if (streamed.includes("spinning\n")) stopProgram();
                }
            });
            const status = await finished;
            fs.remove("spin.zig");
            return { streamed, status, listens };
        });
        assert.match(result.streamed, /spinning/);
        assert.equal(result.listens, 0);
        assert.match(result.status, /\[stopped\]/);
    });

    await test("edits and runs a multi-file program from the environment's files", async () => {
        const result = await page.evaluate(async () => {
            const { fs, run } = window.repl;
            fs.write("util.zig", "pub fn greet() u32 { return 42; }");
            fs.write("main.zig", [
                "const util = @import(\"util.zig\");",
                "pub fn main() void { @import(\"std\").debug.print(\"got {d}\\n\", .{util.greet()}); }"
            ].join("\n"));
            const files = fs.list().map((entry) => entry.path).sort();
            const output = await run("main.zig");
            fs.remove("util.zig");
            return { files, output, afterRemove: fs.list().map((entry) => entry.path).sort() };
        });
        assert.deepEqual(result.files, ["main.zig", "serve.zig", "util.zig"]);
        assert.match(result.output, /got 42/);
        assert.deepEqual(result.afterRemove, ["main.zig", "serve.zig"]);
    });

    await test("resolves @import across subdirectories in the environment", async () => {
        const output = await page.evaluate(async () => {
            const { fs, run } = window.repl;
            fs.write("lib/math.zig", "pub fn square(x: u32) u32 { return x * x; }");
            fs.write("app.zig", [
                "const math = @import(\"lib/math.zig\");",
                "pub fn main() void { @import(\"std\").debug.print(\"sq {d}\\n\", .{math.square(7)}); }"
            ].join("\n"));
            const out = await run("app.zig");
            fs.remove("lib");
            fs.remove("app.zig");
            return out;
        });
        assert.match(output, /sq 49/);
    });

    await test("runs a juicy main that writes to stdout through init.io", async () => {
        const output = await page.evaluate(async () => {
            const { fs, run } = window.repl;
            const source = [
                "const std = @import(\"std\");",
                "pub fn main(init: std.process.Init) !void {",
                "    var buf: [256]u8 = undefined;",
                "    var fw = std.Io.File.stdout().writer(init.io, &buf);",
                "    try fw.interface.print(\"belong to us ({d})\", .{42});",
                "    try fw.interface.flush();",
                "}"
            ].join("\n");
            fs.write("juicy.zig", source);
            const out = await run("juicy.zig");
            fs.remove("juicy.zig");
            return out;
        });
        assert.match(output, /belong to us \(42\)/);
    });

    await test("resolves relative @import against the importing file's directory", async () => {
        const output = await page.evaluate(async () => {
            const { fs, run } = window.repl;
            fs.write("top.zig", "pub const w = 10;");
            fs.write("lib/b.zig", "pub const v = 5;");
            fs.write("lib/a.zig", [
                "const b = @import(\"b.zig\");",
                "const top = @import(\"../top.zig\");",
                "pub fn main() void { @import(\"std\").debug.print(\"sum {d}\\n\", .{b.v + top.w}); }"
            ].join("\n"));
            const out = await run("lib/a.zig");
            fs.remove("top.zig");
            fs.remove("lib");
            return out;
        });
        assert.match(output, /sum 15/);
    });

    await test("reports a program's compile error from run", async () => {
        const output = await page.evaluate(async () => {
            const { fs, run } = window.repl;
            fs.write("bad.zig", "pub fn main() void { const x: u8 = 300; _ = x; }");
            const out = await run("bad.zig");
            fs.remove("bad.zig");
            return out;
        });
        assert.match(output, /error: type 'u8' cannot represent integer value '300'/);
    });

    await test("writes and reads back an empty file", async () => {
        const result = await page.evaluate(() => {
            const { fs } = window.repl;
            fs.write("empty.zig", "");
            const empty = fs.read("empty.zig");
            fs.write("empty.zig", "pub const x = 1;");
            const filled = fs.read("empty.zig");
            fs.remove("empty.zig");
            return { empty, filled };
        });
        assert.equal(result.empty, "");
        assert.equal(result.filled, "pub const x = 1;");
    });

    await test("New File with an existing file's name opens that file as it is", async () => {
        await page.evaluate(() => {
            window.repl.fs.write("existing.zig", "pub const existing = 1;");
        });
        await page.click("[data-view=environment-view]");
        page.once("dialog", async (dialog) => {
            await dialog.accept("existing.zig");
        });
        await page.click("#file-new");
        const result = await page.evaluate(() => ({
            contents: window.repl.fs.read("existing.zig"),
            editor: (document.getElementById("env-editor") as HTMLTextAreaElement).value
        }));
        await page.evaluate(() => {
            window.repl.fs.remove("existing.zig");
        });
        assert.equal(result.contents, "pub const existing = 1;");
        assert.equal(result.editor, "pub const existing = 1;");
    });

    await test("tracks an empty directory and moves or drops a whole subtree", async () => {
        const result = await page.evaluate(() => {
            const { fs } = window.repl;
            fs.mkdir("gamma");
            const madeEmpty = fs.list().find((entry) => entry.path === "gamma");
            fs.write("alpha/a.zig", "pub const a = 1;");
            fs.write("alpha/nested/b.zig", "pub const b = 2;");
            fs.rename("alpha", "beta");
            const movedFile = fs.read("beta/nested/b.zig");
            const alphaGone = fs.list().every((entry) => !entry.path.startsWith("alpha"));
            fs.remove("beta");
            const betaGone = fs.list().every((entry) => !entry.path.startsWith("beta"));
            fs.remove("gamma");
            return { kind: madeEmpty?.kind, movedFile, alphaGone, betaGone };
        });
        assert.equal(result.kind, "directory");
        assert.match(result.movedFile, /pub const b = 2;/);
        assert.ok(result.alphaGone);
        assert.ok(result.betaGone);
    });

    await test("loads with an empty page error log", () => {
        assert.deepEqual(errors, []);
    });
});
