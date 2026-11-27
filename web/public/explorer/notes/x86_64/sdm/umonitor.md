# UMONITOR -- User Level Set Up Monitor Address

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-740.

## Description

> The UMONITOR instruction arms address monitoring hardware using an address specified in the
> source register (the address range that the monitoring hardware checks for store operations can
> be determined by using the CPUID.05H). A store to an address within the specified address range
> triggers the monitoring hardware. The state of monitor hardware is used by UMWAIT.
