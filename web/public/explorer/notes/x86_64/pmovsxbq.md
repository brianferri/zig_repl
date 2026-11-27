# `pmovsxbq` -- **P**acked **Mov**e **S**ign E**x**tend, **B**yte to **Q**word

[PMOVSX -- Packed Move With Sign Extend](sdm/pmovsx.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                                                                             |
| ---------------- | ------------------------- | ------ | ------------------------------------------------------------------------------------------------------- |
| `66 0f 38 22 /r` | `PMOVSXBQ xmm1, xmm2/m16` | SSE4_1 | Sign extend 2 packed 8-bit integers in the low 2 bytes of xmm2/m16 to 2 packed 64-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-67).

For `pmovsxbq xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2   11 22 33 44 55 66 77 88 05 9c 40 fe 01 ff 7f 80
      ------------------------------------------------
xmm1          000000000000007f        ffffffffffffff80
```

The low 2 bytes of xmm2 widen, each filling a quadword of xmm1 with copies of its top bit above it:
80 becomes ffffffffffffff80, the same negative number, and 7f becomes 000000000000007f. The other 14
bytes aren't read.

## Related

- [`vpmovsxbq`](vpmovsxbq.md) -- the VEX form.
- [`pmovzxbq`](pmovzxbq.md) -- zero extends.
- [`pmovsxbw`](pmovsxbw.md), [`pmovsxbd`](pmovsxbd.md) -- sign extend bytes to words or
  doublewords.
