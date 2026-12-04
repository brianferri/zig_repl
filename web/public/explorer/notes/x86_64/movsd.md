# `movsd` -- **Mov**e **S**tring **D**oubleword, or Move Scalar Double

[MOVS/MOVSB/MOVSW/MOVSD/MOVSQ -- Move Data From String to String](sdm/movs.md)

[MOVSD -- Move or Merge Scalar Double Precision Floating-Point Value](sdm/movsd.md)

## Opcodes

From MOVS/MOVSB/MOVSW/MOVSD/MOVSQ -- Move Data From String to String:

| Opcode | Instruction | Description                                                                                                                  |
| ------ | ----------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `A5`   | `MOVSD`     | For legacy mode, move dword from address DS:(E)SI to ES:(E)DI. For 64-bit mode move dword from address (R\|E)SI to (R\|E)DI. |

From MOVSD -- Move or Merge Scalar Double Precision Floating-Point Value:

| Opcode                     | Instruction                       | CPUID              | Description                                                                                                 |
| -------------------------- | --------------------------------- | ------------------ | ----------------------------------------------------------------------------------------------------------- |
| `F2 0F 10 /r`              | `MOVSD xmm1, xmm2`                | SSE2               | Move scalar double precision floating-point value from xmm2 to xmm1 register.                               |
| `F2 0F 10 /r`              | `MOVSD xmm1, m64`                 | SSE2               | Load scalar double precision floating-point value from m64 to xmm1 register.                                |
| `F2 0F 11 /r`              | `MOVSD xmm1/m64, xmm2`            | SSE2               | Move scalar double precision floating-point value from xmm2 register to xmm1/m64.                           |
| `VEX.LIG.F2.0F.WIG 10 /r`  | `VMOVSD xmm1, xmm2, xmm3`         | AVX                | Merge scalar double precision floating-point value from xmm2 and xmm3 to xmm1 register.                     |
| `VEX.LIG.F2.0F.WIG 10 /r`  | `VMOVSD xmm1, m64`                | AVX                | Load scalar double precision floating-point value from m64 to xmm1 register.                                |
| `VEX.LIG.F2.0F.WIG 11 /r`  | `VMOVSD xmm1, xmm2, xmm3`         | AVX                | Merge scalar double precision floating-point value from xmm2 and xmm3 registers to xmm1.                    |
| `VEX.LIG.F2.0F.WIG 11 /r`  | `VMOVSD m64, xmm1`                | AVX                | Store scalar double precision floating-point value from xmm1 register to m64.                               |
| `EVEX.LLIG.F2.0F.W1 10 /r` | `VMOVSD xmm1 {k1}{z}, xmm2, xmm3` | AVX512F OR AVX10.1 | Merge scalar double precision floating-point value from xmm2 and xmm3 registers to xmm1 under writemask k1. |
| `EVEX.LLIG.F2.0F.W1 10 /r` | `VMOVSD xmm1 {k1}{z}, m64`        | AVX512F OR AVX10.1 | Load scalar double precision floating-point value from m64 to xmm1 register under writemask k1.             |
| `EVEX.LLIG.F2.0F.W1 11 /r` | `VMOVSD xmm1 {k1}{z}, xmm2, xmm3` | AVX512F OR AVX10.1 | Merge scalar double precision floating-point value from xmm2 and xmm3 registers to xmm1 under writemask k1. |
| `EVEX.LLIG.F2.0F.W1 11 /r` | `VMOVSD m64 {k1}, xmm1`           | AVX512F OR AVX10.1 | Store scalar double precision floating-point value from xmm1 register to m64 under writemask k1.            |

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf) uses the name for two
instructions. The string entry calls MOVSD the "doubleword move" among its "move string"
instructions; the SSE2 entry's title names the other one, Move or Merge Scalar Double Precision
Floating-Point Value. Which one is meant shows in the operands: the string move doesn't take any,
the scalar move takes XMM registers or a 64-bit memory location.

For the string move with DF=0, `rsi = 0x2000` and `rdi = 0x3000`, higher addresses on top:

```
address    before movsd               after movsd
0x3004     0x00000000                 0x00000000          <- rdi
0x3000     0x00000000       <- rdi    0x44434241
0x2004     0x48474645                 0x48474645          <- rsi
0x2000     0x44434241       <- rsi    0x44434241
```

The doubleword at `rsi` is copied to `rdi`, and with DF=0 both registers step up by 4 to the next
doubleword.

For the scalar move, each row starting from the `xmm1` above, with 5.0 in the 8 bytes at `rdi`:

```
quadword                  1          0
xmm1                    2.0        1.0
xmm2                    4.0        3.0
[rdi]                              5.0
                ----------------------
movsd xmm1, xmm2        2.0        3.0
movsd xmm1, [rdi]       0.0        5.0
```

The register form replaces the low quadword and leaves the high one; the load from memory also
zeroes the high quadword.

## Related

- [`movs`](movs.md), [`movsb`](movsb.md), [`movsw`](movsw.md), [`movsq`](movsq.md) -- the other
  string moves.
- [`vmovsd`](vmovsd.md) -- the VEX form of the scalar move.
- [`movss`](movss.md) -- moves a scalar single precision value.
- [`movq`](movq.md) -- moves a quadword between XMM registers and memory.
