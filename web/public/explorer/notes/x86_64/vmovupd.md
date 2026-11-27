# `vmovupd` -- **V**EX-Encoded **Mov**e **U**naligned **P**acked **D**ouble Precision Floating-Point Values

[MOVUPD -- Move Unaligned Packed Double Precision Floating-Point Values](sdm/movupd.md)

## Opcodes

| Opcode                    | Instruction                       | CPUID                             | Description                                                                                             |
| ------------------------- | --------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 10 /r` | `VMOVUPD xmm1, xmm2/m128`         | AVX                               | Move unaligned packed double precision floating-point from xmm2/mem to xmm1.                            |
| `VEX.128.66.0F.WIG 11 /r` | `VMOVUPD xmm2/m128, xmm1`         | AVX                               | Move unaligned packed double precision floating-point from xmm1 to xmm2/mem.                            |
| `VEX.256.66.0F.WIG 10 /r` | `VMOVUPD ymm1, ymm2/m256`         | AVX                               | Move unaligned packed double precision floating-point from ymm2/mem to ymm1.                            |
| `VEX.256.66.0F.WIG 11 /r` | `VMOVUPD ymm2/m256, ymm1`         | AVX                               | Move unaligned packed double precision floating-point from ymm1 to ymm2/mem.                            |
| `EVEX.128.66.0F.W1 10 /r` | `VMOVUPD xmm1 {k1}{z}, xmm2/m128` | (AVX512VL AND AVX512F) OR AVX10.1 | Move unaligned packed double precision floating-point from xmm2/m128 to xmm1 using writemask k1.        |
| `EVEX.128.66.0F.W1 11 /r` | `VMOVUPD xmm2/m128 {k1}{z}, xmm1` | (AVX512VL AND AVX512F) OR AVX10.1 | Move unaligned packed double precision floating-point from xmm1 to xmm2/m128 using writemask k1.        |
| `EVEX.256.66.0F.W1 10 /r` | `VMOVUPD ymm1 {k1}{z}, ymm2/m256` | (AVX512VL AND AVX512F) OR AVX10.1 | Move unaligned packed double precision floating-point from ymm2/m256 to ymm1 using writemask k1.        |
| `EVEX.256.66.0F.W1 11 /r` | `VMOVUPD ymm2/m256 {k1}{z}, ymm1` | (AVX512VL AND AVX512F) OR AVX10.1 | Move unaligned packed double precision floating-point from ymm1 to ymm2/m256 using writemask k1.        |
| `EVEX.512.66.0F.W1 10 /r` | `VMOVUPD zmm1 {k1}{z}, zmm2/m512` | AVX512F OR AVX10.1                | Move unaligned packed double precision floating-point values from zmm2/m512 to zmm1 using writemask k1. |
| `EVEX.512.66.0F.W1 11 /r` | `VMOVUPD zmm2/m512 {k1}{z}, zmm1` | AVX512F OR AVX10.1                | Move unaligned packed double precision floating-point values from zmm1 to zmm2/m512 using writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

## Related

- [`movupd`](movupd.md) -- the legacy SSE2 form.
- [`vmovups`](vmovups.md) -- moves single precision values.
- [`vmovapd`](vmovapd.md) -- the aligned move.
- [`vmovdqu`](vmovdqu.md) -- moves unaligned packed integer values.
