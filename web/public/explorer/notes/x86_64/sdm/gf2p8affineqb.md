# GF2P8AFFINEQB -- Galois Field Affine Transformation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-429.

## Description

> The AFFINEB instruction computes an affine transformation in the Galois Field 2^8. For this
> instruction, an affine transformation is defined by A * x + b where "A" is an 8 by 8 bit matrix,
> and "x" and "b" are 8-bit vectors. One SIMD register (operand 1) holds "x" as either 16, 32 or 64
> 8-bit vectors. A second SIMD (operand 2) register or memory operand contains 2, 4, or 8 "A"
> values, which are operated upon by the correspondingly aligned 8 "x" values in the first
> register. The "b" vector is constant for all calculations and contained in the immediate byte.
