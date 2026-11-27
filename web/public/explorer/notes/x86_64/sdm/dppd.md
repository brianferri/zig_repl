# DPPD -- Dot Product of Packed Double Precision Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-277.

## Description

> Conditionally multiplies the packed double precision floating-point values in the destination
> operand (first operand) with the packed double precision floating-point values in the source
> (second operand) depending on a mask extracted from bits [5:4] of the immediate operand (third
> operand). If a condition mask bit is zero, the corresponding multiplication is replaced by a
> value of 0.0 in the manner described by Section 12.8.4 of Intel(R) 64 and IA-32 Architectures
> Software Developer's Manual, Volume 1.
