# `set_union_tag` -- **Set** **Union** **Tag**

> Given a pointer to a tagged union, set its tag to the provided value. Result type is always void.
> Uses the `bin_op` field. LHS is union pointer, RHS is new tag value.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L706).
The doc comment uses the name's words. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L27309)
emits it when it initializes a field of a [tagged union](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2564)
through a pointer, as a union literal written into memory does.

The tag changes to the initialized field's; a [`struct_field_ptr`](struct_field_ptr.md) to the
field follows, and the payload is stored through it. Any other access to a field through a pointer
leaves the tag as it is and, in safe builds, checks it with a [`load`](load.md) and a
[`get_union_tag`](get_union_tag.md).

```zig
blk: { var u: union(enum) { a: u8, b: bool } = .{ .a = 1 }; u = .{ .b = true }; break :blk u; }
```

## Related

- [`get_union_tag`](get_union_tag.md) -- reads the tag of a union value.
- [`union_init`](union_init.md) -- builds a union value from a field.
- [`struct_field_ptr`](struct_field_ptr.md) -- the pointer to the payload field.
