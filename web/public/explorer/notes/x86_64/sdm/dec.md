# DEC -- Decrement by 1

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-262.

## Description

> Subtracts 1 from the destination operand, while preserving the state of the CF flag. The
> destination operand can be a register or a memory location. This instruction allows a loop
> counter to be updated without disturbing the CF flag. (To perform a decrement operation that
> updates the CF flag, use a SUB instruction with an immediate operand of 1.)

## Flags affected

> The CF flag is not affected. The OF, SF, ZF, AF, and PF flags are set according to the result.
