# `rdpmc` -- **R**ea**d** **P**erformance-**M**onitoring **C**ounters

[RDPMC -- Read Performance-Monitoring Counters](sdm/rdpmc.md)

## Opcodes

| Opcode  | Instruction | Description                                                        |
| ------- | ----------- | ------------------------------------------------------------------ |
| `0F 33` | `RDPMC`     | Read performance-monitoring counter specified by ECX into EDX:EAX. |

In protected or virtual-8086 mode, the PCE flag in CR4 decides where it can run: with PCE set, at
any privilege level; with PCE clear, only at privilege level 0.

## Related

- [`rdmsr`](rdmsr.md) -- also reads the counters, at privilege level 0.
- [`rdtsc`](rdtsc.md) -- reads the time-stamp counter.
