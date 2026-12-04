# `errunion_payload_ptr_set` -- **Err**or **Union** **Payload** **P**oin**t**e**r**, **Set**

> *(E!T) => *T. Sets the value to non-error with an undefined payload value. Uses the `ty_op`
> field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L681).
The name is a pointer to the payload of an error union, `errunion` being the compiler's
contraction, plus `set`, for the non-error state it sets.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L8232)
emits it when a struct or array literal initializes an error union in place: the literal's fields
go through the returned pointer.

The error union becomes a non-error first, and the stores that follow fill in its payload:

```zig
blk: { var r: anyerror!struct { a: u8 } = error.Oops; r = .{ .a = 3 }; break :blk r; }
```

## Related

- [`unwrap_errunion_payload_ptr`](unwrap_errunion_payload_ptr.md) -- the pointer to the payload of
  an error union that already contains one.
- [`optional_payload_ptr_set`](optional_payload_ptr_set.md) -- the same for an optional.
- [`wrap_errunion_payload`](wrap_errunion_payload.md) -- builds an error union value from a
  payload.
