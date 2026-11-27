# PAUSE -- Spin Loop Hint

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-226.

## Description

> Improves the performance of spin-wait loops. When executing a "spin-wait loop," processors will
> suffer a severe performance penalty when exiting the loop because it detects a possible memory
> order violation. The PAUSE instruction provides a hint to the processor that the code sequence
> is a spin-wait loop. The processor uses this hint to avoid the memory order violation in most
> situations, which greatly improves processor performance. For this reason, it is recommended
> that a PAUSE instruction be placed in all spin-wait loops.
