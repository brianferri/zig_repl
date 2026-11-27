# `vgf2p8mulb` -- **V**EX-Encoded **G**alois **F**ield **2**^**8** **Mul**tiply **B**ytes

[GF2P8MULB -- Galois Field Multiply Bytes](sdm/gf2p8mulb.md)

## Opcodes

| Opcode                      | Instruction                               | CPUID                      | Description                                      |
| --------------------------- | ----------------------------------------- | -------------------------- | ------------------------------------------------ |
| `VEX.128.66.0F38.W0 CF /r`  | `VGF2P8MULB xmm1, xmm2, xmm3/m128`        | AVX GFNI                   | Multiplies elements in the finite field GF(2^8). |
| `VEX.256.66.0F38.W0 CF /r`  | `VGF2P8MULB ymm1, ymm2, ymm3/m256`        | AVX GFNI                   | Multiplies elements in the finite field GF(2^8). |
| `EVEX.128.66.0F38.W0 CF /r` | `VGF2P8MULB xmm1{k1}{z}, xmm2, xmm3/m128` | (AVX512VL OR AVX10.1) GFNI | Multiplies elements in the finite field GF(2^8). |
| `EVEX.256.66.0F38.W0 CF /r` | `VGF2P8MULB ymm1{k1}{z}, ymm2, ymm3/m256` | (AVX512VL OR AVX10.1) GFNI | Multiplies elements in the finite field GF(2^8). |
| `EVEX.512.66.0F38.W0 CF /r` | `VGF2P8MULB zmm1{k1}{z}, zmm2, zmm3/m512` | (AVX512F OR AVX10.1) GFNI  | Multiplies elements in the finite field GF(2^8). |

The entry title names the instruction and the rows' description gives the field, GF(2^8); the SDM
doesn't spell out the `P` of the name. The `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The VEX form reads two sources and writes a third register. For `vgf2p8mulb xmm1, xmm2, xmm3`, in
hex, the low four bytes, byte 0 on the right:

```
byte               3       2       1       0
xmm2              53      02      80      03
xmm3              ca      87      02      03
            --------------------------------
carry-less      3f7e    010e    0100    0005
xmm1              01      15      1b      05
```

`xmm2` and `xmm3` are left as they were, and the VEX.128 form zeroes `ymm1` above bit 127. The
[`gf2p8mulb`](gf2p8mulb.md) note walks through the reduction.

## Related

- [`gf2p8mulb`](gf2p8mulb.md) -- the legacy GFNI form.
- [`vgf2p8affineqb`](vgf2p8affineqb.md) -- an affine transformation in the same field.
- [`vgf2p8affineinvqb`](vgf2p8affineinvqb.md) -- the affine transformation of each byte's
  inverse.
