# SYSEXIT -- Fast Return from Fast System Call

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-706.

## Description

> Executes a fast return to privilege level 3 user code. SYSEXIT is a companion instruction to the
> SYSENTER instruction. The instruction is optimized to provide the maximum performance for returns
> from system procedures executing at protections levels 0 to user procedures executing at
> protection level 3. It must be executed from code executing at privilege level 0.

## Flags affected

> None.
