# CVTTSD2SI -- Convert With Truncation Scalar Double Precision Floating-Point Value to Signed Integer

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-253.

## Description

> Converts a double precision floating-point value in the source operand (the second operand) to a
> signed doubleword integer (or signed quadword integer if operand size is 64 bits) in the
> destination operand (the first operand). The source operand can be an XMM register or a 64-bit
> memory location. The destination operand is a general purpose register. When the source operand
> is an XMM register, the double precision floating-point value is contained in the low quadword of
> the register.
