# MOVBE -- Move Data After Swapping Bytes

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-45.

## Description

> Performs a byte swap operation on the data copied from the second operand (source operand) and
> store the result in the first operand (destination operand). The source operand can be a
> general-purpose register, or memory location; the destination register can be a general-purpose
> register, or a memory location; however, both operands can not be registers, and only one
> operand can be a memory location. Both operands must be the same size, which can be a word, a
> doubleword or quadword.

## Flags affected

> None.
