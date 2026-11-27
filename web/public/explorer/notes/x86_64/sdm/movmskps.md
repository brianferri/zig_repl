# MOVMSKPS -- Extract Packed Single Precision Floating-Point Sign Mask

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-86.

## Description

> Extracts the sign bits from the packed single precision floating-point values in the source
> operand (second operand), formats them into a 4- or 8-bit mask, and stores the mask in the
> destination operand (first operand). The source operand is an XMM or YMM register, and the
> destination operand is a general-purpose register. The mask is stored in the 4 or 8 low-order
> bits of the destination operand. The upper bits of the destination operand beyond the mask are
> filled with zeros.
