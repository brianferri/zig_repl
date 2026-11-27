# `int_from_ptr` -- **Int**eger **From** **P**oin**t**e**r**

> Cast a pointer (not a slice) to an integer. Result type is always `usize`. Supports vectors of
> pointers. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L314).
It is named after the builtin [`@intFromPtr`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5229),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L9207)
analyzes into this one.

A comptime-known pointer that came from an integer folds to that integer. Sema treats any other
pointer, such as the address of a global, as a runtime operation, so it produces this instruction
even when the pointer is comptime-known. Pointer subtraction also uses it, on both operands,
before subtracting the addresses.

```zig
@as(usize, @intFromPtr(@as(*u8, @ptrFromInt(0x1000))))
```

## Related

- [`ptr_from_int`](ptr_from_int.md) -- `@ptrFromInt`, the cast back.
- [`ptr_sub`](ptr_sub.md) -- subtracting an offset from a pointer, next to subtracting two
  pointers.
