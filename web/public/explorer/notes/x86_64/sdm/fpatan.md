# FPATAN -- Partial Arctangent

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-364.

## Description

> Computes the arctangent of the source operand in register ST(1) divided by the source operand in
> register ST(0), stores the result in ST(1), and pops the FPU register stack. The result in
> register ST(0) has the same sign as the source operand ST(1) and a magnitude less than +pi.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Set if result was rounded up; cleared otherwise.

> C0, C2, C3 -- Undefined.
