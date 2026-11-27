# RDTSCP -- Read Time-Stamp Counter and Processor ID

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-561.

## Description

> Reads the current value of the processor's time-stamp counter (a 64-bit MSR) into the EDX:EAX
> registers and also reads the value of the IA32_TSC_AUX MSR (address C0000103H) into the ECX
> register. The EDX register is loaded with the high-order 32 bits of the IA32_TSC MSR; the EAX
> register is loaded with the low-order 32 bits of the IA32_TSC MSR; and the ECX register is
> loaded with the low-order 32-bits of IA32_TSC_AUX MSR. On processors that support the Intel 64
> architecture, the high-order 32 bits of each of RAX, RDX, and RCX are cleared.

## Flags affected

> None.
