# `pmovsxdq` -- **P**acked **Mov**e **S**ign E**x**tend, **D**word to **Q**word

[PMOVSX -- Packed Move With Sign Extend](sdm/pmovsx.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                                                                              |
| ---------------- | ------------------------- | ------ | -------------------------------------------------------------------------------------------------------- |
| `66 0f 38 25 /r` | `PMOVSXDQ xmm1, xmm2/m64` | SSE4_1 | Sign extend 2 packed 32-bit integers in the low 8 bytes of xmm2/m64 to 2 packed 64-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-67).

For `pmovsxdq xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2      00000001    ffffffff    7fffffff    80000000
      ------------------------------------------------
xmm1          000000007fffffff        ffffffff80000000
```

The low 2 doublewords of xmm2 widen, each filling a quadword of xmm1 with copies of its top bit
above it: 80000000 becomes ffffffff80000000, the same negative number, and 7fffffff becomes
000000007fffffff. The other 2 doublewords aren't read.

## Related

- [`vpmovsxdq`](vpmovsxdq.md) -- the VEX form.
- [`pmovzxdq`](pmovzxdq.md) -- zero extends.
- [`movsxd`](movsxd.md) -- sign extends one doubleword in a general-purpose register.
- [`punpckldq`](punpckldq.md) -- interleaves low doublewords.
