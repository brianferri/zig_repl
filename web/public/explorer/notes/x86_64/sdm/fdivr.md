# FDIVR/FDIVRP/FIDIVR -- Reverse Divide

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-336.

## Description

> Divides the source operand by the destination operand and stores the result in the destination
> location. The destination operand (divisor) is always in an FPU register; the source operand
> (dividend) can be a register or a memory location. Source operands in memory can be in single
> precision or double precision floating-point format, word or doubleword integer format.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Set if result was rounded up; cleared otherwise.

> C0, C2, C3 -- Undefined.
