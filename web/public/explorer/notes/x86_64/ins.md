# `ins` -- **In**put from Port to **S**tring

[INS/INSB/INSW/INSD -- Input from Port to String](sdm/ins.md)

## Opcodes

| Opcode | Instruction   | Description                                                                                       |
| ------ | ------------- | ------------------------------------------------------------------------------------------------- |
| `6C`   | `INS m8, DX`  | Input byte from I/O port specified in DX into memory location specified in ES:(E)DI or RDI.       |
| `6D`   | `INS m16, DX` | Input word from I/O port specified in DX into memory location specified in ES:(E)DI or RDI.       |
| `6D`   | `INS m32, DX` | Input doubleword from I/O port specified in DX into memory location specified in ES:(E)DI or RDI. |

> In 64-bit mode, only 64-bit (RDI) and 32-bit (EDI) address sizes are supported. In non-64-bit
> mode, only 32-bit (EDI) and 16-bit (DI) address sizes are supported.

Every row carries that note in the SDM. The memory operand only gives the size: the entry says the
location is always ES:(E)DI, which steps forward or back after each transfer as the DF flag says.

## Related

- [`insb`](insb.md), [`insw`](insw.md), [`insd`](insd.md) -- the forms that name the size in the
  mnemonic.
- [`in`](in.md) -- reads from a port into a register.
- [`outs`](outs.md) -- writes a string to a port.
