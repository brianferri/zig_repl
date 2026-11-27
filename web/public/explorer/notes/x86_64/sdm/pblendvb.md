# PBLENDVB -- Variable Blend Packed Bytes

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-231.

## Description

> Conditionally copies byte elements from the source operand (second operand) to the destination
> operand (first operand) depending on mask bits defined in the implicit third register argument,
> XMM0. The mask bits are the most significant bit in each byte element of the XMM0 register.
