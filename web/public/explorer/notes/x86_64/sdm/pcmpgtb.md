# PCMPGTB/PCMPGTW/PCMPGTD -- Compare Packed Signed Integers for Greater Than

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-258.

## Description

> Performs an SIMD signed compare for the greater value of the packed byte, word, or doubleword
> integers in the destination operand (first operand) and the source operand (second operand). If a
> data element in the destination operand is greater than the corresponding date element in the
> source operand, the corresponding data element in the destination operand is set to all 1s;
> otherwise, it is set to all 0s.

## Flags affected

> None.
