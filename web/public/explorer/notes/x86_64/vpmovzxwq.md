# `vpmovzxwq` -- **V**EX-Encoded **P**acked **Mov**e With **Z**ero E**x**tend, **W**ord to **Q**word

[PMOVZX -- Packed Move With Zero Extend](sdm/pmovzx.md)

| Opcode                       | Instruction                         | CPUID                             | Description                                                                                                                      |
| ---------------------------- | ----------------------------------- | --------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 34 /r`  | `VPMOVZXWQ xmm1, xmm2/m32`          | AVX                               | Zero extend 2 packed 16-bit integers in the low 4 bytes of xmm2/m32 to 2 packed 64-bit integers in xmm1.                         |
| `VEX.256.66.0F38.WIG 34 /r`  | `VPMOVZXWQ ymm1, xmm2/m64`          | AVX2                              | Zero extend 4 packed 16-bit integers in the low 8 bytes of xmm2/m64 to 4 packed 64-bit integers in ymm1.                         |
| `EVEX.128.66.0F38.WIG 34 /r` | `VPMOVZXWQ xmm1 {k1}{z}, xmm2/m32`  | (AVX512VL AND AVX512F) OR AVX10.1 | Zero extend 2 packed 16-bit integers in the low 4 bytes of xmm2/m32 to 2 packed 64-bit integers in xmm1 subject to writemask k1. |
| `EVEX.256.66.0F38.WIG 34 /r` | `VPMOVZXWQ ymm1 {k1}{z}, xmm2/m64`  | (AVX512VL AND AVX512F) OR AVX10.1 | Zero extend 4 packed 16-bit integers in the low 8 bytes of xmm2/m64 to 4 packed 64-bit integers in ymm1 subject to writemask k1. |
| `EVEX.512.66.0F38.WIG 34 /r` | `VPMOVZXWQ zmm1 {k1}{z}, xmm2/m128` | AVX512F OR AVX10.1                | Zero extend 8 packed 16-bit integers in xmm2/m128 to 8 packed 64-bit integers in zmm1 subject to writemask k1.                   |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `WQ` is the element pair the entry's Operation spells out in
`Packed_Zero_Extend_WORD_to_QWORD`.

For `vpmovzxwq ymm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2                                                  0005  9c00  4000  fffe  0001  ffff  7fff  8000
    ------------------------------------------------------------------------------------------------
ymm1        0000000000000001        000000000000ffff        0000000000007fff        0000000000008000
```

The low 4 words of xmm2 widen, each filling a quadword of ymm1 with zeros above it: 8000 becomes
0000000000008000, a positive number, and 7fff becomes 0000000000007fff. The other 4 words aren't
read.

## Related

- [`pmovzxwq`](pmovzxwq.md) -- the legacy SSE4.1 form.
- [`vpmovsxwq`](vpmovsxwq.md) -- sign extends.
- [`vpmovzxwd`](vpmovzxwd.md) -- zero extends words to doublewords.
- [`vpmovzxdq`](vpmovzxdq.md) -- zero extends doublewords to quadwords.
