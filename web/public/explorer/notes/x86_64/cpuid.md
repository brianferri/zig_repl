# `cpuid` -- **CPU** **Id**entification

[CPUID -- CPU Identification](sdm/cpuid.md)

## Opcodes

| Opcode  | Instruction | Description                                                                                                                                                      |
| ------- | ----------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `0F A2` | `CPUID`     | Returns processor identification and feature information to the EAX, EBX, ECX, and EDX registers, as determined by input entered in EAX and, in some cases, ECX. |

## Related

- [`xgetbv`](xgetbv.md) -- reads an extended control register.
- [`rdtsc`](rdtsc.md) -- reads the time-stamp counter.
- [`serialize`](serialize.md) -- serializes execution, which the entry names the preferred way on
  newer processors.
