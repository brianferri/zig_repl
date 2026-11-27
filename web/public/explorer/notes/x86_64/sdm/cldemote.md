# CLDEMOTE -- Cache Line Demote

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-142.

## Description

> Hints to hardware that the cache line that contains the linear address specified with the memory
> operand should be moved ("demoted") from the cache(s) closest to the processor core to a level
> more distant from the processor core. This may accelerate subsequent accesses to the line by
> other cores in the same coherence domain, especially if the line was written by the core that
> demotes the line. Moving the line in such a manner is a performance optimization, i.e., it is a
> hint which does not modify architectural state. Hardware may choose which level in the cache
> hierarchy to retain the line (e.g., L3 in typical server designs). The source operand is a byte
> memory location.

## Flags affected

> None.
