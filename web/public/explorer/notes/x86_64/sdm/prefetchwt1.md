# PREFETCHWT1 -- Prefetch Vector Data Into Caches With Intent to Write and T1 Hint

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2D, page 8-2.

## Description

> Fetches the line of data from memory that contains the byte specified with the source operand to
> a location in the cache hierarchy specified by an intent to write hint (so that data is brought
> into 'Exclusive' state via a request for ownership) and a locality hint:

- T1 (temporal data with respect to first level cache)--prefetch data into the second level cache.

## Flags affected

> All flags are affected.
