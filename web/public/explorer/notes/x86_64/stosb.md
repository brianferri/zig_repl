# `stosb` -- **Sto**re **S**tring, **B**yte

[STOS/STOSB/STOSW/STOSD/STOSQ -- Store String](sdm/stos.md)

## Opcodes

| Opcode | Instruction | Description                                                                                    |
| ------ | ----------- | ---------------------------------------------------------------------------------------------- |
| `AA`   | `STOSB`     | For legacy mode, store AL at address ES:(E)DI; For 64-bit mode store AL at address RDI or EDI. |

The SDM's description gives the size letters: "The size of the destination and source operands is
selected by the mnemonic: STOSB (byte read from register AL), STOSW (word from AX), STOSD
(doubleword from EAX)."

For `stosb` with DF=0, `al = 0x41` and `rdi = 0x3000`, higher addresses on top:

```
address    before stosb               after stosb
0x3001     0x00                       0x00                <- rdi
0x3000     0x00             <- rdi    0x41

al         0x41                       0x41
```

`al` is stored at `rdi`, and with DF=0 `rdi` steps up by 1 to the next byte.

## Related

- [`stos`](stos.md) -- the explicit-operands form of the same opcode.
- [`stosw`](stosw.md), [`stosd`](stosd.md), [`stosq`](stosq.md) -- the other sizes.
- [`scasb`](scasb.md) -- compares AL with the string.
