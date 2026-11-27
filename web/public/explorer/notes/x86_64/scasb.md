# `scasb` -- **Sca**n **S**tring, **B**yte

[SCAS/SCASB/SCASW/SCASD -- Scan String](sdm/scas.md)

## Opcodes

| Opcode | Instruction | Description                                                    |
| ------ | ----------- | -------------------------------------------------------------- |
| `AE`   | `SCASB`     | Compare AL with byte at ES:(E)DI or RDI then set status flags. |

> In 64-bit mode, only 64-bit (RDI) and 32-bit (EDI) address sizes are supported. In non-64-bit
> mode, only 32-bit (EDI) and 16-bit (DI) address sizes are supported.

The row carries that note in the SDM.

The SDM's description gives the size letters: "The size of operands is selected by the mnemonic:
SCASB (byte comparison), SCASW (word comparison), or SCASD (doubleword comparison)."

For `scasb` with DF=0, `al = 0x41` and `rdi = 0x3000`, higher addresses on top:

```
address    before scasb               after scasb
0x3001     0x42                       0x42                <- rdi
0x3000     0x41             <- rdi    0x41

al         0x41                       0x41
ZF                                    1
CF                                    0
```

`al` minus the byte at `rdi` is 0, so ZF=1. Neither changes, and with DF=0 `rdi` steps up by 1 to
the next byte.

## Related

- [`scas`](scas.md) -- the explicit-operand form of the same opcode.
- [`scasw`](scasw.md), [`scasd`](scasd.md), [`scasq`](scasq.md) -- the other sizes.
- [`stosb`](stosb.md) -- stores AL into the string.
