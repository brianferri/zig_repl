# ROUNDSS -- Round Scalar Single Precision Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-590.

## Description

> Round the single precision floating-point value in the lowest dword of the source operand
> (second operand) using the rounding mode specified in the immediate operand (third operand) and
> place the result in the destination operand (first operand). The rounding process rounds a single
> precision floating-point input to an integer value and returns the result as a single precision
> floating-point value in the lowest position. The upper three single precision floating-point
> values in the destination are retained.
