# `punpckhbw` -- **Unp**a**ck** and Interleave **H**igh-Order **B**ytes

[PUNPCKHBW/PUNPCKHWD/PUNPCKHDQ/PUNPCKHQDQ -- Unpack High Data](sdm/punpckhbw.md)

## Opcodes

| Opcode        | Instruction                 | CPUID | Description                                                               |
| ------------- | --------------------------- | ----- | ------------------------------------------------------------------------- |
| `NP 0F 68 /r` | `PUNPCKHBW mm, mm/m64`      | MMX   | Unpack and interleave high-order bytes from mm and mm/m64 into mm.        |
| `66 0F 68 /r` | `PUNPCKHBW xmm1, xmm2/m128` | SSE2  | Unpack and interleave high-order bytes from xmm1 and xmm2/m128 into xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

The SDM doesn't spell out the `p` or the `w`.

For `punpckhbw xmm1, xmm2`, byte 0 on the right, the high 8 bytes of each register interleave,
starting with byte 8 of `xmm1`:

```
byte    15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
xmm1   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
xmm2   b15 b14 b13 b12 b11 b10  b9  b8  b7  b6  b5  b4  b3  b2  b1  b0
      ----------------------------------------------------------------
xmm1   b15 a15 b14 a14 b13 a13 b12 a12 b11 a11 b10 a10  b9  a9  b8  a8
```

Bytes 0 to 7 of both inputs don't reach the result.

## Related

- [`vpunpckhbw`](vpunpckhbw.md) -- the VEX and EVEX forms.
- [`punpcklbw`](punpcklbw.md) -- interleaves the low-order bytes.
- [`punpckhwd`](punpckhwd.md) -- interleaves high-order words.
