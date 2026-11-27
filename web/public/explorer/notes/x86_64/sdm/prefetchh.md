# PREFETCHh -- Prefetch Data Into Caches

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-414.

## Description

> Fetches the line of data or code (instructions' bytes) from memory that contains the byte
> specified with the source operand to a location in the cache hierarchy specified by a locality
> hint:

- T0 (temporal data)--prefetch data into all levels of the cache hierarchy.
- T1 (temporal data with respect to first level cache misses)--prefetch data into level 2 cache
  and higher.
- T2 (temporal data with respect to second level cache misses)--prefetch data into level 3 cache
  and higher, or an implementation-specific choice.
- NTA (non-temporal data with respect to all cache levels)--prefetch data into non-temporal cache
  structure and into a location close to the processor, minimizing cache pollution.
- IT0 (temporal code)--prefetch code into all levels of the cache hierarchy.
- IT1 (temporal code with respect to first level cache misses)--prefetch code into all but the
  first-level of the cache hierarchy.
