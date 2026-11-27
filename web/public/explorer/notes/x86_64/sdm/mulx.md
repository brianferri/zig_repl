# MULX -- Unsigned Multiply Without Affecting Flags

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-152.

## Description

> Performs an unsigned multiplication of the implicit source operand (EDX/RDX) and the specified
> source operand (the third operand) and stores the low half of the result in the second
> destination (second operand), the high half of the result in the first destination operand
> (first operand), without reading or writing the arithmetic flags. This enables efficient
> programming where the software can interleave add with carry operations and multiplications.

## Flags affected

> None.
