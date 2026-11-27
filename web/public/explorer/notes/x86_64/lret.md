# `lret` -- Far **Ret**urn

[RET -- Return From Procedure](sdm/ret.md)

## Opcodes

| Opcode  | Instruction | Description                                                     |
| ------- | ----------- | --------------------------------------------------------------- |
| `CB`    | `RET`       | Far return to calling procedure.                                |
| `CA iw` | `RET imm16` | Far return to calling procedure and pop imm16 bytes from stack. |

The [GNU assembler manual](https://sourceware.org/binutils/docs-2.47/as/i386_002dVariations.html)
spells the far return instruction `lret`, Intel syntax `ret far`, and doesn't spell out the L.
The compiler's encoding table
[gives `lret`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/encodings.zon#L462)
the opcode `CB`. A far return pops the instruction pointer and then the CS selector.

## Related

- [`ret`](ret.md) -- the near return.
- [`call`](call.md) -- its far forms push the CS and EIP that LRET pops.
- [`iret`](iret.md) -- returns from an interrupt handler.
