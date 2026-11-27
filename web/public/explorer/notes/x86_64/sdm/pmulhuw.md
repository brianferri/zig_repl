# PMULHUW -- Multiply Packed Unsigned Integers and Store High Result

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-379.

## Description

> Performs a SIMD unsigned multiply of the packed unsigned word integers in the destination operand
> (first operand) and the source operand (second operand), and stores the high 16 bits of each
> 32-bit intermediate results in the destination operand. (Figure 4-12 shows this operation when
> using 64-bit operands.)
