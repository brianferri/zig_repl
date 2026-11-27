# `vpmovzxdq` -- **V**EX-Encoded **P**acked **Mov**e With **Z**ero E**x**tend, **D**word to **Q**word

[PMOVZX -- Packed Move With Zero Extend](sdm/pmovzx.md)

| Opcode                       | Instruction                         | CPUID                             | Description                                                                                                                 |
| ---------------------------- | ----------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F 38.WIG 35 /r` | `VPMOVZXDQ xmm1, xmm2/m64`          | AVX                               | Zero extend 2 packed 32-bit integers in the low 8 bytes of xmm2/m64 to 2 packed 64-bit integers in xmm1.                    |
| `VEX.256.66.0F38.WIG 35 /r`  | `VPMOVZXDQ ymm1, xmm2/m128`         | AVX2                              | Zero extend 4 packed 32-bit integers in xmm2/m128 to 4 packed 64-bit integers in ymm1.                                      |
| `EVEX.128.66.0F38.W0 35 /r`  | `VPMOVZXDQ xmm1 {k1}{z}, xmm2/m64`  | (AVX512VL AND AVX512F) OR AVX10.1 | Zero extend 2 packed 32-bit integers in the low 8 bytes of xmm2/m64 to 2 packed 64-bit integers in xmm1 using writemask k1. |
| `EVEX.256.66.0F38.W0 35 /r`  | `VPMOVZXDQ ymm1 {k1}{z}, xmm2/m128` | (AVX512VL AND AVX512F) OR AVX10.1 | Zero extend 4 packed 32-bit integers in xmm2/m128 to 4 packed 64-bit integers in ymm1 using writemask k1.                   |
| `EVEX.512.66.0F38.W0 35 /r`  | `VPMOVZXDQ zmm1 {k1}{z}, ymm2/m256` | AVX512F OR AVX10.1                | Zero extend 8 packed 32-bit integers in ymm2/m256 to 8 packed 64-bit integers in zmm1 using writemask k1.                   |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `DQ` is the element pair the entry's Operation spells out in
`Packed_Zero_Extend_DWORD_to_QWORD`.

For `vpmovzxdq ymm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2                                                    00000001    ffffffff    7fffffff    80000000
    ------------------------------------------------------------------------------------------------
ymm1        0000000000000001        00000000ffffffff        000000007fffffff        0000000080000000
```

All 4 doublewords of xmm2 widen, each filling a quadword of ymm1 with zeros above it: 80000000
becomes 0000000080000000, a positive number, and 7fffffff becomes 000000007fffffff.

## Related

- [`pmovzxdq`](pmovzxdq.md) -- the legacy SSE4.1 form.
- [`vpmovsxdq`](vpmovsxdq.md) -- sign extends.
- [`vpmovzxwq`](vpmovzxwq.md) -- zero extends words to quadwords.
