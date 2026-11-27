# PHADDW/PHADDD -- Packed Horizontal Add

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-294.

## Description

> (V)PHADDW adds two adjacent 16-bit signed integers horizontally from the source and destination
> operands and packs the 16-bit signed results to the destination operand (first operand).
> (V)PHADDD adds two adjacent 32-bit signed integers horizontally from the source and destination
> operands and packs the 32-bit signed results to the destination operand (first operand). When
> the source operand is a 128-bit memory operand, the operand must be aligned on a 16-byte
> boundary or a general-protection exception (#GP) will be generated.
