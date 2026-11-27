# MOVSHDUP -- Replicate Single Precision Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-111.

## Description

> Duplicates odd-indexed single precision floating-point values from the source operand (the
> second operand) to adjacent element pair in the destination operand (the first operand). See
> Figure 4-3. The source operand is an XMM, YMM or ZMM register or 128, 256 or 512-bit memory
> location and the destination operand is an XMM, YMM or ZMM register.
