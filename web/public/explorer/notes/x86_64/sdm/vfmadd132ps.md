# VFMADD132PS/VFMADD213PS/VFMADD231PS -- Fused Multiply-Add of Packed Single Precision Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-220.

## Description

> Performs a set of SIMD multiply-add computation on packed single precision floating-point values
> using three source operands and writes the multiply-add results in the destination operand. The
> destination operand is also the first source operand. The second operand must be a SIMD
> register. The third source operand can be a SIMD register or a memory location.
