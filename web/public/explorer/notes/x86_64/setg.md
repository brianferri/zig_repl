# `setg` -- **Set** Byte if **G**reater

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction | Description                           |
| ------- | ----------- | ------------------------------------- |
| `0F 9F` | `SETG r/m8` | Set byte if greater (ZF=0 and SF=OF). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the byte is 1 when
`a > b` as signed numbers.

For `cmp al, bl` with `al = 0x7f` and `bl = 0x80`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0111 1111    0x7f        127      127
bl              1000 0000    0x80        128     -128
             ----------------------------------------
al - bl         1111 1111    0xff        255       -1
true difference                           -1      255

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    1
```

Here ZF=0, and SF and OF are both 1, so `setg cl` stores 1 in `cl`: as signed bytes, 127 > -128; the
true difference, 255, doesn't fit in a signed byte, which flips the stored sign bit and sets OF.

## Related

- [`setnle`](setnle.md) -- the same opcode, `0F 9F`.
- [`setle`](setle.md) -- the opposite condition.
- [`seta`](seta.md) -- the unsigned counterpart.
- [`jg`](jg.md) -- jumps on the same condition.
- [`cmovg`](cmovg.md) -- moves on the same condition.
