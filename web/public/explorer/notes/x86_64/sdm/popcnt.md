# POPCNT -- Return the Count of Number of Bits Set to 1

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-405.

## Description

> This instruction calculates the number of bits set to 1 in the second operand (source) and
> returns the count in the first operand (a destination register).

## Flags affected

> OF, SF, ZF, AF, CF, PF are all cleared. ZF is set if SRC = 0, otherwise ZF is cleared.
