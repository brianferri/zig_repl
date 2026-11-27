# FPTAN -- Partial Tangent

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-370.

## Description

> Computes the approximate tangent of the source operand in register ST(0), stores the result in
> ST(0), and pushes a 1.0 onto the FPU register stack. The source operand must be given in radians
> and must be less than +/-2^63. The following table shows the unmasked results obtained when
> computing the partial tangent of various classes of numbers, assuming that underflow does not
> occur.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred; set to 1 if stack overflow occurred. Set if result was
> rounded up; cleared otherwise.

> C2 -- Set to 1 if outside range (-2^63 < source operand < +2^63); otherwise, set to 0.

> C0, C3 -- Undefined.
