# `stosw` -- **Sto**re **S**tring, **W**ord

[STOS/STOSB/STOSW/STOSD/STOSQ -- Store String](sdm/stos.md)

## Opcodes

| Opcode | Instruction | Description                                                                                    |
| ------ | ----------- | ---------------------------------------------------------------------------------------------- |
| `AB`   | `STOSW`     | For legacy mode, store AX at address ES:(E)DI; For 64-bit mode store AX at address RDI or EDI. |

The SDM's description gives the size letters: "The size of the destination and source operands is
selected by the mnemonic: STOSB (byte read from register AL), STOSW (word from AX), STOSD
(doubleword from EAX)."

For `stosw` with DF=0, `ax = 0x4241` and `rdi = 0x3000`, higher addresses on top:

```
address    before stosw               after stosw
0x3002     0x0000                     0x0000              <- rdi
0x3000     0x0000           <- rdi    0x4241

ax         0x4241                     0x4241
```

`ax` is stored at `rdi`, and with DF=0 `rdi` steps up by 2 to the next word.

## Related

- [`stos`](stos.md) -- the explicit-operands form of the same opcode.
- [`stosb`](stosb.md), [`stosd`](stosd.md), [`stosq`](stosq.md) -- the other sizes.
- [`scasw`](scasw.md) -- compares AX with the string.
