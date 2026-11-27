# `gf2p8mulb` -- **G**alois **F**ield **2**^**8** **Mul**tiply **B**ytes

[GF2P8MULB -- Galois Field Multiply Bytes](sdm/gf2p8mulb.md)

## Opcodes

| Opcode          | Instruction                 | CPUID | Description                                      |
| --------------- | --------------------------- | ----- | ------------------------------------------------ |
| `66 0F38 CF /r` | `GF2P8MULB xmm1, xmm2/m128` | GFNI  | Multiplies elements in the finite field GF(2^8). |

The SDM writes the field as GF(2^8) and doesn't spell out the `p`.

Each byte pair is multiplied carry-less, the way [`pclmulqdq`](pclmulqdq.md) multiplies
quadwords, into up to 15 bits; then the bits above bit 7 are cleared by XORing in shifted copies
of the reduction polynomial x^8 + x^4 + x^3 + x + 1, `11b` in hex. For `gf2p8mulb xmm1, xmm2`, in
hex, the low four bytes, byte 0 on the right:

```
byte               3       2       1       0
xmm1              53      02      80      03
xmm2              ca      87      02      03
            --------------------------------
carry-less      3f7e    010e    0100    0005
xmm1              01      15      1b      05
```

Byte 1 shows the reduction alone: `80 x 02` is `100`, and XORing in `11b` leaves `1b`. Byte 3
reduces to `01`, so `53` and `ca` are inverses in this field.

## Related

- [`vgf2p8mulb`](vgf2p8mulb.md) -- the VEX and EVEX forms.
- [`gf2p8affineqb`](gf2p8affineqb.md) -- an affine transformation in the same field.
- [`gf2p8affineinvqb`](gf2p8affineinvqb.md) -- an affine transformation of the inverse in the same
  field.
