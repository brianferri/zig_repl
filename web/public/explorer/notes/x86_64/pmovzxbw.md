# `pmovzxbw` -- **P**acked **Mov**e **Z**ero E**x**tend, **B**yte to **W**ord

[PMOVZX -- Packed Move With Zero Extend](sdm/pmovzx.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                                                                             |
| ---------------- | ------------------------- | ------ | ------------------------------------------------------------------------------------------------------- |
| `66 0f 38 30 /r` | `PMOVZXBW xmm1, xmm2/m64` | SSE4_1 | Zero extend 8 packed 8-bit integers in the low 8 bytes of xmm2/m64 to 8 packed 16-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-68).

For `pmovzxbw xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2   11 22 33 44 55 66 77 88 05 9c 40 fe 01 ff 7f 80
      ------------------------------------------------
xmm1    0005  009c  0040  00fe  0001  00ff  007f  0080
```

The low 8 bytes of xmm2 widen, each filling a word of xmm1 with zeros above it: 80 becomes 0080, a
positive number, and 7f becomes 007f. The other 8 bytes aren't read.

## Related

- [`vpmovzxbw`](vpmovzxbw.md) -- the VEX form.
- [`pmovsxbw`](pmovsxbw.md) -- sign extends.
- [`pmovzxbd`](pmovzxbd.md), [`pmovzxbq`](pmovzxbq.md) -- zero extend bytes to doublewords or
  quadwords.
- [`punpcklbw`](punpcklbw.md) -- interleaves low bytes.
