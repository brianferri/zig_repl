# CVTSD2SI -- Convert Scalar Double Precision Floating-Point Value to Signed Integer

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-232.

## Description

> Converts a double precision floating-point value in the source operand (the second operand) to a
> signed integer in the destination operand (first operand). The source operand can be an XMM
> register or a 64-bit memory location. The destination operand is a general-purpose register. When
> the source operand is an XMM register, the double precision floating-point value is contained in
> the low quadword of the register.
