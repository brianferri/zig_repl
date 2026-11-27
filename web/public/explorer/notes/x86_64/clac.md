# `clac` -- **Cl**ear **AC** Flag in EFLAGS Register

[CLAC -- Clear AC Flag in EFLAGS Register](sdm/clac.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description                               |
| ------------- | ----------- | ----- | ----------------------------------------- |
| `NP 0F 01 CA` | `CLAC`      | SMAP  | Clear the AC flag in the EFLAGS register. |

## Related

- [`stac`](stac.md) -- sets the AC flag.
- [`cli`](cli.md) -- clears the interrupt flag.
