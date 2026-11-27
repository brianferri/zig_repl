# `vmovq` -- **V**EX-Encoded **Mov**e **Q**uadword

[MOVD/MOVQ -- Move Doubleword/Move Quadword](sdm/movd.md)

[MOVQ -- Move Quadword](sdm/movq.md)

## Opcodes

| Opcode                    | Instruction            | CPUID              | Description                                   |
| ------------------------- | ---------------------- | ------------------ | --------------------------------------------- |
| `VEX.128.66.0F.W1 6E /r`  | `VMOVQ xmm1, r64/m64`  | AVX                | Move quadword from r/m64 to xmm1.             |
| `VEX.128.66.0F.W1 7E /r`  | `VMOVQ r64/m64, xmm1`  | AVX                | Move quadword from xmm1 register to r/m64.    |
| `EVEX.128.66.0F.W1 6E /r` | `VMOVQ xmm1, r64/m64`  | AVX512F OR AVX10.1 | Move quadword from r/m64 to xmm1.             |
| `EVEX.128.66.0F.W1 7E /r` | `VMOVQ r64/m64, xmm1`  | AVX512F OR AVX10.1 | Move quadword from xmm1 register to r/m64.    |
| `VEX.128.F3.0F.WIG 7E /r` | `VMOVQ xmm1, xmm2/m64` | AVX                | Move quadword from xmm2 to xmm1.              |
| `EVEX.128.F3.0F.W1 7E /r` | `VMOVQ xmm1, xmm2/m64` | AVX512F OR AVX10.1 | Move quadword from xmm2/m64 to xmm1.          |
| `VEX.128.66.0F.WIG D6 /r` | `VMOVQ xmm1/m64, xmm2` | AVX                | Move quadword from xmm2 register to xmm1/m64. |
| `EVEX.128.66.0F.W1 D6 /r` | `VMOVQ xmm1/m64, xmm2` | AVX512F OR AVX10.1 | Move quadword from xmm2 register to xmm1/m64. |

The first four rows are in the MOVD/MOVQ entry, whose table marks the 64/32-bit mode support of
the two VEX rows and of the EVEX `7E` row with this note:

> 1. For this specific instruction, VEX.W/EVEX.W in non-64 bit is ignored; the instruction behaves
> as if the W0 version is used.

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmovq xmm1, xmm2`, drawn across `ymm1`, whose low half is `xmm1`, quadword 0 on the right:

```
quadword       3   2   1   0
ymm1          c3  c2  c1  c0
xmm2                  a1  a0
            ----------------
ymm1           0   0   0  a0
```

The low quadword of `xmm2` lands in bits 63:0, and every bit above it is zeroed, as it is when
the source is `r64` or `m64`.

## Related

- [`movq`](movq.md) -- the legacy MMX and SSE2 form.
- [`vmovd`](vmovd.md) -- moves a doubleword.
- [`vpextrq`](vpextrq.md) -- extracts either quadword of an XMM register.
- [`vpinsrq`](vpinsrq.md) -- inserts a quadword at either position.
- [`vmovsd`](vmovsd.md) -- moves a scalar double precision value.
