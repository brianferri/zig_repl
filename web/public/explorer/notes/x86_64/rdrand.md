# `rdrand` -- **R**ea**d** **Rand**om Number

[RDRAND -- Read Random Number](sdm/rdrand.md)

## Opcodes

| Opcode                 | Instruction  | CPUID  | Description                                                        |
| ---------------------- | ------------ | ------ | ------------------------------------------------------------------ |
| `NFx 0F C7 /6`         | `RDRAND r16` | RDRAND | Read a 16-bit random number and store in the destination register. |
| `NFx 0F C7 /6`         | `RDRAND r32` | RDRAND | Read a 32-bit random number and store in the destination register. |
| `NFx REX.W + 0F C7 /6` | `RDRAND r64` | RDRAND | Read a 64-bit random number and store in the destination register. |

## Related

- [`rdseed`](rdseed.md) -- reads a random seed value.
