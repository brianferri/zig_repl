# `rdtscp` -- **R**ea**d** **T**ime-**S**tamp **C**ounter and **P**rocessor ID

[RDTSCP -- Read Time-Stamp Counter and Processor ID](sdm/rdtscp.md)

## Opcodes

| Opcode     | Instruction | Description                                                                 |
| ---------- | ----------- | --------------------------------------------------------------------------- |
| `0F 01 F9` | `RDTSCP`    | Read 64-bit time-stamp counter and IA32_TSC_AUX value into EDX:EAX and ECX. |

RDTSCP isn't a serializing instruction, but it waits until all earlier instructions have executed
and all earlier loads are globally visible. It doesn't wait for earlier stores; the SDM suggests
MFENCE before it for that.

## Related

- [`rdtsc`](rdtsc.md) -- reads the counter alone, at once.
- [`rdpid`](rdpid.md) -- reads IA32_TSC_AUX alone.
