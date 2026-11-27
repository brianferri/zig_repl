# `punpcklwd` -- **Unp**a**ck** **L**ow-Order **W**ords

[PUNPCKLBW/PUNPCKLWD/PUNPCKLDQ/PUNPCKLQDQ -- Unpack Low Data](sdm/punpcklbw.md)

## Opcodes

| Opcode        | Instruction                 | CPUID | Description                                                   |
| ------------- | --------------------------- | ----- | ------------------------------------------------------------- |
| `NP 0F 61 /r` | `PUNPCKLWD mm, mm/m32`      | MMX   | Interleave low-order words from mm and mm/m32 into mm.        |
| `66 0F 61 /r` | `PUNPCKLWD xmm1, xmm2/m128` | SSE2  | Interleave low-order words from xmm1 and xmm2/m128 into xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name joins the SDM's title, "Unpack Low Data", and its row, "Interleave low-order words". The
SDM doesn't spell out the `p` or the `d`.

For `punpcklwd xmm1, xmm2`, word 0 on the right, the low 4 words of each register interleave,
starting with word 0 of `xmm1`:

```
word             7     6     5     4     3     2     1     0
xmm1            a7    a6    a5    a4    a3    a2    a1    a0
xmm2            b7    b6    b5    b4    b3    b2    b1    b0
            ------------------------------------------------
xmm1            b3    a3    b2    a2    b1    a1    b0    a0
```

Words 4 to 7 of both inputs don't reach the result.

## Related

- [`vpunpcklwd`](vpunpcklwd.md) -- the VEX and EVEX forms.
- [`punpckhwd`](punpckhwd.md) -- interleaves the high-order words.
- [`punpcklbw`](punpcklbw.md), [`punpckldq`](punpckldq.md) -- interleave low-order bytes or
  doublewords.
