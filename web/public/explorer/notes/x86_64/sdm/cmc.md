# CMC -- Complement Carry Flag

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-156.

## Description

> Complements the CF flag in the EFLAGS register. CMC operation is the same in non-64-bit modes and
> 64-bit mode.

## Flags affected

> The CF flag contains the complement of its original value. The OF, ZF, SF, AF, and PF flags are
> unaffected.
