# `fnsave` -- **F**PU **N**on-waiting State **Save**

[FSAVE/FNSAVE -- Store x87 FPU State](sdm/fsave.md)

## Opcodes

| Opcode  | Instruction          | Description                                                                                                                               |
| ------- | -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| `DD /6` | `FNSAVE m94/108byte` | Store FPU environment to m94byte or m108byte without checking for pending unmasked floating-point exceptions. Then re-initialize the FPU. |

> 1. See IA-32 Architecture Compatibility section below.

The FNSAVE row carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Save FPU state without checking error conditions"; Section 8.3.12 calls the forms with the "FN"
prefix the non-waiting versions.

## Related

- [`fsave`](fsave.md) -- the waiting form, which checks for pending exceptions first.
- [`frstor`](frstor.md) -- restores the state this one stores.
- [`fnstenv`](fnstenv.md) -- stores only the environment.
- [`fxsave`](fxsave.md) -- stores the x87 FPU, MMX, XMM and MXCSR state.
