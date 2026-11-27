# `fnstcw` -- **F**PU **N**on-waiting **St**ore **C**ontrol **W**ord

[FSTCW/FNSTCW -- Store x87 FPU Control Word](sdm/fstcw.md)

## Opcodes

| Opcode  | Instruction     | Description                                                                                       |
| ------- | --------------- | ------------------------------------------------------------------------------------------------- |
| `D9 /7` | `FNSTCW m2byte` | Store FPU control word to m2byte without checking for pending unmasked floating-point exceptions. |

> 1. See IA-32 Architecture Compatibility section below.

The FNSTCW row carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Store FPU control word without checking error conditions"; Section 8.3.12 calls the forms with
the "FN" prefix the non-waiting versions.

## Related

- [`fstcw`](fstcw.md) -- the waiting form, which checks for pending exceptions first.
- [`fldcw`](fldcw.md) -- loads the control word.
- [`fnstsw`](fnstsw.md) -- stores the status word.
