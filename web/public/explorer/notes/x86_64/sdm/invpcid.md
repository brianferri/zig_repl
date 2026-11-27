# INVPCID -- Invalidate Process-Context Identifier

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-487.

## Description

> Invalidates mappings in the translation lookaside buffers (TLBs) and paging-structure caches
> based on process-context identifier (PCID). (See Section 5.10, "Caching Translation
> Information," in the Intel 64 and IA-32 Architecture Software Developer's Manual, Volume 3A.)
> Invalidation is based on the INVPCID type specified in the register operand and the INVPCID
> descriptor specified in the memory operand.
