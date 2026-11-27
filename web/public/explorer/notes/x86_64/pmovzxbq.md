# `pmovzxbq` -- **P**acked **Mov**e **Z**ero E**x**tend, **B**yte to **Q**word

[PMOVZX -- Packed Move With Zero Extend](sdm/pmovzx.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                                                                             |
| ---------------- | ------------------------- | ------ | ------------------------------------------------------------------------------------------------------- |
| `66 0f 38 32 /r` | `PMOVZXBQ xmm1, xmm2/m16` | SSE4_1 | Zero extend 2 packed 8-bit integers in the low 2 bytes of xmm2/m16 to 2 packed 64-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-68).

For `pmovzxbq xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2   11 22 33 44 55 66 77 88 05 9c 40 fe 01 ff 7f 80
      ------------------------------------------------
xmm1          000000000000007f        0000000000000080
```

The low 2 bytes of xmm2 widen, each filling a quadword of xmm1 with zeros above it: 80 becomes
0000000000000080, a positive number, and 7f becomes 000000000000007f. The other 14 bytes aren't
read.

## Related

- [`vpmovzxbq`](vpmovzxbq.md) -- the VEX form.
- [`pmovsxbq`](pmovsxbq.md) -- sign extends.
- [`pmovzxbw`](pmovzxbw.md), [`pmovzxbd`](pmovzxbd.md) -- zero extend bytes to words or
  doublewords.
