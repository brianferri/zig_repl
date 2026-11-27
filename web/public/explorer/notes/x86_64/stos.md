# `stos` -- **Sto**re **S**tring

[STOS/STOSB/STOSW/STOSD/STOSQ -- Store String](sdm/stos.md)

## Opcodes

| Opcode       | Instruction | Description                                                                                      |
| ------------ | ----------- | ------------------------------------------------------------------------------------------------ |
| `AA`         | `STOS m8`   | For legacy mode, store AL at address ES:(E)DI; For 64-bit mode store AL at address RDI or EDI.   |
| `AB`         | `STOS m16`  | For legacy mode, store AX at address ES:(E)DI; For 64-bit mode store AX at address RDI or EDI.   |
| `AB`         | `STOS m32`  | For legacy mode, store EAX at address ES:(E)DI; For 64-bit mode store EAX at address RDI or EDI. |
| `REX.W + AB` | `STOS m64`  | Store RAX at address RDI or EDI.                                                                 |

The SDM calls this the explicit-operands form: "The explicit-operands form (specified with the
STOS mnemonic) allows the destination operand to be specified explicitly." The operand only gives
the size; "The location is always specified by the ES:(E)DI register."

For the byte form, `STOS m8`, with DF=1, `al = 0x41` and `rdi = 0x3001`, higher addresses on top:

```
address    before stos                after stos
0x3001     0x00             <- rdi    0x41
0x3000     0x00                       0x00                <- rdi

al         0x41                       0x41
```

`al` is stored at `rdi`, and with DF=1 `rdi` steps down by 1.

## Related

- [`stosb`](stosb.md), [`stosw`](stosw.md), [`stosd`](stosd.md), [`stosq`](stosq.md) -- the
  no-operands forms, one per size.
- [`lods`](lods.md) -- loads from a string into the register.
- [`movs`](movs.md) -- moves from one string to another.
- [`scas`](scas.md) -- compares the register with the string.
