# `shuffle_one` -- **Shuffle** **One** vector

> Constructs a vector by selecting elements from a single vector based on a mask. Each mask element
> is either an index into the vector, or a comptime-known value, or "undef". Uses the `ty_pl`
> field, where the payload index points to: 1. mask_elem: ShuffleOneMask // for each `mask_len`,
> which comes from `ty_pl.ty` 2. operand: Ref // guaranteed not to be an interned value See
> `unwrapShuffleOne` for a way to load this tag's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L793).
The name is the builtin [`@shuffle`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5588)
with one runtime vector. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23553)
emits it when only one of the two vectors the mask selects from is runtime-known.

Mask elements that select from the comptime-known vector become those elements' values, so each
mask element is an index into the runtime vector, a value, or undefined. With both vectors
runtime-known Sema emits [`shuffle_two`](shuffle_two.md). For the example below, lane 0 on the
right:

```
lane        3     2     1     0
a          40    30    20    10
mask        0     1     2     3
       ------------------------
result     10    20    30    40
```

Result lane `i` takes the lane of `a` that `mask[i]` names: lane 0 takes lane 3, 40. At compile
time the mask reorders the elements:

```zig
@shuffle(u8, @Vector(4, u8){ 10, 20, 30, 40 }, undefined, [4]i32{ 3, 2, 1, 0 })
```

## Related

- [`shuffle_two`](shuffle_two.md) -- selects from two runtime vectors.
- [`select`](select.md) -- picks each element from one of two vectors by a `bool` vector.
- [`splat`](splat.md) -- fills a vector with one value.
