# `sysexit` -- Fast Return from Fast **Sys**tem Call

[SYSEXIT -- Fast Return from Fast System Call](sdm/sysexit.md)

## Opcodes

| Opcode          | Instruction | Description                                             |
| --------------- | ----------- | ------------------------------------------------------- |
| `0F 35`         | `SYSEXIT`   | Fast return to privilege level 3 user code.             |
| `REX.W + 0F 35` | `SYSEXIT`   | Fast return to 64-bit mode privilege level 3 user code. |

The SDM names it Fast Return from Fast System Call and doesn't spell out the "exit" in the
mnemonic.

## Related

- [`sysenter`](sysenter.md) -- the companion fast system call.
- [`sysret`](sysret.md) -- the return from `syscall`.
