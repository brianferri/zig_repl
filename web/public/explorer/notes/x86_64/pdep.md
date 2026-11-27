# `pdep` -- **P**arallel Bits **Dep**osit

[PDEP -- Parallel Bits Deposit](sdm/pdep.md)

## Opcodes

| Opcode                    | Instruction              | CPUID | Description                                                                        |
| ------------------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------- |
| `VEX.LZ.F2.0F38.W0 F5 /r` | `PDEP r32a, r32b, r/m32` | BMI2  | Parallel deposit of bits from r32b using mask in r/m32, result is written to r32a. |
| `VEX.LZ.F2.0F38.W1 F5 /r` | `PDEP r64a, r64b, r/m64` | BMI2  | Parallel deposit of bits from r64b using mask in r/m64, result is written to r64a. |

For `pdep eax, ebx, ecx` with `ebx = 0x0d` and the mask `ecx = 0xb2`:

```
bit                       31-8   7   6   5   4   3   2   1   0
ebx (source)          0x000000   0   0   0   0   1   1   0   1
ecx (mask)            0x000000   1   0   1   1   0   0   1   0
                ----------------------------------------------
pdep eax, ebx, ecx    0x000000   1   0   1   0   0   0   1   0
```

The mask sets bits 1, 4, 5 and 7. Bits 0 to 3 of `ebx`, 1, 0, 1 and 1, land there in order and
every other bit is 0: `eax` is 0xa2.

## Related

- [`pext`](pext.md) -- the inverse: gathers the masked bits into the low bits.
- [`bzhi`](bzhi.md), [`bextr`](bextr.md) -- work on one contiguous field.
