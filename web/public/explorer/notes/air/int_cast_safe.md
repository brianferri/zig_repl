# `int_cast_safe` -- **Int**eger **Cast**, **Safe**

> Like `int_cast`, but includes two safety checks: * triggers a safety panic if the cast truncates
> bits * triggers a safety panic if the destination type is an exhaustive enum and the operand is
> not a valid value of this type; i.e. equivalent to a safety check based on `.is_named_enum_value`

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L650).
The name is [`int_cast`](int_cast.md) plus `safe`, the suffix of the tags Sema picks when runtime
safety is on. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L9369)
emits it for a runtime [`@intCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5164)
when the block wants safety, and for `@enumFromInt` ([Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L7948)).

A failing check is [Cast Truncates Data](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6245)
or [Invalid Enum Cast](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6398).
The Legalize feature [`expand_int_cast_safe`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L166)
replaces it with an explicit check that calls the panic function on failure. At compile time the
same check is a compile error:

```zig
@as(u8, @intCast(@as(u32, 300)))
```

## Related

- [`int_cast`](int_cast.md) -- the unchecked cast.
- [`is_named_enum_value`](is_named_enum_value.md) -- the enum check on its own.
- [`int_from_float_safe`](int_from_float_safe.md) -- the checked float to integer conversion.
