# `is_non_err` -- **Is** **Non**-**Err**or

> E!T => bool (inverted logic) Result type is always bool. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L584).
The name is the question it tests about an [error union](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3108),
with `err`, the compiler's abbreviation for error; the doc comment gives its type and calls it the
inverted [`is_err`](is_err.md). [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L31611)
analyzes the ZIR instruction `is_non_err` into it, which AstGen emits for `catch` and for an `if` or
`while` with an error union condition.

The result is `true` when the error union contains a payload. Sema folds it to a constant when the
result is known at compile time:

```zig
@as(anyerror!u8, error.Oops) catch 0
```

## Related

- [`is_err`](is_err.md) -- the test it inverts.
- [`is_non_err_ptr`](is_non_err_ptr.md) -- the same through a pointer.
- [`unwrap_errunion_payload`](unwrap_errunion_payload.md),
  [`unwrap_errunion_err`](unwrap_errunion_err.md) -- read either side once the test decided.
- [`try`](try.md) -- tests and unwraps in one instruction.
