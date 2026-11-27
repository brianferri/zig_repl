# `vpmovzxbq` -- **V**EX-Encoded **P**acked **Mov**e With **Z**ero E**x**tend, **B**yte to **Q**word

[PMOVZX -- Packed Move With Zero Extend](sdm/pmovzx.md)

| Opcode                       | Instruction                        | CPUID                             | Description                                                                                                                     |
| ---------------------------- | ---------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 32 /r`  | `VPMOVZXBQ xmm1, xmm2/m16`         | AVX                               | Zero extend 2 packed 8-bit integers in the low 2 bytes of xmm2/m16 to 2 packed 64-bit integers in xmm1.                         |
| `VEX.256.66.0F38.WIG 32 /r`  | `VPMOVZXBQ ymm1, xmm2/m32`         | AVX2                              | Zero extend 4 packed 8-bit integers in the low 4 bytes of xmm2/m32 to 4 packed 64-bit integers in ymm1.                         |
| `EVEX.128.66.0F38.WIG 32 /r` | `VPMOVZXBQ xmm1 {k1}{z}, xmm2/m16` | (AVX512VL AND AVX512F) OR AVX10.1 | Zero extend 2 packed 8-bit integers in the low 2 bytes of xmm2/m16 to 2 packed 64-bit integers in xmm1 subject to writemask k1. |
| `EVEX.256.66.0F38.WIG 32 /r` | `VPMOVZXBQ ymm1 {k1}{z}, xmm2/m32` | (AVX512VL AND AVX512F) OR AVX10.1 | Zero extend 4 packed 8-bit integers in the low 4 bytes of xmm2/m32 to 4 packed 64-bit integers in ymm1 subject to writemask k1. |
| `EVEX.512.66.0F38.WIG 32 /r` | `VPMOVZXBQ zmm1 {k1}{z}, xmm2/m64` | AVX512F OR AVX10.1                | Zero extend 8 packed 8-bit integers in the low 8 bytes of xmm2/m64 to 8 packed 64-bit integers in zmm1 subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `BQ` is the element pair the entry's Operation spells out in
`Packed_Zero_Extend_BYTE_to_QWORD`.

For `vpmovzxbq ymm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2                                                 11 22 33 44 55 66 77 88 05 9c 40 fe 01 ff 7f 80
    ------------------------------------------------------------------------------------------------
ymm1        0000000000000001        00000000000000ff        000000000000007f        0000000000000080
```

The low 4 bytes of xmm2 widen, each filling a quadword of ymm1 with zeros above it: 80 becomes
0000000000000080, a positive number, and 7f becomes 000000000000007f. The other 12 bytes aren't
read.

## Related

- [`pmovzxbq`](pmovzxbq.md) -- the legacy SSE4.1 form.
- [`vpmovsxbq`](vpmovsxbq.md) -- sign extends.
- [`vpmovzxbw`](vpmovzxbw.md), [`vpmovzxbd`](vpmovzxbd.md) -- zero extend bytes to narrower
  elements.
