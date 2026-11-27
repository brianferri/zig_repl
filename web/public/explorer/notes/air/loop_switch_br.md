# `loop_switch_br` -- **Loop** **Switch** **Br**anch

> Switch branch which can dispatch back to itself with a different operand. Result type is always
> noreturn; no instructions in a block follow this one. Uses the `pl_op` field. Operand is the
> condition. Payload is `SwitchBr`. See `unwrapSwitch` for a way to load this tags's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L511).
The doc comment describes a [`switch_br`](switch_br.md) that dispatches back to itself; the
compiler doesn't spell the name out further. It is the AIR of a
[labeled switch](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2716):
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L10996)
picks it over `switch_br` when the switch is labeled and some `continue :label` in its prongs
dispatches at runtime.

Each such `continue` becomes a [`switch_dispatch`](switch_dispatch.md), which runs the switch again
on a new operand. The Legalize feature
[`expand_loop_switch_br`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L219)
turns the pair into a [`loop`](loop.md) around a `switch_br`.

For
`sw: switch (start) { 0 => { n +%= 1; continue :sw 1; }, 1 => n +%= 10, else => {} }`,
`%0` being the `u8` parameter `start` and `%2` the `alloc` of a `u8` `n`, as the explorer lowers
it, with the debug-info instructions left out:

```
%6!= block(void, ...)
  %19!= loop_switch_br(%0!, ...)
    case:                                     <- the operand is 0
      %8 = load(u8, %2)
      %9 = add_wrap(%8!, @.one_u8)
      %10!= store(%2, %9!)
      %12!= switch_dispatch(%19, @.one_u8)    -> runs %19 again on 1
    case:                                     <- the operand is 1
      %14 = load(u8, %2)
      %15 = add_wrap(%14!, <u8, 10>)
      %16!= store(%2, %15!)
      %17!= br(%6, @.void_value)              -> leaves %6
    else:
      %18!= br(%6, @.void_value)              -> leaves %6
%22 = load(u8, %2!)                           <- after %6
```

Starting from 0, `n` gets 1, the dispatch runs the second case, and `n` ends at 11. At compile
time the dispatch is a jump to the matching prong:

```zig
sw: switch (@as(u8, 0)) { 0 => continue :sw 3, 3 => break :sw @as(u8, 30), else => unreachable }
```

## Related

- [`switch_dispatch`](switch_dispatch.md) -- jumps back into it with a new operand.
- [`switch_br`](switch_br.md) -- the switch that runs once.
- [`loop`](loop.md) -- what Legalize wraps the `switch_br` in when it expands the pair.
