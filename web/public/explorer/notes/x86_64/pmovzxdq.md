# `pmovzxdq` -- **P**acked **Mov**e **Z**ero E**x**tend, **D**word to **Q**word

[PMOVZX -- Packed Move With Zero Extend](sdm/pmovzx.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                                                                              |
| ---------------- | ------------------------- | ------ | -------------------------------------------------------------------------------------------------------- |
| `66 0f 38 35 /r` | `PMOVZXDQ xmm1, xmm2/m64` | SSE4_1 | Zero extend 2 packed 32-bit integers in the low 8 bytes of xmm2/m64 to 2 packed 64-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-68).

For `pmovzxdq xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2      00000001    ffffffff    7fffffff    80000000
      ------------------------------------------------
xmm1          000000007fffffff        0000000080000000
```

The low 2 doublewords of xmm2 widen, each filling a quadword of xmm1 with zeros above it: 80000000
becomes 0000000080000000, a positive number, and 7fffffff becomes 000000007fffffff. The other 2
doublewords aren't read.

## Related

- [`vpmovzxdq`](vpmovzxdq.md) -- the VEX form.
- [`pmovsxdq`](pmovsxdq.md) -- sign extends.
- [`punpckldq`](punpckldq.md) -- interleaves low doublewords.
