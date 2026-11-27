# RDPMC -- Read Performance-Monitoring Counters

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-551.

## Description

> Reads the contents of the performance monitoring counter (PMC) specified in ECX register into
> registers EDX:EAX. (On processors that support the Intel 64 architecture, the high-order 32 bits
> of RCX are ignored.) The EDX register is loaded with the high-order 32 bits of the PMC and the
> EAX register is loaded with the low-order 32 bits. (On processors that support the Intel 64
> architecture, the high-order 32 bits of each of RAX and RDX are cleared.) If fewer than 64 bits
> are implemented in the PMC being read, unimplemented bits returned to EDX:EAX will have value
> zero.

## Flags affected

> None.
