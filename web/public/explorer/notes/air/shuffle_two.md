# `shuffle_two` -- **Shuffle** **Two** vectors

> Constructs a vector by selecting elements from two vectors based on a mask. Each mask element is
> either an index into one of the vectors, or "undef". Uses the `ty_pl` field, where the payload
> index points to: 1. mask_elem: ShuffleOneMask // for each `mask_len`, which comes from
> `ty_pl.ty` 2. operand_a: Ref // guaranteed not to be an interned value 3. operand_b: Ref //
> guaranteed not to be an interned value See `unwrapShuffleTwo` for a way to load this tag's
> data..

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L801).
The name is the builtin [`@shuffle`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5588)
with two runtime vectors. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23534)
emits it when the mask selects from both vectors and both are runtime-known.

In the builtin's mask, a non-negative index selects from the first vector and a negative one, `~i`,
selects element `i` of the second. When only one vector is runtime-known, Sema emits
[`shuffle_one`](shuffle_one.md). For the example below, lane 0 on the right:

```
lane        3     2     1     0
a                       2     1
b                       4     3
mask       -2     1    -1     0
picks    b[1]  a[1]  b[0]  a[0]
       ------------------------
result      4     2     3     1
```

-1 is `~0` and -2 is `~1`, so those lanes take elements 0 and 1 of `b`: the result interleaves
the two vectors.

```zig
@shuffle(u8, @Vector(2, u8){ 1, 2 }, @Vector(2, u8){ 3, 4 }, [4]i32{ 0, -1, 1, -2 })
```

## Related

- [`shuffle_one`](shuffle_one.md) -- selects from one runtime vector.
- [`select`](select.md) -- picks each element from one of two vectors by a `bool` vector.
