# PSLLDQ -- Shift Double Quadword Left Logical

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-441.

## Description

> Shifts the destination operand (first operand) to the left by the number of bytes specified in
> the count operand (second operand). The empty low-order bytes are cleared (set to all 0s). If the
> value specified by the count operand is greater than 15, the destination operand is set to all
> 0s. The count operand is an 8-bit immediate.
