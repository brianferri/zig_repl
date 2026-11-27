# `block` -- **Block**

> A block runs its body which always ends with a `noreturn` instruction, so the only way to
> proceed to the code after the `block` is to encounter a `br` that targets this `block`. If the
> `block` type is `noreturn`, then there do not exist any `br` instructions targeting this
> `block`. Uses the `ty_pl` field with payload `Block`. See `unwrapBlock` for a way to load this
> tag's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L342).
It keeps the name of the ZIR instruction `block`, which
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5190)
analyzes into this one.

A labeled block in Zig is one, and `break :label value` leaves it as a `br` carrying the result;
AstGen wraps an `if` and a loop's condition in ZIR blocks too. Sema drops the AIR `block` when it
can: when nothing targets it with a `br`, the body goes straight into the parent, and
[with a single `br` at the end](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5379)
of the body, the body goes into the parent and the result is the `br`'s operand.

For `return if (a > b) a else b;` in a function of two `u32` parameters, `%0` and `%1`, as the
explorer lowers it, with the debug-info instructions left out:

```
%3 = block(u32, ...)
  %4 = cmp_gt(%0, %1)
  %7!= cond_br(%4!, ...)
    then:
      %5!= br(%3, %0!)      -> leaves %3 with a
    else:
      %6!= br(%3, %1!)      -> leaves %3 with b
%9!= ret(%3!)               <- %3 is a or b
```

Each branch ends in a `br` to `%3`, so `%3` itself stands for the value of the `if`. A block in a
comptime scope is evaluated directly:

```zig
blk: { break :blk @as(u32, 1) + 2; }
```

## Related

- [`br`](br.md) -- leaves a block, carrying its result.
- [`loop`](loop.md) -- the body Sema wraps in a `block` for each loop.
- [`dbg_inline_block`](dbg_inline_block.md) -- the block an inlined call becomes.
- [`cond_br`](cond_br.md) -- the branch whose bodies usually end by leaving a block.
