# MOVMSKPD -- Extract Packed Double Precision Floating-Point Sign Mask

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-84.

## Description

> Extracts the sign bits from the packed double precision floating-point values in the source
> operand (second operand), formats them into a 2-bit mask, and stores the mask in the destination
> operand (first operand). The source operand is an XMM register, and the destination operand is a
> general-purpose register. The mask is stored in the 2 low-order bits of the destination operand.
> Zero-extend the upper bits of the destination.
