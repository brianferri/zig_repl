# UMWAIT -- User Level Monitor Wait

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-742.

## Description

> UMWAIT instructs the processor to enter an implementation-dependent optimized state while
> monitoring a range of addresses. The optimized state may be either a light-weight
> power/performance optimized state or an improved power/performance optimized state. The
> selection between the two states is governed by the explicit input register bit[0] source
> operand.
