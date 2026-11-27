# `try_ptr` -- **Try** through a **P**oin**t**e**r**

> Same as `try` except the operand is a pointer to an error union, and the result is a pointer to
> the payload. Result is as if `unwrap_errunion_payload_ptr` was executed on the operand. Uses the
> `ty_pl` field. Payload is `TryPtr`. See `unwrapTryPtr` for a way to load this tag's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L536).
The name is [`try`](try.md) plus `ptr`, the compiler's abbreviation for pointer. AstGen emits the
ZIR instruction `try_ptr` when the result of a [`try`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3156)
is used by reference, and [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L17923)
analyzes it into this one.

Taking the address of a `try` result reaches the payload inside the error union itself, so a write
through it changes the error union:

```zig
struct { fn f() !u8 { var r: anyerror!u8 = 7; (&(try r)).* += 1; return r; } }.f()
```

## Related

- [`try`](try.md) -- the same on an error union value.
- [`try_ptr_cold`](try_ptr_cold.md) -- the same with a cold error branch.
- [`unwrap_errunion_payload_ptr`](unwrap_errunion_payload_ptr.md) -- what the non-error path is
  equivalent to.
