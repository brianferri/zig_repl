# CPUID -- CPU Identification

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-203.

## Description

> The ID flag (bit 21) in the EFLAGS register indicates support for the CPUID instruction. If a
> software procedure can set and clear this flag, the processor executing the procedure supports
> the CPUID instruction. This instruction operates the same in non-64-bit modes and 64-bit mode.

## Flags affected

> None.
