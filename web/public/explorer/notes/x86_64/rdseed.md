# `rdseed` -- **R**ea**d** Random **SEED**

[RDSEED -- Read Random SEED](sdm/rdseed.md)

## Opcodes

| Opcode                 | Instruction  | CPUID  | Description                                                                                    |
| ---------------------- | ------------ | ------ | ---------------------------------------------------------------------------------------------- |
| `NFx 0F C7 /7`         | `RDSEED r16` | RDSEED | Read a 16-bit NIST SP800-90B & C compliant random value and store in the destination register. |
| `NFx 0F C7 /7`         | `RDSEED r32` | RDSEED | Read a 32-bit NIST SP800-90B & C compliant random value and store in the destination register. |
| `NFx REX.W + 0F C7 /7` | `RDSEED r64` | RDSEED | Read a 64-bit NIST SP800-90B & C compliant random value and store in the destination register. |

## Related

- [`rdrand`](rdrand.md) -- reads a random number.
