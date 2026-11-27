# CLRSSBSY -- Clear Busy Flag in a Supervisor Shadow Stack Token

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-150.

## Description

> Clear busy flag in supervisor shadow stack token reference by m64. Subsequent to marking the
> shadow stack as not busy the SSP is loaded with value 0.

## Flags affected

> CF is set if an invalid token was detected, else it is cleared. ZF, PF, AF, OF, and SF are
> cleared.
