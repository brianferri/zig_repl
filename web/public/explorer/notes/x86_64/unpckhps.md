# `unpckhps` -- **Unp**a**ck** and Interleave **H**igh **P**acked **S**ingle Precision Floating-Point Values

[UNPCKHPS -- Unpack and Interleave High Packed Single Precision Floating-Point
Values](sdm/unpckhps.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                               |
| ------------- | -------------------------- | ----- | --------------------------------------------------------------------------------------------------------- |
| `NP 0F 15 /r` | `UNPCKHPS xmm1, xmm2/m128` | SSE   | Unpacks and Interleaves single precision floating-point values from high quadwords of xmm1 and xmm2/m128. |

For `unpckhps xmm1, xmm2`, dword 0 on the right, the high two values of each register interleave,
starting with dword 2 of `xmm1`:

```
dword            3     2     1     0
xmm1            a3    a2    a1    a0
xmm2            b3    b2    b1    b0
            ------------------------
xmm1            b3    a3    b2    a2
```

Dwords 0 and 1 of both inputs don't reach the result.

## Related

- [`vunpckhps`](vunpckhps.md) -- the VEX and EVEX forms.
- [`unpcklps`](unpcklps.md) -- interleaves the low values.
- [`unpckhpd`](unpckhpd.md) -- interleaves the high double precision values.
