# `pmovsxwd` -- **P**acked **Mov**e **S**ign E**x**tend, **W**ord to **D**word

[PMOVSX -- Packed Move With Sign Extend](sdm/pmovsx.md)

## Opcodes

| Opcode          | Instruction               | CPUID  | Description                                                                                              |
| --------------- | ------------------------- | ------ | -------------------------------------------------------------------------------------------------------- |
| `66 0f 38 23/r` | `PMOVSXWD xmm1, xmm2/m64` | SSE4_1 | Sign extend 4 packed 16-bit integers in the low 8 bytes of xmm2/m64 to 4 packed 32-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-67).

For `pmovsxwd xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2    0005  9c00  4000  fffe  0001  ffff  7fff  8000
      ------------------------------------------------
xmm1      00000001    ffffffff    00007fff    ffff8000
```

The low 4 words of xmm2 widen, each filling a doubleword of xmm1 with copies of its top bit above
it: 8000 becomes ffff8000, the same negative number, and 7fff becomes 00007fff. The other 4 words
aren't read.

## Related

- [`vpmovsxwd`](vpmovsxwd.md) -- the VEX form.
- [`pmovzxwd`](pmovzxwd.md) -- zero extends.
- [`pmovsxwq`](pmovsxwq.md) -- sign extends words to quadwords.
- [`punpcklwd`](punpcklwd.md) -- interleaves low words.
