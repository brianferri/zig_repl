# PDEP -- Parallel Bits Deposit

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-282.

## Description

> PDEP uses a mask in the second source operand (the third operand) to transfer/scatter contiguous
> low order bits in the first source operand (the second operand) into the destination (the first
> operand). PDEP takes the low bits from the first source operand and deposit them in the
> destination operand at the corresponding bit locations that are set in the second source operand
> (mask). All other bits (bits not set in mask) in destination are set to zero.

## Flags affected

> None.
