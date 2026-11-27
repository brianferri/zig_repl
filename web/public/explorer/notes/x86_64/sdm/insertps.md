# INSERTPS -- Insert Scalar Single Precision Floating-Point Value

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-461.

## Description

> (register source form) Copy a single precision scalar floating-point element into a 128-bit
> vector register. The immediate operand has three fields, where the ZMask bits specify which
> elements of the destination will be set to zero, the Count_D bits specify which element of the
> destination will be overwritten with the scalar value, and for vector register sources the
> Count_S bits specify which element of the source will be copied. When the scalar source is a
> memory operand the Count_S bits are ignored.
