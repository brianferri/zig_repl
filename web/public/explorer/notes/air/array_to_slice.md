# `array_to_slice` -- **Array** **to** **Slice**

> Given a pointer to an array, return a slice. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L750).
The doc comment uses the name's words. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L30401)
emits it for the [coercion](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3633)
of a runtime pointer to an array, `*[N]T`, to a slice `[]T`.

The slice's pointer is the array's address and its length is the array's length `N`, known from
the type. The Legalize feature
[`expand_array_to_slice`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L209)
replaces it with a [`ptr_cast`](ptr_cast.md) followed by a [`slice`](slice.md).

```zig
blk: { const a = [_]u8{ 1, 2, 3 }; const s: []const u8 = &a; break :blk s.len; }
```

## Related

- [`slice`](slice.md) -- builds a slice from any pointer and length.
- [`array_to_vector`](array_to_vector.md) -- the other conversion out of an array.
- [`slice_len`](slice_len.md), [`slice_ptr`](slice_ptr.md) -- take the result apart.
