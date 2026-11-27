# WRMSR -- Write to Model Specific Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2D, page 6-8.

## Description

> Writes the contents of registers EDX:EAX into the 64-bit model specific register (MSR) specified
> in the ECX register. (On processors that support the Intel 64 architecture, the high-order 32 bits
> of RCX are ignored.) The contents of the EDX register are copied to high-order 32 bits of the
> selected MSR and the contents of the EAX register are copied to low-order 32 bits of the MSR. (On
> processors that support the Intel 64 architecture, the high-order 32 bits of each of RAX and RDX
> are ignored.) Undefined or reserved bits in an MSR should be set to values previously read.

## Flags affected

> None.
