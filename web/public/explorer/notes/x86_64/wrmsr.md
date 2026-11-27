# `wrmsr` -- **Wr**ite to **M**odel **S**pecific **R**egister

[WRMSR -- Write to Model Specific Register](sdm/wrmsr.md)

## Opcodes

| Opcode  | Instruction | Description                                         |
| ------- | ----------- | --------------------------------------------------- |
| `0F 30` | `WRMSR`     | Write the value in EDX:EAX to MSR specified by ECX. |

## Related

- [`rdmsr`](rdmsr.md) -- reads a model specific register into EDX:EAX.
