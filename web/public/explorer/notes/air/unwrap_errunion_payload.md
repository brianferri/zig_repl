# `unwrap_errunion_payload` -- **Unwrap** **Err**or **Union** **Payload**

> E!T -> T. If the value is an error, illegal behavior. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L669).
The name unwraps the payload, the `T`, of an [error union](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3108)
`E!T`; `errunion` is the compiler's contraction of error union. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L8144)
emits it for the payload an `if` or `while` on an error union captures, for the value `catch`
yields, and for the non-error prongs of a `switch` on an error union.

The operand must contain a payload, which the surrounding [`is_non_err`](is_non_err.md) test
establishes. When the payload type has only one possible value, Sema returns that value
directly.

```zig
@as(anyerror!u8, 5) catch 0
```

## Related

- [`unwrap_errunion_err`](unwrap_errunion_err.md) -- reads the error side.
- [`wrap_errunion_payload`](wrap_errunion_payload.md) -- builds an error union from a payload.
- [`unwrap_errunion_payload_ptr`](unwrap_errunion_payload_ptr.md) -- the same through a pointer.
- [`try`](try.md) -- tests and unwraps in one instruction.
- [`optional_payload`](optional_payload.md) -- the same for an optional.
