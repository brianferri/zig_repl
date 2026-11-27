# CVTSI2SD -- Convert Signed Integer to Scalar Double Precision Floating-Point Value

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-236.

## Description

> Converts a signed doubleword or quadword integer in the "convert-from" source operand to a double
> precision floating-point value in the destination operand. The result is stored in the low
> quadword of the destination operand, and the high quadword left unchanged. When conversion is
> inexact, the value returned is rounded according to the rounding control bits in the MXCSR
> register.
