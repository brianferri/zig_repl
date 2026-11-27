# AESIMC -- Perform the AES InvMixColumn Transformation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-57.

## Description

> Perform the InvMixColumns transformation on the source operand and store the result in the
> destination operand. The destination operand is an XMM register. The source operand can be an
> XMM register or a 128-bit memory location.
