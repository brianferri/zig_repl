# `vcvtsd2ss` -- **V**EX-Encoded **C**on**v**er**t** **S**calar **D**ouble Precision Floating-Point Value to (**2**) **S**calar **S**ingle Precision Floating-Point Value

[CVTSD2SS -- Convert Scalar Double Precision Floating-Point Value to Scalar Single
Precision Floating-Point Value](sdm/cvtsd2ss.md)

| Opcode                     | Instruction                                  | CPUID              | Description                                                                                                                                                     |
| -------------------------- | -------------------------------------------- | ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F2.0F.WIG 5A /r`  | `VCVTSD2SS xmm1,xmm2, xmm3/m64`              | AVX                | Convert one double precision floating-point value in xmm3/m64 to one single precision floating-point value and merge with high bits in xmm2.                    |
| `EVEX.LLIG.F2.0F.W1 5A /r` | `VCVTSD2SS xmm1 {k1}{z}, xmm2, xmm3/m64{er}` | AVX512F OR AVX10.1 | Convert one double precision floating-point value in xmm3/m64 to one single precision floating-point value and merge with high bits in xmm2 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vcvtsd2ss xmm1, xmm2, xmm3` under MXCSR's reset value (1F80H), which rounds to nearest even,
each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm2             4           3           2           1
xmm3                       9.5                16777217
      ------------------------------------------------
xmm1             4           3           2    16777216
```

Floats 1 to 3 come from xmm2 and float 0 is the low double of xmm3, narrowed to the even neighbor;
the bits above 127 are zeroed.

## Related

- [`cvtsd2ss`](cvtsd2ss.md) -- the legacy SSE2 form.
- [`vcvtss2sd`](vcvtss2sd.md) -- converts back.
- [`vcvtpd2ps`](vcvtpd2ps.md) -- converts every element.
