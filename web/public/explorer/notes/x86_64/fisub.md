# `fisub` -- **F**loating-Point **I**nteger **Sub**tract

[FSUB/FSUBP/FISUB -- Subtract](sdm/fsub.md)

## Opcodes

| Opcode  | Instruction    | Description                                           |
| ------- | -------------- | ----------------------------------------------------- |
| `DA /4` | `FISUB m32int` | Subtract m32int from ST(0) and store result in ST(0). |
| `DE /4` | `FISUB m16int` | Subtract m16int from ST(0) and store result in ST(0). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 8.3.5, lists it
as "Subtract integer from floating-point". The entry adds:

> The FISUB instructions convert an integer source operand to double extended-precision
> floating-point format before performing the subtraction.

## Related

- [`fsub`](fsub.md) -- subtracts a floating-point operand.
- [`fisubr`](fisubr.md) -- subtracts ST(0) from the integer.
- [`fiadd`](fiadd.md) -- adds an integer from memory.
