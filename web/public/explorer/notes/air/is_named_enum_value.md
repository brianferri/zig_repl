# `is_named_enum_value` -- **Is** **Named** **Enum** **Value**

> Returns true if enum tag value has a name. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L876).
The name is the question it answers, in the doc comment's words.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19875)
emits it only as a safety check, in safe builds, when the backend supports it: before a runtime
`@tagName`, and in a `switch` on an enum that has an `else` or `_` prong
([Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L10849)),
and before a [`switch_dispatch`](switch_dispatch.md) on an exhaustive enum.

A failing check calls the panic handler. The [`int_cast_safe`](int_cast_safe.md) of `@enumFromInt`
performs the same check as part of the cast. At compile time, `@tagName` of an unnamed value is an
error:

```zig
@tagName(@as(enum(u8) { a, _ }, @enumFromInt(7)))
```

## Related

- [`tag_name`](tag_name.md) -- the name it checks for.
- [`int_cast_safe`](int_cast_safe.md) -- the cast that includes the same check.
- [`switch_dispatch`](switch_dispatch.md) -- another place Sema checks it.
