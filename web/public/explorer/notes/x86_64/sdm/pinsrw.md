# PINSRW -- Insert Word

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-308.

## Description

> Three operand MMX and SSE instructions:
>
> Copies a word from the source operand and inserts it in the destination operand at the location
> specified with the count operand. (The other words in the destination register are left
> untouched.) The source operand can be a general-purpose register or a 16-bit memory location.
> (When the source operand is a general-purpose register, the low word of the register is copied.)
> The destination operand can be an MMX technology register or an XMM register. The count operand
> is an 8-bit immediate. When specifying a word location in an MMX technology register, the 2
> least-significant bits of the count operand specify the location; for an XMM register, the 3
> least-significant bits specify the location.

## Flags affected

> None.
