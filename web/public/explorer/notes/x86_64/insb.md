# `insb` -- **In**put from Port to **S**tring **B**yte

[INS/INSB/INSW/INSD -- Input from Port to String](sdm/ins.md)

## Opcodes

| Opcode | Instruction | Description                                                                                   |
| ------ | ----------- | --------------------------------------------------------------------------------------------- |
| `6C`   | `INSB`      | Input byte from I/O port specified in DX into memory location specified with ES:(E)DI or RDI. |

> In 64-bit mode, only 64-bit (RDI) and 32-bit (EDI) address sizes are supported. In non-64-bit
> mode, only 32-bit (EDI) and 16-bit (DI) address sizes are supported.

The row carries that note in the SDM. The entry names the forms by size: "INSB (byte), INSW (word),
or INSD (doubleword)".

## Related

- [`ins`](ins.md) -- the same input, with the size given by the operand.
- [`insw`](insw.md), [`insd`](insd.md) -- input a word or doubleword.
- [`in`](in.md) -- reads from a port into a register.
