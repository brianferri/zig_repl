# FCOM/FCOMP/FCOMPP -- Compare Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-324.

## Description

> Compares the contents of register ST(0) and source value and sets condition code flags C0, C2,
> and C3 in the FPU status word according to the results (see the table below). The source operand
> can be a data register or a memory location. If no source operand is given, the value in ST(0)
> is compared with the value in ST(1). The sign of zero is ignored, so that -0.0 is equal to +0.0.

## FPU flags affected

> C1 -- Set to 0.

> C0, C2, C3 -- See table on previous page.
