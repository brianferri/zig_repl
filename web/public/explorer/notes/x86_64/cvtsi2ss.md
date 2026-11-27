# `cvtsi2ss` -- **C**on**v**er**t** **S**igned **I**nteger to (**2**) **S**calar **S**ingle Precision Floating-Point Value

[CVTSI2SS -- Convert Signed Integer to Scalar Single Precision Floating-Point
Value](sdm/cvtsi2ss.md)

## Opcodes

| Opcode              | Instruction            | CPUID | Description                                                                                            |
| ------------------- | ---------------------- | ----- | ------------------------------------------------------------------------------------------------------ |
| `F3 0F 2A /r`       | `CVTSI2SS xmm1, r/m32` | SSE   | Convert one signed doubleword integer from r/m32 to one single precision floating-point value in xmm1. |
| `F3 REX.W 0F 2A /r` | `CVTSI2SS xmm1, r/m64` | SSE   | Convert one signed quadword integer from r/m64 to one single precision floating-point value in xmm1.   |

For `cvtsi2ss xmm1, eax` with eax = 16777217, under MXCSR's reset value (1F80H), which rounds to
nearest even, dword 0 on the right:

```
lane            3          2          1          0
xmm1          4.5         -3       0.25          1
eax                                       16777217
      --------------------------------------------
xmm1          4.5         -3       0.25   16777216
```

Only lane 0 changes, and lanes 1 to 3 keep what xmm1 held. 16777217 needs 25 significant bits, one
more than a float holds, so it rounds to the even neighbor.

## Related

- [`vcvtsi2ss`](vcvtsi2ss.md) -- the VEX and EVEX forms.
- [`cvtss2si`](cvtss2si.md) -- converts the other way, rounding.
- [`cvttss2si`](cvttss2si.md) -- converts the other way, truncating.
- [`cvtsi2sd`](cvtsi2sd.md) -- converts to a double precision value.
