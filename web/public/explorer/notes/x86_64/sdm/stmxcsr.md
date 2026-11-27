# STMXCSR -- Store MXCSR Register State

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-676.

## Description

> Stores the contents of the MXCSR control and status register to the destination operand. The
> destination operand is a 32-bit memory location. The reserved bits in the MXCSR register are
> stored as 0s.
