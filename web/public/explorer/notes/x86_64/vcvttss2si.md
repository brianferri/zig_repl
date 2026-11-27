# `vcvttss2si` -- **V**EX-Encoded **C**on**v**er**t** With **T**runcation **S**calar **S**ingle Precision Floating-Point Value to (**2**) **S**igned **I**nteger

[CVTTSS2SI -- Convert With Truncation Scalar Single Precision Floating-Point Value to
Signed Integer](sdm/cvttss2si.md)

| Opcode                     | Instruction                     | CPUID              | Description                                                                                                               |
| -------------------------- | ------------------------------- | ------------------ | ------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F3.0F.W0 2C /r`   | `VCVTTSS2SI r32, xmm1/m32`      | AVX                | Convert one single precision floating-point value from xmm1/m32 to one signed doubleword integer in r32 using truncation. |
| `VEX.LIG.F3.0F.W1 2C /r`   | `VCVTTSS2SI r64, xmm1/m32`      | AVX                | Convert one single precision floating-point value from xmm1/m32 to one signed quadword integer in r64 using truncation.   |
| `EVEX.LLIG.F3.0F.W0 2C /r` | `VCVTTSS2SI r32, xmm1/m32{sae}` | AVX512F OR AVX10.1 | Convert one single precision floating-point value from xmm1/m32 to one signed doubleword integer in r32 using truncation. |
| `EVEX.LLIG.F3.0F.W1 2C /r` | `VCVTTSS2SI r64, xmm1/m32{sae}` | AVX512F OR AVX10.1 | Convert one single precision floating-point value from xmm1/m32 to one signed quadword integer in r64 using truncation.   |

> 1. Software should ensure VCVTTSS2SI is encoded with VEX.L=0. Encoding VCVTTSS2SI with VEX.L=1
> may encounter unpredictable behavior across different processor generations.

> 2. For this specific instruction, VEX.W/EVEX.W in non-64 bit is ignored; the instructions
> behaves as if the W0 version is used.

The two VEX rows carry note 1 on their opcode; the W1 rows carry note 2 on their 64/32 bit mode
support, `V/N.E.`.

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Four separate conversions into `r32`, one per column, with [`vcvtss2si`](vcvtss2si.md) below for
comparison, which rounds to nearest even under MXCSR's reset value (1F80H):

```
case                        4            3            2            1
xmm1[31:0]         3000000000        -2.75         -1.5          2.5
                ----------------------------------------------------
vcvttss2si r32    -2147483648           -2           -1            2
vcvtss2si r32     -2147483648           -3           -2            2
```

Truncation drops the fraction, so -2.75 becomes -2 where rounding gives -3. 3000000000 is past the
largest doubleword, so both return the integer indefinite value 80000000H, -2147483648, when the
invalid exception is masked.

## Related

- [`cvttss2si`](cvttss2si.md) -- the legacy SSE form.
- [`vcvtss2si`](vcvtss2si.md) -- rounds with the MXCSR rounding control.
- [`vcvttsd2si`](vcvttsd2si.md) -- truncates a double precision value.
- [`vcvtsi2ss`](vcvtsi2ss.md) -- converts back.
