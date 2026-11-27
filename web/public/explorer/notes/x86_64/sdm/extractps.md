# EXTRACTPS -- Extract Packed Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-305.

## Description

> Extracts a single precision floating-point value from the source operand (second operand) at the
> 32-bit offset specified from imm8. Immediate bits higher than the most significant offset for the
> vector length are ignored.
