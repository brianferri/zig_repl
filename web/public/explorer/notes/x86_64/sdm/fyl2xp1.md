# FYL2XP1 -- Compute y * log2(x +1)

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-424.

## Description

> Computes (ST(1) * log2(ST(0) + 1.0)), stores the result in register ST(1), and pops the FPU
> register stack. The source operand in ST(0) must be in the range:
>
> -(1 - sqrt(2)/2)) to (1 - sqrt(2)/2)

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Set if result was rounded up; cleared otherwise.

> C0, C2, C3 -- Undefined.
