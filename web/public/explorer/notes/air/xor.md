# `xor` -- Bitwise E**x**clusive **Or**

> Bitwise XOR. `^` Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L283).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `^` Bitwise Xor, and the name follows LLVM's
[`xor`](https://releases.llvm.org/23.1.0/docs/LangRef.html#xor-instruction), which "returns the
bitwise logical exclusive or of its two operands". [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1250)
analyzes the ZIR instruction `xor` that `^` produces into this one.

[`zirBitwise`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig)
accepts integer and `bool` operands after peer type resolution. Each result bit is 1 where the
operands' bits differ. For `0b1100 ^ 0b1010` on a `u8`:

```
bit            7   6   5   4   3   2   1   0
a = 0b1100     0   0   0   0   1   1   0   0
b = 0b1010     0   0   0   0   1   0   1   0
            --------------------------------
a ^ b = 6      0   0   0   0   0   1   1   0
```

Bit 3 is 1 in both, so it is 0 in the result; bits 2 and 1 differ and come out 1.

```zig
@as(u8, 0b1100) ^ 0b1010
```

## Related

- [`bit_and`](bit_and.md) -- `&`.
- [`bit_or`](bit_or.md) -- `|`.
- [`not`](not.md) -- `~`, which flips every bit.
