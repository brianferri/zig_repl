# CLD -- Clear Direction Flag

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-141.

## Description

> Clears the DF flag in the EFLAGS register. When the DF flag is set to 0, string operations
> increment the index registers (ESI and/or EDI). Operation is the same in all modes.

## Flags affected

> The DF flag is set to 0. The CF, OF, ZF, SF, AF, and PF flags are unaffected.
