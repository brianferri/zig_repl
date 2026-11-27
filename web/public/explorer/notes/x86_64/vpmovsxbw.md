# `vpmovsxbw` -- **V**EX-Encoded **P**acked **Mov**e With **S**ign E**x**tend, **B**yte to **W**ord

[PMOVSX -- Packed Move With Sign Extend](sdm/pmovsx.md)

| Opcode                       | Instruction                         | CPUID                              | Description                                                                                                                     |
| ---------------------------- | ----------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 20 /r`  | `VPMOVSXBW xmm1, xmm2/m64`          | AVX                                | Sign extend 8 packed 8-bit integers in the low 8 bytes of xmm2/m64 to 8 packed 16-bit integers in xmm1.                         |
| `VEX.256.66.0F38.WIG 20 /r`  | `VPMOVSXBW ymm1, xmm2/m128`         | AVX2                               | Sign extend 16 packed 8-bit integers in xmm2/m128 to 16 packed 16-bit integers in ymm1.                                         |
| `EVEX.128.66.0F38.WIG 20 /r` | `VPMOVSXBW xmm1 {k1}{z}, xmm2/m64`  | (AVX512VL AND AVX512BW) OR AVX10.1 | Sign extend 8 packed 8-bit integers in the low 8 bytes of xmm2/m64 to 8 packed 16-bit integers in xmm1 subject to writemask k1. |
| `EVEX.256.66.0F38.WIG 20 /r` | `VPMOVSXBW ymm1 {k1}{z}, xmm2/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Sign extend 16 packed 8-bit integers in xmm2/m128 to 16 packed 16-bit integers in ymm1 subject to writemask k1.                 |
| `EVEX.512.66.0F38.WIG 20 /r` | `VPMOVSXBW zmm1 {k1}{z}, ymm2/m256` | AVX512BW OR AVX10.1                | Sign extend 32 packed 8-bit integers in ymm2/m256 to 32 packed 16-bit integers in zmm1 subject to writemask k1.                 |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `BW` is the element pair the entry's Operation spells out in
`Packed_Sign_Extend_BYTE_to_WORD`.

For `vpmovsxbw ymm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2                                                 11 22 33 44 55 66 77 88 05 9c 40 fe 01 ff 7f 80
    ------------------------------------------------------------------------------------------------
ymm1  0011  0022  0033  0044  0055  0066  0077  ff88  0005  ff9c  0040  fffe  0001  ffff  007f  ff80
```

All 16 bytes of xmm2 widen, each filling a word of ymm1 with copies of its top bit above it: 80
becomes ff80, the same negative number, and 7f becomes 007f.

## Related

- [`pmovsxbw`](pmovsxbw.md) -- the legacy SSE4.1 form.
- [`vpmovzxbw`](vpmovzxbw.md) -- zero extends.
- [`vpmovsxbd`](vpmovsxbd.md), [`vpmovsxbq`](vpmovsxbq.md) -- sign extend bytes to wider elements.
- [`vpmovsxwd`](vpmovsxwd.md) -- sign extends words to doublewords.
