# `setna` -- **Set** Byte if **N**ot **A**bove

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                           |
| ------- | ------------ | ------------------------------------- |
| `0F 96` | `SETNA r/m8` | Set byte if not above (CF=1 or ZF=1). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the byte is 1 when
`a <= b` as unsigned numbers.

For `cmp al, bl` with `al = 0x10` and `bl = 0x20`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0001 0000    0x10         16       16
bl              0010 0000    0x20         32       32
             ----------------------------------------
al - bl         1111 0000    0xf0        240      -16
true difference                          -16      -16

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    0    1
```

Here CF=1, so `setna cl` stores 1 in `cl`: as unsigned bytes, 16 <= 32.

## Related

- [`setbe`](setbe.md) -- the same opcode, `0F 96`.
- [`seta`](seta.md) -- the opposite condition.
- [`setng`](setng.md) -- the signed counterpart.
- [`jna`](jna.md) -- jumps on the same condition.
- [`cmovna`](cmovna.md) -- moves on the same condition.
