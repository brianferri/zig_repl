# VEXTRACTI128/VEXTRACTI32x4/VEXTRACTI64x2/VEXTRACTI32x8/VEXTRACTI64x4 -- Extract Packed Integer Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-174.

## Description

> VEXTRACTI128/VEXTRACTI32x4 and VEXTRACTI64x2 extract 128-bits of doubleword integer values from
> the source operand (the second operand) and store to the low 128-bit of the destination operand
> (the first operand). The 128-bit data extraction occurs at an 128-bit granular offset specified
> by imm8[0] (256-bit) or imm8[1:0] as the multiply factor. The destination may be either a vector
> register or an 128-bit memory location.
