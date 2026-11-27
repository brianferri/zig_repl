# `unwrap_errunion_err_ptr` -- **Unwrap** **Err**or **Union** **Err**or via **P**oin**t**e**r**

> *(E!T) -> E. If the value is not an error, illegal behavior. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L678).
The name is [`unwrap_errunion_err`](unwrap_errunion_err.md) plus `ptr`, for the pointer the
operand is. The result is the error itself, read through the pointer.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L8306)
emits it for the error a `catch |e|` captures when the `catch` result is used by reference, and
for the error prongs of a `switch` on an error union reached through a pointer.

## Related

- [`unwrap_errunion_err`](unwrap_errunion_err.md) -- the same on an error union value.
- [`unwrap_errunion_payload_ptr`](unwrap_errunion_payload_ptr.md) -- the pointer to the payload
  side.
- [`is_non_err_ptr`](is_non_err_ptr.md) -- the test that decides which side to read.
