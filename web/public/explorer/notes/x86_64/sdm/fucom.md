# FUCOM/FUCOMP/FUCOMPP -- Unordered Compare Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-402.

## Description

> Performs an unordered comparison of the contents of register ST(0) and ST(i) and sets condition
> code flags C0, C2, and C3 in the FPU status word according to the results (see the table below).
> If no operand is specified, the contents of registers ST(0) and ST(1) are compared. The sign of
> zero is ignored, so that -0.0 is equal to +0.0.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred.

> C0, C2, C3 -- See Table 3-43.
