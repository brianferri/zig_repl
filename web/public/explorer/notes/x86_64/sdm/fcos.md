# FCOS -- Cosine

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-330.

## Description

> Computes the approximate cosine of the source operand in register ST(0) and stores the result in
> ST(0). The source operand must be given in radians and must be within the range -2^63 to +2^63.
> The following table shows the results obtained when taking the cosine of various classes of
> numbers.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Set if result was rounded up; cleared otherwise.
> Undefined if C2 is 1.

> C2 -- Set to 1 if outside range (-2^63 < source operand < +2^63); otherwise, set to 0.

> C0, C3 -- Undefined.
