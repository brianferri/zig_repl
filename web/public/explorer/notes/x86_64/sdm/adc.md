# ADC -- Add With Carry

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-9.

## Description

> Adds the destination operand (first operand), the source operand (second operand), and the carry
> (CF) flag and stores the result in the destination operand. The destination operand can be a
> register or a memory location; the source operand can be an immediate, a register, or a memory
> location. (However, two memory operands cannot be used in one instruction.) The state of the CF
> flag represents a carry from a previous addition. When an immediate value is used as an operand,
> it is sign-extended to the length of the destination operand format.

## Flags affected

> The OF, SF, ZF, AF, CF, and PF flags are set according to the result.
