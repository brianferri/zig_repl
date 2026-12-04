# zig-repl

An expression-first REPL for Zig.

It evaluates input with the Zig compiler itself, vendored at `src/compiler`, so results match what
`zig` computes.

---

## How it works

A session is one live compilation. Each line is appended to the session's source file and analyzed
by an incremental update, so later lines see the bindings earlier ones introduced, and a line that
fails analysis is rolled back out of the file.

Analysis folds everything comptime-known. The rest of a line runs as a function body on an
interpreter over the compiler's AIR, which works on every target the REPL runs on, the browser
included. The program's memory is the interpreter's own: every access is checked against the
allocation it reaches, and the result is read back as a compiler value for printing.

---

## Run it

```sh
zig build run     # the terminal REPL
zig build wasm    # the wasm REPL + web explorer -> zig-out/web
zig build test    # compliance and unit tests (--fuzz to drive the coverage-guided fuzzer)
```

A hosted build runs in the browser at [brianferri.github.io/zig_repl](https://brianferri.github.io/zig_repl).

A Windows build is tested in a Windows VM that runs in Docker:

```sh
zig build -Dtarget=x86_64-windows-gnu    # zig_repl.exe -> zig-out/bin
./dc windows up                          # web viewer on :8006, RDP on :3389, SSH on :2222
```

The VM sees `zig-out/bin` as its shared folder, and installs the OpenSSH server on its first boot
(see `docker/compose/windows/oem/install.bat`).

---

## Commands

- `:help` list every command with its summary
- `:dump <expr>` show the AST and tree-walked ZIR for an expression
- `:theme [name]` show or switch the prompt theme (`zig`, `catppuccin`, `adwaita-dark`)
- `:terminal` show the active terminal's detected capabilities
- `:clear` wipe the output log (web)
- `:quit` exit the REPL

---

## What it evaluates

### Values & aggregates

Integers, floats, bools, strings; structs, tuples, enums, unions; arrays,
slices, and vectors.

### Pointers & wrappers

Pointers, optionals, and error unions, with the pointer-cast family
(`@ptrCast`, `@alignCast`, `@constCast`, `@volatileCast`).

### Control flow

`if` / `switch` / `while` / `for`, plus `catch`, `try`, and error-union capture.

### Types & reflection

`@TypeOf`, `@typeInfo`, `@Type`, `@sizeOf` / `@alignOf` / `@offsetOf`, and
`@import` of `std`, `root`, and local modules.

---

## Web explorer

The wasm frontend is three views over the same core:

- a **REPL** with persistent session state,
- an **explorer** that previews an input's value and type and shows each stage
  the compiler takes it through: its **AST** and tree-walked **ZIR**, then, for
  each function the x86_64 backend compiles, its **AIR**, **MIR** and
  **assembly**. Every line is colored by the source line it came from, in
  every stage and in the editor, and hovering one highlights the rest, and
- an **environment** of files, stored in the browser's storage, that compiles a
  program through the self-hosted backend and runs it.

The compiler and each program run in their own Web Worker, so a line or a
program can run for as long as it takes: **stop** ends the compiler's work
(starting an empty session) and the environment's **Stop** ends the program.

A running program can serve HTTP. It listens on a port with
`std.Io.net.IpAddress.listen`, and the page's service worker hands it every
request the same browser makes under `./:<port>/` next to the page, from a tab
or from `fetch`; requests from outside the browser, such as `curl`, reach the
static server only. `serve.zig` in a fresh environment shows the pattern: a
server on port 8080 that accepts each connection and responds with
`std.http.Server`. WASI preview 1 can't open a socket, so the vendored standard
library opens, binds and listens on one through
[WASIX](https://wasix.org/docs/api-reference)'s socket calls, which the page
provides.

---

