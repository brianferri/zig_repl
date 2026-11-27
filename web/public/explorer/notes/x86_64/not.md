# `not` -- One's Complement Negation, bitwise **NOT**

[NOT -- One's Complement Negation](sdm/not.md)

## Opcodes

| Opcode          | Instruction | Description                |
| --------------- | ----------- | -------------------------- |
| `F6 /2`         | `NOT r/m8`  | Reverse each bit of r/m8.  |
| `F7 /2`         | `NOT r/m16` | Reverse each bit of r/m16. |
| `F7 /2`         | `NOT r/m32` | Reverse each bit of r/m32. |
| `REX.W + F7 /2` | `NOT r/m64` | Reverse each bit of r/m64. |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The `r/m8` row carries that note in the SDM.

The mnemonic is the operation the
[SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry names, "a bitwise
NOT operation". It flips every bit, as `~` does:

```zig
~@as(u8, 0b1111_0000) == 0b0000_1111
```

## Related

- [`neg`](neg.md) -- the two's complement negation.
- [`xor`](xor.md) -- flips the bits a mask selects.
