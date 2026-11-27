# STAC -- Set AC Flag in EFLAGS Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-671.

## Description

> Sets the AC flag bit in EFLAGS register. This may enable alignment checking of user-mode data
> accesses. This allows explicit supervisor-mode data accesses to user-mode pages even if the SMAP
> bit is set in the CR4 register.

## Flags affected

> AC set. Other flags are unaffected.
