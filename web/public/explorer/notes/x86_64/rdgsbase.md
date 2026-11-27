# `rdgsbase` -- **R**ea**d** FS/**GS** Segment **Base**

[RDFSBASE/RDGSBASE -- Read FS/GS Segment Base](sdm/rdfsbase.md)

## Opcodes

| Opcode              | Instruction    | CPUID    | Description                                                    |
| ------------------- | -------------- | -------- | -------------------------------------------------------------- |
| `F3 0F AE /1`       | `RDGSBASE r32` | FSGSBASE | Load the 32-bit destination register with the GS base address. |
| `F3 REX.W 0F AE /1` | `RDGSBASE r64` | FSGSBASE | Load the 64-bit destination register with the GS base address. |

The instruction is supported only in 64-bit mode.

## Related

- [`rdfsbase`](rdfsbase.md) -- reads the FS base.
- [`wrgsbase`](wrgsbase.md) -- writes the GS base.
- [`swapgs`](swapgs.md) -- swaps the GS base with an MSR.
