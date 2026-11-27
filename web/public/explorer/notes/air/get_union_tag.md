# `get_union_tag` -- **Get** **Union** **Tag**

> Given a tagged union value, get its tag value. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L709).
The doc comment uses the name's words. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L32596)
emits it when a runtime [tagged union](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2564)
is coerced to its tag enum, and to read the tag a `switch` on a tagged union branches on.

In safe builds Sema also emits it to check, before a field access, that the field is the active
one, which panics with
[Wrong Union Field Access](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6424)
when it isn't.

```zig
switch (@as(union(enum) { a: u8, b: bool }, .{ .b = true })) { .a => "a", .b => "b" }
```

## Related

- [`set_union_tag`](set_union_tag.md) -- sets the tag through a pointer.
- [`switch_br`](switch_br.md) -- branches on the tag it reads.
- [`union_init`](union_init.md) -- builds a union value with a given active field.
