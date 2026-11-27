# `error_from_int` -- **Error** **From** **Int**eger

> Cast an integer to an error set type. The integer operand type is unsigned and has bit width
> equal to `zcu.errorSetBits()`. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L324).
It is named after the builtin [`@errorFromInt`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4939),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L7717)
analyzes into this one.

The result is always `anyerror`. An integer that doesn't match an error is safety-checked illegal
behavior: with runtime safety on, Sema checks ahead of the cast that the integer is nonzero and
at most the number of errors (`cmp_lte_errors_len`), joining the two conditions with `bit_and`.
The langref recommends avoiding the cast, as the integer for an error isn't stable across source
changes.

## Related

- [`int_from_error`](int_from_error.md) -- `@intFromError`, the cast back.
- [`cmp_lte_errors_len`](cmp_lte_errors_len.md) -- the range test of the safety check.
- [`error_cast`](error_cast.md) -- the cast between error sets.
