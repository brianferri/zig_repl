# `wrfsbase` -- **Wr**ite **FS** Segment **Base**

[WRFSBASE/WRGSBASE -- Write FS/GS Segment Base](sdm/wrfsbase.md)

## Opcodes

| Opcode              | Instruction    | CPUID    | Description                                                            |
| ------------------- | -------------- | -------- | ---------------------------------------------------------------------- |
| `F3 0F AE /2`       | `WRFSBASE r32` | FSGSBASE | Load the FS base address with the 32-bit value in the source register. |
| `F3 REX.W 0F AE /2` | `WRFSBASE r64` | FSGSBASE | Load the FS base address with the 64-bit value in the source register. |

## Related

- [`rdfsbase`](rdfsbase.md) -- reads the FS base.
- [`wrgsbase`](wrgsbase.md) -- writes the GS base.
