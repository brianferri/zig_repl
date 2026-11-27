# `punpckldq` -- **Unp**a**ck** **L**ow-Order **D**oublewords

[PUNPCKLBW/PUNPCKLWD/PUNPCKLDQ/PUNPCKLQDQ -- Unpack Low Data](sdm/punpcklbw.md)

## Opcodes

| Opcode        | Instruction                 | CPUID | Description                                                         |
| ------------- | --------------------------- | ----- | ------------------------------------------------------------------- |
| `NP 0F 62 /r` | `PUNPCKLDQ mm, mm/m32`      | MMX   | Interleave low-order doublewords from mm and mm/m32 into mm.        |
| `66 0F 62 /r` | `PUNPCKLDQ xmm1, xmm2/m128` | SSE2  | Interleave low-order doublewords from xmm1 and xmm2/m128 into xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name joins the SDM's title, "Unpack Low Data", and its row, "Interleave low-order
doublewords". The SDM doesn't spell out the `p` or the `q`.

For `punpckldq xmm1, xmm2`, dword 0 on the right, the low 2 doublewords of each register
interleave, starting with dword 0 of `xmm1`:

```
dword            3     2     1     0
xmm1            a3    a2    a1    a0
xmm2            b3    b2    b1    b0
            ------------------------
xmm1            b1    a1    b0    a0
```

Dwords 2 and 3 of both inputs don't reach the result.

## Related

- [`vpunpckldq`](vpunpckldq.md) -- the VEX and EVEX forms.
- [`punpckhdq`](punpckhdq.md) -- interleaves the high-order doublewords.
- [`punpcklwd`](punpcklwd.md), [`punpcklqdq`](punpcklqdq.md) -- interleave low-order words or
  quadwords.
- [`unpcklps`](unpcklps.md) -- interleaves low-order single precision values.
