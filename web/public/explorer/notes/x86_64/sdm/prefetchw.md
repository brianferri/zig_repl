# PREFETCHW -- Prefetch Data Into Caches in Anticipation of a Write

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-416.

## Description

> Fetches the cache line of data from memory that contains the byte specified with the source
> operand to a location in the 1st or 2nd level cache and invalidates other cached instances of the
> line.

## Flags affected

> None.
