# `pmovmskb` -- **Mov**e **M**a**sk** of **B**ytes

[PMOVMSKB -- Move Byte Mask](sdm/pmovmskb.md)

## Opcodes

| Opcode        | Instruction         | CPUID | Description                                                             |
| ------------- | ------------------- | ----- | ----------------------------------------------------------------------- |
| `NP 0F D7 /r` | `PMOVMSKB reg, mm`  | SSE   | Move a byte mask of mm to reg. The upper bits of r32 or r64 are zeroed  |
| `66 0F D7 /r` | `PMOVMSKB reg, xmm` | SSE2  | Move a byte mask of xmm to reg. The upper bits of r32 or r64 are zeroed |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name reads the SDM's title, "Move Byte Mask", with "Byte" after "Mask", where the mnemonic
puts its `b`. The SDM doesn't spell out the `p` in `pmovmskb`.

For `pmovmskb eax, xmm0`, bytes in hex, byte 0 on the right, with bit i of eax under byte i:

```
xmm0    0f  f0  11  ee  55  aa  09  90  3c  c3  fe  01  7f  80  00  ff
      ----------------------------------------------------------------
eax      0   1   0   1   0   1   0   1   0   1   1   0   0   1   0   1
```

Bit i of eax is bit 7 of byte i, and bits 31:16 are zeroed: eax = 5565H.

## Related

- [`vpmovmskb`](vpmovmskb.md) -- the VEX forms.
- [`movmskps`](movmskps.md), [`movmskpd`](movmskpd.md) -- extract the sign bits of single or
  double precision values.
