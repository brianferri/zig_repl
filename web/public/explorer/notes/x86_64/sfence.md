# `sfence` -- **S**tore **Fence**

[SFENCE -- Store Fence](sdm/sfence.md)

## Opcodes

| Opcode        | Instruction | Description                  |
| ------------- | ----------- | ---------------------------- |
| `NP 0F AE F8` | `SFENCE`    | Serializes store operations. |

## Related

- [`mfence`](mfence.md) -- orders loads and stores.
- [`lfence`](lfence.md) -- orders loads.
