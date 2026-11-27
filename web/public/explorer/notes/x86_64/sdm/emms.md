# EMMS -- Empty MMX Technology State

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-282.

## Description

> Sets the values of all the tags in the x87 FPU tag word to empty (all 1s). This operation marks
> the x87 FPU data registers (which are aliased to the MMX technology registers) as available for
> use by x87 FPU floating-point instructions. (See Figure 8-7 in the Intel(R) 64 and IA-32
> Architectures Software Developer's Manual, Volume 1, for the format of the x87 FPU tag word.) All
> other MMX instructions (other than the EMMS instruction) set all the tags in x87 FPU tag word to
> valid (all 0s).

## Flags affected

> None
