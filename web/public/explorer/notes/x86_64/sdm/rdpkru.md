# RDPKRU -- Read Protection Key Rights for User Pages

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-549.

## Description

> Reads the value of PKRU into EAX and clears EDX. ECX must be 0 when RDPKRU is executed;
> otherwise, a general-protection exception (#GP) occurs.

## Flags affected

> None.
