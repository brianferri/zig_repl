# `rdfsbase` -- **R**ea**d** **FS**/GS Segment **Base**

[RDFSBASE/RDGSBASE -- Read FS/GS Segment Base](sdm/rdfsbase.md)

## Opcodes

| Opcode              | Instruction    | CPUID    | Description                                                    |
| ------------------- | -------------- | -------- | -------------------------------------------------------------- |
| `F3 0F AE /0`       | `RDFSBASE r32` | FSGSBASE | Load the 32-bit destination register with the FS base address. |
| `F3 REX.W 0F AE /0` | `RDFSBASE r64` | FSGSBASE | Load the 64-bit destination register with the FS base address. |

The instruction is supported only in 64-bit mode.

## Related

- [`rdgsbase`](rdgsbase.md) -- reads the GS base.
- [`wrfsbase`](wrfsbase.md) -- writes the FS base.
