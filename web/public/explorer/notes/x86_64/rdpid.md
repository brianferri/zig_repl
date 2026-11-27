# `rdpid` -- **R**ea**d** **P**rocessor **ID**

[RDPID -- Read Processor ID](sdm/rdpid.md)

## Opcodes

| Opcode        | Instruction | CPUID | Description                 |
| ------------- | ----------- | ----- | --------------------------- |
| `F3 0F C7 /7` | `RDPID r32` | RDPID | Read IA32_TSC_AUX into r32. |
| `F3 0F C7 /7` | `RDPID r64` | RDPID | Read IA32_TSC_AUX into r64. |

## Related

- [`rdtscp`](rdtscp.md) -- reads the time-stamp counter together with IA32_TSC_AUX.
- [`rdmsr`](rdmsr.md) -- reads any model specific register at privilege level 0.
