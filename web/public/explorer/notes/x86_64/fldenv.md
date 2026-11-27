# `fldenv` -- **F**PU **L**oa**d** **Env**ironment

[FLDENV -- Load x87 FPU Environment](sdm/fldenv.md)

## Opcodes

| Opcode  | Instruction         | Description                                   |
| ------- | ------------------- | --------------------------------------------- |
| `D9 /4` | `FLDENV m14/28byte` | Load FPU environment from m14byte or m28byte. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Load FPU environment".

## Related

- [`fstenv`](fstenv.md), [`fnstenv`](fnstenv.md) -- store the environment this one loads.
- [`frstor`](frstor.md) -- loads the environment and the register stack.
- [`fldcw`](fldcw.md) -- loads only the control word.
