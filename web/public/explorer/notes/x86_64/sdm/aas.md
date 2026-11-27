# AAS -- ASCII Adjust AL After Subtraction

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-7.

## Description

> Adjusts the result of the subtraction of two unpacked BCD values to create a unpacked BCD result.
> The AL register is the implied source and destination operand for this instruction. The AAS
> instruction is only useful when it follows a SUB instruction that subtracts (binary subtraction)
> one unpacked BCD value from another and stores a byte result in the AL register. The AAA
> instruction then adjusts the contents of the AL register to contain the correct 1-digit unpacked
> BCD result.

## Flags affected

> The AF and CF flags are set to 1 if there is a decimal borrow; otherwise, they are cleared to 0.
> The OF, SF, ZF, and PF flags are undefined.
