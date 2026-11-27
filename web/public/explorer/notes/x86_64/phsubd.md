# `phsubd` -- **P**acked **H**orizontal **Sub**tract **D**ouble Words

[PHSUBW/PHSUBD -- Packed Horizontal Subtract](sdm/phsubw.md)

## Opcodes

| Opcode           | Instruction              | CPUID | Description                                                 |
| ---------------- | ------------------------ | ----- | ----------------------------------------------------------- |
| `NP 0F 38 06 /r` | `PHSUBD mm1, mm2/m64`    | SSSE3 | Subtract 32-bit signed integers horizontally, pack to mm1.  |
| `66 0F 38 06 /r` | `PHSUBD xmm1, xmm2/m128` | SSSE3 | Subtract 32-bit signed integers horizontally, pack to xmm1. |

The name is the one the SDM's Appendix B gives it (Table B-32, Volume 2D, page B-59).

Each result doubleword is the lower doubleword of a neighbouring pair minus the upper one. For
`phsubd xmm1, xmm2`, doubleword 0 on the right:

```
dword                   3            2            1            0
xmm1                    2            9            4           10
xmm2                    1  -2147483648            5           50
            ----------------------------------------------------
xmm1           2147483647           45            7            6
```

The pairs of `xmm1` fill doublewords 0 and 1 and the pairs of `xmm2` fill doublewords 2 and 3:
doubleword 0 is 10 - 4. Doubleword 3 is -2147483648 - 1, which wraps to 2147483647.

## Related

- [`vphsubd`](vphsubd.md) -- the VEX form.
- [`phsubw`](phsubw.md) -- the word version.
- [`phaddd`](phaddd.md) -- adds horizontally.
- [`hsubps`](hsubps.md) -- the single precision counterpart.
- [`psubd`](psubd.md) -- subtracts element by element.
