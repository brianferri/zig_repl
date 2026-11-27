# `frstor` -- **F**PU State **R**e**stor**e

[FRSTOR -- Restore x87 FPU State](sdm/frstor.md)

## Opcodes

| Opcode  | Instruction          | Description                              |
| ------- | -------------------- | ---------------------------------------- |
| `DD /4` | `FRSTOR m94/108byte` | Load FPU state from m94byte or m108byte. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Restore FPU state".

## Related

- [`fsave`](fsave.md), [`fnsave`](fnsave.md) -- store the state this one restores.
- [`fldenv`](fldenv.md) -- loads only the environment.
- [`fxrstor`](fxrstor.md) -- restores the x87 FPU, MMX, XMM and MXCSR state.
