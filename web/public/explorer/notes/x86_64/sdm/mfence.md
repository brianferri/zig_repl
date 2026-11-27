# MFENCE -- Memory Fence

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-15.

## Description

> Performs a serializing operation on all load-from-memory and store-to-memory instructions that
> were issued prior the MFENCE instruction. This serializing operation guarantees that every load
> and store instruction that precedes the MFENCE instruction in program order becomes globally
> visible before any load or store instruction that follows the MFENCE instruction. The MFENCE
> instruction is ordered with respect to all load and store instructions, other MFENCE
> instructions, any LFENCE and SFENCE instructions, and any serializing instructions (such as the
> CPUID instruction). MFENCE does not serialize the instruction stream.
