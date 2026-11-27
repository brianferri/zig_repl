# `serialize` -- **Serialize** Instruction Execution

[SERIALIZE -- Serialize Instruction Execution](sdm/serialize.md)

## Opcodes

| Opcode        | Instruction | CPUID     | Description                                |
| ------------- | ----------- | --------- | ------------------------------------------ |
| `NP 0F 01 E8` | `SERIALIZE` | SERIALIZE | Serialize instruction fetch and execution. |

## Related

- [`cpuid`](cpuid.md) -- the SDM's other example of a serializing instruction.
- [`mfence`](mfence.md), [`lfence`](lfence.md), [`sfence`](sfence.md) -- order loads and stores.
