# `xlatb` -- Table Look-up Trans**lat**ion

[XLAT/XLATB -- Table Look-up Translation](sdm/xlat.md)

## Opcodes

| Opcode       | Instruction | Description                                     |
| ------------ | ----------- | ----------------------------------------------- |
| `D7`         | `XLATB`     | Set AL to memory byte DS:[(E)BX + unsigned AL]. |
| `REX.W + D7` | `XLATB`     | Set AL to memory byte [RBX + unsigned AL].      |

The SDM names it Table Look-up Translation and doesn't spell out the "x" or the "b" in the
mnemonic. It calls this the "no-operands form", a "short form" of XLAT.

## Related

- [`xlat`](xlat.md) -- the explicit-operand form of the same opcode.
