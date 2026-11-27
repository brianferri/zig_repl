# LFENCE -- Load Fence

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-552.

## Description

> Performs a serializing operation on all load-from-memory instructions that were issued prior the
> LFENCE instruction. Specifically, LFENCE does not execute until all prior instructions have
> completed locally, and no later instruction begins execution until LFENCE completes. In
> particular, an instruction that loads from memory and that precedes an LFENCE receives data from
> memory prior to completion of the LFENCE. (An LFENCE that follows an instruction that stores to
> memory might complete before the data being stored have become globally visible.) Instructions
> following an LFENCE may be fetched from memory before the LFENCE, but they will not execute (even
> speculatively) until the LFENCE completes.
