# `bit_or` -- **Bit**wise **Or**

> Bitwise OR. `|`. Result type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L256).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `|` Bitwise Or. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1163)
analyzes the ZIR instruction `bit_or` it produces into this one.

[`zirBitwise`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig)
accepts integer and `bool` operands after peer type resolution. The keyword `or` evaluates its
right side only when the left is `false`, and is a ZIR instruction of its own, `bool_br_or`. Sema
also emits `bit_or` itself to combine two conditions of a safety check, for example in the
[division overflow check](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14489).

For `0b1100 | 0b1010` on a `u8`, bit by bit:

```
bit            7   6   5   4   3   2   1   0
a = 0b1100     0   0   0   0   1   1   0   0
b = 0b1010     0   0   0   0   1   0   1   0
            --------------------------------
a | b = 14     0   0   0   0   1   1   1   0
```

A result bit is 1 where either operand has a 1, here bits 3, 2 and 1.

```zig
@as(u8, 0b1100) | 0b1010
```

## Related

- [`bit_and`](bit_and.md) -- `&`.
- [`xor`](xor.md) -- `^`.
- [`not`](not.md) -- `~` and `!`.
