# `reduce` -- **Reduce**

> Transforms a vector into a scalar value by performing a sequential horizontal reduction of its
> elements using the specified operator. The vector element type (and hence result type) will be:
> * and, or, xor => integer or boolean * min, max, add, mul => integer or float Uses the `reduce`
> field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L780).
The name is the builtin's, [`@reduce`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5657),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L756)
turns into this one for a runtime vector; in a scope with optimized float mode, a float vector gets
[`reduce_optimized`](reduce_optimized.md).

Sema also emits it itself, an `.And` reduction folding a vector of comparison results into the
single `bool` of a safety check. The langref states that "`.Add` and `.Mul` reductions on integral
types are wrapping". At compile time Sema folds the elements in order, starting from element 0;
for the example below, lane 0 on the right:

```
lane                      3     2     1     0
v                         1   100   100   100
running sum, wrapped     45    44   200   100
```

Lane 2 brings the sum to 300, which wraps to 44 in a `u8`, and lane 3 adds 1 to give 45:

```zig
@reduce(.Add, @as(@Vector(4, u8), .{ 100, 100, 100, 1 }))
```

## Related

- [`reduce_optimized`](reduce_optimized.md) -- the same in optimized float mode.
- [`splat`](splat.md) -- the opposite direction, one scalar into every element.
- [`cmp_vector`](cmp_vector.md) -- produces the `bool` vectors safety checks reduce.
