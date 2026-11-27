# BLSR -- Reset Lowest Set Bit

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-89.

## Description

> Copies all bits from the source operand to the destination operand and resets (=0) the bit
> position in the destination operand that corresponds to the lowest set bit of the source
> operand. If the source operand is zero BLSR sets CF.

## Flags affected

> ZF and SF flags are updated based on the result. CF is set if the source is zero. OF flag is
> cleared. AF and PF flags are undefined.
