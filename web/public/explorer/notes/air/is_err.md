# `is_err` -- **Is** **Err**or

> E!T => bool Result type is always bool. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L580).
The name is the question it tests about an [error union](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3108),
with `err`, the compiler's abbreviation for error; the doc comment gives its type.

The result is `true` when the error union contains an error. At this commit neither Sema nor
Legalize emits it: Sema tests error unions with [`is_non_err`](is_non_err.md).

## Related

- [`is_non_err`](is_non_err.md) -- the inverted test, the one Sema emits.
- [`is_err_ptr`](is_err_ptr.md) -- the same through a pointer.
- [`is_null`](is_null.md) -- the same question for an optional.
