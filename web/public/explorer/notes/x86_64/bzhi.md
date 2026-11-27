# `bzhi` -- **B**its: **Z**ero **H**igh, Starting at **I**ndex

[BZHI -- Zero High Bits Starting with Specified Bit Position](sdm/bzhi.md)

## Opcodes

| Opcode                 | Instruction              | CPUID | Description                                                                  |
| ---------------------- | ------------------------ | ----- | ---------------------------------------------------------------------------- |
| `VEX.LZ.0F38.W0 F5 /r` | `BZHI r32a, r/m32, r32b` | BMI2  | Zero bits in r/m32 starting with the position in r32b, write result to r32a. |
| `VEX.LZ.0F38.W1 F5 /r` | `BZHI r64a, r/m64, r64b` | BMI2  | Zero bits in r/m64 starting with the position in r64b, write result to r64a. |

The entry title gives Zero High Bits, and its description calls the specified bit position the
INDEX. With an index `n` below the operand size, the result is the source's low `n` bits.

For `bzhi eax, ebx, ecx` with `ebx = 0xffffffff` and an index of `ecx = 5`:

```
bit                       31-8   7   6   5   4   3   2   1   0
ebx = 0xffffffff      0xffffff   1   1   1   1   1   1   1   1
                ----------------------------------------------
bzhi eax, ebx, ecx    0x000000   0   0   0   1   1   1   1   1
```

Bits 5 to 31 are cleared and bits 0 to 4 stay: `eax` is 0x1f.

## Related

- [`bextr`](bextr.md) -- extracts a bit field from any start.
- [`blsmsk`](blsmsk.md) -- builds a mask up to the lowest set bit.
- [`and`](and.md) -- masks with an explicit operand.
