# `vpmaxub` -- **V**EX-Encoded **P**acked **Max**imum of **U**nsigned **B**yte Integers

[PMAXUB/PMAXUW -- Maximum of Packed Unsigned Integers](sdm/pmaxub.md)

## Opcodes

| Opcode                     | Instruction                            | CPUID                              | Description                                                                                                             |
| -------------------------- | -------------------------------------- | ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F DE /r`      | `VPMAXUB xmm1, xmm2, xmm3/m128`        | AVX                                | Compare packed unsigned byte integers in xmm2 and xmm3/m128 and store packed maximum values in xmm1.                    |
| `VEX.256.66.0F DE /r`      | `VPMAXUB ymm1, ymm2, ymm3/m256`        | AVX2                               | Compare packed unsigned byte integers in ymm2 and ymm3/m256 and store packed maximum values in ymm1.                    |
| `EVEX.128.66.0F.WIG DE /r` | `VPMAXUB xmm1{k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed unsigned byte integers in xmm2 and xmm3/m128 and store packed maximum values in xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG DE /r` | `VPMAXUB ymm1{k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed unsigned byte integers in ymm2 and ymm3/m256 and store packed maximum values in ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG DE /r` | `VPMAXUB zmm1{k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Compare packed unsigned byte integers in zmm2 and zmm3/m512 and store packed maximum values in zmm1 under writemask k1. |

The entry title names the instruction ("Maximum of Packed Unsigned Integers", reordered here to
follow the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present
all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `B` comes from the rows' description: "Compare packed unsigned byte
integers".

For `vpmaxub xmm1, xmm2, xmm3`, byte 0 on the right, values read as unsigned; the bytes are the
ones in the [`vpmaxsb`](vpmaxsb.md) figure:

```
xmm2      8    7    6    5    4    3    2    1    3  246   10    0  127  128    5  255
xmm3      1    2    3    4    5    6    7    8    3  236   20    0  128  127  251    1
      --------------------------------------------------------------------------------
xmm1      8    7    6    5    5    6    7    8    3  246   20    0  128  128  251  255
```

Byte 0 picks 255, the byte `vpmaxsb` reads as -1 and passes over; byte 1 picks 251, which is -5.

## Related

- [`pmaxub`](pmaxub.md) -- the legacy form.
- [`vpmaxuw`](vpmaxuw.md), [`vpmaxud`](vpmaxud.md) -- the maximum of wider unsigned elements.
- [`vpmaxsb`](vpmaxsb.md) -- the signed counterpart.
- [`vpminub`](vpminub.md) -- the minimum.
