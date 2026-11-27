# `switch_dispatch` -- **Switch** **Dispatch**

> Dispatches back to a branch of a parent `loop_switch_br`. Result type is always noreturn; no
> instructions in a block follow this one. Uses the `br` field. `block_inst` is a `loop_switch_br`
> instruction.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L515).
The doc comment uses the name's words. It is the runtime form of `continue :label value` inside a
[labeled switch](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2716):
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L10400)
rewrites the ZIR instruction `switch_continue` into it.

Its operand is the new value to switch on, coerced to the switch's operand type. In safe builds,
when that type is an exhaustive enum and the backend supports it, Sema checks the value with
[`is_named_enum_value`](is_named_enum_value.md) before dispatching. When the switched type has
only one possible value, Sema emits a [`repeat`](repeat.md) to a [`loop`](loop.md) in its place.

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

`continue :sw 1` is `%12`: it names the switch, `%19`, and the new operand, 1. At compile time the
dispatch is a jump to the matching prong:

```zig
sw: switch (@as(u8, 0)) { 0 => continue :sw 3, 3 => break :sw @as(u8, 30), else => unreachable }
```

## Related

- [`loop_switch_br`](loop_switch_br.md) -- the switch it dispatches to.
- [`repeat`](repeat.md) -- the same jump back for a [`loop`](loop.md).
- [`br`](br.md) -- leaves a block; this one shares its data layout.
