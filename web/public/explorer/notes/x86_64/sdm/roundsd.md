# ROUNDSD -- Round Scalar Double Precision Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-588.

## Description

> Round the double precision floating-point value in the lower qword of the source operand (second
> operand) using the rounding mode specified in the immediate operand (third operand) and place the
> result in the destination operand (first operand). The rounding process rounds a double precision
> floating-point input to an integer value and returns the integer result as a double precision
> floating-point value in the lowest position. The upper double precision floating-point value in
> the destination is retained.
