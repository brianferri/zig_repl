# `setbe` -- **Set** Byte if **B**elow or **E**qual

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                                |
| ------- | ------------ | ------------------------------------------ |
| `0F 96` | `SETBE r/m8` | Set byte if below or equal (CF=1 or ZF=1). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the byte is 1 when
`a <= b` as unsigned numbers.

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

Here CF=1, so `setbe cl` stores 1 in `cl`: as unsigned bytes, 5 <= 251. As signed bytes the order is
the other way: 5 > -5.

## Related

- [`setna`](setna.md) -- the same opcode, `0F 96`.
- [`seta`](seta.md) -- the opposite condition.
- [`setle`](setle.md) -- the signed counterpart.
- [`jbe`](jbe.md) -- jumps on the same condition.
- [`cmovbe`](cmovbe.md) -- moves on the same condition.
