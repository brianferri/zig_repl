# `is_null` -- **Is** **Null**

> ?T => bool Result type is always bool. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L564).
The name is the question it answers about an [optional](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3414);
the doc comment gives its type. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L31439)
emits it for `x == null`, and [`is_non_null`](is_non_null.md) for `x != null`.

The result is `true` when the optional holds `null`. When the optional's type or value settles the
answer at compile time, Sema folds the comparison to a constant:

```zig
@as(?u8, null) == null
```

## Related

- [`is_non_null`](is_non_null.md) -- the inverted test.
- [`is_null_ptr`](is_null_ptr.md) -- the same through a pointer.
- [`is_err`](is_err.md) -- the same question for an error union.
- [`optional_payload`](optional_payload.md) -- reads the value of a non-null optional.
