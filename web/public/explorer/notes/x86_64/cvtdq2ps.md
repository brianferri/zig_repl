# `cvtdq2ps` -- **C**on**v**er**t** Packed **D**oubleword Integers to (**2**) **P**acked **S**ingle Precision Floating-Point Values

[CVTDQ2PS -- Convert Packed Doubleword Integers to Packed Single Precision
Floating-Point Values](sdm/cvtdq2ps.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                                                 |
| ------------- | -------------------------- | ----- | --------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 5B /r` | `CVTDQ2PS xmm1, xmm2/m128` | SSE2  | Convert four packed signed doubleword integers from xmm2/mem to four packed single precision floating-point values in xmm1. |

The SDM doesn't spell out the `q` in `cvtdq2ps`.

For `cvtdq2ps xmm1, xmm2` under MXCSR's reset value (1F80H), which rounds to nearest even, dword 0
on the right:

```
lane            3          2          1          0
xmm2          100         -3   16777217          7
      --------------------------------------------
xmm1          100         -3   16777216          7
```

16777217 needs 25 significant bits and a single precision value holds 24, so lane 1 rounds to the
even neighbor, 16777216.

## Related

- [`vcvtdq2ps`](vcvtdq2ps.md) -- the VEX and EVEX forms.
- [`cvtps2dq`](cvtps2dq.md) -- converts back, rounding.
- [`cvttps2dq`](cvttps2dq.md) -- converts back, truncating.
- [`cvtdq2pd`](cvtdq2pd.md) -- converts to double precision.
- [`cvtpi2ps`](cvtpi2ps.md) -- converts doublewords from an MMX register.
