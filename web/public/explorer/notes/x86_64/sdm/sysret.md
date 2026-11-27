# SYSRET -- Return From Fast System Call

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-709.

## Description

> SYSRET is a companion instruction to the SYSCALL instruction. It returns from an OS system-call
> handler to user code at privilege level 3. It does so by loading RIP from RCX and loading RFLAGS
> from R11. With a 64-bit operand size, SYSRET remains in 64-bit mode; otherwise, it enters
> compatibility mode and only the low 32 bits of the registers are loaded.

## Flags affected

> All.
