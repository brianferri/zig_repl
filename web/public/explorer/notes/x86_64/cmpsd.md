# `cmpsd` -- **C**o**mp**are **S**tring **D**oubleword, or Compare Scalar Double

[CMPS/CMPSB/CMPSW/CMPSD/CMPSQ -- Compare String Operands](sdm/cmps.md)

## Opcodes

| Opcode | Instruction | Description                                                                                                                                                                                                |
| ------ | ----------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `A7`   | `CMPSD`     | For legacy mode, compare dword at address DS:(E)SI with dword at address ES:(E)DI; For 64-bit mode compare dword at address (R\|E)SI with dword at address (R\|E)DI. The status flags are set accordingly. |

[CMPSD -- Compare Scalar Double Precision Floating-Point Value](sdm/cmpsd.md)

## Opcodes

| Opcode                        | Instruction                                 | CPUID              | Description                                                                                                                                                                       |
| ----------------------------- | ------------------------------------------- | ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `F2 0F C2 /r ib`              | `CMPSD xmm1, xmm2/m64, imm8`                | SSE2               | Compare low double precision floating-point value in xmm2/m64 and xmm1 using bits 2:0 of imm8 as comparison predicate.                                                            |
| `VEX.LIG.F2.0F.WIG C2 /r ib`  | `VCMPSD xmm1, xmm2, xmm3/m64, imm8`         | AVX                | Compare low double precision floating-point value in xmm3/m64 and xmm2 using bits 4:0 of imm8 as comparison predicate.                                                            |
| `EVEX.LLIG.F2.0F.W1 C2 /r ib` | `VCMPSD k1 {k2}, xmm2, xmm3/m64{sae}, imm8` | AVX512F OR AVX10.1 | Compare low double precision floating-point value in xmm3/m64 and xmm2 using bits 4:0 of imm8 as comparison predicate with writemask k2 and leave the result in mask register k1. |

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf) uses the name for two
instructions. The string entry calls CMPSD the "doubleword comparison" among its "compare string"
instructions; the SSE2 entry's title names the other one, Compare Scalar Double Precision
Floating-Point Value. The compiler's encoding table lists both under the one mnemonic, told apart by
the operands: the [string compare](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/encodings.zon#L279)
takes none, the [scalar compare](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/encodings.zon#L1402)
takes an XMM register, an XMM register or 64-bit memory location, and an imm8.

For the string compare with DF=0, `rsi = 0x2000` and `rdi = 0x3000`, higher addresses on top:

```
address    before cmpsd               after cmpsd
0x3004     0x68676665                 0x68676665          <- rdi
0x3000     0x64636262       <- rdi    0x64636262
0x2004     0x68676665                 0x68676665          <- rsi
0x2000     0x64636261       <- rsi    0x64636261

ZF                                    0
CF                                    1
```

The doubleword at `rsi` minus the one at `rdi` borrows in the low byte, 0x61 - 0x62, so ZF=0 and
CF=1. With DF=0 both registers step up by 4 to the next doubleword.

For the scalar compare with predicate 1, which the SDM's table names LT_OS, "Less-than (ordered,
signaling)":

```
quadword                       1                     0
xmm1                         2.0                   1.0
xmm2                         9.0                   3.0
                  ------------------------------------
cmpsd xmm1, xmm2, 1          2.0    0xffffffffffffffff
```

1.0 < 3.0 is true, so the low quadword becomes all ones; the high quadword stays 2.0.

## Related

- [`cmps`](cmps.md), [`cmpsb`](cmpsb.md), [`cmpsw`](cmpsw.md), [`cmpsq`](cmpsq.md) -- the other
  string compares.
- [`vcmpsd`](vcmpsd.md) -- the VEX form of the scalar compare.
- [`cmpss`](cmpss.md) -- compares scalar single precision values.
- [`comisd`](comisd.md), [`ucomisd`](ucomisd.md) -- compare scalar doubles and set EFLAGS.
