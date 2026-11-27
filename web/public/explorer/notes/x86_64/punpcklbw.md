# `punpcklbw` -- **Unp**a**ck** **L**ow-Order **B**ytes

[PUNPCKLBW/PUNPCKLWD/PUNPCKLDQ/PUNPCKLQDQ -- Unpack Low Data](sdm/punpcklbw.md)

## Opcodes

| Opcode        | Instruction                 | CPUID | Description                                                   |
| ------------- | --------------------------- | ----- | ------------------------------------------------------------- |
| `NP 0F 60 /r` | `PUNPCKLBW mm, mm/m32`      | MMX   | Interleave low-order bytes from mm and mm/m32 into mm.        |
| `66 0F 60 /r` | `PUNPCKLBW xmm1, xmm2/m128` | SSE2  | Interleave low-order bytes from xmm1 and xmm2/m128 into xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The name joins the SDM's title, "Unpack Low Data", and its row, "Interleave low-order bytes". The
SDM doesn't spell out the `p` or the `w`.

For `punpcklbw xmm1, xmm2`, byte 0 on the right, the low 8 bytes of each register interleave,
starting with byte 0 of `xmm1`:

```
xmm1   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
xmm2   b15 b14 b13 b12 b11 b10  b9  b8  b7  b6  b5  b4  b3  b2  b1  b0
      ----------------------------------------------------------------
xmm1    b7  a7  b6  a6  b5  a5  b4  a4  b3  a3  b2  a2  b1  a1  b0  a0
```

Bytes 8 to 15 of both inputs don't reach the result.

## Related

- [`vpunpcklbw`](vpunpcklbw.md) -- the VEX and EVEX forms.
- [`punpckhbw`](punpckhbw.md) -- interleaves the high-order bytes.
- [`punpcklwd`](punpcklwd.md) -- interleaves low-order words.
