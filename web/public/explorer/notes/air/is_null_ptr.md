# `is_null_ptr` -- **Is** **Null** through a **P**oin**t**e**r**

> *?T => bool Result type is always bool. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L572).
The name is [`is_null`](is_null.md) plus `ptr`, for the pointer the operand is; the doc comment
gives its type.

It answers whether the optional the operand points to holds `null`, reading through the pointer.
At this commit neither Sema nor Legalize emits it: Sema tests optionals through pointers with
[`is_non_null_ptr`](is_non_null_ptr.md).

## Related

- [`is_non_null_ptr`](is_non_null_ptr.md) -- the inverted test, the one Sema emits.
- [`is_null`](is_null.md) -- the same on an optional value.
- [`is_err_ptr`](is_err_ptr.md) -- the same question for an error union.
