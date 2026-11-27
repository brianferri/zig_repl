# `pmovzxbd` -- **P**acked **Mov**e **Z**ero E**x**tend, **B**yte to **D**word

[PMOVZX -- Packed Move With Zero Extend](sdm/pmovzx.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                                                                             |
| ---------------- | ------------------------- | ------ | ------------------------------------------------------------------------------------------------------- |
| `66 0f 38 31 /r` | `PMOVZXBD xmm1, xmm2/m32` | SSE4_1 | Zero extend 4 packed 8-bit integers in the low 4 bytes of xmm2/m32 to 4 packed 32-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-68).

For `pmovzxbd xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2   11 22 33 44 55 66 77 88 05 9c 40 fe 01 ff 7f 80
      ------------------------------------------------
xmm1      00000001    000000ff    0000007f    00000080
```

The low 4 bytes of xmm2 widen, each filling a doubleword of xmm1 with zeros above it: 80 becomes
00000080, a positive number, and 7f becomes 0000007f. The other 12 bytes aren't read.

## Related

- [`vpmovzxbd`](vpmovzxbd.md) -- the VEX form.
- [`pmovsxbd`](pmovsxbd.md) -- sign extends.
- [`pmovzxbw`](pmovzxbw.md), [`pmovzxbq`](pmovzxbq.md) -- zero extend bytes to words or quadwords.
