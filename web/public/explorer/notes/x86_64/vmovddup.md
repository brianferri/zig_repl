# `vmovddup` -- **V**EX-Encoded **Mov**e **D**ouble Precision Floating-Point Value and **Dup**licate

[MOVDDUP -- Replicate Double Precision Floating-Point Values](sdm/movddup.md)

## Opcodes

| Opcode                    | Instruction                        | CPUID                             | Description                                                                                                                         |
| ------------------------- | ---------------------------------- | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.F2.0F.WIG 12 /r` | `VMOVDDUP xmm1, xmm2/m64`          | AVX                               | Move double precision floating-point value from xmm2/m64 and duplicate into xmm1.                                                   |
| `VEX.256.F2.0F.WIG 12 /r` | `VMOVDDUP ymm1, ymm2/m256`         | AVX                               | Move even index double precision floating-point values from ymm2/mem and duplicate each element into ymm1.                          |
| `EVEX.128.F2.0F.W1 12 /r` | `VMOVDDUP xmm1 {k1}{z}, xmm2/m64`  | (AVX512VL AND AVX512F) OR AVX10.1 | Move double precision floating-point value from xmm2/m64 and duplicate each element into xmm1 subject to writemask k1.              |
| `EVEX.256.F2.0F.W1 12 /r` | `VMOVDDUP ymm1 {k1}{z}, ymm2/m256` | (AVX512VL AND AVX512F) OR AVX10.1 | Move even index double precision floating-point values from ymm2/m256 and duplicate each element into ymm1 subject to writemask k1. |
| `EVEX.512.F2.0F.W1 12 /r` | `VMOVDDUP zmm1 {k1}{z}, zmm2/m512` | AVX512F OR AVX10.1                | Move even index double precision floating-point values from zmm2/m512 and duplicate each element into zmm1 subject to writemask k1. |

The rows' description ("Move double precision floating-point value from xmm2/m64 and duplicate into
xmm1") gives the name, and the `V` stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmovddup ymm1, ymm2`, quadword 0 on the right, each 128-bit half duplicates its own low
value:

```
qword            3     2     1     0
ymm2            a3    a2    a1    a0
            ------------------------
ymm1            a2    a2    a0    a0
```

## Related

- [`movddup`](movddup.md) -- the legacy SSE3 form.
- [`vmovsldup`](vmovsldup.md) -- duplicates the even-indexed single precision values.
- [`vmovshdup`](vmovshdup.md) -- duplicates the odd-indexed single precision values.
- [`vbroadcastsd`](vbroadcastsd.md) -- copies one double precision value to every element.
