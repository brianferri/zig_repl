# `ptr_sub` -- **P**oin**t**e**r** **Sub**traction

> Subtract an offset, in element type units, from a pointer, returning a new pointer. Element type
> may not be zero bits. Wrapping is illegal behavior. If the newly computed address is outside the
> provenance of the operand, the result is undefined. Uses the `ty_pl` field. Payload is `Bin`.
> The lhs is the pointer, rhs is the offset. Result type is the same as lhs. The operand type's
> pointer size may be `.slice`, `.many`, or `.c`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L195).
The compiler doesn't spell the name out; the doc comment subtracts an offset from a pointer, and
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15136)
emits it for `-` between a many-item or C pointer and an integer.

[`analyzePtrArithmetic`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15237)
coerces the offset to `usize` and computes a comptime-known pointer and offset itself. The
difference of two pointers is a separate case:
[Sema lowers it](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15125)
to `int_from_ptr` on both, a
`sub_wrap`, and a `div_exact` by the element size, giving a `usize` count of elements.

For `(p + 2) - p` over the `[3]u16` of the second example below, byte 0 on the right:

```
byte    5   4   3   2   1   0
      [ a[2] ][ a[1] ][ a[0] ]
      [  30  ][  20  ][  10  ]
            ^ p + 2         ^ p
```

The two addresses are 4 bytes apart; the explorer shows `sub_wrap` on the two `int_from_ptr`
results and `div_exact(%6!, <usize, 2>)`, so the difference is 4 / 2 = 2 elements.

```zig
blk: { const a = [_]u8{ 10, 20, 30 }; const p: [*]const u8 = &a; break :blk (p + 2 - 1)[0]; }
```

```zig
blk: { const a = [_]u16{ 10, 20, 30 }; const p: [*]const u16 = &a; break :blk (p + 2) - p; }
```

## Related

- [`ptr_add`](ptr_add.md) -- adds an offset to a pointer.
- [`div_exact`](div_exact.md), [`sub_wrap`](sub_wrap.md) -- what the difference of two pointers
  lowers to.
