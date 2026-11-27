# XGETBV -- Get Value of Extended Control Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2D, page 6-36.

## Description

> Reads the contents of the extended control register (XCR) specified in the ECX register into
> registers EDX:EAX. (On processors that support the Intel 64 architecture, the high-order 32 bits
> of RCX are ignored.) The EDX register is loaded with the high-order 32 bits of the XCR and the EAX
> register is loaded with the low-order 32 bits. (On processors that support the Intel 64
> architecture, the high-order 32 bits of each of RAX and RDX are cleared.) If fewer than 64 bits
> are implemented in the XCR being read, the values returned to EDX:EAX in unimplemented bit
> locations are undefined.

## Flags affected

> None.
