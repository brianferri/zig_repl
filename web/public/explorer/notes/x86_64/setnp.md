# `setnp` -- **Set** Byte if **N**ot **P**arity

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                    |
| ------- | ------------ | ------------------------------ |
| `0F 9B` | `SETNP r/m8` | Set byte if not parity (PF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x80` and `bl = 0x01`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1000 0000    0x80        128     -128
bl              0000 0001    0x01          1        1
             ----------------------------------------
al - bl         0111 1111    0x7f        127      127
true difference                          127     -129

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    0
```

Here PF=0, so `setnp cl` stores 1 in `cl`: the stored difference, 0x7f, has 7 bits set, an odd
count.

## Related

- [`setpo`](setpo.md) -- the same opcode, `0F 9B`.
- [`setp`](setp.md) -- the opposite condition.
- [`jnp`](jnp.md) -- jumps on the same condition.
- [`cmovnp`](cmovnp.md) -- moves on the same condition.
