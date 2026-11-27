# PSRLDQ -- Shift Double Quadword Right Logical

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-465.

## Description

> Shifts the destination operand (first operand) to the right by the number of bytes specified in
> the count operand (second operand). The empty high-order bytes are cleared (set to all 0s). If
> the value specified by the count operand is greater than 15, the destination operand is set to
> all 0s. The count operand is an 8-bit immediate.
