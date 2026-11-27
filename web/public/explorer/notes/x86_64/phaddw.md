# `phaddw` -- **P**acked **H**orizontal **Add** **W**ords

[PHADDW/PHADDD -- Packed Horizontal Add](sdm/phaddw.md)

## Opcodes

| Opcode           | Instruction              | CPUID | Description                                     |
| ---------------- | ------------------------ | ----- | ----------------------------------------------- |
| `NP 0F 38 01 /r` | `PHADDW mm1, mm2/m64`    | SSSE3 | Add 16-bit integers horizontally, pack to mm1.  |
| `66 0F 38 01 /r` | `PHADDW xmm1, xmm2/m128` | SSSE3 | Add 16-bit integers horizontally, pack to xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The MMX register form carries that note in the SDM.

The name is the one the SDM's Appendix B gives it (Table B-32, Volume 2D, page B-59). The sums
wrap: the entry says it "does not set bits in the EFLAGS register to indicate overflow and/or a
carry".

Each result word is the sum of a pair of neighbouring words. For `phaddw xmm1, xmm2`, word 0 on
the right:

```
word               7       6       5       4       3       2       1       0
xmm1               8       7       6       5       4       3       2       1
xmm2           32767       1      60      50      40      30      20      10
            ----------------------------------------------------------------
xmm1          -32768     110      70      30      15      11       7       3
```

The pairs of `xmm1` fill words 0 to 3 and the pairs of `xmm2` fill words 4 to 7. Word 7 is
32767 + 1, which wraps to -32768.

## Related

- [`vphaddw`](vphaddw.md) -- the VEX form.
- [`phaddsw`](phaddsw.md) -- saturates the sums.
- [`phaddd`](phaddd.md) -- the doubleword version.
- [`phsubw`](phsubw.md) -- subtracts horizontally.
- [`paddw`](paddw.md) -- adds element by element.
