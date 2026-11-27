# `store` -- **Store**

> Write a value to a pointer. LHS is pointer, RHS is value. Result type is always void. Uses the
> `bin_op` field. The value to store may be undefined, in which case the destination memory region
> has undefined bytes after this instruction is evaluated. In such case ignoring this instruction
> is legal lowering.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L621).
The name is LLVM's for the same operation, its
[`store`](https://releases.llvm.org/23.1.0/docs/LangRef.html#i-store) instruction.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L30056)
emits it for an assignment through a runtime pointer, `p.* = v` or `x = v` to a `var`, when
runtime safety is off; with safety on it emits [`store_safe`](store_safe.md).

The Legalize feature
[`expand_packed_store`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L199)
replaces a store through a packed pointer with a non-packed `load` and `store` around
[`bit_and`](bit_and.md), [`bit_or`](bit_or.md) and [`shl`](shl.md).

For the example below as the body of a runtime function, as the explorer lowers it (ReleaseSmall,
so runtime safety is off), with the debug-info instructions left out and `?` marking memory
nothing has written yet:

```
instruction                 x's memory  result
%1 = alloc(*u8)                      ?      &x
%2!= store(%1, @.one_u8)             1
%5 = load(u8, %1)                    1       1
%7 = add(%5!, <u8, 41>)              1      42
%8!= store(%1, %7!)                 42
%10 = load(u8, %1!)                 42      42
%12!= ret(%10!)
```

The initializer and `x += 41` are each a `store`, and the `load` after each one reads the value it
wrote. At compile time a store changes the `var`:

```zig
blk: { var x: u8 = 1; x += 41; break :blk x; }
```

## Related

- [`store_safe`](store_safe.md) -- the same, with undefined values marked.
- [`load`](load.md) -- reads a value from a pointer.
- [`alloc`](alloc.md) -- reserves the stack memory a local variable's pointer addresses.
- [`atomic_store_seq_cst`](atomic_store_seq_cst.md) and the other atomic stores.
