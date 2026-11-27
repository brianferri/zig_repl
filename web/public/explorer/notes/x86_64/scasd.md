# `scasd` -- **Sca**n **S**tring, **D**oubleword

[SCAS/SCASB/SCASW/SCASD -- Scan String](sdm/scas.md)

## Opcodes

| Opcode | Instruction | Description                                                           |
| ------ | ----------- | --------------------------------------------------------------------- |
| `AF`   | `SCASD`     | Compare EAX with doubleword at ES:(E)DI or RDI then set status flags. |

> In 64-bit mode, only 64-bit (RDI) and 32-bit (EDI) address sizes are supported. In non-64-bit
> mode, only 32-bit (EDI) and 16-bit (DI) address sizes are supported.

The row carries that note in the SDM.

The SDM's description gives the size letters: "The size of operands is selected by the mnemonic:
SCASB (byte comparison), SCASW (word comparison), or SCASD (doubleword comparison)."

For `scasd` with DF=0, `eax = 0x44434241` and `rdi = 0x3000`, higher addresses on top:

```
address    before scasd               after scasd
0x3004     0x48474645                 0x48474645          <- rdi
0x3000     0x44434241       <- rdi    0x44434241

eax        0x44434241                 0x44434241
ZF                                    1
CF                                    0
```

`eax` minus the doubleword at `rdi` is 0, so ZF=1. Neither changes, and with DF=0 `rdi` steps up
by 4 to the next doubleword.

## Related

- [`scas`](scas.md) -- the explicit-operand form of the same opcode.
- [`scasb`](scasb.md), [`scasw`](scasw.md), [`scasq`](scasq.md) -- the other sizes.
- [`stosd`](stosd.md) -- stores EAX into the string.
