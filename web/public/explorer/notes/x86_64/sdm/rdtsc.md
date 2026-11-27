# RDTSC -- Read Time-Stamp Counter

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-559.

## Description

> Reads the current value of the processor's time-stamp counter (a 64-bit MSR) into the EDX:EAX
> registers. The EDX register is loaded with the high-order 32 bits of the MSR and the EAX
> register is loaded with the low-order 32 bits. (On processors that support the Intel 64
> architecture, the high-order 32 bits of each of RAX and RDX are cleared.)

## Flags affected

> None.
