# `wrap_errunion_err` -- **Wrap** **Err**or **Union** from an **Err**or

> wrap from E to E!T Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L687).
The doc comment gives the words: wrap an error `E` into an [error union](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3108)
`E!T`, with `errunion` and `err` the compiler's contractions. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L32571)
emits it for the [error union coercion](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3648)
of a runtime error, as when a function returning `!T` returns an error, and for an `@errorCast` from
an error set to an error union.

The result is an error union holding the operand as its error.

```zig
@as(anyerror!u8, error.Oops)
```

## Related

- [`wrap_errunion_payload`](wrap_errunion_payload.md) -- builds an error union from a payload.
- [`unwrap_errunion_err`](unwrap_errunion_err.md) -- reads the error back out.
- [`error_cast`](error_cast.md) -- converts between error sets.
