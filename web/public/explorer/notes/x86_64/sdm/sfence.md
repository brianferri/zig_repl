# SFENCE -- Store Fence

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-628.

## Description

> Orders processor execution relative to all memory stores prior to the SFENCE instruction. The
> processor ensures that every store prior to SFENCE is globally visible before any store after
> SFENCE becomes globally visible. The SFENCE instruction is ordered with respect to memory stores,
> other SFENCE instructions, MFENCE instructions, and any serializing instructions (such as the
> CPUID instruction). It is not ordered with respect to memory loads or the LFENCE instruction.
