# `union_from_enum` -- **Union** **From** **Enum**

> Cast an enum value to a tagged union, whose tag type is that enum, and which has no payload bits
> (i.e. all payloads are equivalent to `void`). Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L334).
The name and the doc comment say the same thing: a union from an enum.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L30619)
emits it when coercing a runtime enum value to a tagged union whose fields all have one possible
value: the union's layout is then only the tag, so the enum converts straight to it. A runtime
coercion from a non-exhaustive enum is a compile error. A comptime-known enum value coerces to a
comptime-known union:

```zig
@as(union(enum) { a, b }, .b)
```

## Related

- [`get_union_tag`](get_union_tag.md) -- reads the tag back out of a tagged union.
- [`union_init`](union_init.md) -- builds a union with a payload.
