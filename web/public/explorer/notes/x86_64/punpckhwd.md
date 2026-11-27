# `punpckhwd` -- **Unp**a**ck** and Interleave **H**igh-Order **W**ords

[PUNPCKHBW/PUNPCKHWD/PUNPCKHDQ/PUNPCKHQDQ -- Unpack High Data](sdm/punpckhbw.md)

## Opcodes

| Opcode        | Instruction                 | CPUID | Description                                                               |
| ------------- | --------------------------- | ----- | ------------------------------------------------------------------------- |
| `NP 0F 69 /r` | `PUNPCKHWD mm, mm/m64`      | MMX   | Unpack and interleave high-order words from mm and mm/m64 into mm.        |
| `66 0F 69 /r` | `PUNPCKHWD xmm1, xmm2/m128` | SSE2  | Unpack and interleave high-order words from xmm1 and xmm2/m128 into xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The SDM doesn't spell out the `p` or the `d`.

For `punpckhwd xmm1, xmm2`, word 0 on the right, the high 4 words of each register interleave,
starting with word 4 of `xmm1`:

```
word             7     6     5     4     3     2     1     0
xmm1            a7    a6    a5    a4    a3    a2    a1    a0
xmm2            b7    b6    b5    b4    b3    b2    b1    b0
            ------------------------------------------------
xmm1            b7    a7    b6    a6    b5    a5    b4    a4
```

Words 0 to 3 of both inputs don't reach the result.

## Related

- [`vpunpckhwd`](vpunpckhwd.md) -- the VEX and EVEX forms.
- [`punpcklwd`](punpcklwd.md) -- interleaves the low-order words.
- [`punpckhbw`](punpckhbw.md), [`punpckhdq`](punpckhdq.md) -- interleave high-order bytes or
  doublewords.
