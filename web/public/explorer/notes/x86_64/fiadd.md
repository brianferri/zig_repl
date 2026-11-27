# `fiadd` -- **F**loating-Point **I**nteger **Add**

[FADD/FADDP/FIADD -- Add](sdm/fadd.md)

## Opcodes

| Opcode  | Instruction    | Description                                    |
| ------- | -------------- | ---------------------------------------------- |
| `DA /0` | `FIADD m32int` | Add m32int to ST(0) and store result in ST(0). |
| `DE /0` | `FIADD m16int` | Add m16int to ST(0) and store result in ST(0). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 8.3.5, lists it
as "Add integer to floating-point". The entry adds:

> The FIADD instructions convert an integer source operand to double extended-precision
> floating-point format before performing the addition.

## Related

- [`fadd`](fadd.md) -- adds a floating-point operand.
- [`fisub`](fisub.md) -- subtracts an integer from memory.
- [`fild`](fild.md) -- loads an integer from memory.
