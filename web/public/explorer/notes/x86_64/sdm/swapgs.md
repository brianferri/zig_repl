# SWAPGS -- Swap GS Base Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-697.

## Description

> SWAPGS exchanges the current GS base register value with the IA32_KERNEL_GS_BASE MSR (MSR
> address C0000102H). The SWAPGS instruction is a privileged instruction intended for use by system
> software.

## Flags affected

> None.
