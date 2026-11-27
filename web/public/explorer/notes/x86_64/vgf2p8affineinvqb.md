# `vgf2p8affineinvqb` -- **V**EX-Encoded **G**alois **F**ield **2**^**8** **Affine** Transformation **Inv**erse

[GF2P8AFFINEINVQB -- Galois Field Affine Transformation Inverse](sdm/gf2p8affineinvqb.md)

## Opcodes

| Opcode                          | Instruction                                                    | CPUID                      | Description                                                         |
| ------------------------------- | -------------------------------------------------------------- | -------------------------- | ------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W1 CF /r /ib`  | `VGF2P8AFFINEINVQB xmm1, xmm2, xmm3/m128, imm8`                | AVX GFNI                   | Computes inverse affine transformation in the finite field GF(2^8). |
| `VEX.256.66.0F3A.W1 CF /r /ib`  | `VGF2P8AFFINEINVQB ymm1, ymm2, ymm3/m256, imm8`                | AVX GFNI                   | Computes inverse affine transformation in the finite field GF(2^8). |
| `EVEX.128.66.0F3A.W1 CF /r /ib` | `VGF2P8AFFINEINVQB xmm1{k1}{z}, xmm2, xmm3/m128/m64bcst, imm8` | (AVX512VL OR AVX10.1) GFNI | Computes inverse affine transformation in the finite field GF(2^8). |
| `EVEX.256.66.0F3A.W1 CF /r /ib` | `VGF2P8AFFINEINVQB ymm1{k1}{z}, ymm2, ymm3/m256/m64bcst, imm8` | (AVX512VL OR AVX10.1) GFNI | Computes inverse affine transformation in the finite field GF(2^8). |
| `EVEX.512.66.0F3A.W1 CF /r /ib` | `VGF2P8AFFINEINVQB zmm1{k1}{z}, zmm2, zmm3/m512/m64bcst, imm8` | (AVX512F OR AVX10.1) GFNI  | Computes inverse affine transformation in the finite field GF(2^8). |

The entry title names the instruction and the rows' description gives the field, GF(2^8); the SDM
doesn't spell out the `P`, `Q` and `B` of the name. The `V` stands for its VEX prefix: "If the VEX
prefix is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the
[Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

## Related

- [`gf2p8affineinvqb`](gf2p8affineinvqb.md) -- the legacy GFNI form.
- [`vgf2p8affineqb`](vgf2p8affineqb.md) -- computes the plain affine transformation.
- [`vgf2p8mulb`](vgf2p8mulb.md) -- multiplies bytes in the same field.
