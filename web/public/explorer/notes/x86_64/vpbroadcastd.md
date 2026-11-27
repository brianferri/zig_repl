# `vpbroadcastd` -- **V**EX **P**acked Integer **Broadcast**, **D**word

[VPBROADCAST -- Load Integer and Broadcast](sdm/vpbroadcast.md)

[VPBROADCASTB/W/D/Q -- Load With Broadcast Integer Data From General Purpose
Register](sdm/vpbroadcastb.md)

## Opcodes

| Opcode                      | Instruction                           | CPUID                             | Description                                                                                                |
| --------------------------- | ------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 58 /r`  | `VPBROADCASTD xmm1, xmm2/m32`         | AVX2                              | Broadcast a dword integer in the source operand to four locations in xmm1.                                 |
| `VEX.256.66.0F38.W0 58 /r`  | `VPBROADCASTD ymm1, xmm2/m32`         | AVX2                              | Broadcast a dword integer in the source operand to eight locations in ymm1.                                |
| `EVEX.128.66.0F38.W0 58 /r` | `VPBROADCASTD xmm1 {k1}{z}, xmm2/m32` | (AVX512VL AND AVX512F) OR AVX10.1 | Broadcast a dword integer in the source operand to locations in xmm1 subject to writemask k1.              |
| `EVEX.256.66.0F38.W0 58 /r` | `VPBROADCASTD ymm1 {k1}{z}, xmm2/m32` | (AVX512VL AND AVX512F) OR AVX10.1 | Broadcast a dword integer in the source operand to locations in ymm1 subject to writemask k1.              |
| `EVEX.512.66.0F38.W0 58 /r` | `VPBROADCASTD zmm1 {k1}{z}, xmm2/m32` | AVX512F OR AVX10.1                | Broadcast a dword integer in the source operand to locations in zmm1 subject to writemask k1.              |
| `EVEX.128.66.0F38.W0 7C /r` | `VPBROADCASTD xmm1 {k1}{z}, r32`      | (AVX512VL AND AVX512F) OR AVX10.1 | Broadcast a 32-bit value from a GPR to all doublewords in the 128-bit destination subject to writemask k1. |
| `EVEX.256.66.0F38.W0 7C /r` | `VPBROADCASTD ymm1 {k1}{z}, r32`      | (AVX512VL AND AVX512F) OR AVX10.1 | Broadcast a 32-bit value from a GPR to all doublewords in the 256-bit destination subject to writemask k1. |
| `EVEX.512.66.0F38.W0 7C /r` | `VPBROADCASTD zmm1 {k1}{z}, r32`      | AVX512F OR AVX10.1                | Broadcast a 32-bit value from a GPR to all doublewords in the 512-bit destination subject to writemask k1. |

The entry title gives Load Integer and Broadcast; the SDM doesn't spell out the P, which its
packed-integer instructions carry (Packed Shuffle Bytes, Packed Absolute Value). The `V` stands for
the VEX prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is usually
prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vpbroadcastd ymm1, xmm2`, doubleword 0 on the right, the low doubleword of `xmm2` fills all
eight:

```
dword          7   6   5   4   3   2   1   0
xmm2                          a3  a2  a1  a0
            --------------------------------
ymm1          a0  a0  a0  a0  a0  a0  a0  a0
```

The 128-bit form fills four doublewords and zeroes bits 128 and up.

## Related

- [`vpbroadcastb`](vpbroadcastb.md), [`vpbroadcastw`](vpbroadcastw.md),
  [`vpbroadcastq`](vpbroadcastq.md) -- the byte, word and quadword versions.
- [`vbroadcastss`](vbroadcastss.md) -- broadcasts a single precision element.
- [`pshufd`](pshufd.md) -- broadcasts a doubleword with an immediate of 0.
