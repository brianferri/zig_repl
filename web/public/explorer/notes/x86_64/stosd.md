# `stosd` -- **Sto**re **S**tring, **D**oubleword

[STOS/STOSB/STOSW/STOSD/STOSQ -- Store String](sdm/stos.md)

## Opcodes

| Opcode | Instruction | Description                                                                                      |
| ------ | ----------- | ------------------------------------------------------------------------------------------------ |
| `AB`   | `STOSD`     | For legacy mode, store EAX at address ES:(E)DI; For 64-bit mode store EAX at address RDI or EDI. |

The SDM's description gives the size letters: "The size of the destination and source operands is
selected by the mnemonic: STOSB (byte read from register AL), STOSW (word from AX), STOSD
(doubleword from EAX)."

For `stosd` with DF=0, `eax = 0x44434241` and `rdi = 0x3000`, higher addresses on top:

```
address    before stosd               after stosd
0x3004     0x00000000                 0x00000000          <- rdi
0x3000     0x00000000       <- rdi    0x44434241

eax        0x44434241                 0x44434241
```

`eax` is stored at `rdi`, and with DF=0 `rdi` steps up by 4 to the next doubleword.

## Related

- [`stos`](stos.md) -- the explicit-operands form of the same opcode.
- [`stosb`](stosb.md), [`stosw`](stosw.md), [`stosq`](stosq.md) -- the other sizes.
- [`scasd`](scasd.md) -- compares EAX with the string.
