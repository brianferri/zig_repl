# `alloc` -- **Alloc**ate

> Allocates stack local memory. Uses the `ty` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L230).
The doc comment's verb gives the name: it allocates.

The result is a pointer to the new memory; its type is the `ty` field. A local `var` with a type
annotation becomes the ZIR instruction `alloc_mut`, which
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L3808)
analyzes into this one. A `var` whose type comes from its initializer starts as `inferred_alloc`,
and Sema
[turns it into an `alloc`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L3928)
once the stores have fixed its type. Inside an inlined call,
[the return value gets an `alloc`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L3079)
in place of `ret_ptr`.

For a function whose body is `var x: u8 = 1; x += 41; return x;`, as the explorer lowers it
(ReleaseSmall, so runtime safety is off), with the debug-info instructions left out and `?`
marking memory nothing has written yet:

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

`x` lives in the memory `%1` addresses: every write to `x` is a `store` through `%1`, and every
read a `load`.

## Related

- [`store`](store.md), [`load`](load.md) -- write and read the memory it allocates.
- [`inferred_alloc`](inferred_alloc.md) -- the placeholder for a local whose type comes from its
  initializer.
- [`ret_ptr`](ret_ptr.md) -- the pointer to a function's result.
- [`dbg_var_ptr`](dbg_var_ptr.md) -- names the local for debug info.
