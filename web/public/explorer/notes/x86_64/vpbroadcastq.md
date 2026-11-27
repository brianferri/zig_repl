# `vpbroadcastq` -- **V**EX **P**acked Integer **Broadcast**, **Q**word

[VPBROADCAST -- Load Integer and Broadcast](sdm/vpbroadcast.md)

[VPBROADCASTB/W/D/Q -- Load With Broadcast Integer Data From General Purpose
Register](sdm/vpbroadcastb.md)

## Opcodes

| Opcode                      | Instruction                           | CPUID                             | Description                                                                                              |
| --------------------------- | ------------------------------------- | --------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 59 /r`  | `VPBROADCASTQ xmm1, xmm2/m64`         | AVX2                              | Broadcast a qword element in source operand to two locations in xmm1.                                    |
| `VEX.256.66.0F38.W0 59 /r`  | `VPBROADCASTQ ymm1, xmm2/m64`         | AVX2                              | Broadcast a qword element in source operand to four locations in ymm1.                                   |
| `EVEX.128.66.0F38.W1 59 /r` | `VPBROADCASTQ xmm1 {k1}{z}, xmm2/m64` | (AVX512VL AND AVX512F) OR AVX10.1 | Broadcast a qword element in source operand to locations in xmm1 subject to writemask k1.                |
| `EVEX.256.66.0F38.W1 59 /r` | `VPBROADCASTQ ymm1 {k1}{z}, xmm2/m64` | (AVX512VL AND AVX512F) OR AVX10.1 | Broadcast a qword element in source operand to locations in ymm1 subject to writemask k1.                |
| `EVEX.512.66.0F38.W1 59 /r` | `VPBROADCASTQ zmm1 {k1}{z}, xmm2/m64` | AVX512F OR AVX10.1                | Broadcast a qword element in source operand to locations in zmm1 subject to writemask k1.                |
| `EVEX.128.66.0F38.W1 7C /r` | `VPBROADCASTQ xmm1 {k1}{z}, r64`      | (AVX512VL AND AVX512F) OR AVX10.1 | Broadcast a 64-bit value from a GPR to all quadwords in the 128-bit destination subject to writemask k1. |
| `EVEX.256.66.0F38.W1 7C /r` | `VPBROADCASTQ ymm1 {k1}{z}, r64`      | (AVX512VL AND AVX512F) OR AVX10.1 | Broadcast a 64-bit value from a GPR to all quadwords in the 256-bit destination subject to writemask k1. |
| `EVEX.512.66.0F38.W1 7C /r` | `VPBROADCASTQ zmm1 {k1}{z}, r64`      | AVX512F OR AVX10.1                | Broadcast a 64-bit value from a GPR to all quadwords in the 512-bit destination subject to writemask k1. |

> EVEX.W in non-64 bit is ignored; the instruction behaves as if the W0 version is used.

The general-purpose register forms carry that note in the SDM.

The entry title gives Load Integer and Broadcast; the SDM doesn't spell out the P, which its
packed-integer instructions carry (Packed Shuffle Bytes, Packed Absolute Value). The `V` stands for
the VEX prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is usually
prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vpbroadcastq ymm1, xmm2`, quadword 0 on the right, the low quadword of `xmm2` fills all
four:

```
quadword       3   2   1   0
xmm2                  a1  a0
            ----------------
ymm1          a0  a0  a0  a0
```

## Related

- [`vpbroadcastb`](vpbroadcastb.md), [`vpbroadcastw`](vpbroadcastw.md),
  [`vpbroadcastd`](vpbroadcastd.md) -- the byte, word and doubleword versions.
- [`vbroadcastsd`](vbroadcastsd.md) -- broadcasts a double precision element.
- [`vbroadcasti128`](vbroadcasti128.md) -- broadcasts 128 bits.
