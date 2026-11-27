# SUB -- Subtract

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-685.

## Description

> Subtracts the second operand (source operand) from the first operand (destination operand) and
> stores the result in the destination operand. The destination operand can be a register or a
> memory location; the source operand can be an immediate, register, or memory location. (However,
> two memory operands cannot be used in one instruction.) When an immediate value is used as an
> operand, it is sign-extended to the length of the destination operand format.

## Flags affected

> The OF, SF, ZF, AF, PF, and CF flags are set according to the result.
