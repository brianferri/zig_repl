# INC -- Increment by 1

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-457.

## Description

> Adds 1 to the destination operand, while preserving the state of the CF flag. The destination
> operand can be a register or a memory location. This instruction allows a loop counter to be
> updated without disturbing the CF flag. (Use a ADD instruction with an immediate operand of 1 to
> perform an increment operation that does updates the CF flag.)

## Flags affected

> The CF flag is not affected. The OF, SF, ZF, AF, and PF flags are set according to the result.
