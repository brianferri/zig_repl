# `unwrap_errunion_payload_ptr` -- **Unwrap** **Err**or **Union** **Payload** **P**oin**t**e**r**

> *(E!T) -> *T. If the value is an error, illegal behavior. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L675).
The name is [`unwrap_errunion_payload`](unwrap_errunion_payload.md) plus `ptr`: a pointer to the
payload, from a pointer to the error union.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L8236)
emits it for a capture by pointer, `|*p|`, of an `if` or `while` on an error union, for a `catch`
whose result is used by reference, and for the non-error prongs of a `switch` that captures by
pointer.

The result points into the error union, so a write through it changes the payload:

```zig
blk: { var r: anyerror!u8 = 5; const p = &(r catch unreachable); p.* += 1; break :blk r; }
```

## Related

- [`unwrap_errunion_payload`](unwrap_errunion_payload.md) -- the same on an error union value.
- [`errunion_payload_ptr_set`](errunion_payload_ptr_set.md) -- also clears the error.
- [`try_ptr`](try_ptr.md) -- tests and unwraps through a pointer in one instruction.
- [`optional_payload_ptr`](optional_payload_ptr.md) -- the same for an optional.
