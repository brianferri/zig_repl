# `vcvtsi2sd` -- **V**EX-Encoded **C**on**v**er**t** **S**igned **I**nteger to (**2**) **S**calar **D**ouble Precision Floating-Point Value

[CVTSI2SD -- Convert Signed Integer to Scalar Double Precision Floating-Point
Value](sdm/cvtsi2sd.md)

| Opcode                     | Instruction                       | CPUID              | Description                                                                                            |
| -------------------------- | --------------------------------- | ------------------ | ------------------------------------------------------------------------------------------------------ |
| `VEX.LIG.F2.0F.W0 2A /r`   | `VCVTSI2SD xmm1, xmm2, r/m32`     | AVX                | Convert one signed doubleword integer from r/m32 to one double precision floating-point value in xmm1. |
| `VEX.LIG.F2.0F.W1 2A /r`   | `VCVTSI2SD xmm1, xmm2, r/m64`     | AVX                | Convert one signed quadword integer from r/m64 to one double precision floating-point value in xmm1.   |
| `EVEX.LLIG.F2.0F.W0 2A /r` | `VCVTSI2SD xmm1, xmm2, r/m32`     | AVX512F OR AVX10.1 | Convert one signed doubleword integer from r/m32 to one double precision floating-point value in xmm1. |
| `EVEX.LLIG.F2.0F.W1 2A /r` | `VCVTSI2SD xmm1, xmm2, r/m64{er}` | AVX512F OR AVX10.1 | Convert one signed quadword integer from r/m64 to one double precision floating-point value in xmm1.   |

> 1. VEX.W1/EVEX.W1 in non-64 bit is ignored; the instructions behaves as if the W0 version is
> used.

The W1 rows carry that note on their 64/32 bit mode support, `V/N.E.`.

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vcvtsi2sd xmm1, xmm2, rax` with rax = 2^53 + 1, under MXCSR's reset value (1F80H), which rounds
to nearest even, qword 0 on the right:

```
lane                   1                 0
xmm2                 6.5                 1
rax                       9007199254740993
      ------------------------------------
xmm1                 6.5  9007199254740992
```

The high double comes from xmm2 and the low one is the converted integer, rounded to the even
neighbor; the bits above 127 are zeroed.

## Related

- [`cvtsi2sd`](cvtsi2sd.md) -- the legacy SSE2 form.
- [`vcvtsi2ss`](vcvtsi2ss.md) -- converts to single precision.
- [`vcvtsd2si`](vcvtsd2si.md) -- converts back, rounding.
- [`vcvttsd2si`](vcvttsd2si.md) -- converts back, truncating.
