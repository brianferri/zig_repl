# `fsave` -- **F**PU State **Save**

[FSAVE/FNSAVE -- Store x87 FPU State](sdm/fsave.md)

## Opcodes

| Opcode     | Instruction         | Description                                                                                                                       |
| ---------- | ------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| `9B DD /6` | `FSAVE m94/108byte` | Store FPU state to m94byte or m108byte after checking for pending unmasked floating-point exceptions. Then re-initialize the FPU. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Save FPU state after checking error conditions".

The `9B` that starts the opcode is WAIT: the SDM says the assembler issues an FWAIT followed by an
FNSAVE for this mnemonic.

## Related

- [`fnsave`](fnsave.md) -- the non-waiting form.
- [`fwait`](fwait.md) -- the `9B` this form starts with.
- [`frstor`](frstor.md) -- restores the state this one stores.
- [`fxsave`](fxsave.md) -- stores the x87 FPU, MMX, XMM and MXCSR state.
