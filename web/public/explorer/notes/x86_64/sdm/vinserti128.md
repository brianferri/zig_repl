# VINSERTI128/VINSERTI32x4/VINSERTI64x2/VINSERTI32x8/VINSERTI64x4 -- Insert Packed Integer Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-411.

## Description

> VINSERTI32x4 and VINSERTI64x2 inserts 128-bits of packed integer values from the second source
> operand (the third operand) into the destination operand (the first operand) at an 128-bit
> granular offset multiplied by imm8[0] (256-bit) or imm8[1:0]. The remaining portions of the
> destination are copied from the corresponding fields of the first source operand (the second
> operand). The second source operand can be either an XMM register or a 128-bit memory location.
> The high 6/7bits of the immediate are ignored. The destination operand is a ZMM/YMM register and
> updated at 32 and 64-bit granularity according to the writemask.
