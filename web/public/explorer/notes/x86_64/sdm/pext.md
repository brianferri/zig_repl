# PEXT -- Parallel Bits Extract

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-284.

## Description

> PEXT uses a mask in the second source operand (the third operand) to transfer either contiguous
> or non-contiguous bits in the first source operand (the second operand) to contiguous low order
> bit positions in the destination (the first operand). For each bit set in the MASK, PEXT
> extracts the corresponding bits from the first source operand and writes them into contiguous
> lower bits of destination operand. The remaining upper bits of destination are zeroed.

## Flags affected

> None.
