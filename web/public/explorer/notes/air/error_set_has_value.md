# `error_set_has_value` -- **Error** **Set** **Has** **Value**

> Returns true if error set has error with value. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L889).
The name is the question it answers, in the doc comment's words. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21725)
emits it as the safety check of a runtime [`@errorCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4977),
in safe builds, when the backend supports it and the destination set isn't a superset of the source
set.

The operand is the error's integer value, from an [`int_from_error`](int_from_error.md); the type is
the destination error set. A failing check calls the panic handler with the error, which is [Invalid
Error Set Cast](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6407).
At compile time the same check is a compile error:

```zig
@as(error{A}!u8, @errorCast(@as(anyerror!u8, error.B)))
```

## Related

- [`error_cast`](error_cast.md) -- the cast it checks.
- [`cmp_lte_errors_len`](cmp_lte_errors_len.md) -- the check for `@errorFromInt`.
- [`int_from_error`](int_from_error.md) -- produces its operand.
