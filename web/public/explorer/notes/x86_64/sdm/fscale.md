# FSCALE -- Scale

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-378.

## Description

> Truncates the value in the source operand (toward 0) to an integral value and adds that value to
> the exponent of the destination operand. The destination and source operands are floating-point
> values located in registers ST(0) and ST(1), respectively. This instruction provides rapid
> multiplication or division by integral powers of 2. The following table shows the results
> obtained when scaling various classes of numbers, assuming that neither overflow nor underflow
> occurs.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Set if result was rounded up; cleared otherwise.

> C0, C2, C3 -- Undefined.
