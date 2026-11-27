# XOR -- Logical Exclusive OR

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2D, page 6-40.

## Description

> Performs a bitwise exclusive OR (XOR) operation on the destination (first) and source (second)
> operands and stores the result in the destination operand location. The source operand can be an
> immediate, a register, or a memory location; the destination operand can be a register or a
> memory location. (However, two memory operands cannot be used in one instruction.) Each bit of
> the result is 1 if the corresponding bits of the operands are different; each bit is 0 if the
> corresponding bits are the same.

## Flags affected

> The OF and CF flags are cleared; the SF, ZF, and PF flags are set according to the result. The
> state of the AF flag is undefined.
