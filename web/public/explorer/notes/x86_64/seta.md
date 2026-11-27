# `seta` -- **Set** Byte if **A**bove

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction | Description                        |
| ------- | ----------- | ---------------------------------- |
| `0F 97` | `SETA r/m8` | Set byte if above (CF=0 and ZF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the byte is 1 when
`a > b` as unsigned numbers.

For `cmp al, bl` with `al = 0x80` and `bl = 0x7f`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1000 0000    0x80        128     -128
bl              0111 1111    0x7f        127      127
             ----------------------------------------
al - bl         0000 0001    0x01          1        1
true difference                            1     -255

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    0
```

Here CF=0 and ZF=0, so `seta cl` stores 1 in `cl`: as unsigned bytes, 128 > 127. As signed bytes the
order is the other way: -128 < 127.

## Related

- [`setnbe`](setnbe.md) -- the same opcode, `0F 97`.
- [`setbe`](setbe.md) -- the opposite condition.
- [`setg`](setg.md) -- the signed counterpart.
- [`ja`](ja.md) -- jumps on the same condition.
- [`cmova`](cmova.md) -- moves on the same condition.
