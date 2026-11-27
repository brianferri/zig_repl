# XADD -- Exchange and Add

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2D, page 6-27.

## Description

> Exchanges the first operand (destination operand) with the second operand (source operand), then
> loads the sum of the two values into the destination operand. The destination operand can be a
> register or a memory location; the source operand is a register.

## Flags affected

> The CF, PF, AF, SF, ZF, and OF flags are set according to the result of the addition, which is
> stored in the destination operand.
