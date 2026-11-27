# `vcvtsi2ss` -- **V**EX-Encoded **C**on**v**er**t** **S**igned **I**nteger to (**2**) **S**calar **S**ingle Precision Floating-Point Value

[CVTSI2SS -- Convert Signed Integer to Scalar Single Precision Floating-Point
Value](sdm/cvtsi2ss.md)

| Opcode                     | Instruction                       | CPUID              | Description                                                                                            |
| -------------------------- | --------------------------------- | ------------------ | ------------------------------------------------------------------------------------------------------ |
| `VEX.LIG.F3.0F.W0 2A /r`   | `VCVTSI2SS xmm1, xmm2, r/m32`     | AVX                | Convert one signed doubleword integer from r/m32 to one single precision floating-point value in xmm1. |
| `VEX.LIG.F3.0F.W1 2A /r`   | `VCVTSI2SS xmm1, xmm2, r/m64`     | AVX                | Convert one signed quadword integer from r/m64 to one single precision floating-point value in xmm1.   |
| `EVEX.LLIG.F3.0F.W0 2A /r` | `VCVTSI2SS xmm1, xmm2, r/m32{er}` | AVX512F OR AVX10.1 | Convert one signed doubleword integer from r/m32 to one single precision floating-point value in xmm1. |
| `EVEX.LLIG.F3.0F.W1 2A /r` | `VCVTSI2SS xmm1, xmm2, r/m64{er}` | AVX512F OR AVX10.1 | Convert one signed quadword integer from r/m64 to one single precision floating-point value in xmm1.   |

> 1. VEX.W1/EVEX.W1 in non-64 bit is ignored; the instructions behaves as if the W0 version is
> used.

The W1 rows carry that note on their 64/32 bit mode support, `V/N.E.`.

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vcvtsi2ss xmm1, xmm2, eax` with eax = 16777217, under MXCSR's reset value (1F80H), which rounds
to nearest even, dword 0 on the right:

```
lane            3          2          1          0
xmm2          4.5         -3       0.25          1
eax                                       16777217
      --------------------------------------------
xmm1          4.5         -3       0.25   16777216
```

Lanes 1 to 3 come from xmm2 and lane 0 is the converted integer, rounded to the even neighbor; the
bits above 127 are zeroed.

## Related

- [`cvtsi2ss`](cvtsi2ss.md) -- the legacy SSE form.
- [`vcvtsi2sd`](vcvtsi2sd.md) -- converts to double precision.
- [`vcvtss2si`](vcvtss2si.md) -- converts back, rounding.
- [`vcvttss2si`](vcvttss2si.md) -- converts back, truncating.
