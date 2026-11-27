# VPERM2F128 -- Permute Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-494.

## Description

> Permute 128 bit floating-point-containing fields from the first source operand (second operand)
> and second source operand (third operand) using bits in the 8-bit immediate and store results in
> the destination operand (first operand). The first source operand is a YMM register, the second
> source operand is a YMM register or a 256-bit memory location, and the destination operand is a
> YMM register.
