# `tag_name` -- **Tag** **Name**

> Given an enum tag value, returns the tag name. The enum type may be non-exhaustive. Result type
> is always `[:0]const u8`. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L881).
The name is the builtin's, [`@tagName`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5854),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19881)
turns into this one for a runtime value.

A union operand is first coerced to its tag enum. In safe builds Sema checks the value with
[`is_named_enum_value`](is_named_enum_value.md) first, since an unnamed value of a non-exhaustive
enum is illegal behavior. Sema's comment gives the reason for an instruction: an optimization pass
may later find the operand comptime-known and drop the `tag_name`.

```zig
@tagName(@as(enum { red, green }, .green))
```

## Related

- [`is_named_enum_value`](is_named_enum_value.md) -- the check before it.
- [`error_name`](error_name.md) -- the same for an error.
- [`get_union_tag`](get_union_tag.md) -- the tag of a union, which `@tagName` names.
