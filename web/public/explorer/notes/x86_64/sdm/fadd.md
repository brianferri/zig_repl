# FADD/FADDP/FIADD -- Add

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-311.

## Description

> Adds the destination and source operands and stores the sum in the destination location. The
> destination operand is always an FPU register; the source operand can be a register or a memory
> location. Source operands in memory can be in single precision or double precision floating-point
> format or in word or doubleword integer format.

## FPU flags affected

> C1 -- Set to 0 if stack underflow occurred. Set if result was rounded up; cleared otherwise.

> C0, C2, C3 -- Undefined.
