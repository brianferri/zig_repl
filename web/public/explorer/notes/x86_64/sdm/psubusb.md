# PSUBUSB/PSUBUSW -- Subtract Packed Unsigned Integers With Unsigned Saturation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-494.

## Description

> Performs a SIMD subtract of the packed unsigned integers of the source operand (second operand)
> from the packed unsigned integers of the destination operand (first operand), and stores the
> packed unsigned integer results in the destination operand. See Figure 9-4 in the Intel(R) 64 and
> IA-32 Architectures Software Developer's Manual, Volume 1, for an illustration of a SIMD
> operation. Overflow is handled with unsigned saturation, as described in the following
> paragraphs.

## Flags affected

> None.
