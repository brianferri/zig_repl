# INVD -- Invalidate Internal Caches

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-483.

## Description

> Invalidates (flushes) the processor's internal caches and issues a special-function bus cycle
> that directs external caches to also flush themselves. Data held in internal caches is not
> written back to main memory.

## Flags affected

> None.
