# `setnbe` -- **Set** Byte if **N**ot **B**elow or **E**qual

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction   | Description                                     |
| ------- | ------------- | ----------------------------------------------- |
| `0F 97` | `SETNBE r/m8` | Set byte if not below or equal (CF=0 and ZF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the byte is 1 when
`a > b` as unsigned numbers.

For `cmp al, bl` with `al = 0x21` and `bl = 0x20`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0010 0001    0x21         33       33
bl              0010 0000    0x20         32       32
             ----------------------------------------
al - bl         0000 0001    0x01          1        1
true difference                            1        1

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    0
```

Here CF=0 and ZF=0, so `setnbe cl` stores 1 in `cl`: as unsigned bytes, 33 > 32.

## Related

- [`seta`](seta.md) -- the same opcode, `0F 97`.
- [`setna`](setna.md) -- the opposite condition.
- [`setnle`](setnle.md) -- the signed counterpart.
- [`jnbe`](jnbe.md) -- jumps on the same condition.
- [`cmovnbe`](cmovnbe.md) -- moves on the same condition.
