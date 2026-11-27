# `cvttsd2si` -- **C**on**v**er**t** With **T**runcation **S**calar **D**ouble Precision Floating-Point Value to (**2**) **S**igned **I**nteger

[CVTTSD2SI -- Convert With Truncation Scalar Double Precision Floating-Point Value to Signed
Integer](sdm/cvttsd2si.md)

## Opcodes

| Opcode              | Instruction               | CPUID | Description                                                                                                               |
| ------------------- | ------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------- |
| `F2 0F 2C /r`       | `CVTTSD2SI r32, xmm1/m64` | SSE2  | Convert one double precision floating-point value from xmm1/m64 to one signed doubleword integer in r32 using truncation. |
| `F2 REX.W 0F 2C /r` | `CVTTSD2SI r64, xmm1/m64` | SSE2  | Convert one double precision floating-point value from xmm1/m64 to one signed quadword integer in r64 using truncation.   |

An inexact result is truncated (rounded toward zero).

Four separate conversions into `r32`, one per column, with [`cvtsd2si`](cvtsd2si.md) below for
comparison, which rounds to nearest even under MXCSR's reset value (1F80H):

```
case                        4            3            2            1
xmm1[63:0]         3000000000        -2.75         -1.5          2.5
                ----------------------------------------------------
cvttsd2si r32     -2147483648           -2           -1            2
cvtsd2si r32      -2147483648           -3           -2            2
```

Truncation drops the fraction, so -2.75 becomes -2 where rounding gives -3. 3000000000 is past the
largest doubleword, so both return the integer indefinite value 80000000H, -2147483648, when the
invalid exception is masked.

## Related

- [`vcvttsd2si`](vcvttsd2si.md) -- the VEX and EVEX forms.
- [`cvtsd2si`](cvtsd2si.md) -- rounds by MXCSR.
- [`cvtsi2sd`](cvtsi2sd.md) -- converts back.
- [`cvttss2si`](cvttss2si.md) -- converts a single precision value.
