# `blsmsk` -- **B**its Up to **L**owest **S**et Bit, **M**a**sk**

[BLSMSK -- Get Mask Up to Lowest Set Bit](sdm/blsmsk.md)

## Opcodes

| Opcode                 | Instruction         | CPUID | Description                                                                      |
| ---------------------- | ------------------- | ----- | -------------------------------------------------------------------------------- |
| `VEX.LZ.0F38.W0 F3 /2` | `BLSMSK r32, r/m32` | BMI1  | Set all lower bits in r32 to "1" starting from bit 0 to lowest set bit in r/m32. |
| `VEX.LZ.0F38.W1 F3 /2` | `BLSMSK r64, r/m64` | BMI1  | Set all lower bits in r64 to "1" starting from bit 0 to lowest set bit in r/m64. |

The letters follow the entry title, Get Mask Up to Lowest Set Bit, with the B of Bit first. The
Operation section computes it as `(SRC-1) XOR (SRC)`.

For `blsmsk eax, ebx` with `ebx = 0x68`:

```
bit                       31-8   7   6   5   4   3   2   1   0
ebx = 0x68            0x000000   0   1   1   0   1   0   0   0
ebx - 1               0x000000   0   1   1   0   0   1   1   1
                ----------------------------------------------
blsmsk eax, ebx       0x000000   0   0   0   0   1   1   1   1
```

Subtracting 1 clears bit 3, the lowest set bit, and sets the bits below it, so the XOR sets bits 0
to 3: `eax` is 0x0f.

## Related

- [`blsi`](blsi.md) -- leaves only the lowest set bit.
- [`blsr`](blsr.md) -- clears the lowest set bit.
- [`bzhi`](bzhi.md) -- zeroes the bits from a position upward.
