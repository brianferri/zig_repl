# FXTRACT -- Extract Exponent and Significand

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-420.

## Description

> Separates the source value in the ST(0) register into its exponent and significand, stores the
> exponent in ST(0), and pushes the significand onto the register stack. Following this operation,
> the new top-of-stack register ST(0) contains the value of the original significand expressed as a
> floating-point value. The sign and significand of this value are the same as those found in the
> source operand, and the exponent is 3FFFH (biased value for a true exponent of zero). The ST(1)
> register contains the value of the original operand's true (unbiased) exponent expressed as a
> floating-point value. (The operation performed by this instruction is a superset of the
> IEEE-recommended logb(x) function.)

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred; set to 1 if stack overflow occurred.

> C0, C2, C3 -- Undefined.
