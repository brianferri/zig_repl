# FFREE -- Free Floating-Point Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-339.

## Description

> Sets the tag in the FPU tag register associated with register ST(i) to empty (11B). The contents
> of ST(i) and the FPU stack-top pointer (TOP) are not affected.

## FPU flags affected

> C0, C1, C2, C3 undefined.
