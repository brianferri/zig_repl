# PAVGB/PAVGW -- Average Packed Integers

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-227.

## Description

> Performs a SIMD average of the packed unsigned integers from the source operand (second operand)
> and the destination operand (first operand), and stores the results in the destination operand.
> For each corresponding pair of data elements in the first and second operands, the elements are
> added together, a 1 is added to the temporary sum, and that result is shifted right one bit
> position.
