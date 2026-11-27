# PCMPGTQ -- Compare Packed Data for Greater Than

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-264.

## Description

> Performs an SIMD signed compare for the packed quadwords in the destination operand (first
> operand) and the source operand (second operand). If the data element in the first (destination)
> operand is greater than the corresponding element in the second (source) operand, the
> corresponding data element in the destination is set to all 1s; otherwise, it is set to 0s.

## Flags affected

> None.
