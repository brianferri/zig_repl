# `xlat` -- Table Look-up Trans**lat**ion

[XLAT/XLATB -- Table Look-up Translation](sdm/xlat.md)

## Opcodes

| Opcode | Instruction | Description                                     |
| ------ | ----------- | ----------------------------------------------- |
| `D7`   | `XLAT m8`   | Set AL to memory byte DS:[(E)BX + unsigned AL]. |

The SDM names it Table Look-up Translation and doesn't spell out the "x" in the mnemonic. The
`m8` operand is the SDM's "explicit-operand" form; the table's base address still comes from
DS:(E)BX, or RBX in 64-bit mode.

## Related

- [`xlatb`](xlatb.md) -- the no-operands form of the same opcode.
