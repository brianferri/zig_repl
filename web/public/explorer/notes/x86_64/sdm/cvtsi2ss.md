# CVTSI2SS -- Convert Signed Integer to Scalar Single Precision Floating-Point Value

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-238.

## Description

> Converts a signed doubleword or quadword integer in the "convert-from" source operand to a single
> precision floating-point value in the destination operand (first operand). The "convert-from"
> source operand can be a general-purpose register or a memory location. The destination operand is
> an XMM register. The result is stored in the low doubleword of the destination operand, and the
> upper three doublewords are left unchanged. When a conversion is inexact, the value returned is
> rounded according to the rounding control bits in the MXCSR register or the embedded rounding
> control bits.
