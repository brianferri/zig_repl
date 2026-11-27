# `select` -- **Select**

> Constructs a vector element-wise from `a` or `b` based on `pred`. Uses the `pl_op` field with
> `pred` as operand, and payload `Bin`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L804).
The name is the builtin's, [`@select`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5473),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23680)
turns into this one for runtime operands; LLVM's
[`select`](https://releases.llvm.org/23.1.0/docs/LangRef.html#i-select) has the same name.

The langref: "If `pred[i]` is `true`, the corresponding element in the result will be `a[i]` and
otherwise `b[i]`." The Legalize feature `scalarize_select` rewrites it to handle one element at a
time. For the example below, lane 0 on the right:

```
lane         2      1      0
pred      true  false   true
a            3      2      1
b            9      8      7
       ---------------------
result       3      8      1
```

Lanes 0 and 2 take `a`'s element; lane 1, where `pred` is `false`, takes `b`'s.

```zig
@select(u8, [3]bool{ true, false, true }, [3]u8{ 1, 2, 3 }, [3]u8{ 7, 8, 9 })
```

## Related

- [`shuffle_two`](shuffle_two.md) -- picks elements from two vectors by a comptime mask.
- [`cmp_vector`](cmp_vector.md) -- produces the `bool` vector it selects by.
- [`cond_br`](cond_br.md) -- the scalar choice, as control flow.
