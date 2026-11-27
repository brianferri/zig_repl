# CLWB -- Cache Line Write Back

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-154.

## Description

> Writes back to memory the cache line (if modified) that contains the linear address specified
> with the memory operand from any level of the cache hierarchy in the cache coherence domain. The
> line may be retained in the cache hierarchy in non-modified state. Retaining the line in the
> cache hierarchy is a performance optimization (treated as a hint by hardware) to reduce the
> possibility of cache miss on a subsequent access. Hardware may choose to retain the line at any
> of the levels in the cache hierarchy, and in some cases, may invalidate the line from the cache
> hierarchy. The source operand is a byte memory location.

## Flags affected

> None.
