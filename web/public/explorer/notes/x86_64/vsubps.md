# `vsubps` -- **V**EX-Encoded **Sub**tract **P**acked **S**ingle Precision Floating-Point Values

[SUBPS -- Subtract Packed Single Precision Floating-Point Values](sdm/subps.md)

| Opcode                 | Instruction                                        | CPUID                             | Description                                                                                                                        |
| ---------------------- | -------------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 5C /r` | `VSUBPS xmm1,xmm2, xmm3/m128`                      | AVX                               | Subtract packed single precision floating-point values in xmm3/mem from xmm2 and stores result in xmm1.                            |
| `VEX.256.0F.WIG 5C /r` | `VSUBPS ymm1, ymm2, ymm3/m256`                     | AVX                               | Subtract packed single precision floating-point values in ymm3/mem from ymm2 and stores result in ymm1.                            |
| `EVEX.128.0F.W0 5C /r` | `VSUBPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Subtract packed single precision floating-point values from xmm3/m128/m32bcst to xmm2 and stores result in xmm1 with writemask k1. |
| `EVEX.256.0F.W0 5C /r` | `VSUBPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Subtract packed single precision floating-point values from ymm3/m256/m32bcst to ymm2 and stores result in ymm1 with writemask k1. |
| `EVEX.512.0F.W0 5C /r` | `VSUBPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst{er}` | AVX512F OR AVX10.1                | Subtract packed single precision floating-point values in zmm3/m512/m32bcst from zmm2 and stores result in zmm1 with writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vsubps ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             7     6     5     4     3     2     1     0
ymm2             1     2     3     4     5     6     7     8
ymm3           0.5   0.5   0.5   0.5     8     8     8     8
            ------------------------------------------------
ymm1           0.5   1.5   2.5   3.5    -3    -2    -1     0
```

All eight lanes subtract the `ymm3` value from the `ymm2` value. The result goes to `ymm1`, and
`ymm2` and `ymm3` stay as they were.

## Related

- [`subps`](subps.md) -- the legacy SSE form.
- [`vsubpd`](vsubpd.md) -- subtracts double precision values.
- [`vsubss`](vsubss.md) -- subtracts only the lowest element.
- [`vaddps`](vaddps.md) -- adds.
- [`vaddsubps`](vaddsubps.md) -- subtracts in the even elements and adds in the odd ones.
