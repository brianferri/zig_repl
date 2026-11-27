# `fstenv` -- **F**PU **St**ore **Env**ironment

[FSTENV/FNSTENV -- Store x87 FPU Environment](sdm/fstenv.md)

## Opcodes

| Opcode     | Instruction         | Description                                                                                                                                         |
| ---------- | ------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| `9B D9 /6` | `FSTENV m14/28byte` | Store FPU environment to m14byte or m28byte after checking for pending unmasked floating-point exceptions. Then mask all floating-point exceptions. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Store FPU environment after checking error conditions".

The `9B` that starts the opcode is WAIT: the SDM says the assembler issues an FWAIT followed by an
FNSTENV for this mnemonic.

## Related

- [`fnstenv`](fnstenv.md) -- the non-waiting form.
- [`fldenv`](fldenv.md) -- loads the environment this one stores.
- [`fsave`](fsave.md) -- stores the environment and the register stack.
