# `smsw` -- **S**tore **M**achine **S**tatus **W**ord

[SMSW -- Store Machine Status Word](sdm/smsw.md)

## Opcodes

| Opcode             | Instruction    | Description                                                                                         |
| ------------------ | -------------- | --------------------------------------------------------------------------------------------------- |
| `0F 01 /4`         | `SMSW r/m16`   | Store machine status word to r/m16.                                                                 |
| `0F 01 /4`         | `SMSW r32/m16` | Store machine status word in low-order 16 bits of r32/m16; high-order 16 bits of r32 are undefined. |
| `REX.W + 0F 01 /4` | `SMSW r64/m16` | Store machine status word in low-order 16 bits of r64/m16; high-order 16 bits of r32 are undefined. |

## Related

- [`lmsw`](lmsw.md) -- loads the machine status word.
