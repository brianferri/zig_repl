# `vbroadcastss` -- **V**EX-Encoded **Broadcast** of a **S**calar **S**ingle Precision Floating-Point Element

[VBROADCAST -- Load with Broadcast Floating-Point Data](sdm/vbroadcast.md)

## Opcodes

| Opcode                      | Instruction                           | CPUID                             | Description                                                                                                    |
| --------------------------- | ------------------------------------- | --------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 18 /r`  | `VBROADCASTSS xmm1, m32`              | AVX                               | Broadcast single precision floating-point element in mem to four locations in xmm1.                            |
| `VEX.256.66.0F38.W0 18 /r`  | `VBROADCASTSS ymm1, m32`              | AVX                               | Broadcast single precision floating-point element in mem to eight locations in ymm1.                           |
| `VEX.128.66.0F38.W0 18/r`   | `VBROADCASTSS xmm1, xmm2`             | AVX2                              | Broadcast the low single precision floating-point element in the source operand to four locations in xmm1.     |
| `VEX.256.66.0F38.W0 18 /r`  | `VBROADCASTSS ymm1, xmm2`             | AVX2                              | Broadcast low single precision floating-point element in the source operand to eight locations in ymm1.        |
| `EVEX.128.66.0F38.W0 18 /r` | `VBROADCASTSS xmm1 {k1}{z}, xmm2/m32` | (AVX512VL AND AVX512F) OR AVX10.1 | Broadcast low single precision floating-point element in xmm2/m32 to all locations in xmm1 using writemask k1. |
| `EVEX.256.66.0F38.W0 18 /r` | `VBROADCASTSS ymm1 {k1}{z}, xmm2/m32` | (AVX512VL AND AVX512F) OR AVX10.1 | Broadcast low single precision floating-point element in xmm2/m32 to all locations in ymm1 using writemask k1. |
| `EVEX.512.66.0F38.W0 18 /r` | `VBROADCASTSS zmm1 {k1}{z}, xmm2/m32` | AVX512F OR AVX10.1                | Broadcast low single precision floating-point element in xmm2/m32 to all locations in zmm1 using writemask k1. |

The rows' descriptions name the operation, and the SDM's opcode map defines the operand type `ss` as
"Scalar element of a 128-bit single precision floating data" (Volume 2D, section A.2.2, page A-3).
The `V` stands for the VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vbroadcastss ymm1, xmm2`, lane 0 on the right, the low element of `xmm2` fills every lane:

```
lane           7   6   5   4   3   2   1   0
xmm2                          a3  a2  a1  a0
            --------------------------------
ymm1          a0  a0  a0  a0  a0  a0  a0  a0
```

The `m32` forms copy the value in memory the same way, and the 128-bit forms fill four lanes and
zero bits 128 and up.

## Related

- [`vbroadcastsd`](vbroadcastsd.md) -- broadcasts a double precision element.
- [`vbroadcastf128`](vbroadcastf128.md) -- broadcasts 128 bits.
- [`vpbroadcastd`](vpbroadcastd.md) -- broadcasts a doubleword integer.
