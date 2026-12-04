# `optional_payload` -- **Optional** **Payload**

> ?T => T. If the value is null, illegal behavior. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L657).
The name is the payload, the `T`, of an [optional](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3414)
`?T`. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L8088)
emits it for `x.?`, for the payload an `if` or `while` on an optional captures, and for the value
`orelse` yields.

The operand must have a value. For `x.?` in safe builds, Sema first checks
[`is_non_null`](is_non_null.md) and panics with
[Attempt to Unwrap Null](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6364)
when it fails. At compile time, unwrapping `null` is an error:

```zig
@as(?u8, null).?
```

## Related

- [`wrap_optional`](wrap_optional.md) -- builds an optional from a payload.
- [`optional_payload_ptr`](optional_payload_ptr.md) -- the same through a pointer.
- [`is_non_null`](is_non_null.md) -- tests whether there is a payload to read.
- [`unwrap_errunion_payload`](unwrap_errunion_payload.md) -- the same for an error union.
