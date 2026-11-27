# `optional_payload_ptr` -- **Optional** **Payload** **P**oin**t**e**r**

> *?T => *T. If the value is null, illegal behavior. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L660).
The name is [`optional_payload`](optional_payload.md) plus `ptr`: a pointer to the payload, from
a pointer to the optional.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L8035)
emits it for `&x.?`, an assignment to `x.?`, and a capture by pointer, `|*p|`.

The result points into the optional, so a write through it changes the optional's payload. For
`x.?` in safe builds, Sema first checks [`is_non_null_ptr`](is_non_null_ptr.md):

```zig
blk: { var o: ?u8 = 4; const p = &o.?; p.* *= 2; break :blk o; }
```

## Related

- [`optional_payload`](optional_payload.md) -- the same on an optional value.
- [`optional_payload_ptr_set`](optional_payload_ptr_set.md) -- also marks the optional non-null.
- [`unwrap_errunion_payload_ptr`](unwrap_errunion_payload_ptr.md) -- the same for an error union.
