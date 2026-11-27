# FLD -- Load Floating-Point Value

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-352.

## Description

> Pushes the source operand onto the FPU register stack. The source operand can be in single
> precision, double precision, or double extended-precision floating-point format. If the source
> operand is in single precision or double precision floating-point format, it is automatically
> converted to the double extended-precision floating-point format before being pushed on the stack.

## FPU flags affected

> C1 -- Set to 1 if stack overflow occurred; otherwise, set to 0.

> C0, C2, C3 -- Undefined.
