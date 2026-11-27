# IMUL -- Signed Multiply

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-451.

## Description

> Performs a signed multiplication of two operands. This instruction has three forms, depending on
> the number of operands.

## Flags affected

> For the one operand form of the instruction, the CF and OF flags are set when significant bits
> are carried into the upper half of the result and cleared when the result fits exactly in the
> lower half of the result. For the two- and three-operand forms of the instruction, the CF and OF
> flags are set when the result must be truncated to fit in the destination operand size and
> cleared when the result fits exactly in the destination operand size. The SF, ZF, AF, and PF
> flags are undefined.
