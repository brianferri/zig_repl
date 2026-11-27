# `repeat` -- **Repeat**

> Sends control flow back to the beginning of a parent `loop` body. Uses the `repeat` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L353).
It keeps the name of the ZIR instruction `repeat` that AstGen ends a loop body with.

The `repeat` field names the `loop` it goes back to. At runtime, Sema stops analyzing a loop body
at its ZIR `repeat`, and
[`zirLoop` appends the AIR `repeat`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5166)
when the analyzed body doesn't end in a `noreturn` instruction. In a comptime scope, a ZIR
`repeat` restarts the body during analysis and counts against the backward branch quota.
Legalize also emits `repeat` for the loops it builds.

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

`%32` is the last instruction of the loop body, and each pass through the then body reaches it.

## Related

- [`loop`](loop.md) -- the loop it goes back to.
- [`br`](br.md) -- leaves a block.
- [`switch_dispatch`](switch_dispatch.md) -- goes back to a `loop_switch_br`.
