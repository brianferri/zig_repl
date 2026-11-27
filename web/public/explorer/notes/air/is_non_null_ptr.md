# `is_non_null_ptr` -- **Is** **Non**-**Null** through a **P**oin**t**e**r**

> *?T => bool (inverted logic) Result type is always bool. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L576).
The name is [`is_non_null`](is_non_null.md) plus `ptr`, for the pointer the operand is; the doc
comment gives its type.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L17664)
analyzes the ZIR instruction `is_non_null_ptr` into it, which AstGen emits for an `if` or `while`
that captures the payload by pointer, `|*p|`, and for an `orelse` whose result is used by
reference.

It reads the optional through the pointer, so the capture can point into the optional itself. In
safe builds Sema also emits it as the
[safety check](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L8026)
before an [`optional_payload_ptr`](optional_payload_ptr.md).

```zig
blk: { var o: ?u8 = 4; if (o) |*p| p.* += 1; break :blk o; }
```

## Related

- [`is_null_ptr`](is_null_ptr.md) -- the test it inverts.
- [`is_non_null`](is_non_null.md) -- the same on an optional value.
- [`optional_payload_ptr`](optional_payload_ptr.md) -- the pointer to the payload the capture gets.
