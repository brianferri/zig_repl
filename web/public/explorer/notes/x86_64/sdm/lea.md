# LEA -- Load Effective Address

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-547.

## Description

> Computes the effective address of the second operand (the source operand) and stores it in the
> first operand (destination operand). The source operand is a memory address (offset part)
> specified with one of the processors addressing modes; the destination operand is a
> general-purpose register. The address-size and operand-size attributes affect the action
> performed by this instruction, as shown in the following table. The operand-size attribute of the
> instruction is determined by the chosen register; the address-size attribute is determined by the
> attribute of the code segment.

## Flags affected

> None.
