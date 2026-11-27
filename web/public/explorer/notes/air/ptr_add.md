# `ptr_add` -- **P**oin**t**e**r** **Add**ition

> Add an offset, in element type units, to a pointer, returning a new pointer. Element type may
> not be zero bits. Wrapping is illegal behavior. If the newly computed address is outside the
> provenance of the operand, the result is undefined. Uses the `ty_pl` field. Payload is `Bin`.
> The lhs is the pointer, rhs is the offset. Result type is the same as lhs. The operand type's
> pointer size may be `.slice`, `.many`, or `.c`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L185).
The compiler doesn't spell the name out; the doc comment adds an offset to a pointer, and
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15135)
emits it for `+` between a many-item or C pointer and an integer.

[`analyzePtrArithmetic`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15237)
coerces the offset to `usize` and computes a comptime-known pointer and offset itself. When the
element type has one possible value, the result is the pointer unchanged. Slicing
[adds the start index](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L31794)
to the base pointer with it as well.

The offset counts elements. For the example below, index 0 on the right:

```
index      2     1     0
a         30    20    10
           ^ p + 2     ^ p
```

`p + 2` points two elements past `p`, at 30:

```zig
blk: { const a = [_]u8{ 10, 20, 30 }; const p: [*]const u8 = &a; break :blk (p + 2)[0]; }
```

## Related

- [`ptr_sub`](ptr_sub.md) -- subtracts an offset from a pointer.
- [`ptr_elem_ptr`](ptr_elem_ptr.md) -- the address of an element by index.
- [`int_from_ptr`](int_from_ptr.md) -- the address as an integer.
