# FRNDINT -- Round to Integer

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-372.

## Description

> Rounds the source value in the ST(0) register to the nearest integral value, depending on the
> current rounding mode (setting of the RC field of the FPU control word), and stores the result in
> ST(0).

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Set if result was rounded up; cleared otherwise.

> C0, C2, C3 -- Undefined.
