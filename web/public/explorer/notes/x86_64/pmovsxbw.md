# `pmovsxbw` -- **P**acked **Mov**e **S**ign E**x**tend, **B**yte to **W**ord

[PMOVSX -- Packed Move With Sign Extend](sdm/pmovsx.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                                                                             |
| ---------------- | ------------------------- | ------ | ------------------------------------------------------------------------------------------------------- |
| `66 0f 38 20 /r` | `PMOVSXBW xmm1, xmm2/m64` | SSE4_1 | Sign extend 8 packed 8-bit integers in the low 8 bytes of xmm2/m64 to 8 packed 16-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-67).

For `pmovsxbw xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2   11 22 33 44 55 66 77 88 05 9c 40 fe 01 ff 7f 80
      ------------------------------------------------
xmm1    0005  ff9c  0040  fffe  0001  ffff  007f  ff80
```

The low 8 bytes of xmm2 widen, each filling a word of xmm1 with copies of its top bit above it: 80
becomes ff80, the same negative number, and 7f becomes 007f. The other 8 bytes aren't read.

## Related

- [`vpmovsxbw`](vpmovsxbw.md) -- the VEX form.
- [`pmovzxbw`](pmovzxbw.md) -- zero extends.
- [`pmovsxbd`](pmovsxbd.md), [`pmovsxbq`](pmovsxbq.md) -- sign extend bytes to doublewords or
  quadwords.
- [`punpcklbw`](punpcklbw.md) -- interleaves low bytes.
