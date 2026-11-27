# `iretw` -- **I**nterrupt **Ret**urn **W**ord

[IRET/IRETD/IRETQ -- Interrupt Return](sdm/iret.md)

## Opcodes

| Opcode | Instruction | Description                             |
| ------ | ----------- | --------------------------------------- |
| `CF`   | `IRET`      | Interrupt return (16-bit operand size). |

The SDM doesn't list IRETW. The compiler's encoding table
[defines it](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/encodings.zon#L386)
as `CF` with the 16-bit operand size, the row above. The W follows the GNU assembler's suffixes,
where "The letters 'b', 'w', 'l' and 'q' specify byte, word, long and quadruple word operands"
([GNU as manual](https://sourceware.org/binutils/docs-2.47/as/i386_002dMnemonics.html)).

## Related

- [`iret`](iret.md), [`iretd`](iretd.md), [`iretq`](iretq.md) -- the other operand sizes.
- [`int`](int.md) -- calls the handler IRETW returns from.
