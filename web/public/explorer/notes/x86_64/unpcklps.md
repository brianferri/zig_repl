# `unpcklps` -- **Unp**a**ck** and Interleave **L**ow **P**acked **S**ingle Precision Floating-Point Values

[UNPCKLPS -- Unpack and Interleave Low Packed Single Precision Floating-Point
Values](sdm/unpcklps.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                              |
| ------------- | -------------------------- | ----- | -------------------------------------------------------------------------------------------------------- |
| `NP 0F 14 /r` | `UNPCKLPS xmm1, xmm2/m128` | SSE   | Unpacks and Interleaves single precision floating-point values from low quadwords of xmm1 and xmm2/m128. |

For `unpcklps xmm1, xmm2`, dword 0 on the right, the low two values of each register interleave,
starting with dword 0 of `xmm1`:

```
dword            3     2     1     0
xmm1            a3    a2    a1    a0
xmm2            b3    b2    b1    b0
            ------------------------
xmm1            b1    a1    b0    a0
```

Dwords 2 and 3 of both inputs don't reach the result.

## Related

- [`vunpcklps`](vunpcklps.md) -- the VEX and EVEX forms.
- [`unpckhps`](unpckhps.md) -- interleaves the high values.
- [`unpcklpd`](unpcklpd.md) -- interleaves the low double precision values.
