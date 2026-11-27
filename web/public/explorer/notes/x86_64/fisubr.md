# `fisubr` -- **F**loating-Point **I**nteger **Sub**tract **R**everse

[FSUBR/FSUBRP/FISUBR -- Reverse Subtract](sdm/fsubr.md)

## Opcodes

| Opcode  | Instruction     | Description                                           |
| ------- | --------------- | ----------------------------------------------------- |
| `DA /5` | `FISUBR m32int` | Subtract ST(0) from m32int and store result in ST(0). |
| `DE /5` | `FISUBR m16int` | Subtract ST(0) from m16int and store result in ST(0). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 8.3.5, lists it
as "Reverse subtract floating-point from integer". The entry adds:

> The FISUBR instructions convert an integer source operand to double extended-precision
> floating-point format before performing the subtraction.

## Related

- [`fisub`](fisub.md) -- subtracts the integer from ST(0).
- [`fsubr`](fsubr.md) -- subtracts ST(0) from a floating-point operand.
- [`fidivr`](fidivr.md) -- divides an integer from memory by ST(0).
