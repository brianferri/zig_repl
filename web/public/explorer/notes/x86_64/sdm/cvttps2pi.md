# CVTTPS2PI -- Convert With Truncation Packed Single Precision Floating-Point Values to Packed Dword Integers

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-252.

## Description

> Converts two packed single precision floating-point values in the source operand (second operand)
> to two packed signed doubleword integers in the destination operand (first operand). The source
> operand can be an XMM register or a 64-bit memory location. The destination operand is an MMX
> technology register. When the source operand is an XMM register, the two single precision
> floating-point values are contained in the low quadword of the register.
