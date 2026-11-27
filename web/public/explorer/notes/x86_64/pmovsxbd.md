# `pmovsxbd` -- **P**acked **Mov**e **S**ign E**x**tend, **B**yte to **D**word

[PMOVSX -- Packed Move With Sign Extend](sdm/pmovsx.md)

## Opcodes

| Opcode           | Instruction               | CPUID  | Description                                                                                             |
| ---------------- | ------------------------- | ------ | ------------------------------------------------------------------------------------------------------- |
| `66 0f 38 21 /r` | `PMOVSXBD xmm1, xmm2/m32` | SSE4_1 | Sign extend 4 packed 8-bit integers in the low 4 bytes of xmm2/m32 to 4 packed 32-bit integers in xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-35, Volume 2D, page B-67).

For `pmovsxbd xmm1, xmm2`, in hex, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2   11 22 33 44 55 66 77 88 05 9c 40 fe 01 ff 7f 80
      ------------------------------------------------
xmm1      00000001    ffffffff    0000007f    ffffff80
```

The low 4 bytes of xmm2 widen, each filling a doubleword of xmm1 with copies of its top bit above
it: 80 becomes ffffff80, the same negative number, and 7f becomes 0000007f. The other 12 bytes
aren't read.

## Related

- [`vpmovsxbd`](vpmovsxbd.md) -- the VEX form.
- [`pmovzxbd`](pmovzxbd.md) -- zero extends.
- [`pmovsxbw`](pmovsxbw.md), [`pmovsxbq`](pmovsxbq.md) -- sign extend bytes to words or quadwords.
