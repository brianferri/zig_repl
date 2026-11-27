# `sysenter` -- Fast **Sys**tem Call

[SYSENTER -- Fast System Call](sdm/sysenter.md)

## Opcodes

| Opcode  | Instruction | Description                                       |
| ------- | ----------- | ------------------------------------------------- |
| `0F 34` | `SYSENTER`  | Fast call to privilege level 0 system procedures. |

The SDM names it Fast System Call and doesn't spell out the "enter" in the mnemonic.

## Related

- [`sysexit`](sysexit.md) -- the companion return to privilege level 3.
- [`syscall`](syscall.md) -- the other fast system call, returned from with `sysret`.
