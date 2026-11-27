# `cmp_lte_errors_len` -- **C**o**mp**are **L**ess **T**han or **E**qual to **Errors** **Len**gth

> Returns `true` if and only if the operand, an integer with the same size as the error integer
> type, is less than *or equal to* the total number of errors in the Zcu. The "or equal to" is a
> consequence of value 0 being reserved for the "non-error" status in error unions. This
> instruction exists (as opposed to just using `cmp_lte` against a constant) because the number of
> errors in the Zcu is not known until `Compilation.flush`. Before then, semantic analysis could
> discover new errors at any time. Result type is always `bool`. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L941).
The name is [`cmp_lte`](cmp_lte.md), the `<=` comparison, against the length of the list of errors,
which the doc comment calls "the total number of errors". [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L7711)
emits it as the safety check of a runtime [`@errorFromInt`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4939),
in safe builds.

Sema joins it with a `cmp_neq` against zero, since `0` isn't an error, and a failing check is
[Invalid Error Code](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6390).
At compile time the same check is a compile error:

```zig
@errorFromInt(0)
```

## Related

- [`cmp_lte`](cmp_lte.md) -- the comparison against a known constant.
- [`error_set_has_value`](error_set_has_value.md) -- the check for `@errorCast`.
- [`int_from_error`](int_from_error.md) -- the conversion the other way.
