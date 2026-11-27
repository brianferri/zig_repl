# `fnop` -- **F**PU **N**o **Op**eration

[FNOP -- No Operation](sdm/fnop.md)

## Opcodes

| Opcode  | Instruction | Description                |
| ------- | ----------- | -------------------------- |
| `D9 D0` | `FNOP`      | No operation is performed. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "FPU no operation".

## Related

- [`nop`](nop.md) -- the general-purpose no operation.
- [`fwait`](fwait.md) -- checks for pending floating-point exceptions.
