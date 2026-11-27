# VINSERTF128/VINSERTF32x4/VINSERTF64x2/VINSERTF32x8/VINSERTF64x4 -- Insert Packed Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-406.

## Description

> VINSERTF128/VINSERTF32x4 and VINSERTF64x2 insert 128-bits of packed floating-point values from
> the second source operand (the third operand) into the destination operand (the first operand)
> at an 128-bit granularity offset multiplied by imm8[0] (256-bit) or imm8[1:0]. The remaining
> portions of the destination operand are copied from the corresponding fields of the first
> source operand (the second operand). The second source operand can be either an XMM register or
> a 128-bit memory location. The destination and first source operands are vector registers.
