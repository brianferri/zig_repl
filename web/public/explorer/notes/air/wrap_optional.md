# `wrap_optional` -- **Wrap** in an **Optional**

> Given a payload value, wraps it in an optional type. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L666).
The doc comment uses the name's words.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L32529)
emits it for the [optional coercion](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3638)
of a runtime value: a `T` used where a `?T` is expected.

The result is a non-null optional containing the operand.

```zig
@as(?u8, 5)
```

## Related

- [`optional_payload`](optional_payload.md) -- reads the payload back out.
- [`optional_payload_ptr_set`](optional_payload_ptr_set.md) -- makes an optional in memory
  non-null.
- [`wrap_errunion_payload`](wrap_errunion_payload.md) -- the same for an error union.
