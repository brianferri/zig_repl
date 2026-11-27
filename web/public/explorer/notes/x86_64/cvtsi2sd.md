# `cvtsi2sd` -- **C**on**v**er**t** **S**igned **I**nteger to (**2**) **S**calar **D**ouble Precision Floating-Point Value

[CVTSI2SD -- Convert Signed Integer to Scalar Double Precision Floating-Point
Value](sdm/cvtsi2sd.md)

## Opcodes

| Opcode              | Instruction              | CPUID | Description                                                                                              |
| ------------------- | ------------------------ | ----- | -------------------------------------------------------------------------------------------------------- |
| `F2 0F 2A /r`       | `CVTSI2SD xmm1, r32/m32` | SSE2  | Convert one signed doubleword integer from r32/m32 to one double precision floating-point value in xmm1. |
| `F2 REX.W 0F 2A /r` | `CVTSI2SD xmm1, r/m64`   | SSE2  | Convert one signed quadword integer from r/m64 to one double precision floating-point value in xmm1.     |

For `cvtsi2sd xmm1, rax` with rax = 2^53 + 1, under MXCSR's reset value (1F80H), which rounds to
nearest even, qword 0 on the right:

```
lane                   1                 0
xmm1                 6.5                 1
rax                       9007199254740993
      ------------------------------------
xmm1                 6.5  9007199254740992
```

Only the low double changes, and the high one keeps what xmm1 held. 2^53 + 1 needs 54 significant
bits, one more than a double holds, so it rounds to the even neighbor.

## Related

- [`vcvtsi2sd`](vcvtsi2sd.md) -- the VEX and EVEX forms.
- [`cvtsd2si`](cvtsd2si.md) -- converts back, rounding.
- [`cvttsd2si`](cvttsd2si.md) -- converts back, truncating.
- [`cvtsi2ss`](cvtsi2ss.md) -- converts to single precision.
