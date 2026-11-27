# `wrap_errunion_payload` -- **Wrap** **Err**or **Union** from a **Payload**

> wrap from T to E!T Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L684).
The doc comment gives the words: wrap a payload `T` into an [error union](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3108)
`E!T`, with `errunion` the compiler's contraction. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L32550)
emits it for the [error union coercion](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3648)
of a runtime payload: a `T` used where an `E!T` is expected, as when a function returning `!T`
returns a `T`.

The result is an error union in its non-error state, holding the operand as its payload.

```zig
@as(anyerror!u8, 5)
```

## Related

- [`wrap_errunion_err`](wrap_errunion_err.md) -- builds an error union from an error.
- [`unwrap_errunion_payload`](unwrap_errunion_payload.md) -- reads the payload back out.
- [`wrap_optional`](wrap_optional.md) -- the same for an optional.
