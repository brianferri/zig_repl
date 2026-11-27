# `fidiv` -- **F**loating-Point **I**nteger **Div**ide

[FDIV/FDIVP/FIDIV -- Divide](sdm/fdiv.md)

## Opcodes

| Opcode  | Instruction    | Description                                       |
| ------- | -------------- | ------------------------------------------------- |
| `DA /6` | `FIDIV m32int` | Divide ST(0) by m32int and store result in ST(0). |
| `DE /6` | `FIDIV m16int` | Divide ST(0) by m16int and store result in ST(0). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 8.3.5, lists it
as "Divide floating-point by integer". The entry adds:

> The FIDIV instructions convert an integer source operand to double extended-precision
> floating-point format before performing the division. When the source operand is an integer 0,
> it is treated as a +0.

## Related

- [`fdiv`](fdiv.md) -- divides by a floating-point operand.
- [`fidivr`](fidivr.md) -- divides the integer by ST(0).
- [`fimul`](fimul.md) -- multiplies by an integer from memory.
