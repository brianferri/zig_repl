# `sysret` -- Fast **Sys**tem Call, **Ret**urn From

[SYSRET -- Return From Fast System Call](sdm/sysret.md)

## Opcodes

| Opcode          | Instruction | Description                                         |
| --------------- | ----------- | --------------------------------------------------- |
| `0F 07`         | `SYSRET`    | Return to compatibility mode from fast system call. |
| `REX.W + 0F 07` | `SYSRET`    | Return to 64-bit mode from fast system call.        |

The SDM's footnote on loading RFLAGS from R11:

> Regardless of the value of R11, the RF and VM flags are always 0 in RFLAGS after execution of
> SYSRET. In addition, all reserved bits in RFLAGS retain the fixed values.

## Related

- [`syscall`](syscall.md) -- the companion call into the OS handler.
- [`sysexit`](sysexit.md) -- the return from `sysenter`.
