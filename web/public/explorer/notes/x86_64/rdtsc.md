# `rdtsc` -- **R**ea**d** **T**ime-**S**tamp **C**ounter

[RDTSC -- Read Time-Stamp Counter](sdm/rdtsc.md)

## Opcodes

| Opcode  | Instruction | Description                           |
| ------- | ----------- | ------------------------------------- |
| `0F 31` | `RDTSC`     | Read time-stamp counter into EDX:EAX. |

RDTSC isn't a serializing instruction: it doesn't necessarily wait for earlier instructions to
finish, and later instructions may start before the counter is read. The SDM suggests LFENCE
before it to wait for earlier instructions, and LFENCE after it so later ones start only after the
counter is read.

## Related

- [`rdtscp`](rdtscp.md) -- also reads IA32_TSC_AUX, and waits for earlier instructions.
- [`lfence`](lfence.md) -- orders RDTSC with the instructions around it.
- [`rdmsr`](rdmsr.md) -- also reads the counter, at privilege level 0.
