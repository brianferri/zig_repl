# `is_non_null` -- **Is** **Non**-**Null**

> ?T => bool (inverted logic) Result type is always bool. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L568).
The name is the question it answers about an [optional](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3414);
the doc comment gives its type and calls it the inverted [`is_null`](is_null.md). [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L31439)
emits it for `x != null` and for the ZIR instruction `is_non_null`, which AstGen emits for an `if`
or `while` with an optional condition and for `orelse`.

The result is `true` when the optional holds a value. In safe builds, Sema also emits it as the
[safety check](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L8081)
of `x.?`, before the [`optional_payload`](optional_payload.md).

```zig
@as(?u8, 5) != null
```

## Related

- [`is_null`](is_null.md) -- the test it inverts.
- [`is_non_null_ptr`](is_non_null_ptr.md) -- the same through a pointer.
- [`cond_br`](cond_br.md) -- branches on its result.
- [`optional_payload`](optional_payload.md) -- reads the value once the test passed.
