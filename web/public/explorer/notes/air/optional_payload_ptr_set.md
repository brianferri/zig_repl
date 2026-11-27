# `optional_payload_ptr_set` -- **Optional** **Payload** **P**oin**t**e**r**, **Set**

> *?T => *T. Sets the value to non-null with an undefined payload value. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L663).
The name is [`optional_payload_ptr`](optional_payload_ptr.md) plus `set`, for the non-null state it
sets.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L8031)
emits it when a struct or array literal initializes an optional in place: the literal's fields go
through the returned pointer.

The optional becomes non-null first, and the stores that follow fill in its payload:

```zig
blk: { var o: ?[2]u8 = null; o = .{ 1, 2 }; break :blk o; }
```

## Related

- [`optional_payload_ptr`](optional_payload_ptr.md) -- the pointer to the payload of an optional
  already non-null.
- [`errunion_payload_ptr_set`](errunion_payload_ptr_set.md) -- the same for an error union.
- [`wrap_optional`](wrap_optional.md) -- builds an optional value from a payload.
