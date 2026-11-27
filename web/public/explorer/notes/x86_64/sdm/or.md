# OR -- Logical Inclusive OR

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-163.

## Description

> Performs a bitwise inclusive OR operation between the destination (first) and source (second)
> operands and stores the result in the destination operand location. The source operand can be
> an immediate, a register, or a memory location; the destination operand can be a register or a
> memory location. (However, two memory operands cannot be used in one instruction.) Each bit of
> the result of the OR instruction is set to 0 if both corresponding bits of the first and second
> operands are 0; otherwise, each bit is set to 1.

## Flags affected

> The OF and CF flags are cleared; the SF, ZF, and PF flags are set according to the result. The
> state of the AF flag is undefined.
