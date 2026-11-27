# BLENDVPD -- Variable Blend Packed Double Precision Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-82.

## Description

> Conditionally copy each quadword data element of double precision floating-point value from the
> second source operand and the first source operand depending on mask bits defined in the mask
> register operand. The mask bits are the most significant bit in each quadword element of the
> mask register.
