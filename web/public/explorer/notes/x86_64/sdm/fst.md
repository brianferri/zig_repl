# FST/FSTP -- Store Floating-Point Value

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-386.

## Description

> The FST instruction copies the value in the ST(0) register to the destination operand, which can
> be a memory location or another register in the FPU register stack. When storing the value in
> memory, the value is converted to single precision or double precision floating-point format.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Indicates rounding direction of if the floating-point
> inexact exception (#P) is generated: 0 := not roundup; 1 := roundup.

> C0, C2, C3 -- Undefined.
