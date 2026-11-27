# MAXSD -- Return Maximum Scalar Double Precision Floating-Point Value

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-11.

## Description

> Compares the low double precision floating-point values in the first source operand and the
> second source operand, and returns the maximum value to the low quadword of the destination
> operand. The second source operand can be an XMM register or a 64-bit memory location. The first
> source and destination operands are XMM registers. When the second source operand is a memory
> operand, only 64 bits are accessed.
