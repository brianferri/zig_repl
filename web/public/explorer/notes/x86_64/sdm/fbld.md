# FBLD -- Load Binary Coded Decimal

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-314.

## Description

> Converts the BCD source operand into double extended-precision floating-point format and pushes
> the value onto the FPU stack. The source operand is loaded without rounding errors. The sign of
> the source operand is preserved, including that of -0.

## FPU flags affected

> C1 -- Set to 1 if stack overflow occurred; otherwise, set to 0.

> C0, C2, C3 -- Undefined.
