# PANDN -- Logical AND NOT

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-223.

## Description

> Performs a bitwise logical NOT operation on the first source operand, then performs bitwise AND
> with second source operand and stores the result in the destination operand. Each bit of the
> result is set to 1 if the corresponding bit in the first operand is 0 and the corresponding bit in
> the second operand is 1, otherwise it is set to 0.

## Flags affected

> None.
