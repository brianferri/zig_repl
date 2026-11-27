# LMSW -- Load Machine Status Word

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-560.

## Description

> Loads the source operand into the machine status word, bits 0 through 15 of register CR0. The
> source operand can be a 16-bit general-purpose register or a memory location. Only the low-order
> 4 bits of the source operand (which contains the PE, MP, EM, and TS flags) are loaded into CR0.
> The PG, CD, NW, AM, WP, NE, and ET flags of CR0 are not affected. The operand-size attribute has
> no effect on this instruction.

## Flags affected

> None.
