# `scasw` -- **Sca**n **S**tring, **W**ord

[SCAS/SCASB/SCASW/SCASD -- Scan String](sdm/scas.md)

## Opcodes

| Opcode | Instruction | Description                                                    |
| ------ | ----------- | -------------------------------------------------------------- |
| `AF`   | `SCASW`     | Compare AX with word at ES:(E)DI or RDI then set status flags. |

> In 64-bit mode, only 64-bit (RDI) and 32-bit (EDI) address sizes are supported. In non-64-bit
> mode, only 32-bit (EDI) and 16-bit (DI) address sizes are supported.

The row carries that note in the SDM.

The SDM's description gives the size letters: "The size of operands is selected by the mnemonic:
SCASB (byte comparison), SCASW (word comparison), or SCASD (doubleword comparison)."

For `scasw` with DF=0, `ax = 0x4241` and `rdi = 0x3000`, higher addresses on top:

```
address    before scasw               after scasw
0x3002     0x4445                     0x4445              <- rdi
0x3000     0x4243           <- rdi    0x4243

ax         0x4241                     0x4241
ZF                                    0
CF                                    1
```

`ax` minus the word at `rdi`, 0x4241 - 0x4243, borrows, so ZF=0 and CF=1. Neither changes, and
with DF=0 `rdi` steps up by 2 to the next word.

## Related

- [`scas`](scas.md) -- the explicit-operand form of the same opcode.
- [`scasb`](scasb.md), [`scasd`](scasd.md), [`scasq`](scasq.md) -- the other sizes.
- [`stosw`](stosw.md) -- stores AX into the string.
