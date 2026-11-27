# PHADDSW -- Packed Horizontal Add and Saturate

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-292.

## Description

> (V)PHADDSW adds two adjacent signed 16-bit integers horizontally from the source and destination
> operands and saturates the signed results; packs the signed, saturated 16-bit results to the
> destination operand (first operand) When the source operand is a 128-bit memory operand, the
> operand must be aligned on a 16-byte boundary or a general-protection exception (#GP) will be
> generated.
