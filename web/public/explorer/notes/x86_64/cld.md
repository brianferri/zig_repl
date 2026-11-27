# `cld` -- **Cl**ear **D**irection Flag

[CLD -- Clear Direction Flag](sdm/cld.md)

## Opcodes

| Opcode | Instruction | Description    |
| ------ | ----------- | -------------- |
| `FC`   | `CLD`       | Clear DF flag. |

## Related

- [`std`](std.md) -- sets DF, so string operations decrement.
- [`movs`](movs.md), [`stos`](stos.md), [`lods`](lods.md), [`cmps`](cmps.md) -- string
  operations that step by DF.
