# `is_err_ptr` -- **Is** **Err**or through a **P**oin**t**e**r**

> *E!T => bool Result type is always bool. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L588).
The name is [`is_err`](is_err.md) plus `ptr`, for the pointer the operand is; the doc comment
gives its type.

It returns whether the error union the operand points to contains an error, reading through the
pointer. At this commit neither Sema nor Legalize emits it: Sema tests error unions through
pointers with [`is_non_err_ptr`](is_non_err_ptr.md).

## Related

- [`is_non_err_ptr`](is_non_err_ptr.md) -- the inverted test, the one Sema emits.
- [`is_err`](is_err.md) -- the same on an error union value.
- [`is_null_ptr`](is_null_ptr.md) -- the same question for an optional.
