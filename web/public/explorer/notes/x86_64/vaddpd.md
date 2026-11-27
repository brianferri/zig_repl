# `vaddpd` -- **V**EX-Encoded **Add** **P**acked **D**ouble Precision Floating-Point Values

[ADDPD -- Add Packed Double Precision Floating-Point Values](sdm/addpd.md)

## Opcodes

| Opcode                    | Instruction                                         | CPUID                             | Description                                                                                                                  |
| ------------------------- | --------------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 58 /r` | `VADDPD xmm1,xmm2, xmm3/m128`                       | AVX                               | Add packed double precision floating-point values from xmm3/mem to xmm2 and store result in xmm1.                            |
| `VEX.256.66.0F.WIG 58 /r` | `VADDPD ymm1, ymm2, ymm3/m256`                      | AVX                               | Add packed double precision floating-point values from ymm3/mem to ymm2 and store result in ymm1.                            |
| `EVEX.128.66.0F.W1 58 /r` | `VADDPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Add packed double precision floating-point values from xmm3/m128/m64bcst to xmm2 and store result in xmm1 with writemask k1. |
| `EVEX.256.66.0F.W1 58 /r` | `VADDPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Add packed double precision floating-point values from ymm3/m256/m64bcst to ymm2 and store result in ymm1 with writemask k1. |
| `EVEX.512.66.0F.W1 58 /r` | `VADDPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst {er}` | AVX512F OR AVX10.1                | Add packed double precision floating-point values from zmm3/m512/m64bcst to zmm2 and store result in zmm1 with writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vaddpd ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             3     2     1     0
ymm2           1.5    -2  1000  0.25
ymm3           1.5     2    24   0.5
            ------------------------
ymm1             3     0  1024  0.75
```

All four lanes add on their own. The result goes to `ymm1`, and `ymm2` and `ymm3` stay as they were.

## Related

- [`addpd`](addpd.md) -- the legacy SSE2 form.
- [`vaddps`](vaddps.md) -- adds single precision values.
- [`vaddsd`](vaddsd.md) -- adds only the lowest element.
- [`vsubpd`](vsubpd.md) -- subtracts.
- [`vaddsubpd`](vaddsubpd.md) -- subtracts in the even elements and adds in the odd ones.
