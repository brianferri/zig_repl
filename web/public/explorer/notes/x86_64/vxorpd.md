# `vxorpd` -- **V**EX-Encoded Bitwise Logical **XOR** of **P**acked **D**ouble Precision Floating-Point Values

[XORPD -- Bitwise Logical XOR of Packed Double Precision Floating-Point Values](sdm/xorpd.md)

## Opcodes

| Opcode                    | Instruction                                    | CPUID                              | Description                                                                                                                            |
| ------------------------- | ---------------------------------------------- | ---------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 57 /r` | `VXORPD xmm1,xmm2, xmm3/m128`                  | AVX                                | Return the bitwise logical XOR of packed double precision floating-point values in xmm2 and xmm3/mem.                                  |
| `VEX.256.66.0F.WIG 57 /r` | `VXORPD ymm1, ymm2, ymm3/m256`                 | AVX                                | Return the bitwise logical XOR of packed double precision floating-point values in ymm2 and ymm3/mem.                                  |
| `EVEX.128.66.0F.W1 57 /r` | `VXORPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512DQ) OR AVX10.1 | Return the bitwise logical XOR of packed double precision floating-point values in xmm2 and xmm3/m128/m64bcst subject to writemask k1. |
| `EVEX.256.66.0F.W1 57 /r` | `VXORPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512DQ) OR AVX10.1 | Return the bitwise logical XOR of packed double precision floating-point values in ymm2 and ymm3/m256/m64bcst subject to writemask k1. |
| `EVEX.512.66.0F.W1 57 /r` | `VXORPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512DQ OR AVX10.1                | Return the bitwise logical XOR of packed double precision floating-point values in zmm2 and zmm3/m512/m64bcst subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vxorpd ymm1, ymm2, ymm3` with only the sign bit set in each lane of `ymm3`, the register rows
in hex and the `(value)` rows giving the double precision values they encode, lane 0 on the right:

```
lane                            3                 2                 1                 0
ymm2 (value)                    3              -0.5                 2              -1.5
ymm2             4008000000000000  bfe0000000000000  4000000000000000  bff8000000000000
ymm3             8000000000000000  8000000000000000  8000000000000000  8000000000000000
               ------------------------------------------------------------------------
ymm1             c008000000000000  3fe0000000000000  c000000000000000  3ff8000000000000
ymm1 (value)                   -3               0.5                -2               1.5
```

Flipping each sign bit negates every lane, and the sources stay as they were.

## Related

- [`xorpd`](xorpd.md) -- the legacy SSE2 form.
- [`vxorps`](vxorps.md) -- the single precision form.
- [`vandpd`](vandpd.md), [`vorpd`](vorpd.md) -- the bitwise AND and OR.
- [`vpxor`](vpxor.md) -- the bitwise XOR of packed integers.
