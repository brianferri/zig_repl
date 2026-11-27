# POPF/POPFD/POPFQ -- Pop Stack Into EFLAGS Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-407.

## Description

> Pops a doubleword (POPFD) from the top of the stack (if the current operand-size attribute is
> 32) and stores the value in the EFLAGS register, or pops a word from the top of the stack (if
> the operand-size attribute is 16) and stores it in the lower 16 bits of the EFLAGS register
> (that is, the FLAGS register). These instructions reverse the operation of the
> PUSHF/PUSHFD/PUSHFQ instructions.

## Flags affected

> All flags may be affected; see the Operation section for details.
