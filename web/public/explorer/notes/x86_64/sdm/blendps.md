# BLENDPS -- Blend Packed Single Precision Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-80.

## Description

> Packed single precision floating-point values from the second source operand (third operand)
> are conditionally merged with values from the first source operand (second operand) and written
> to the destination operand (first operand). The immediate bits [7:0] determine whether the
> corresponding single precision floating-point value in the destination is copied from the second
> source or first source. If a bit in the mask, corresponding to a word, is "1", then the single
> precision floating-point value in the second source operand is copied, else the value in the
> first source operand is copied.
