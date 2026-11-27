# GF2P8AFFINEINVQB -- Galois Field Affine Transformation Inverse

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-426.

## Description

> The AFFINEINVB instruction computes an affine transformation in the Galois Field 2^8. For this
> instruction, an affine transformation is defined by A * inv(x) + b where "A" is an 8 by 8 bit
> matrix, and "x" and "b" are 8-bit vectors. The inverse of the bytes in x is defined with respect
> to the reduction polynomial x^8 + x^4 + x^3 + x + 1.
