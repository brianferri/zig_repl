# `vsubpd` -- **V**EX-Encoded **Sub**tract **P**acked **D**ouble Precision Floating-Point Values

[SUBPD -- Subtract Packed Double Precision Floating-Point Values](sdm/subpd.md)

| Opcode                    | Instruction                                        | CPUID                             | Description                                                                                                                       |
| ------------------------- | -------------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 5C /r` | `VSUBPD xmm1,xmm2, xmm3/m128`                      | AVX                               | Subtract packed double precision floating-point values in xmm3/mem from xmm2 and store result in xmm1.                            |
| `VEX.256.66.0F.WIG 5C /r` | `VSUBPD ymm1, ymm2, ymm3/m256`                     | AVX                               | Subtract packed double precision floating-point values in ymm3/mem from ymm2 and store result in ymm1.                            |
| `EVEX.128.66.0F.W1 5C /r` | `VSUBPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Subtract packed double precision floating-point values from xmm3/m128/m64bcst to xmm2 and store result in xmm1 with writemask k1. |
| `EVEX.256.66.0F.W1 5C /r` | `VSUBPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Subtract packed double precision floating-point values from ymm3/m256/m64bcst to ymm2 and store result in ymm1 with writemask k1. |
| `EVEX.512.66.0F.W1 5C /r` | `VSUBPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst{er}` | AVX512F OR AVX10.1                | Subtract packed double precision floating-point values from zmm3/m512/m64bcst to zmm2 and store result in zmm1 with writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vsubpd ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             3     2     1     0
ymm2             0    10  -2.5     6
ymm3             1  0.25  -2.5     8
            ------------------------
ymm1            -1  9.75     0    -2
```

All four lanes subtract the `ymm3` value from the `ymm2` value. The result goes to `ymm1`, and
`ymm2` and `ymm3` stay as they were.

## Related

- [`subpd`](subpd.md) -- the legacy SSE2 form.
- [`vsubps`](vsubps.md) -- subtracts single precision values.
- [`vsubsd`](vsubsd.md) -- subtracts only the lowest element.
- [`vaddpd`](vaddpd.md) -- adds.
- [`vaddsubpd`](vaddsubpd.md) -- subtracts in the even elements and adds in the odd ones.
