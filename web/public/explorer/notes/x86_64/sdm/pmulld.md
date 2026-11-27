# PMULLD/PMULLQ -- Multiply Packed Integers and Store Low Result

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-387.

## Description

> Performs a SIMD signed multiply of the packed signed dword/qword integers from each element of
> the first source operand with the corresponding element in the second source operand. The low
> 32/64 bits of each 64/128-bit intermediate results are stored to the destination operand.
