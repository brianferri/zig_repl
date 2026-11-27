# `stac` -- **S**e**t** **AC** Flag in EFLAGS Register

[STAC -- Set AC Flag in EFLAGS Register](sdm/stac.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description                             |
| ------------- | ----------- | ----- | --------------------------------------- |
| `NP 0F 01 CB` | `STAC`      | SMAP  | Set the AC flag in the EFLAGS register. |

## Related

- [`clac`](clac.md) -- clears the AC flag.
