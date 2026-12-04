# `blsr` -- **B**it: **L**owest **S**et, **R**eset

[BLSR -- Reset Lowest Set Bit](sdm/blsr.md)

## Opcodes

| Opcode                 | Instruction       | CPUID | Description                                                                          |
| ---------------------- | ----------------- | ----- | ------------------------------------------------------------------------------------ |
| `VEX.LZ.0F38.W0 F3 /1` | `BLSR r32, r/m32` | BMI1  | Reset lowest set bit of r/m32, keep all other bits of r/m32 and write result to r32. |
| `VEX.LZ.0F38.W1 F3 /1` | `BLSR r64, r/m64` | BMI1  | Reset lowest set bit of r/m64, keep all other bits of r/m64 and write result to r64. |

The letters follow the entry title, Reset Lowest Set Bit, with the B of Bit first.

For `blsr eax, ebx` with `ebx = 0x68`, computed the way the entry's Operation section does,
`(SRC-1) bitwiseAND (SRC)`:

```
bit                       31-8   7   6   5   4   3   2   1   0
ebx = 0x68            0x000000   0   1   1   0   1   0   0   0
ebx - 1               0x000000   0   1   1   0   0   1   1   1
                ----------------------------------------------
blsr eax, ebx         0x000000   0   1   1   0   0   0   0   0
```

Subtracting 1 clears bit 3, the lowest set bit, and sets the bits below it, so the AND clears bit 3
and leaves the rest: `eax` is 0x60.

## Related

- [`blsi`](blsi.md) -- leaves only the lowest set bit.
- [`blsmsk`](blsmsk.md) -- sets every bit up to the lowest set bit.
- [`btr`](btr.md) -- resets a bit chosen by index.
