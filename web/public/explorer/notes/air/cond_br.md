# `cond_br` -- **Cond**itional **Br**anch

> Conditional branch. Result type is always noreturn; no instructions in a block follow this one.
> Uses the `pl_op` field. Operand is the condition. Payload is `CondBr`. See `unwrapCondBr` for a
> way to load this tags's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L499).
The doc comment spells the name out, the name LLVM gives the two-way form of its
[`br`](https://releases.llvm.org/23.1.0/docs/LangRef.html#i-br) instruction.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L17777)
analyzes the ZIR instruction `condbr` into this one; AstGen emits `condbr` for `if`, `while`,
`for`, `orelse` and `catch`.

The operand is a `bool`. The payload contains the then body, the else body and a branch hint for
each, which [`@branchHint`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4609)
sets. Sema emits `cond_br` only when the condition is runtime-known.

For `return f(x) catch 0;`, `f` returning `!u8`, as the explorer lowers it, with the debug-info
instructions left out and long types shortened to `...`:

```
%2 = block(u8, ...)
  %4 = call(..., [%0!])
  %5 = is_non_err(%4)
  %10!= cond_br(%5!, ...)
    then:                                      <- %5 is true
      %6 = unwrap_errunion_payload(u8, %4!)
      %7!= br(%2, %6!)                         -> leaves %2 with the payload
    else:                                      <- %5 is false
      %8!= unwrap_errunion_err(..., %4)
      %9!= br(%2, @.zero_u8)                   -> leaves %2 with 0
%12!= ret(%2!)
```

Both bodies end in a `br`, so nothing follows the `cond_br` inside `%2`. A condition known at
compile time picks its body during analysis:

```zig
if (2 > 1) "taken" else "not taken"
```

## Related

- [`switch_br`](switch_br.md) -- branches on any number of cases.
- [`block`](block.md), [`br`](br.md) -- the bodies usually end by leaving a block.
- [`cmp_lt`](cmp_lt.md), [`is_non_null`](is_non_null.md), [`is_non_err`](is_non_err.md) --
  produce the `bool` it branches on.
