# `fstcw` -- **F**PU **St**ore **C**ontrol **W**ord

[FSTCW/FNSTCW -- Store x87 FPU Control Word](sdm/fstcw.md)

## Opcodes

| Opcode     | Instruction    | Description                                                                                     |
| ---------- | -------------- | ----------------------------------------------------------------------------------------------- |
| `9B D9 /7` | `FSTCW m2byte` | Store FPU control word to m2byte after checking for pending unmasked floating-point exceptions. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Store FPU control word after checking error conditions".

The `9B` that starts the opcode is WAIT: the SDM says the assembler issues an FWAIT followed by an
FNSTCW for this mnemonic.

## Related

- [`fnstcw`](fnstcw.md) -- the non-waiting form.
- [`fldcw`](fldcw.md) -- loads the control word.
- [`fstsw`](fstsw.md) -- stores the status word.
