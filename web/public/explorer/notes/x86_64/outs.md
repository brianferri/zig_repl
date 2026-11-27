# `outs` -- **Out**put **S**tring to Port

[OUTS/OUTSB/OUTSW/OUTSD -- Output String to Port](sdm/outs.md)

## Opcodes

| Opcode | Instruction    | Description                                                                                      |
| ------ | -------------- | ------------------------------------------------------------------------------------------------ |
| `6E`   | `OUTS DX, m8`  | Output byte from memory location specified in DS:(E)SI or RSI to I/O port specified in DX.       |
| `6F`   | `OUTS DX, m16` | Output word from memory location specified in DS:(E)SI or RSI to I/O port specified in DX.       |
| `6F`   | `OUTS DX, m32` | Output doubleword from memory location specified in DS:(E)SI or RSI to I/O port specified in DX. |

> 1. See the IA-32 Architecture Compatibility section below.

> 2. In 64-bit mode, only 64-bit (RSI) and 32-bit (ESI) address sizes are supported. In
> non-64-bit mode, only 32-bit (ESI) and 16-bit (SI) address sizes are supported.

The SDM puts note 1 on the Opcode column of its table and note 2 on the DX of each description.

The memory operand gives only the size: the address always comes from DS:(E)SI or RSI, which is
incremented or decremented after each transfer, as the DF flag says.

## Related

- [`outsb`](outsb.md), [`outsw`](outsw.md), [`outsd`](outsd.md) -- the same transfers, with the
  size in the mnemonic.
- [`out`](out.md) -- outputs from a register.
- [`ins`](ins.md) -- reads from an I/O port into a string.
