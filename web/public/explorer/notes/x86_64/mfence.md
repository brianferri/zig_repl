# `mfence` -- **M**emory **Fence**

[MFENCE -- Memory Fence](sdm/mfence.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description                           |
| ------------- | ----------- | ----- | ------------------------------------- |
| `NP 0F AE F0` | `MFENCE`    | SSE2  | Serializes load and store operations. |

## Related

- [`lfence`](lfence.md) -- serializes load operations.
- [`sfence`](sfence.md) -- serializes store operations.
