# BLSI -- Extract Lowest Set Isolated Bit

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-87.

## Description

> Extracts the lowest set bit from the source operand and set the corresponding bit in the
> destination register. All other bits in the destination operand are zeroed. If no bits are set
> in the source operand, BLSI sets all the bits in the destination to 0 and sets ZF and CF.

## Flags affected

> ZF and SF are updated based on the result. CF is set if the source is not zero. OF flags are
> cleared. AF and PF flags are undefined.
