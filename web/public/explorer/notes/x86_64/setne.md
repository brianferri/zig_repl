# `setne` -- **Set** Byte if **N**ot **E**qual

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                   |
| ------- | ------------ | ----------------------------- |
| `0F 95` | `SETNE r/m8` | Set byte if not equal (ZF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x00` and `bl = 0x80`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0000    0x00          0        0
bl              1000 0000    0x80        128     -128
             ----------------------------------------
al - bl         1000 0000    0x80        128     -128
true difference                         -128      128

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    0
```

Here ZF=0, so `setne cl` stores 1 in `cl`: the two bytes differ, so their difference isn't 0.

## Related

- [`setnz`](setnz.md) -- the same opcode, `0F 95`.
- [`sete`](sete.md) -- the opposite condition.
- [`jne`](jne.md) -- jumps on the same condition.
- [`cmovne`](cmovne.md) -- moves on the same condition.
