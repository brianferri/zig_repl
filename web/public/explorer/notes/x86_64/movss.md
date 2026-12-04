# `movss` -- **Mov**e or Merge **S**calar **S**ingle Precision Floating-Point Value

[MOVSS -- Move or Merge Scalar Single Precision Floating-Point Value](sdm/movss.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                       |
| ------------- | ---------------------- | ----- | --------------------------------------------------------------------------------- |
| `F3 0F 10 /r` | `MOVSS xmm1, xmm2`     | SSE   | Merge scalar single precision floating-point value from xmm2 to xmm1 register.    |
| `F3 0F 10 /r` | `MOVSS xmm1, m32`      | SSE   | Load scalar single precision floating-point value from m32 to xmm1 register.      |
| `F3 0F 11 /r` | `MOVSS xmm2/m32, xmm1` | SSE   | Move scalar single precision floating-point value from xmm1 register to xmm2/m32. |

Between registers, `movss xmm1, xmm2` replaces lane 0 and merges, lane 0 on the right:

```
lane           3   2   1   0
xmm1          a3  a2  a1  a0
xmm2          b3  b2  b1  b0
            ----------------
xmm1          a3  a2  a1  b0
```

From memory, `movss xmm1, m32` loads lane 0 and zeroes lanes 1 to 3:

```
lane           3   2   1   0
xmm1          a3  a2  a1  a0
m32                       m0
            ----------------
xmm1           0   0   0  m0
```

The register form leaves lanes 1 to 3 of `xmm1` unchanged; the load overwrites all four lanes.

## Related

- [`vmovss`](vmovss.md) -- the VEX and EVEX forms.
- [`movsd`](movsd.md) -- moves a scalar double precision value.
- [`movaps`](movaps.md), [`movups`](movups.md) -- move all four packed values.
