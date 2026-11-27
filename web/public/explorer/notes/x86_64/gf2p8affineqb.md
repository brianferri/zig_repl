# `gf2p8affineqb` -- **G**alois **F**ield **2**^**8** **Affine** Transformation, **Q**uadword Matrix on **B**ytes

[GF2P8AFFINEQB -- Galois Field Affine Transformation](sdm/gf2p8affineqb.md)

## Opcodes

| Opcode              | Instruction                           | CPUID | Description                                                 |
| ------------------- | ------------------------------------- | ----- | ----------------------------------------------------------- |
| `66 0F3A CE /r /ib` | `GF2P8AFFINEQB xmm1, xmm2/m128, imm8` | GFNI  | Computes affine transformation in the finite field GF(2^8). |

The SDM writes the field as GF(2^8) and doesn't spell out the `p`. The `qb` follows its Operation
section, which applies each quadword of the second source as the matrix "A" to each byte of the
first source.

## Related

- [`vgf2p8affineqb`](vgf2p8affineqb.md) -- the VEX and EVEX forms.
- [`gf2p8affineinvqb`](gf2p8affineinvqb.md) -- the same transformation applied to each byte's
  inverse.
- [`gf2p8mulb`](gf2p8mulb.md) -- multiplies bytes in the same field.
