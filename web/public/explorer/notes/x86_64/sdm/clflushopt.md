# CLFLUSHOPT -- Flush Cache Line Optimized

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-146.

## Description

> Invalidates from every level of the cache hierarchy in the cache coherence domain the cache line
> that contains the linear address specified with the memory operand. If that cache line contains
> modified data at any level of the cache hierarchy, that data is written back to memory. The
> source operand is a byte memory location.
