# VFMADD132SD/VFMADD213SD/VFMADD231SD -- Fused Multiply-Add of Scalar Double Precision Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-226.

## Description

> Performs a SIMD multiply-add computation on the low double precision floating-point values using
> three source operands and writes the multiply-add result in the destination operand. The
> destination operand is also the first source operand. The first and second operand are XMM
> registers. The third source operand can be an XMM register or a 64-bit memory location.
