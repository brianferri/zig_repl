# `vandpd` -- **V**EX-Encoded Bitwise Logical **AND** of **P**acked **D**ouble Precision Floating-Point Values

[ANDPD -- Bitwise Logical AND of Packed Double Precision Floating-Point Values](sdm/andpd.md)

## Opcodes

| Opcode                    | Instruction                                    | CPUID                              | Description                                                                                                                            |
| ------------------------- | ---------------------------------------------- | ---------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F 54 /r`     | `VANDPD xmm1, xmm2, xmm3/m128`                 | AVX                                | Return the bitwise logical AND of packed double precision floating-point values in xmm2 and xmm3/mem.                                  |
| `VEX.256.66.0F 54 /r`     | `VANDPD ymm1, ymm2, ymm3/m256`                 | AVX                                | Return the bitwise logical AND of packed double precision floating-point values in ymm2 and ymm3/mem.                                  |
| `EVEX.128.66.0F.W1 54 /r` | `VANDPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512DQ) OR AVX10.1 | Return the bitwise logical AND of packed double precision floating-point values in xmm2 and xmm3/m128/m64bcst subject to writemask k1. |
| `EVEX.256.66.0F.W1 54 /r` | `VANDPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512DQ) OR AVX10.1 | Return the bitwise logical AND of packed double precision floating-point values in ymm2 and ymm3/m256/m64bcst subject to writemask k1. |
| `EVEX.512.66.0F.W1 54 /r` | `VANDPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512DQ OR AVX10.1                | Return the bitwise logical AND of packed double precision floating-point values in zmm2 and zmm3/m512/m64bcst subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vandpd ymm1, ymm2, ymm3` with every bit but the sign bit set in each lane of `ymm3`, the
register rows in hex and the `(value)` rows giving the double precision values they encode, lane 0
on the right:

```
lane                            3                 2                 1                 0
ymm2 (value)                    3              -0.5                 2              -1.5
ymm2             4008000000000000  bfe0000000000000  4000000000000000  bff8000000000000
ymm3             7fffffffffffffff  7fffffffffffffff  7fffffffffffffff  7fffffffffffffff
               ------------------------------------------------------------------------
ymm1             4008000000000000  3fe0000000000000  4000000000000000  3ff8000000000000
ymm1 (value)                    3               0.5                 2               1.5
```

Each lane of `ymm1` gets the absolute value of the lane of `ymm2`, and the sources stay as they
were.

## Related

- [`andpd`](andpd.md) -- the legacy SSE2 form.
- [`vandnpd`](vandnpd.md) -- inverts the first source before the AND.
- [`vandps`](vandps.md) -- the single precision form.
- [`vorpd`](vorpd.md), [`vxorpd`](vxorpd.md) -- OR and XOR.
- [`vpand`](vpand.md) -- the integer form.
