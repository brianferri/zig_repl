# FYL2X -- Compute y * log2x

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-422.

## Description

> Computes (ST(1) * log2 (ST(0))), stores the result in register ST(1), and pops the FPU register
> stack. The source operand in ST(0) must be a non-zero positive number.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Set if result was rounded up; cleared otherwise.

> C0, C2, C3 -- Undefined.
