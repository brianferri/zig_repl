# `vcvtsd2si` -- **V**EX-Encoded **C**on**v**er**t** **S**calar **D**ouble Precision Floating-Point Value to (**2**) **S**igned **I**nteger

[CVTSD2SI -- Convert Scalar Double Precision Floating-Point Value to Signed
Integer](sdm/cvtsd2si.md)

| Opcode                     | Instruction                   | CPUID              | Description                                                                                                            |
| -------------------------- | ----------------------------- | ------------------ | ---------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F2.0F.W0 2D /r`   | `VCVTSD2SI r32, xmm1/m64`     | AVX                | Convert one double precision floating-point value from xmm1/m64 to one signed doubleword integer r32.                  |
| `VEX.LIG.F2.0F.W1 2D /r`   | `VCVTSD2SI r64, xmm1/m64`     | AVX                | Convert one double precision floating-point value from xmm1/m64 to one signed quadword integer sign-extended into r64. |
| `EVEX.LLIG.F2.0F.W0 2D /r` | `VCVTSD2SI r32, xmm1/m64{er}` | AVX512F OR AVX10.1 | Convert one double precision floating-point value from xmm1/m64 to one signed doubleword integer r32.                  |
| `EVEX.LLIG.F2.0F.W1 2D /r` | `VCVTSD2SI r64, xmm1/m64{er}` | AVX512F OR AVX10.1 | Convert one double precision floating-point value from xmm1/m64 to one signed quadword integer sign-extended into r64. |

> 1. Software should ensure VCVTSD2SI is encoded with VEX.L=0. Encoding VCVTSD2SI with VEX.L=1 may
> encounter unpredictable behavior across different processor generations.

> 2. VEX.W1/EVEX.W1 in non-64 bit is ignored; the instructions behaves as if the W0 version is
> used.

The two VEX rows carry note 1 on their opcode; the W1 rows carry note 2 on their 64/32 bit mode
support, `V/N.E.`.

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The entry says an inexact result "is rounded according to the rounding control bits in the
MXCSR register".

Four separate conversions into `r32`, one per column, under MXCSR's reset value (1F80H), which
rounds to nearest even, with [`vcvttsd2si`](vcvttsd2si.md) below for comparison:

```
case                        4            3            2            1
xmm1[63:0]         3000000000        -2.75         -1.5          2.5
                ----------------------------------------------------
vcvtsd2si r32     -2147483648           -3           -2            2
vcvttsd2si r32    -2147483648           -2           -1            2
```

2.5 and -1.5 sit halfway and go to the even neighbor, and -2.75 goes to -3; truncation drops the
fraction. 3000000000 is past the largest doubleword, so both return the integer indefinite value
80000000H, -2147483648, when the invalid exception is masked.

## Related

- [`cvtsd2si`](cvtsd2si.md) -- the legacy SSE2 form.
- [`vcvttsd2si`](vcvttsd2si.md) -- truncates.
- [`vcvtss2si`](vcvtss2si.md) -- converts a single precision value.
- [`vcvtsi2sd`](vcvtsi2sd.md) -- converts back.
