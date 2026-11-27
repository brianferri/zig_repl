# `phaddd` -- **P**acked **H**orizontal **Add** **D**ouble Words

[PHADDW/PHADDD -- Packed Horizontal Add](sdm/phaddw.md)

## Opcodes

| Opcode           | Instruction              | CPUID | Description                                     |
| ---------------- | ------------------------ | ----- | ----------------------------------------------- |
| `NP 0F 38 02 /r` | `PHADDD mm1, mm2/m64`    | SSSE3 | Add 32-bit integers horizontally, pack to mm1.  |
| `66 0F 38 02 /r` | `PHADDD xmm1, xmm2/m128` | SSSE3 | Add 32-bit integers horizontally, pack to xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-32, Volume 2D, page B-59). The sums
wrap: the entry says it "does not set bits in the EFLAGS register to indicate overflow and/or a
carry".

Each result doubleword is the sum of a pair of neighbouring doublewords. For `phaddd xmm1, xmm2`,
doubleword 0 on the right:

```
dword                   3            2            1            0
xmm1                    4            3            2            1
xmm2           2147483647            1           20           10
            ----------------------------------------------------
xmm1          -2147483648           30            7            3
```

The pairs of `xmm1` fill doublewords 0 and 1 and the pairs of `xmm2` fill doublewords 2 and 3.
Doubleword 3 is 2147483647 + 1, which wraps to -2147483648.

## Related

- [`vphaddd`](vphaddd.md) -- the VEX form.
- [`phaddw`](phaddw.md) -- the word version.
- [`phsubd`](phsubd.md) -- subtracts horizontally.
- [`haddps`](haddps.md) -- the single precision counterpart.
- [`paddd`](paddd.md) -- adds element by element.
