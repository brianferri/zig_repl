# PHSUBW/PHSUBD -- Packed Horizontal Subtract

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-302.

## Description

> (V)PHSUBW performs horizontal subtraction on each adjacent pair of 16-bit signed integers by
> subtracting the most significant word from the least significant word of each pair in the source
> and destination operands, and packs the signed 16-bit results to the destination operand (first
> operand). (V)PHSUBD performs horizontal subtraction on each adjacent pair of 32-bit signed
> integers by subtracting the most significant doubleword from the least significant doubleword of
> each pair, and packs the signed 32-bit result to the destination operand. When the source operand
> is a 128-bit memory operand, the operand must be aligned on a 16-byte boundary or a
> general-protection exception (#GP) will be generated.
