# `vgf2p8affineqb` -- **V**EX-Encoded **G**alois **F**ield **2**^**8** **Affine** Transformation

[GF2P8AFFINEQB -- Galois Field Affine Transformation](sdm/gf2p8affineqb.md)

## Opcodes

| Opcode                          | Instruction                                                 | CPUID                      | Description                                                 |
| ------------------------------- | ----------------------------------------------------------- | -------------------------- | ----------------------------------------------------------- |
| `VEX.128.66.0F3A.W1 CE /r /ib`  | `VGF2P8AFFINEQB xmm1, xmm2, xmm3/m128, imm8`                | AVX GFNI                   | Computes affine transformation in the finite field GF(2^8). |
| `VEX.256.66.0F3A.W1 CE /r /ib`  | `VGF2P8AFFINEQB ymm1, ymm2, ymm3/m256, imm8`                | AVX GFNI                   | Computes affine transformation in the finite field GF(2^8). |
| `EVEX.128.66.0F3A.W1 CE /r /ib` | `VGF2P8AFFINEQB xmm1{k1}{z}, xmm2, xmm3/m128/m64bcst, imm8` | (AVX512VL OR AVX10.1) GFNI | Computes affine transformation in the finite field GF(2^8). |
| `EVEX.256.66.0F3A.W1 CE /r /ib` | `VGF2P8AFFINEQB ymm1{k1}{z}, ymm2, ymm3/m256/m64bcst, imm8` | (AVX512VL OR AVX10.1) GFNI | Computes affine transformation in the finite field GF(2^8). |
| `EVEX.512.66.0F3A.W1 CE /r /ib` | `VGF2P8AFFINEQB zmm1{k1}{z}, zmm2, zmm3/m512/m64bcst, imm8` | (AVX512F OR AVX10.1) GFNI  | Computes affine transformation in the finite field GF(2^8). |

The entry title names the instruction and the rows' description gives the field, GF(2^8); the SDM
doesn't spell out the `P`, `Q` and `B` of the name. The `V` stands for its VEX prefix: "If the VEX
prefix is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the
[Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

## Related

- [`gf2p8affineqb`](gf2p8affineqb.md) -- the legacy GFNI form.
- [`vgf2p8affineinvqb`](vgf2p8affineinvqb.md) -- applies the transformation to each byte's
  inverse.
- [`vgf2p8mulb`](vgf2p8mulb.md) -- multiplies bytes in the same field.
