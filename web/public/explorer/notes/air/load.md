# `load` -- **Load**

> Read a value from a pointer. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L595).
The name is LLVM's for the same operation, its
[`load`](https://releases.llvm.org/23.1.0/docs/LangRef.html#i-load) instruction.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L31350)
emits it wherever a runtime pointer is dereferenced: `p.*`, and every runtime read of a `var`,
whose value lives behind the pointer an [`alloc`](alloc.md) returns.

The type is the loaded value's type, the pointer's child type. The Legalize feature
[`expand_packed_load`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L195)
replaces a load through a packed pointer with a non-packed `load`, a [`shr`](shr.md) and a
[`trunc`](trunc.md).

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

Each `load` returns what the memory contains at that point: 1 before the `store` of 42, 42 after
it. At compile time a read of a `var` yields its current value:

```zig
blk: { var x: u8 = 1; x += 41; break :blk x; }
```

## Related

- [`store`](store.md) -- writes a value through a pointer.
- [`alloc`](alloc.md) -- reserves the stack memory a local variable's pointer addresses.
- [`atomic_load`](atomic_load.md) -- the atomic read.
- [`ret_load`](ret_load.md) -- a load and a return in one.
