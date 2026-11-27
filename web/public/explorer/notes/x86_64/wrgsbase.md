# `wrgsbase` -- **Wr**ite **GS** Segment **Base**

[WRFSBASE/WRGSBASE -- Write FS/GS Segment Base](sdm/wrfsbase.md)

## Opcodes

| Opcode              | Instruction    | CPUID    | Description                                                            |
| ------------------- | -------------- | -------- | ---------------------------------------------------------------------- |
| `F3 0F AE /3`       | `WRGSBASE r32` | FSGSBASE | Load the GS base address with the 32-bit value in the source register. |
| `F3 REX.W 0F AE /3` | `WRGSBASE r64` | FSGSBASE | Load the GS base address with the 64-bit value in the source register. |

## Related

- [`rdgsbase`](rdgsbase.md) -- reads the GS base.
- [`wrfsbase`](wrfsbase.md) -- writes the FS base.
- [`swapgs`](swapgs.md) -- exchanges the GS base with the IA32_KERNEL_GS_BASE MSR.
