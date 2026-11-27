# `rdmsr` -- **R**ea**d** From **M**odel **S**pecific **R**egister

[RDMSR -- Read From Model Specific Register](sdm/rdmsr.md)

## Opcodes

| Opcode                             | Instruction        | CPUID   | Description                                                                       |
| ---------------------------------- | ------------------ | ------- | --------------------------------------------------------------------------------- |
| `0F 32`                            | `RDMSR`            |         | Read MSR specified by ECX into EDX:EAX.                                           |
| `VEX.128.F2.MAP7:W0.F6 11:000:bbb` | `RDMSR r64, imm32` | MSR_IMM | Load into register bbb the value of the MSR with address in the 32-bit immediate. |

The SDM's CPUID column is empty for the `0F 32` row.

> See the IA-32 Architecture Compatibility section below.

The SDM puts that note on the Opcode column of its table. The section it points to says the MSRs
and RDMSR came with the Pentium processor.

The implicit form returns the high 32 bits of the MSR in EDX and the low 32 bits in EAX. It runs
only at privilege level 0 or in real-address mode.

## Related

- [`wrmsr`](wrmsr.md) -- writes a model specific register.
- [`rdpmc`](rdpmc.md) -- reads a performance-monitoring counter.
- [`rdtsc`](rdtsc.md) -- reads the time-stamp counter.
