# PMADDWD -- Multiply and Add Packed Integers

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-313.

## Description

> Multiplies the individual signed words of the destination operand (first operand) by the
> corresponding signed words of the source operand (second operand), producing temporary signed,
> doubleword results. The adjacent doubleword results are then summed and stored in the destination
> operand. For example, the corresponding low-order words (15-0) and (31-16) in the source and
> destination operands are multiplied by one another and the doubleword results are added together
> and stored in the low doubleword of the destination register (31-0). The same operation is
> performed on the other pairs of adjacent words. (Figure 4-11 shows this operation when using
> 64-bit operands).

## Flags affected

> None.
