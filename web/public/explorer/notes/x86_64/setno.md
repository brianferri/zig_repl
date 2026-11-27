# `setno` -- **Set** Byte if **N**ot **O**verflow

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                      |
| ------- | ------------ | -------------------------------- |
| `0F 91` | `SETNO r/m8` | Set byte if not overflow (OF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x05` and `bl = 0xfb`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0101    0x05          5        5
bl              1111 1011    0xfb        251       -5
             ----------------------------------------
al - bl         0000 1010    0x0a         10       10
true difference                         -246       10

flag             CF   ZF   SF   OF   PF
after cmp         1    0    0    0    1
```

Here OF=0, so `setno cl` stores 1 in `cl`: the true signed difference, 10, fits in a signed byte.

## Related

- [`seto`](seto.md) -- the opposite condition.
- [`jno`](jno.md) -- jumps on the same condition.
- [`cmovno`](cmovno.md) -- moves on the same condition.
