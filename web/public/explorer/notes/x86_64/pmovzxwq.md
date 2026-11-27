# `pmovzxwq` -- **P**acked **Mov**e **Z**ero E**x**tend, **W**ord to **Q**word

[PMOVZX -- Packed Move With Zero Extend](sdm/pmovzx.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                                                                              |
| ---------------- | ------------------------- | ------ | -------------------------------------------------------------------------------------------------------- |
| `66 0f 38 34 /r` | `PMOVZXWQ xmm1, xmm2/m32` | SSE4_1 | Zero extend 2 packed 16-bit integers in the low 4 bytes of xmm2/m32 to 2 packed 64-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-68).

For `pmovzxwq xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2    0005  9c00  4000  fffe  0001  ffff  7fff  8000
      ------------------------------------------------
xmm1          0000000000007fff        0000000000008000
```

The low 2 words of xmm2 widen, each filling a quadword of xmm1 with zeros above it: 8000 becomes
0000000000008000, a positive number, and 7fff becomes 0000000000007fff. The other 6 words aren't
read.

## Related

- [`vpmovzxwq`](vpmovzxwq.md) -- the VEX form.
- [`pmovsxwq`](pmovsxwq.md) -- sign extends.
- [`pmovzxwd`](pmovzxwd.md) -- zero extends words to doublewords.
