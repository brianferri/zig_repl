# PSUBQ -- Subtract Packed Quadword Integers

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-487.

## Description

> Subtracts the second operand (source operand) from the first operand (destination operand) and
> stores the result in the destination operand. When packed quadword operands are used, a SIMD
> subtract is performed. When a quadword result is too large to be represented in 64 bits
> (overflow), the result is wrapped around and the low 64 bits are written to the destination
> element (that is, the carry is ignored).
