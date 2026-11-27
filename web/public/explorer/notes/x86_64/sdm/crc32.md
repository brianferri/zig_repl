# CRC32 -- Accumulate CRC32 Value

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-205.

## Description

> Starting with an initial value in the first operand (destination operand), accumulates a CRC32
> (polynomial 11EDC6F41H) value for the second operand (source operand) and stores the result in
> the destination operand. The source operand can be a register or a memory location. The
> destination operand must be an r32 or r64 register. If the destination is an r64 register, then
> the 32-bit result is stored in the least significant double word and 00000000H is stored in the
> most significant double word of the r64 register.

## Flags affected

> None.
