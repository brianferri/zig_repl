# `vpmovsxdq` -- **V**EX-Encoded **P**acked **Mov**e With **S**ign E**x**tend, **D**word to **Q**word

[PMOVSX -- Packed Move With Sign Extend](sdm/pmovsx.md)

| Opcode                      | Instruction                         | CPUID                             | Description                                                                                                                 |
| --------------------------- | ----------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 25 /r` | `VPMOVSXDQ xmm1, xmm2/m64`          | AVX                               | Sign extend 2 packed 32-bit integers in the low 8 bytes of xmm2/m64 to 2 packed 64-bit integers in xmm1.                    |
| `VEX.256.66.0F38.WIG 25 /r` | `VPMOVSXDQ ymm1, xmm2/m128`         | AVX2                              | Sign extend 4 packed 32-bit integers in xmm2/m128 to 4 packed 64-bit integers in ymm1.                                      |
| `EVEX.128.66.0F38.W0 25 /r` | `VPMOVSXDQ xmm1 {k1}{z}, xmm2/m64`  | (AVX512VL AND AVX512F) OR AVX10.1 | Sign extend 2 packed 32-bit integers in the low 8 bytes of xmm2/m64 to 2 packed 64-bit integers in xmm1 using writemask k1. |
| `EVEX.256.66.0F38.W0 25 /r` | `VPMOVSXDQ ymm1 {k1}{z}, xmm2/m128` | (AVX512VL AND AVX512F) OR AVX10.1 | Sign extend 4 packed 32-bit integers in xmm2/m128 to 4 packed 64-bit integers in ymm1 using writemask k1.                   |
| `EVEX.512.66.0F38.W0 25 /r` | `VPMOVSXDQ zmm1 {k1}{z}, ymm2/m256` | AVX512F OR AVX10.1                | Sign extend 8 packed 32-bit integers in ymm2/m256 to 8 packed 64-bit integers in zmm1 using writemask k1.                   |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `DQ` is the element pair the entry's Operation spells out in
`Packed_Sign_Extend_DWORD_to_QWORD`.

For `vpmovsxdq ymm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2                                                    00000001    ffffffff    7fffffff    80000000
    ------------------------------------------------------------------------------------------------
ymm1        0000000000000001        ffffffffffffffff        000000007fffffff        ffffffff80000000
```

All 4 doublewords of xmm2 widen, each filling a quadword of ymm1 with copies of its top bit above
it: 80000000 becomes ffffffff80000000, the same negative number, and 7fffffff becomes
000000007fffffff.

## Related

- [`pmovsxdq`](pmovsxdq.md) -- the legacy SSE4.1 form.
- [`vpmovzxdq`](vpmovzxdq.md) -- zero extends.
- [`vpmovsxwq`](vpmovsxwq.md) -- sign extends words to quadwords.
- [`movsxd`](movsxd.md) -- sign extends one doubleword in a general-purpose register.
