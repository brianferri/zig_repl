# `vcvttsd2si` -- **V**EX-Encoded **C**on**v**er**t** With **T**runcation **S**calar **D**ouble Precision Floating-Point Value to (**2**) **S**igned **I**nteger

[CVTTSD2SI -- Convert With Truncation Scalar Double Precision Floating-Point Value to
Signed Integer](sdm/cvttsd2si.md)

| Opcode                     | Instruction                     | CPUID              | Description                                                                                                               |
| -------------------------- | ------------------------------- | ------------------ | ------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F2.0F.W0 2C /r`   | `VCVTTSD2SI r32, xmm1/m64`      | AVX                | Convert one double precision floating-point value from xmm1/m64 to one signed doubleword integer in r32 using truncation. |
| `VEX.LIG.F2.0F.W1 2C /r`   | `VCVTTSD2SI r64, xmm1/m64`      | AVX                | Convert one double precision floating-point value from xmm1/m64 to one signed quadword integer in r64 using truncation.   |
| `EVEX.LLIG.F2.0F.W0 2C /r` | `VCVTTSD2SI r32, xmm1/m64{sae}` | AVX512F OR AVX10.1 | Convert one double precision floating-point value from xmm1/m64 to one signed doubleword integer in r32 using truncation. |
| `EVEX.LLIG.F2.0F.W1 2C /r` | `VCVTTSD2SI r64, xmm1/m64{sae}` | AVX512F OR AVX10.1 | Convert one double precision floating-point value from xmm1/m64 to one signed quadword integer in r64 using truncation.   |

> 1. Software should ensure VCVTTSD2SI is encoded with VEX.L=0. Encoding VCVTTSD2SI with VEX.L=1
> may encounter unpredictable behavior across different processor generations.

> 2. For this specific instruction, VEX.W/EVEX.W in non-64 bit is ignored; the instructions
> behaves as if the W0 version is used.

The two VEX rows carry note 1 on their opcode; the W1 rows carry note 2 on their 64/32 bit mode
support, `V/N.E.`.

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Four separate conversions into `r32`, one per column, with [`vcvtsd2si`](vcvtsd2si.md) below for
comparison, which rounds to nearest even under MXCSR's reset value (1F80H):

```
case                        4            3            2            1
xmm1[63:0]         3000000000        -2.75         -1.5          2.5
                ----------------------------------------------------
vcvttsd2si r32    -2147483648           -2           -1            2
vcvtsd2si r32     -2147483648           -3           -2            2
```

Truncation drops the fraction, so -2.75 becomes -2 where rounding gives -3. 3000000000 is past the
largest doubleword, so both return the integer indefinite value 80000000H, -2147483648, when the
invalid exception is masked.

## Related

- [`cvttsd2si`](cvttsd2si.md) -- the legacy SSE2 form.
- [`vcvtsd2si`](vcvtsd2si.md) -- rounds with the MXCSR rounding control.
- [`vcvttss2si`](vcvttss2si.md) -- truncates a single precision value.
- [`vcvtsi2sd`](vcvtsi2sd.md) -- converts back.
