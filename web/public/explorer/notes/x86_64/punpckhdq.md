# `punpckhdq` -- **Unp**a**ck** and Interleave **H**igh-Order **D**oublewords

[PUNPCKHBW/PUNPCKHWD/PUNPCKHDQ/PUNPCKHQDQ -- Unpack High Data](sdm/punpckhbw.md)

## Opcodes

| Opcode        | Instruction                 | CPUID | Description                                                                     |
| ------------- | --------------------------- | ----- | ------------------------------------------------------------------------------- |
| `NP 0F 6A /r` | `PUNPCKHDQ mm, mm/m64`      | MMX   | Unpack and interleave high-order doublewords from mm and mm/m64 into mm.        |
| `66 0F 6A /r` | `PUNPCKHDQ xmm1, xmm2/m128` | SSE2  | Unpack and interleave high-order doublewords from xmm1 and xmm2/m128 into xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The SDM doesn't spell out the `p` or the `q`.

For `punpckhdq xmm1, xmm2`, dword 0 on the right, the high 2 doublewords of each register
interleave, starting with dword 2 of `xmm1`:

```
dword            3     2     1     0
xmm1            a3    a2    a1    a0
xmm2            b3    b2    b1    b0
            ------------------------
xmm1            b3    a3    b2    a2
```

Dwords 0 and 1 of both inputs don't reach the result.

## Related

- [`vpunpckhdq`](vpunpckhdq.md) -- the VEX and EVEX forms.
- [`punpckldq`](punpckldq.md) -- interleaves the low-order doublewords.
- [`punpckhwd`](punpckhwd.md), [`punpckhqdq`](punpckhqdq.md) -- interleave high-order words or
  quadwords.
- [`unpckhps`](unpckhps.md) -- interleaves high-order single precision values.
