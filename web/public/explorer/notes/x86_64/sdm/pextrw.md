# PEXTRW -- Extract Word

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-289.

## Description

> Copies the word in the source operand (second operand) specified by the count operand (third
> operand) to the destination operand (first operand). The source operand can be an MMX technology
> register or an XMM register. The destination operand can be the low word of a general-purpose
> register or a 16-bit memory address. The count operand is an 8-bit immediate. When specifying a
> word location in an MMX technology register, the 2 least-significant bits of the count operand
> specify the location; for an XMM register, the 3 least-significant bits specify the location.
> The content of the destination register above bit 16 is cleared (set to all 0s).

## Flags affected

> None.
