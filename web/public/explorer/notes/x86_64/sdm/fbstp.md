# FBSTP -- Store BCD Integer and Pop

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-316.

## Description

> Converts the value in the ST(0) register to an 18-digit packed BCD integer, stores the result in
> the destination operand, and pops the register stack. If the source value is a non-integral
> value, it is rounded to an integer value, according to rounding mode specified by the RC field
> of the FPU control word. To pop the register stack, the processor marks the ST(0) register as
> empty and increments the stack pointer (TOP) by 1.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Set if result was rounded up; cleared otherwise.

> C0, C2, C3 -- Undefined.
