# PSHUFB -- Packed Shuffle Bytes

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-422.

## Description

> PSHUFB (with no VEX or EVEX prefix) performs an in-place shuffle of bytes in the destination
> operand (the first operand) according to the shuffle control mask in the source operand (the
> second operand). The instruction permutes the data in the destination operand, leaving the
> shuffle mask unaffected. If the most significant bit (bit[7]) of each byte of the shuffle control
> mask is set, then constant zero is written in the result byte. Each byte in the shuffle control
> mask forms an index to permute the corresponding byte in the destination operand. The value of
> each index is the least significant 3 bits (64-bit operation) or 4 bits (128-bit operation) of
> the shuffle control byte. See Figure 4-15 for an example for 64-bit operation.
