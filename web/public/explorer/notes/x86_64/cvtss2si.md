# `cvtss2si` -- **C**on**v**er**t** **S**calar **S**ingle Precision Floating-Point Value to (**2**) **S**igned **I**nteger

[CVTSS2SI -- Convert Scalar Single Precision Floating-Point Value to Signed
Integer](sdm/cvtss2si.md)

## Opcodes

| Opcode              | Instruction              | CPUID | Description                                                                                              |
| ------------------- | ------------------------ | ----- | -------------------------------------------------------------------------------------------------------- |
| `F3 0F 2D /r`       | `CVTSS2SI r32, xmm1/m32` | SSE   | Convert one single precision floating-point value from xmm1/m32 to one signed doubleword integer in r32. |
| `F3 REX.W 0F 2D /r` | `CVTSS2SI r64, xmm1/m32` | SSE   | Convert one single precision floating-point value from xmm1/m32 to one signed quadword integer in r64.   |

Four separate conversions into `r32`, one per column, under MXCSR's reset value (1F80H), which
rounds to nearest even, with [`cvttss2si`](cvttss2si.md) below for comparison:

```
case                        4            3            2            1
xmm1[31:0]         3000000000        -2.75         -1.5          2.5
                ----------------------------------------------------
cvtss2si r32      -2147483648           -3           -2            2
cvttss2si r32     -2147483648           -2           -1            2
```

2.5 and -1.5 sit halfway and go to the even neighbor, and -2.75 goes to -3; truncation drops the
fraction. 3000000000 is past the largest doubleword, so both return the integer indefinite value
80000000H, -2147483648, when the invalid exception is masked.

## Related

- [`vcvtss2si`](vcvtss2si.md) -- the VEX and EVEX forms.
- [`cvttss2si`](cvttss2si.md) -- the same conversion, truncating.
- [`cvtsi2ss`](cvtsi2ss.md) -- converts the other way.
- [`cvtsd2si`](cvtsd2si.md) -- converts from a double precision value.
