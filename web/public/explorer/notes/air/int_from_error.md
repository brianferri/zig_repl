# `int_from_error` -- **Int**eger **From** **Error**

> Cast an error set to an integer type. The integer destination type is unsigned and has bit
> width equal to `zcu.errorSetBits()`. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L329).
It is named after the builtin [`@intFromError`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5203),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L7679)
analyzes into this one.

A comptime-known error folds to its integer. So does any value of an error set with exactly one
error, and a set with none gives 0; only a set of two or more errors, or `anyerror`, needs this
instruction at runtime. Sema also emits it for the safety check of `@errorCast`.

```zig
@intFromError(error.Foo) != 0
```

## Related

- [`error_from_int`](error_from_int.md) -- `@errorFromInt`, the cast back.
- [`error_cast`](error_cast.md) -- `@errorCast`, whose safety check uses it.
