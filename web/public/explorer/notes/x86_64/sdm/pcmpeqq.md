# PCMPEQQ -- Compare Packed Qword Data for Equal

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-251.

## Description

> Performs an SIMD compare for equality of the packed quadwords in the destination operand (first
> operand) and the source operand (second operand). If a pair of data elements is equal, the
> corresponding data element in the destination is set to all 1s; otherwise, it is set to 0s.
