# VPBLENDD -- Blend Packed Dwords

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2C, page 5-435.

## Description

> Dword elements from the source operand (second operand) are conditionally written to the
> destination operand (first operand) depending on bits in the immediate operand (third operand).
> The immediate bits (bits 7:0) form a mask that determines whether the corresponding dword in the
> destination is copied from the source. If a bit in the mask, corresponding to a dword, is "1",
> then the dword is copied, else the dword is unchanged.
