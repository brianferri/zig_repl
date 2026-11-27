# `vpbroadcastw` -- **V**EX **P**acked Integer **Broadcast**, **W**ord

[VPBROADCAST -- Load Integer and Broadcast](sdm/vpbroadcast.md)

[VPBROADCASTB/W/D/Q -- Load With Broadcast Integer Data From General Purpose
Register](sdm/vpbroadcastb.md)

## Opcodes

| Opcode                      | Instruction                          | CPUID                              | Description                                                                                          |
| --------------------------- | ------------------------------------ | ---------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 79 /r`  | `VPBROADCASTW xmm1, xmm2/m16`        | AVX2                               | Broadcast a word integer in the source operand to eight locations in xmm1.                           |
| `VEX.256.66.0F38.W0 79 /r`  | `VPBROADCASTW ymm1, xmm2/m16`        | AVX2                               | Broadcast a word integer in the source operand to sixteen locations in ymm1.                         |
| `EVEX.128.66.0F38.W0 79 /r` | `VPBROADCASTW xmm1{k1}{z}, xmm2/m16` | (AVX512VL AND AVX512BW) OR AVX10.1 | Broadcast a word integer in the source operand to locations in xmm1 subject to writemask k1.         |
| `EVEX.256.66.0F38.W0 79 /r` | `VPBROADCASTW ymm1{k1}{z}, xmm2/m16` | (AVX512VL AND AVX512BW) OR AVX10.1 | Broadcast a word integer in the source operand to locations in ymm1 subject to writemask k1.         |
| `EVEX.512.66.0F38.W0 79 /r` | `VPBROADCASTW zmm1{k1}{z}, xmm2/m16` | AVX512BW OR AVX10.1                | Broadcast a word integer in the source operand to 32 locations in zmm1 subject to writemask k1.      |
| `EVEX.128.66.0F38.W0 7B /r` | `VPBROADCASTW xmm1 {k1}{z}, reg`     | (AVX512VL AND AVX512BW) OR AVX10.1 | Broadcast a 16-bit value from a GPR to all words in the 128-bit destination subject to writemask k1. |
| `EVEX.256.66.0F38.W0 7B /r` | `VPBROADCASTW ymm1 {k1}{z}, reg`     | (AVX512VL AND AVX512BW) OR AVX10.1 | Broadcast a 16-bit value from a GPR to all words in the 256-bit destination subject to writemask k1. |
| `EVEX.512.66.0F38.W0 7B /r` | `VPBROADCASTW zmm1 {k1}{z}, reg`     | AVX512BW OR AVX10.1                | Broadcast a 16-bit value from a GPR to all words in the 512-bit destination subject to writemask k1. |

The entry title gives Load Integer and Broadcast; the SDM doesn't spell out the P, which its
packed-integer instructions carry (Packed Shuffle Bytes, Packed Absolute Value). The `V` stands for
the VEX prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is usually
prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vpbroadcastw ymm1, xmm2`, word 0 on the right, the low word of `xmm2` fills all 16 words:

```
word          15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
xmm2                                          a7  a6  a5  a4  a3  a2  a1  a0
            ----------------------------------------------------------------
ymm1          a0  a0  a0  a0  a0  a0  a0  a0  a0  a0  a0  a0  a0  a0  a0  a0
```

## Related

- [`vpbroadcastb`](vpbroadcastb.md), [`vpbroadcastd`](vpbroadcastd.md),
  [`vpbroadcastq`](vpbroadcastq.md) -- the byte, doubleword and quadword versions.
