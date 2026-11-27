# ENQCMDS -- Enqueue Command Supervisor

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-292.

## Description

> The ENQCMDS instruction allows system software to write commands to enqueue registers, which are
> special device registers accessed using memory-mapped I/O (MMIO).

## Flags affected

> The ZF flag is set if the enqueue-store completion returns the retry status; otherwise it is
> cleared. All other flags are cleared.
