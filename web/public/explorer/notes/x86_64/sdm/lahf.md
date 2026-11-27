# LAHF -- Load Status Flags Into AH Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-532.

## Description

> This instruction executes as described above in compatibility mode and legacy mode. It is valid
> in 64-bit mode only if CPUID.80000001H:ECX.LAHF_SAHF_64[0] = 1.

## Flags affected

> None. The state of the flags in the EFLAGS register is not affected.
