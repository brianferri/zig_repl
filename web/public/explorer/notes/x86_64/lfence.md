# `lfence` -- **L**oad **Fence**

[LFENCE -- Load Fence](sdm/lfence.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description                 |
| ------------- | ----------- | ----- | --------------------------- |
| `NP 0F AE E8` | `LFENCE`    | SSE2  | Serializes load operations. |

The entry adds that the processor ignores the r/m field, so "LFENCE is encoded by any opcode of
the form 0F AE Ex, where x is in the range 8-F".

## Related

- [`sfence`](sfence.md) -- orders stores.
- [`mfence`](mfence.md) -- orders loads and stores.
- [`serialize`](serialize.md) -- serializes instruction execution.
