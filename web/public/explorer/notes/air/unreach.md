# `unreach` -- **Unreach**able

> Indicates the program counter will never get to this instruction. Result type is always
> noreturn; no instructions in a block follow this one.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L629).
The name shortens LLVM's
[`unreachable`](https://releases.llvm.org/23.1.0/docs/LangRef.html#i-unreachable) instruction, the
same idea as Zig's [`unreachable`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2939)
keyword. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L35117)
emits it for `unreachable` when runtime safety is off; with safety on, `unreachable` becomes a call
to the panic handler.

Sema also emits it where analysis proved control can't arrive: after a call to a `noreturn`
function when it skips the safety check there, for a comptime-known `null` unwrapped with safety
off, for an access to a union field whose type can't have a value, and as the else prong of
switches it builds itself. At compile time,
reaching `unreachable` is an error:

```zig
unreachable
```

## Related

- [`trap`](trap.md) -- aborts the program when reached.
- [`br`](br.md), [`ret`](ret.md) -- the other instructions that end a block.
