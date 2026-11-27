# `pext` -- **P**arallel Bits **Ext**ract

[PEXT -- Parallel Bits Extract](sdm/pext.md)

## Opcodes

| Opcode                    | Instruction              | CPUID | Description                                                                        |
| ------------------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------- |
| `VEX.LZ.F3.0F38.W0 F5 /r` | `PEXT r32a, r32b, r/m32` | BMI2  | Parallel extract of bits from r32b using mask in r/m32, result is written to r32a. |
| `VEX.LZ.F3.0F38.W1 F5 /r` | `PEXT r64a, r64b, r/m64` | BMI2  | Parallel extract of bits from r64b using mask in r/m64, result is written to r64a. |

For `pext eax, ebx, ecx` with `ebx = 0xe6` and the mask `ecx = 0xb2`:

```
bit                       31-8   7   6   5   4   3   2   1   0
ebx (source)          0x000000   1   1   1   0   0   1   1   0
ecx (mask)            0x000000   1   0   1   1   0   0   1   0
                ----------------------------------------------
pext eax, ebx, ecx    0x000000   0   0   0   0   1   1   0   1
```

The mask sets bits 1, 4, 5 and 7. Those bits of `ebx`, 1, 0, 1 and 1, gather in order into bits 0
to 3 and every other bit is 0: `eax` is 0x0d.

## Related

- [`pdep`](pdep.md) -- the inverse: scatters the low bits to the masked positions.
- [`bextr`](bextr.md) -- extracts one contiguous field.
