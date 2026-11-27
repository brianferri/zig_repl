# `slice` -- **Slice**

> Constructs a slice from a pointer and a length. Uses the `ty_pl` field, payload is `Bin`. lhs is
> ptr, rhs is len.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L712).
The name is the type it builds, a [slice](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2228).
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L32155)
emits it for a slicing expression `a[start..end]` on runtime operands, after computing the new
pointer and length, and for a `@ptrCast` that produces a slice.

A slice is a pointer and a length side by side; this instruction pairs the two. For `a[1..3]` in
the example below, index 0 on the right:

```
index      3     2     1     0
a          4     3     2     1
               [s.len = 2]
                       ^ s.ptr
```

`s.ptr` points at `a[1]` and `s.len` is 3 - 1 = 2, so `s[0]` is `a[1]`, 2. With both bounds
comptime-known, as here, the explorer shows an `array_to_slice` of a `*[2]u8`; a runtime start
index gives a `ptr_add` and a `slice`. At compile time the example returns `s.len` and `s[0]`:

```zig
blk: { var a = [_]u8{ 1, 2, 3, 4 }; const s: []u8 = a[1..3]; break :blk .{ s.len, s[0] }; }
```

## Related

- [`slice_ptr`](slice_ptr.md), [`slice_len`](slice_len.md) -- take a slice apart again.
- [`array_to_slice`](array_to_slice.md) -- makes a slice from a pointer to an array.
- [`slice_elem_val`](slice_elem_val.md) -- reads an element of a slice.
