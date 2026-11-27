# `not` -- **Not**

> Boolean or binary NOT. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L286).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `~` Bitwise Not and `!` Boolean Not; this tag covers both.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13363)
emits it for `~` on an integer or `bool`, flipping every bit, and
[for `!`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L17455)
on a `bool`. Comparing a runtime `bool` with a comptime-known one
[also lowers to `not`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15855)
or to the operand itself: `x == false` and `x != true` become `not(x)`.

For `~0b1100` on a `u8`:

```
bit            7   6   5   4   3   2   1   0
a = 0b1100     0   0   0   0   1   1   0   0
            --------------------------------
~a = 243       1   1   1   1   0   0   1   1
```

Every bit flips, the zeroes above bit 3 included, so the result depends on the type's width.

```zig
~@as(u8, 0b1100)
```

```zig
!true
```

## Related

- [`xor`](xor.md) -- `^`, which flips the bits selected by its other operand.
- [`cmp_eq`](cmp_eq.md), [`cmp_neq`](cmp_neq.md) -- comparisons with a known `bool` that become
  `not`.
