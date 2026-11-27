# F2XM1 -- Compute 2^x-1

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-307.

## Description

> Computes the exponential value of 2 to the power of the source operand minus 1. The source
> operand is located in register ST(0) and the result is also stored in ST(0). The value of the
> source operand must lie in the range -1.0 to +1.0. If the source value is outside this range, the
> result is undefined.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Set if result was rounded up; cleared otherwise.

> C0, C2, C3 -- Undefined.
