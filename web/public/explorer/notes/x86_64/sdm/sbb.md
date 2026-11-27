# SBB -- Integer Subtraction With Borrow

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-613.

## Description

> Adds the source operand (second operand) and the carry (CF) flag, and subtracts the result from
> the destination operand (first operand). The result of the subtraction is stored in the
> destination operand. The destination operand can be a register or a memory location; the source
> operand can be an immediate, a register, or a memory location. (However, two memory operands
> cannot be used in one instruction.) The state of the CF flag represents a borrow from a previous
> subtraction.

## Flags affected

> The OF, SF, ZF, AF, PF, and CF flags are set according to the result.
