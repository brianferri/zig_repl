# `loop` -- **Loop**

> A labeled block of code that loops forever. The body must be `noreturn`: loops occur through an
> explicit `repeat` instruction pointing back to this one. Result type is always `noreturn`; no
> instructions in a block follow this one. There is always at least one `repeat` instruction
> referencing the loop. Uses the `ty_pl` field. Payload is `Block`. See `unwrapBlock` for a way to
> load this tag's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L350).
It keeps the name of the ZIR instruction `loop`, which
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5102)
analyzes into this one.

[AstGen](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/zig/AstGen.zig#L6460)
turns a `while` or a `for` into a ZIR `loop` whose body is a block holding the condition and a
`condbr`, followed by `repeat`. The taken branch runs the loop body and breaks out of the
condition block; the other branch breaks out of the loop itself. A `for` tests its index against
the length with `cmp_lt`.

Sema puts an AIR `block` around the `loop`
([AIR expects a block outside the loop block too](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5111))
and points the ZIR loop's breaks at it, so leaving the loop is a `br` to that outer `block`. When
the analyzed body doesn't end in a `noreturn` instruction, Sema appends the `repeat`. When it
does end in one, the body can't loop, and Sema puts it into the outer block in place of a `loop`.
A loop in a comptime scope is evaluated directly.

For `while (i < n) : (i += 1) total +%= i;`, `%0` being `n` and `%2` and `%6` the `alloc`s of
`total` and `i`, as the explorer lowers it (ReleaseSmall, so runtime safety is off), with the
debug-info instructions left out:

```
%9!= block(void, ...)
  %10!= loop(noreturn, ...)
    %11!= block(void, ...)               <- %32 comes back here
      %13 = load(u32, %6)
      %14 = cmp_lt(%13!, %0)
      %31!= cond_br(%14!, ...)
        then:
          %17 = load(u32, %2)
          %18 = load(u32, %6)
          %19 = add_wrap(%17!, %18!)
          %20!= store(%2, %19!)
          %25 = load(u32, %6)
          %27 = add(%25!, <u32, 1>)
          %28!= store(%6, %27!)
          %29!= br(%11, @.void_value)    -> leaves %11, on to %32
        else:
          %30!= br(%9, @.void_value)     -> leaves %9: the loop is done
    %32!= repeat(%10)                    -> back to the start of the body, %11
%34 = load(u32, %2!)                     <- after %9
```

`%11` is the condition block, `%9` the block Sema puts around the loop. The loop body and the
continue expression `i += 1` both sit in the then body.

[Legalize](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L1103)
builds `loop`s of its own, for example when it scalarizes a vector operation one element at a
time, and `expand_loop_switch_br` turns a `loop_switch_br` into a `loop` and a `switch_br`.

## Related

- [`repeat`](repeat.md) -- goes back to the start of the loop.
- [`block`](block.md), [`br`](br.md) -- the outer block and the branch that leaves the loop.
- [`cond_br`](cond_br.md) -- tests the loop condition.
- [`loop_switch_br`](loop_switch_br.md) -- the switch branch that can dispatch back to itself.
