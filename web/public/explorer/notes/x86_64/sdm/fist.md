# FIST/FISTP -- Store Integer

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-347.

## Description

> The FIST instruction converts the value in the ST(0) register to a signed integer and stores the
> result in the destination operand. Values can be stored in word or doubleword integer format. The
> destination operand specifies the address where the first byte of the destination value is to be
> stored.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Indicates rounding direction of if the inexact
> exception (#P) is generated: 0 := not roundup; 1 := roundup. Set to 0 otherwise.

> C0, C2, C3 -- Undefined.
