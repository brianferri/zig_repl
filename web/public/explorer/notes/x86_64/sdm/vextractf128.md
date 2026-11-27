# VEXTRACTF128/VEXTRACTF32x4/VEXTRACTF64x2/VEXTRACTF32x8/VEXTRACTF64x4 -- Extract Packed Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-168.

## Description

> VEXTRACTF128/VEXTRACTF32x4 and VEXTRACTF64x2 extract 128-bits of single precision floating-point
> values from the source operand (the second operand) and store to the low 128-bit of the
> destination operand (the first operand). The 128-bit data extraction occurs at an 128-bit
> granular offset specified by imm8[0] (256-bit) or imm8[1:0] as the multiply factor. The
> destination may be either a vector register or an 128-bit memory location.
