# WRPKRU -- Write Data to User Page Key Register

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2D, page 6-15.

## Description

> Writes the value of EAX into PKRU. ECX and EDX must be 0 when WRPKRU is executed; otherwise, a
> general-protection exception (#GP) occurs.

## Flags affected

> None.
