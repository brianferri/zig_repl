# `gf2p8affineinvqb` -- **G**alois **F**ield **2**^**8** **Affine** Transformation **Inv**erse, **Q**uadword Matrix on **B**ytes

[GF2P8AFFINEINVQB -- Galois Field Affine Transformation Inverse](sdm/gf2p8affineinvqb.md)

## Opcodes

| Opcode              | Instruction                              | CPUID | Description                                                         |
| ------------------- | ---------------------------------------- | ----- | ------------------------------------------------------------------- |
| `66 0F3A CF /r /ib` | `GF2P8AFFINEINVQB xmm1, xmm2/m128, imm8` | GFNI  | Computes inverse affine transformation in the finite field GF(2^8). |

The SDM writes the field as GF(2^8) and doesn't spell out the `p`. The `qb` follows its Operation
section, which applies each quadword of the second source as the matrix "A" to each byte of the
first source.

## Related

- [`vgf2p8affineinvqb`](vgf2p8affineinvqb.md) -- the VEX and EVEX forms.
- [`gf2p8affineqb`](gf2p8affineqb.md) -- the same transformation applied to the bytes themselves.
- [`gf2p8mulb`](gf2p8mulb.md) -- multiplies bytes in the same field.
