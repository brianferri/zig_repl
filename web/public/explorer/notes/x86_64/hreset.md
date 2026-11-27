# `hreset` -- **H**istory **Reset**

[HRESET -- History Reset](sdm/hreset.md)

## Opcodes

| Opcode               | Instruction          | CPUID  | Description                                                              |
| -------------------- | -------------------- | ------ | ------------------------------------------------------------------------ |
| `F3 0F 3A F0 C0 /ib` | `HRESET imm8, <EAX>` | HRESET | Processor history reset request. Controlled by the EAX implicit operand. |

## Related

- [`cpuid`](cpuid.md) -- leaf 20H enumerates the history HRESET can reset, as the entry says.
