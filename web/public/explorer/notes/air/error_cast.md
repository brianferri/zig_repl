# `error_cast` -- **Error** **Cast**

> Cast an error set `E1` to a different error set `E2`, or cast an error union `E1!T` to an error
> union `E2!T` with the same payload type but a different error set type. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L319).
It is named after the builtin [`@errorCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4977),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21734)
analyzes into this one.

Converting an error that isn't in the destination set is safety-checked illegal behavior. With
runtime safety on, and when the destination isn't a superset of the operand's set, Sema checks
ahead of the cast that the error code is in the destination set, through `int_from_error` and
`error_set_has_value`. Casting an error set to an error union is an `error_cast` followed by
`wrap_errunion_err`. Sema also emits `error_cast` for
[coercions](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L28171)
between error sets, such as one into a superset.

## Related

- [`int_from_error`](int_from_error.md), [`error_from_int`](error_from_int.md) -- the casts
  between errors and their integer codes.
- [`error_set_has_value`](error_set_has_value.md) -- the membership test of the safety check.
- [`wrap_errunion_err`](wrap_errunion_err.md) -- wraps an error into an error union.
