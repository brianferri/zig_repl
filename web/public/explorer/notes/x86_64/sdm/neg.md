# NEG -- Two's Complement Negation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-158.

## Description

> Replaces the value of operand (the destination operand) with its two's complement. (This
> operation is equivalent to subtracting the operand from 0.) The destination operand is located
> in a general-purpose register or a memory location.

## Flags affected

> The CF flag set to 0 if the source operand is 0; otherwise it is set to 1. The OF, SF, ZF, AF,
> and PF flags are set according to the result.
