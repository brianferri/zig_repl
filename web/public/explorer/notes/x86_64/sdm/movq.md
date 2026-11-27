# MOVQ -- Move Quadword

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-99.

## Description

> Copies a quadword from the source operand (second operand) to the destination operand (first
> operand). The source and destination operands can be MMX technology registers, XMM registers, or
> 64-bit memory locations. This instruction can be used to move a quadword between two MMX
> technology registers or between an MMX technology register and a 64-bit memory location, or to
> move data between two XMM registers or between an XMM register and a 64-bit memory location. The
> instruction cannot be used to transfer data between memory locations.

## Flags affected

> None.
