# SERIALIZE -- Serialize Instruction Execution

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-622.

## Description

> Serializes instruction execution. Before the next instruction is fetched and executed, the
> SERIALIZE instruction ensures that all modifications to flags, registers, and memory by previous
> instructions are completed, draining all buffered writes to memory. This instruction is also a
> serializing instruction as defined in the section "Serializing Instructions" in Chapter 11 of the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3A.
