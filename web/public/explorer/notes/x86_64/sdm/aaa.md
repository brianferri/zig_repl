# AAA -- ASCII Adjust After Addition

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-1.

## Description

> Adjusts the sum of two unpacked BCD values to create an unpacked BCD result. The AL register is
> the implied source and destination operand for this instruction. The AAA instruction is only
> useful when it follows an ADD instruction that adds (binary addition) two unpacked BCD values and
> stores a byte result in the AL register. The AAA instruction then adjusts the contents of the AL
> register to contain the correct 1-digit unpacked BCD result.

## Flags affected

> The AF and CF flags are set to 1 if the adjustment results in a decimal carry; otherwise they are
> set to 0. The OF, SF, ZF, and PF flags are undefined.
