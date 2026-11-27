# FICOM/FICOMP -- Compare Integer

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-340.

## Description

> Compares the value in ST(0) with an integer source operand and sets the condition code flags C0,
> C2, and C3 in the FPU status word according to the results (see table below). The integer value
> is converted to double extended-precision floating-point format before the comparison is made.

## FPU flags affected

> C1 -- Set to 0.

> C0, C2, C3 -- See table on previous page.
