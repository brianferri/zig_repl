# `outsd` -- **Out**put **S**tring to Port, **D**oubleword

[OUTS/OUTSB/OUTSW/OUTSD -- Output String to Port](sdm/outs.md)

## Opcodes

| Opcode | Instruction | Description                                                                                      |
| ------ | ----------- | ------------------------------------------------------------------------------------------------ |
| `6F`   | `OUTSD`     | Output doubleword from memory location specified in DS:(E)SI or RSI to I/O port specified in DX. |

> 1. See the IA-32 Architecture Compatibility section below.

> 2. In 64-bit mode, only 64-bit (RSI) and 32-bit (ESI) address sizes are supported. In
> non-64-bit mode, only 32-bit (ESI) and 16-bit (SI) address sizes are supported.

The SDM puts note 1 on the Opcode column of its table and note 2 on the DX of the description.

The [SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf)'s entry names the
size with the mnemonic: "OUTSB (byte), OUTSW (word), or OUTSD (doubleword)".

## Related

- [`outs`](outs.md) -- the same transfer, with the size given by the operand.
- [`outsb`](outsb.md), [`outsw`](outsw.md) -- output a byte or a word.
