# `vmovsd` -- **V**EX-Encoded **Mov**e or Merge **S**calar **D**ouble Precision Floating-Point Value

[MOVSD -- Move or Merge Scalar Double Precision Floating-Point Value](sdm/movsd.md)

## Opcodes

| Opcode                     | Instruction                       | CPUID              | Description                                                                                                 |
| -------------------------- | --------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F2.0F.WIG 10 /r`  | `VMOVSD xmm1, xmm2, xmm3`         | AVX                | Merge scalar double precision floating-point value from xmm2 and xmm3 to xmm1 register.                     |
| `VEX.LIG.F2.0F.WIG 10 /r`  | `VMOVSD xmm1, m64`                | AVX                | Load scalar double precision floating-point value from m64 to xmm1 register.                                |
| `VEX.LIG.F2.0F.WIG 11 /r`  | `VMOVSD xmm1, xmm2, xmm3`         | AVX                | Merge scalar double precision floating-point value from xmm2 and xmm3 registers to xmm1.                    |
| `VEX.LIG.F2.0F.WIG 11 /r`  | `VMOVSD m64, xmm1`                | AVX                | Store scalar double precision floating-point value from xmm1 register to m64.                               |
| `EVEX.LLIG.F2.0F.W1 10 /r` | `VMOVSD xmm1 {k1}{z}, xmm2, xmm3` | AVX512F OR AVX10.1 | Merge scalar double precision floating-point value from xmm2 and xmm3 registers to xmm1 under writemask k1. |
| `EVEX.LLIG.F2.0F.W1 10 /r` | `VMOVSD xmm1 {k1}{z}, m64`        | AVX512F OR AVX10.1 | Load scalar double precision floating-point value from m64 to xmm1 register under writemask k1.             |
| `EVEX.LLIG.F2.0F.W1 11 /r` | `VMOVSD xmm1 {k1}{z}, xmm2, xmm3` | AVX512F OR AVX10.1 | Merge scalar double precision floating-point value from xmm2 and xmm3 registers to xmm1 under writemask k1. |
| `EVEX.LLIG.F2.0F.W1 11 /r` | `VMOVSD m64 {k1}, xmm1`           | AVX512F OR AVX10.1 | Store scalar double precision floating-point value from xmm1 register to m64 under writemask k1.            |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Between registers, `vmovsd xmm1, xmm2, xmm3` takes lane 0 from `xmm3` and lane 1 from `xmm2`,
lane 0 on the right:

```
lane           1   0
xmm2          a1  a0
xmm3          b1  b0
            --------
xmm1          a1  b0
```

From memory, `vmovsd xmm1, m64` loads lane 0 and zeroes lane 1:

```
lane           1   0
xmm1          c1  c0
m64               m0
            --------
xmm1           0  m0
```

Both forms also zero bits 128 and up of the full register.

## Related

- [`movsd`](movsd.md) -- the legacy SSE2 form, a mnemonic it shares with the string move.
- [`vmovss`](vmovss.md) -- moves a scalar single precision value.
- [`vmovq`](vmovq.md) -- moves a quadword.
- [`vmovlpd`](vmovlpd.md) -- moves the low quadword to or from memory.
