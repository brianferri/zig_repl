# SHUFPD -- Packed Interleave Shuffle of Pairs of Double Precision Floating-Point Values

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-646.

## Description

> Selects a double precision floating-point value of an input pair using a bit control and move to
> a designated element of the destination operand. The low-to-high order of double precision
> element of the destination operand is interleaved between the first source operand and the
> second source operand at the granularity of input pair of 128 bits. Each bit in the imm8 byte,
> starting from bit 0, is the select control of the corresponding element of the destination to
> received the shuffled result of an input pair.
