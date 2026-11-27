# PBLENDW -- Blend Packed Words

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-235.

## Description

> Words from the source operand (second operand) are conditionally written to the destination
> operand (first operand) depending on bits in the immediate operand (third operand). The immediate
> bits (bits 7:0) form a mask that determines whether the corresponding word in the destination is
> copied from the source. If a bit in the mask, corresponding to a word, is "1", then the word is
> copied, else the word element in the destination operand is unchanged.
