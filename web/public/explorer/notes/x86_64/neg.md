# `neg` -- Two's Complement **Neg**ation

[NEG -- Two's Complement Negation](sdm/neg.md)

## Opcodes

| Opcode          | Instruction | Description                    |
| --------------- | ----------- | ------------------------------ |
| `F6 /3`         | `NEG r/m8`  | Two's complement negate r/m8.  |
| `F7 /3`         | `NEG r/m16` | Two's complement negate r/m16. |
| `F7 /3`         | `NEG r/m32` | Two's complement negate r/m32. |
| `REX.W + F7 /3` | `NEG r/m64` | Two's complement negate r/m64. |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The `r/m8` row carries that note in the SDM.

Subtracting from 0 wraps the way `-%` does, so negating 1 in a byte gives `0xff`:

```zig
-%@as(u8, 1) == 0xff
```

For `neg al` with the example's `al = 1`, subtracted from 0 a bit at a time from bit 0:

```
bit              8   7   6   5   4   3   2   1   0
borrow           1   1   1   1   1   1   1   1
0                    0   0   0   0   0   0   0   0
al = 1               0   0   0   0   0   0   0   1
          ----------------------------------------
0 - al               1   1   1   1   1   1   1   1
```

Every bit borrows from the one above it. The borrow out of bit 7 is the CF the entry sets for any
nonzero source.

## Related

- [`not`](not.md) -- the one's complement, which flips every bit.
- [`sub`](sub.md) -- subtracts one operand from another.
