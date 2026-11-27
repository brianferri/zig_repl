# `vmovss` -- **V**EX-Encoded **Mov**e or Merge **S**calar **S**ingle Precision Floating-Point Value

[MOVSS -- Move or Merge Scalar Single Precision Floating-Point Value](sdm/movss.md)

## Opcodes

| Opcode                     | Instruction                       | CPUID              | Description                                                                                               |
| -------------------------- | --------------------------------- | ------------------ | --------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F3.0F.WIG 10 /r`  | `VMOVSS xmm1, xmm2, xmm3`         | AVX                | Merge scalar single precision floating-point value from xmm2 and xmm3 to xmm1 register                    |
| `VEX.LIG.F3.0F.WIG 10 /r`  | `VMOVSS xmm1, m32`                | AVX                | Load scalar single precision floating-point value from m32 to xmm1 register.                              |
| `VEX.LIG.F3.0F.WIG 11 /r`  | `VMOVSS xmm1, xmm2, xmm3`         | AVX                | Move scalar single precision floating-point value from xmm2 and xmm3 to xmm1 register.                    |
| `VEX.LIG.F3.0F.WIG 11 /r`  | `VMOVSS m32, xmm1`                | AVX                | Move scalar single precision floating-point value from xmm1 register to m32.                              |
| `EVEX.LLIG.F3.0F.W0 10 /r` | `VMOVSS xmm1 {k1}{z}, xmm2, xmm3` | AVX512F OR AVX10.1 | Move scalar single precision floating-point value from xmm2 and xmm3 to xmm1 register under writemask k1. |
| `EVEX.LLIG.F3.0F.W0 10 /r` | `VMOVSS xmm1 {k1}{z}, m32`        | AVX512F OR AVX10.1 | Move scalar single precision floating-point values from m32 to xmm1 under writemask k1.                   |
| `EVEX.LLIG.F3.0F.W0 11 /r` | `VMOVSS xmm1 {k1}{z}, xmm2, xmm3` | AVX512F OR AVX10.1 | Move scalar single precision floating-point value from xmm2 and xmm3 to xmm1 register under writemask k1. |
| `EVEX.LLIG.F3.0F.W0 11 /r` | `VMOVSS m32 {k1}, xmm1`           | AVX512F OR AVX10.1 | Move scalar single precision floating-point values from xmm1 to m32 under writemask k1.                   |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Between registers, `vmovss xmm1, xmm2, xmm3` takes lane 0 from `xmm3` and lanes 1 to 3 from
`xmm2`, lane 0 on the right:

```
lane           3   2   1   0
xmm2          a3  a2  a1  a0
xmm3          b3  b2  b1  b0
            ----------------
xmm1          a3  a2  a1  b0
```

From memory, `vmovss xmm1, m32` loads lane 0 and zeroes lanes 1 to 3:

```
lane           3   2   1   0
xmm1          c3  c2  c1  c0
m32                       m0
            ----------------
xmm1           0   0   0  m0
```

Both forms also zero bits 128 and up of the full register.

## Related

- [`movss`](movss.md) -- the legacy SSE form.
- [`vmovsd`](vmovsd.md) -- moves a scalar double precision value.
- [`vmovd`](vmovd.md) -- moves a doubleword.
- [`vinsertps`](vinsertps.md) -- inserts a single precision value at any position.
