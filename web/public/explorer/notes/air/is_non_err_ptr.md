# `is_non_err_ptr` -- **Is** **Non**-**Err**or through a **P**oin**t**e**r**

> *E!T => bool (inverted logic) Result type is always bool. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L592).
The name is [`is_non_err`](is_non_err.md) plus `ptr`, for the pointer the operand is; the doc
comment gives its type.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L31624)
analyzes the ZIR instruction `is_non_err_ptr` into it, which AstGen emits for an `if` or `while`
that captures the payload by pointer, `|*p|`, and for a `catch` whose result is used by
reference.

It reads the error union through the pointer, so the capture can point into the error union
itself, through an [`unwrap_errunion_payload_ptr`](unwrap_errunion_payload_ptr.md).

```zig
blk: { var r: anyerror!u8 = 5; if (r) |*p| p.* += 1 else |_| {} break :blk r; }
```

## Related

- [`is_err_ptr`](is_err_ptr.md) -- the test it inverts.
- [`is_non_err`](is_non_err.md) -- the same on an error union value.
- [`try_ptr`](try_ptr.md) -- tests and unwraps through a pointer in one instruction.
