# `vmovups` -- **V**EX-Encoded **Mov**e **U**naligned **P**acked **S**ingle Precision Floating-Point Values

[MOVUPS -- Move Unaligned Packed Single Precision Floating-Point Values](sdm/movups.md)

## Opcodes

| Opcode                 | Instruction                       | CPUID                             | Description                                                                                             |
| ---------------------- | --------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 10 /r` | `VMOVUPS xmm1, xmm2/m128`         | AVX                               | Move unaligned packed single precision floating-point from xmm2/mem to xmm1.                            |
| `VEX.128.0F.WIG 11 /r` | `VMOVUPS xmm2/m128, xmm1`         | AVX                               | Move unaligned packed single precision floating-point from xmm1 to xmm2/mem.                            |
| `VEX.256.0F.WIG 10 /r` | `VMOVUPS ymm1, ymm2/m256`         | AVX                               | Move unaligned packed single precision floating-point from ymm2/mem to ymm1.                            |
| `VEX.256.0F.WIG 11 /r` | `VMOVUPS ymm2/m256, ymm1`         | AVX                               | Move unaligned packed single precision floating-point from ymm1 to ymm2/mem.                            |
| `EVEX.128.0F.W0 10 /r` | `VMOVUPS xmm1 {k1}{z}, xmm2/m128` | (AVX512VL AND AVX512F) OR AVX10.1 | Move unaligned packed single precision floating-point values from xmm2/m128 to xmm1 using writemask k1. |
| `EVEX.256.0F.W0 10 /r` | `VMOVUPS ymm1 {k1}{z}, ymm2/m256` | (AVX512VL AND AVX512F) OR AVX10.1 | Move unaligned packed single precision floating-point values from ymm2/m256 to ymm1 using writemask k1. |
| `EVEX.512.0F.W0 10 /r` | `VMOVUPS zmm1 {k1}{z}, zmm2/m512` | AVX512F OR AVX10.1                | Move unaligned packed single precision floating-point values from zmm2/m512 to zmm1 using writemask k1. |
| `EVEX.128.0F.W0 11 /r` | `VMOVUPS xmm2/m128 {k1}{z}, xmm1` | (AVX512VL AND AVX512F) OR AVX10.1 | Move unaligned packed single precision floating-point values from xmm1 to xmm2/m128 using writemask k1. |
| `EVEX.256.0F.W0 11 /r` | `VMOVUPS ymm2/m256 {k1}{z}, ymm1` | (AVX512VL AND AVX512F) OR AVX10.1 | Move unaligned packed single precision floating-point values from ymm1 to ymm2/m256 using writemask k1. |
| `EVEX.512.0F.W0 11 /r` | `VMOVUPS zmm2/m512 {k1}{z}, zmm1` | AVX512F OR AVX10.1                | Move unaligned packed single precision floating-point values from zmm1 to zmm2/m512 using writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

## Related

- [`movups`](movups.md) -- the legacy SSE form.
- [`vmovupd`](vmovupd.md) -- moves double precision values.
- [`vmovaps`](vmovaps.md) -- the aligned move.
- [`vmovdqu`](vmovdqu.md) -- moves unaligned packed integer values.
