# `syscall` -- Fast **Sys**tem **Call**

[SYSCALL -- Fast System Call](sdm/syscall.md)

## Opcodes

| Opcode  | Instruction | Description                                       |
| ------- | ----------- | ------------------------------------------------- |
| `0F 05` | `SYSCALL`   | Fast call to privilege level 0 system procedures. |

With FRED transitions disabled, the SDM's Description says the handler's address comes from the
IA32_LSTAR MSR, the address of the next instruction goes to RCX, and RFLAGS goes to R11.

## Related

- [`sysret`](sysret.md) -- the handler's return.
- [`sysenter`](sysenter.md) -- the other fast system call.
- [`swapgs`](swapgs.md) -- gives the handler a pointer to kernel data.
