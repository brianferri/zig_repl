# CVTSS2SD -- Convert Scalar Single Precision Floating-Point Value to Scalar Double Precision Floating-Point Value

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-240.

## Description

> Converts a single precision floating-point value in the "convert-from" source operand to a double
> precision floating-point value in the destination operand. When the "convert-from" source operand
> is an XMM register, the single precision floating-point value is contained in the low doubleword
> of the register. The result is stored in the low quadword of the destination operand.
