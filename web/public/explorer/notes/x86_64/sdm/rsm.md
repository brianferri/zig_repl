# RSM -- Resume From System Management Mode

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-592.

## Description

> Returns program control from system management mode (SMM) to the application program or
> operating-system procedure that was interrupted when the processor received an SMM interrupt.
> The processor's state is restored from the dump created upon entering SMM. If the processor
> detects invalid state information during state restoration, it enters the shutdown state. The
> following invalid information can cause a shutdown:

## Flags affected

> All.
