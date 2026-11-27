# FSINCOS -- Sine and Cosine

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-382.

## Description

> Computes both the approximate sine and the cosine of the source operand in register ST(0), stores
> the sine in ST(0), and pushes the cosine onto the top of the FPU register stack. (This
> instruction is faster than executing the FSIN and FCOS instructions in succession.)

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred; set to 1 of stack overflow occurs. Set if result was
> rounded up; cleared otherwise.

> C2 -- Set to 1 if outside range (-2^63 < source operand < +2^63); otherwise, set to 0.

> C0, C3 -- Undefined.
