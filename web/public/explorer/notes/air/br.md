# `br` -- **Br**anch

> Return from a block with a result. Result type is always noreturn; no instructions in a block
> follow this one. Uses the `br` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L357).
The name follows LLVM's [`br`](https://releases.llvm.org/23.1.0/docs/LangRef.html#br-instruction),
whose unconditional form transfers control to another basic block.

The `br` field contains the target `block` and the operand that becomes the block's result. A
`break` out of a labeled block, a loop or an `if` branch is the ZIR instruction `break`, which
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5723)
analyzes into a `br` to the AIR block of the matching label. The block's result type comes from
the peer types of every `br` operand that targets it.

For a function of a `u32` parameter `x`, `%0`, whose body is
`const y = blk: { if (x > 10) break :blk x - 10; break :blk x + 1; }; return y;`,
as the explorer lowers it, with the debug-info instructions left out:

```
%2 = block(u32, ...)
  %4!= block(void, ...)
    %5 = cmp_gt(%0, <u32, 10>)
    %10!= cond_br(%5!, ...)
      then:
        %7 = sub(%0!, <u32, 10>)
        %8!= br(%2, %7!)             -> leaves %2 with x - 10
      else:
        %9!= br(%4, @.void_value)    -> leaves %4
  %12 = add(%0!, <u32, 1>)           <- after %4
  %13!= br(%2, %12!)                 -> leaves %2 with x + 1
%16!= ret(%2!)                       <- after %2
```

`%2` is `blk` and `%4` is the block AstGen wraps the `if` in. The `br` in the then body leaves
both at once. In a comptime scope, a `break` ends evaluation of the block with its value:

```zig
blk: { break :blk @as(u32, 1) + 2; }
```

## Related

- [`block`](block.md) -- the block it leaves.
- [`repeat`](repeat.md) -- goes back to the start of a loop.
- [`cond_br`](cond_br.md) -- the conditional branch.
