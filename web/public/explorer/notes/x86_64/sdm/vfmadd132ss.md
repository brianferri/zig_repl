# VFMADD132SS/VFMADD213SS/VFMADD231SS -- Fused Multiply-Add of Scalar Single Precision Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-232.

## Description

> Performs a SIMD multiply-add computation on single precision floating-point values using three
> source operands and writes the multiply-add results in the destination operand. The destination
> operand is also the first source operand. The first and second operands are XMM registers. The
> third source operand can be a XMM register or a 32-bit memory location.
