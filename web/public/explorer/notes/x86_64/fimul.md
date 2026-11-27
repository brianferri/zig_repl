# `fimul` -- **F**loating-Point **I**nteger **Mul**tiply

[FMUL/FMULP/FIMUL -- Multiply](sdm/fmul.md)

## Opcodes

| Opcode  | Instruction    | Description                                         |
| ------- | -------------- | --------------------------------------------------- |
| `DA /1` | `FIMUL m32int` | Multiply ST(0) by m32int and store result in ST(0). |
| `DE /1` | `FIMUL m16int` | Multiply ST(0) by m16int and store result in ST(0). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 8.3.5, lists it
as "Multiply integer by floating-point". The entry adds:

> The FIMUL instructions convert an integer source operand to double extended-precision
> floating-point format before performing the multiplication.

## Related

- [`fmul`](fmul.md) -- multiplies by a floating-point operand.
- [`fiadd`](fiadd.md) -- adds an integer from memory.
- [`fidiv`](fidiv.md) -- divides by an integer from memory.
