# `fidivr` -- **F**loating-Point **I**nteger **Div**ide **R**everse

[FDIVR/FDIVRP/FIDIVR -- Reverse Divide](sdm/fdivr.md)

## Opcodes

| Opcode  | Instruction     | Description                                       |
| ------- | --------------- | ------------------------------------------------- |
| `DA /7` | `FIDIVR m32int` | Divide m32int by ST(0) and store result in ST(0). |
| `DE /7` | `FIDIVR m16int` | Divide m16int by ST(0) and store result in ST(0). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 8.3.5, lists it
as "Reverse divide integer by floating-point". The entry adds:

> The FIDIVR instructions convert an integer source operand to double extended-precision
> floating-point format before performing the division.

## Related

- [`fidiv`](fidiv.md) -- divides ST(0) by the integer.
- [`fdivr`](fdivr.md) -- divides a floating-point operand by ST(0).
- [`fisubr`](fisubr.md) -- subtracts ST(0) from an integer.
