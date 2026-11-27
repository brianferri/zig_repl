# LOADIWKEY -- Load Internal Wrapping Key With Key Locker

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-562.

## Description

> The LOADIWKEY instruction writes the Key Locker internal wrapping key, which is called IWKey.
> This IWKey is used by the ENCODEKEY* instructions to wrap keys into handles. Conversely, the
> AESENC/DEC*KL instructions use IWKey to unwrap those keys from the handles and help verify the
> handle integrity. For security reasons, no instruction is designed to allow software to directly
> read the IWKey value.

## Flags affected

> ZF is set to 0 if the operation succeeded and set to 1 if the operation failed due to
> full-entropy random data not being received from RDSEED. The other arithmetic flags (OF, SF, AF,
> PF, CF) are cleared to 0.
