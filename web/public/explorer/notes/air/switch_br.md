# `switch_br` -- **Switch** **Br**anch

> Switch branch. Result type is always noreturn; no instructions in a block follow this one. Uses
> the `pl_op` field. Operand is the condition. Payload is `SwitchBr`. See `unwrapSwitch` for a way
> to load this tags's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L505).
The doc comment spells the name out. A runtime [`switch`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2678)
becomes one: [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L10996)
analyzes the ZIR instruction `switch_block` into it.

The payload lists the cases, each with its items, its ranges and its body, then the else body,
plus a branch hint per case and one for the else. Control goes to the body of the case whose item
or range matches the operand, or to the else body.

For `return switch (x) { 0 => 100, 1...5 => 200, else => 300 };`, `x` being a `u8` parameter,
`%0`, as the explorer lowers it, with the debug-info instructions left out:

```
%2 = block(u32, ...)
  %6!= switch_br(%0!, ...)
    case:                        <- x is 0
      %3!= br(%2, <u32, 100>)    -> leaves %2 with 100
    case:                        <- x is in 1...5
      %4!= br(%2, <u32, 200>)    -> leaves %2 with 200
    else:
      %5!= br(%2, <u32, 300>)    -> leaves %2 with 300
%8!= ret(%2!)
```

The listing leaves out each case's items and ranges, which the payload stores. A `switch` on a
comptime-known operand picks its prong during analysis:

```zig
switch (@as(u8, 3)) { 0 => "zero", 1...5 => "small", else => "big" }
```

## Related

- [`loop_switch_br`](loop_switch_br.md) -- a switch that can dispatch back to itself.
- [`cond_br`](cond_br.md) -- the two-way branch.
- [`get_union_tag`](get_union_tag.md) -- reads the tag a switch on a tagged union branches on.
- [`block`](block.md), [`br`](br.md) -- the prongs leave the switch's block with its result.
