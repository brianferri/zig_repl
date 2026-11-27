# `swapgs` -- **Swap** **GS** Base Register

[SWAPGS -- Swap GS Base Register](sdm/swapgs.md)

## Opcodes

| Opcode     | Instruction | Description                                                                    |
| ---------- | ----------- | ------------------------------------------------------------------------------ |
| `0F 01 F8` | `SWAPGS`    | Exchanges the current GS base register value with the IA32_KERNEL_GS_BASE MSR. |

## Related

- [`rdgsbase`](rdgsbase.md), [`wrgsbase`](wrgsbase.md) -- read and write the GS base itself.
- [`syscall`](syscall.md) -- enters the OS handler, whose entry point uses this instruction to reach
  kernel data.
