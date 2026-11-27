# zig-repl

An expression-first REPL for Zig.

It evaluates input with a faithful port of the compiler's own semantic
analysis, so results match what `zig` folds at comptime.

---

## How it works

Input is parsed by Zig's own parser and lowered to ZIR by
`std.zig.AstGen`; the same front end the compiler uses.

Evaluation is a port of the compiler's `Sema`, `InternPool`, `Type`, and `Value`, run comptime-eager:
every expression folds to a concrete value, with session state persisting across
lines.

---

## Run it

```sh
zig build run     # the terminal REPL
zig build wasm    # the wasm REPL + web explorer -> zig-out/web
zig build test    # compliance and unit tests (--fuzz to drive the coverage-guided fuzzer)
```

A hosted build runs in the browser at [brianferri.github.io/zig_repl](https://brianferri.github.io/zig_repl).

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
- an **environment** of files, kept in the browser's storage, that compiles a
  program through the self-hosted backend and runs it.

The compiler and each program run in their own Web Worker, so a line or a
program can run for as long as it takes: **stop** ends the compiler's work
(starting an empty session) and the environment's **Stop** ends the program.

A running program can serve HTTP. The page gives it a listening socket on
descriptor 6, and the page's service worker hands it every request the same
browser makes under `./serve/` next to the page, from a tab or from `fetch`;
requests from outside the browser, such as `curl`, reach the static server
only. `serve.zig` in a fresh environment shows the pattern: a
`std.Io.net.Server` on that descriptor, accepting the connections
`std.http.Server` answers. WASI preview 1 can't create or bind a socket, so the
program serves on the one the page opens; the vendored standard library accepts,
reads, writes, shuts down and closes connections on WASI.

---

