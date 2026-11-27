# MOVD/MOVQ -- Move Doubleword/Move Quadword

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-54.

## Description

> Copies a doubleword from the source operand (second operand) to the destination operand (first
> operand). The source and destination operands can be general-purpose registers, MMX technology
> registers, XMM registers, or 32-bit memory locations. This instruction can be used to move a
> doubleword to and from the low doubleword of an MMX technology register and a general-purpose
> register or a 32-bit memory location, or to and from the low doubleword of an XMM register and a
> general-purpose register or a 32-bit memory location. The instruction cannot be used to transfer
> data between MMX technology registers, between XMM registers, between general-purpose registers,
> or between memory locations.

## Flags affected

> None.
