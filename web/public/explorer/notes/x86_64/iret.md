# `iret` -- **I**nterrupt **Ret**urn

[IRET/IRETD/IRETQ -- Interrupt Return](sdm/iret.md)

## Opcodes

| Opcode | Instruction | Description                             |
| ------ | ----------- | --------------------------------------- |
| `CF`   | `IRET`      | Interrupt return (16-bit operand size). |

The SDM says IRET and IRETD "are mnemonics for the same opcode" and that "most assemblers use the
IRET mnemonic interchangeably for both operand sizes". The compiler's encoding table gives `iret`
the
[same encoding as `iretd`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/encodings.zon#L387),
`CF` with the default operand size, and uses `iretw` for the 16-bit form.

## Related

- [`iretd`](iretd.md), [`iretq`](iretq.md), [`iretw`](iretw.md) -- the forms that name the
  operand size.
- [`int`](int.md) -- calls the handler IRET returns from.
- [`ret`](ret.md), [`lret`](lret.md) -- return from a procedure.
