# `vmovsldup` -- **V**EX-Encoded **Mov**e Even Index **S**ingle Precision Floating-Point Values and **Dup**licate

[MOVSLDUP -- Replicate Single Precision Floating-Point Values](sdm/movsldup.md)

## Opcodes

| Opcode                    | Instruction                         | CPUID                             | Description                                                                                                                 |
| ------------------------- | ----------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.F3.0F.WIG 12 /r` | `VMOVSLDUP xmm1, xmm2/m128`         | AVX                               | Move even index single precision floating-point values from xmm2/mem and duplicate each element into xmm1.                  |
| `VEX.256.F3.0F.WIG 12 /r` | `VMOVSLDUP ymm1, ymm2/m256`         | AVX                               | Move even index single precision floating-point values from ymm2/mem and duplicate each element into ymm1.                  |
| `EVEX.128.F3.0F.W0 12 /r` | `VMOVSLDUP xmm1 {k1}{z}, xmm2/m128` | (AVX512VL AND AVX512F) OR AVX10.1 | Move even index single precision floating-point values from xmm2/m128 and duplicate each element into xmm1 under writemask. |
| `EVEX.256.F3.0F.W0 12 /r` | `VMOVSLDUP ymm1 {k1}{z}, ymm2/m256` | (AVX512VL AND AVX512F) OR AVX10.1 | Move even index single precision floating-point values from ymm2/m256 and duplicate each element into ymm1 under writemask. |
| `EVEX.512.F3.0F.W0 12 /r` | `VMOVSLDUP zmm1 {k1}{z}, zmm2/m512` | AVX512F OR AVX10.1                | Move even index single precision floating-point values from zmm2/m512 and duplicate each element into zmm1 under writemask. |

The rows' description ("Move even index single precision floating-point values [...] and duplicate
each element") gives the name; the SDM doesn't spell out its `L`. The `V` stands for its VEX prefix:
"If the VEX prefix is present all the operands are valid and the mnemonic is usually prefixed with a
"v"" (the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume
2D, section A.2.4.4, page A-5).

For `vmovsldup ymm1, ymm2`, dword 0 on the right, the even-indexed value of each pair fills the
pair:

```
dword            7     6     5     4     3     2     1     0
ymm2            a7    a6    a5    a4    a3    a2    a1    a0
            ------------------------------------------------
ymm1            a6    a6    a4    a4    a2    a2    a0    a0
```

## Related

- [`movsldup`](movsldup.md) -- the legacy SSE3 form.
- [`vmovshdup`](vmovshdup.md) -- duplicates the odd index values.
- [`vmovddup`](vmovddup.md) -- duplicates double precision values.
