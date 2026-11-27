# PHSUBSW -- Packed Horizontal Subtract and Saturate

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-300.

## Description

> (V)PHSUBSW performs horizontal subtraction on each adjacent pair of 16-bit signed integers by
> subtracting the most significant word from the least significant word of each pair in the source
> and destination operands. The signed, saturated 16-bit results are packed to the destination
> operand (first operand). When the source operand is a 128-bit memory operand, the operand must
> be aligned on a 16-byte boundary or a general-protection exception (#GP) will be generated.
