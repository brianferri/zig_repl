# `bextr` -- **B**it Field **Extr**act

[BEXTR -- Bit Field Extract](sdm/bextr.md)

## Opcodes

| Opcode                 | Instruction               | CPUID | Description                                                                        |
| ---------------------- | ------------------------- | ----- | ---------------------------------------------------------------------------------- |
| `VEX.LZ.0F38.W0 F7 /r` | `BEXTR r32a, r/m32, r32b` | BMI1  | Contiguous bitwise extract from r/m32 using r32b as control; store result in r32a. |
| `VEX.LZ.0F38.W1 F7 /r` | `BEXTR r64a, r/m64, r64b` | BMI1  | Contiguous bitwise extract from r/m64 using r64b as control; store result in r64a. |

The control register holds the start bit in bits 7:0 and the length in bits 15:8, so the result is
the source shifted right by the start and masked to its low length bits.

For `bextr eax, ebx, ecx` with `ebx = 0xb6` and `ecx = 0x0403`, a start of 3 and a length of 4:

```
bit                       31-8   7   6   5   4   3   2   1   0
ebx = 0xb6            0x000000   1   0   1   1   0   1   1   0
                                   [     4 bits    ]
                ----------------------------------------------
bextr eax, ebx, ecx   0x000000   0   0   0   0   0   1   1   0
```

Bits 3 to 6 of `ebx` move down to bits 0 to 3, and the rest of `eax` is 0: `eax` is 6.

## Related

- [`bzhi`](bzhi.md) -- zeroes the bits from a position upward.
- [`shrx`](shrx.md) -- shifts right, leaving the flags unaffected.
- [`pext`](pext.md) -- extracts bits selected by a mask.
