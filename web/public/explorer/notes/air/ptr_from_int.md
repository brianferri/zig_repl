# `ptr_from_int` -- **P**oin**t**e**r** **From** **Int**eger

> Cast an integer to a pointer (not a slice). Operand type is always `usize`. Supports vectors of
> integers. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L308).
It is named after the builtin [`@ptrFromInt`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5427),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21512)
analyzes into this one.

Sema coerces the operand to `usize` first. With runtime safety on, it checks ahead of the cast
that the address isn't zero, unless the pointer type is `allowzero`, and that the address is a
multiple of the pointer's alignment when that alignment is above 1.

```zig
@as(usize, @intFromPtr(@as(*u8, @ptrFromInt(0x1000))))
```

## Related

- [`int_from_ptr`](int_from_ptr.md) -- `@intFromPtr`, the cast back.
- [`ptr_cast`](ptr_cast.md) -- `@ptrCast`, the cast between pointer types.
