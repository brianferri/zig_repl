# `vaddps` -- **V**EX-Encoded **Add** **P**acked **S**ingle Precision Floating-Point Values

[ADDPS -- Add Packed Single Precision Floating-Point Values](sdm/addps.md)

## Opcodes

| Opcode                 | Instruction                                         | CPUID                             | Description                                                                                                                  |
| ---------------------- | --------------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 58 /r` | `VADDPS xmm1,xmm2, xmm3/m128`                       | AVX                               | Add packed single precision floating-point values from xmm3/m128 to xmm2 and store result in xmm1.                           |
| `VEX.256.0F.WIG 58 /r` | `VADDPS ymm1, ymm2, ymm3/m256`                      | AVX                               | Add packed single precision floating-point values from ymm3/m256 to ymm2 and store result in ymm1.                           |
| `EVEX.128.0F.W0 58 /r` | `VADDPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Add packed single precision floating-point values from xmm3/m128/m32bcst to xmm2 and store result in xmm1 with writemask k1. |
| `EVEX.256.0F.W0 58 /r` | `VADDPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Add packed single precision floating-point values from ymm3/m256/m32bcst to ymm2 and store result in ymm1 with writemask k1. |
| `EVEX.512.0F.W0 58 /r` | `VADDPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst {er}` | AVX512F OR AVX10.1                | Add packed single precision floating-point values from zmm3/m512/m32bcst to zmm2 and store result in zmm1 with writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vaddps ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             7     6     5     4     3     2     1     0
ymm2             8     7     6     5     4     3     2     1
ymm3           0.5   0.5   0.5   0.5    -1    -1    -1    -1
            ------------------------------------------------
ymm1           8.5   7.5   6.5   5.5     3     2     1     0
```

All eight lanes add on their own. The result goes to `ymm1`, and `ymm2` and `ymm3` stay as they
were.

## Related

- [`addps`](addps.md) -- the legacy SSE form.
- [`vaddpd`](vaddpd.md) -- adds double precision values.
- [`vaddss`](vaddss.md) -- adds only the lowest element.
- [`vsubps`](vsubps.md) -- subtracts.
- [`vaddsubps`](vaddsubps.md) -- subtracts in the even elements and adds in the odd ones.
