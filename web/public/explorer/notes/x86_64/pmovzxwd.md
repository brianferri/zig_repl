# `pmovzxwd` -- **P**acked **Mov**e **Z**ero E**x**tend, **W**ord to **D**word

[PMOVZX -- Packed Move With Zero Extend](sdm/pmovzx.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                                                                              |
| ---------------- | ------------------------- | ------ | -------------------------------------------------------------------------------------------------------- |
| `66 0f 38 33 /r` | `PMOVZXWD xmm1, xmm2/m64` | SSE4_1 | Zero extend 4 packed 16-bit integers in the low 8 bytes of xmm2/m64 to 4 packed 32-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-68).

For `pmovzxwd xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2    0005  9c00  4000  fffe  0001  ffff  7fff  8000
      ------------------------------------------------
xmm1      00000001    0000ffff    00007fff    00008000
```

The low 4 words of xmm2 widen, each filling a doubleword of xmm1 with zeros above it: 8000 becomes
00008000, a positive number, and 7fff becomes 00007fff. The other 4 words aren't read.

## Related

- [`vpmovzxwd`](vpmovzxwd.md) -- the VEX form.
- [`pmovsxwd`](pmovsxwd.md) -- sign extends.
- [`pmovzxwq`](pmovzxwq.md) -- zero extends words to quadwords.
- [`punpcklwd`](punpcklwd.md) -- interleaves low words.
