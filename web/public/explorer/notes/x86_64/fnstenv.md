# `fnstenv` -- **F**PU **N**on-waiting **St**ore **Env**ironment

[FSTENV/FNSTENV -- Store x87 FPU Environment](sdm/fstenv.md)

## Opcodes

| Opcode  | Instruction          | Description                                                                                                                                           |
| ------- | -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `D9 /6` | `FNSTENV m14/28byte` | Store FPU environment to m14byte or m28byte without checking for pending unmasked floating-point exceptions. Then mask all floating-point exceptions. |

> 1. See IA-32 Architecture Compatibility section below.

The FNSTENV row carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Store FPU environment without checking error conditions"; Section 8.3.12 calls the forms with
the "FN" prefix the non-waiting versions.

## Related

- [`fstenv`](fstenv.md) -- the waiting form, which checks for pending exceptions first.
- [`fldenv`](fldenv.md) -- loads the environment this one stores.
- [`fnsave`](fnsave.md) -- stores the environment and the register stack.
