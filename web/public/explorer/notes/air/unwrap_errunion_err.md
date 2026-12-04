# `unwrap_errunion_err` -- **Unwrap** **Err**or **Union** **Err**or

> E!T -> E. If the value is not an error, illegal behavior. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L672).
The name unwraps the error, the `E`, of an [error union](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3108)
`E!T`; `errunion` and `err` are the compiler's contractions of error union and error. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L8270)
emits it for the error that `catch |e|` and `else |e|` capture, for the error prongs of a `switch`
on an error union, and to compare an error union with an error using `==` or `!=`.

The operand must contain an error, which the surrounding [`is_non_err`](is_non_err.md) test
establishes. `@errorCast` on an error union also uses it, in safe builds, to read the error it
checks.

```zig
@as(anyerror!u8, error.Oops) catch |e| @errorName(e)
```

## Related

- [`unwrap_errunion_payload`](unwrap_errunion_payload.md) -- reads the payload side.
- [`wrap_errunion_err`](wrap_errunion_err.md) -- builds an error union from an error.
- [`unwrap_errunion_err_ptr`](unwrap_errunion_err_ptr.md) -- the same through a pointer.
- [`error_name`](error_name.md) -- the name of the error it yields.
