# PHMINPOSUW -- Packed Horizontal Word Minimum

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-298.

## Description

> Determine the minimum unsigned word value in the source operand (second operand) and place the
> unsigned word in the low word (bits 0-15) of the destination operand (first operand). The word
> index of the minimum value is stored in bits 16-18 of the destination operand. The remaining
> upper bits of the destination are set to zero.
