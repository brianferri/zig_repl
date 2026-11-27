# ARPL -- Adjust RPL Field of Segment Selector

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-75.

## Description

> Compares the RPL fields of two segment selectors. The first operand (the destination operand)
> contains one segment selector and the second operand (source operand) contains the other. (The
> RPL field is located in bits 0 and 1 of each operand.) If the RPL field of the destination operand
> is less than the RPL field of the source operand, the ZF flag is set and the RPL field of the
> destination operand is increased to match that of the source operand. Otherwise, the ZF flag is
> cleared and no change is made to the destination operand. (The destination operand can be a word
> register or a memory location; the source operand must be a word register.)

## Flags affected

> The ZF flag is set to 1 if the RPL field of the destination operand is less than that of the
> source operand; otherwise, it is set to 0.
