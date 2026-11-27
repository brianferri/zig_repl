# `cvtsd2si` -- **C**on**v**er**t** **S**calar **D**ouble Precision Floating-Point Value to (**2**) **S**igned **I**nteger

[CVTSD2SI -- Convert Scalar Double Precision Floating-Point Value to Signed
Integer](sdm/cvtsd2si.md)

## Opcodes

| Opcode              | Instruction              | CPUID | Description                                                                                                            |
| ------------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------------------------------------------- |
| `F2 0F 2D /r`       | `CVTSD2SI r32, xmm1/m64` | SSE2  | Convert one double precision floating-point value from xmm1/m64 to one signed doubleword integer r32.                  |
| `F2 REX.W 0F 2D /r` | `CVTSD2SI r64, xmm1/m64` | SSE2  | Convert one double precision floating-point value from xmm1/m64 to one signed quadword integer sign-extended into r64. |

An inexact result is rounded by the rounding control bits in MXCSR.

Four separate conversions into `r32`, one per column, under MXCSR's reset value (1F80H), which
rounds to nearest even, with [`cvttsd2si`](cvttsd2si.md) below for comparison:

```
case                        4            3            2            1
xmm1[63:0]         3000000000        -2.75         -1.5          2.5
                ----------------------------------------------------
cvtsd2si r32      -2147483648           -3           -2            2
cvttsd2si r32     -2147483648           -2           -1            2
```

2.5 and -1.5 sit halfway and go to the even neighbor, and -2.75 goes to -3; truncation drops the
fraction. 3000000000 is past the largest doubleword, so both return the integer indefinite value
80000000H, -2147483648, when the invalid exception is masked.

## Related

- [`vcvtsd2si`](vcvtsd2si.md) -- the VEX and EVEX forms.
- [`cvttsd2si`](cvttsd2si.md) -- truncates.
- [`cvtsi2sd`](cvtsi2sd.md) -- converts back.
- [`cvtss2si`](cvtss2si.md) -- converts a single precision value.
