# BLSMSK -- Get Mask Up to Lowest Set Bit

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-88.

## Description

> Sets all the lower bits of the destination operand to "1" up to and including lowest set bit
> (=1) in the source operand. If source operand is zero, BLSMSK sets all bits of the destination
> operand to 1 and also sets CF to 1.

## Flags affected

> SF is updated based on the result. CF is set if the source if zero. ZF and OF flags are cleared.
> AF and PF flag are undefined.
