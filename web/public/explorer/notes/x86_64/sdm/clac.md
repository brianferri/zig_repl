# CLAC -- Clear AC Flag in EFLAGS Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-139.

## Description

> Clears the AC flag bit in EFLAGS register. This disables any alignment checking of user-mode data
> accesses. If the SMAP bit is set in the CR4 register, this disallows explicit supervisor-mode data
> accesses to user-mode pages.

## Flags affected

> AC cleared. Other flags are unaffected.
