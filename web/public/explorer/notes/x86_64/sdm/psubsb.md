# PSUBSB/PSUBSW -- Subtract Packed Signed Integers With Signed Saturation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-490.

## Description

> Performs a SIMD subtract of the packed signed integers of the source operand (second operand)
> from the packed signed integers of the destination operand (first operand), and stores the packed
> integer results in the destination operand. See Figure 9-4 in the Intel(R) 64 and IA-32
> Architectures Software Developer's Manual, Volume 1, for an illustration of a SIMD operation.
> Overflow is handled with signed saturation, as described in the following paragraphs.

## Flags affected

> None.
