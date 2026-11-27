# FILD -- Load Integer

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-342.

## Description

> Converts the signed-integer source operand into double extended-precision floating-point format
> and pushes the value onto the FPU register stack. The source operand can be a word, doubleword,
> or quadword integer. It is loaded without rounding errors. The sign of the source operand is
> preserved.

## FPU flags affected

> C1 -- Set to 1 if stack overflow occurred; set to 0 otherwise.

> C0, C2, C3 -- Undefined.
