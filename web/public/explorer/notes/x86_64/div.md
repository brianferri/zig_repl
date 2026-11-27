# `div` -- Unsigned **Div**ide

[DIV -- Unsigned Divide](sdm/div.md)

## Opcodes

| Opcode          | Instruction | Description                                                                                |
| --------------- | ----------- | ------------------------------------------------------------------------------------------ |
| `F6 /6`         | `DIV r/m8`  | Unsigned divide AX by r/m8, with result stored in AL := Quotient, AH := Remainder.         |
| `F7 /6`         | `DIV r/m16` | Unsigned divide DX:AX by r/m16, with result stored in AX := Quotient, DX := Remainder.     |
| `F7 /6`         | `DIV r/m32` | Unsigned divide EDX:EAX by r/m32, with result stored in EAX := Quotient, EDX := Remainder. |
| `REX.W + F7 /6` | `DIV r/m64` | Unsigned divide RDX:RAX by r/m64, with result stored in RAX := Quotient, RDX := Remainder. |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit form carries that note in the SDM.

One instruction yields both the quotient and the remainder, the values Zig's `/` and `%` return
for unsigned integers. The entry adds that "Overflow is indicated with the #DE (divide error)
exception".

```zig
.{ @as(u8, 200) / 7, @as(u8, 200) % 7 }
```

For `div cl` with the example's dividend 200 in `ax` and divisor 7 in `cl`:

```
                     ah     al
ax = 200           0x00   0xc8
cl = 7
            ------------------
div cl             0x04   0x1c
```

The quotient, 28 = 0x1c, lands in `al` and the remainder, 4, in `ah`.

## Related

- [`idiv`](idiv.md) -- the signed counterpart.
- [`mul`](mul.md) -- multiplies unsigned integers.
- [`divss`](divss.md), [`divsd`](divsd.md) -- divide floating-point values.
