# `error_name` -- **Error** **Name**

> Given an error value, return the error name. Result type is always `[:0]const u8`. Uses the
> `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L885).
The name is the builtin's, [`@errorName`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4955),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19726)
turns into this one for a runtime error value.

The langref: when every call to `@errorName` has a comptime-known operand, "no error name table
will be generated".

```zig
@errorName(error.OutOfMemory)
```

## Related

- [`tag_name`](tag_name.md) -- the same for an enum.
- [`unwrap_errunion_err`](unwrap_errunion_err.md) -- reads the error out of an error union.
