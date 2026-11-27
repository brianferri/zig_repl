# AESDECWIDE128KL -- Perform Ten Rounds of AES Decryption Flow With Key Locker on 8 Blocks Using 128-Bit Key

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-41.

## Description

> The AESDECWIDE128KL instruction performs ten rounds of AES to decrypt each of the eight blocks
> in XMM0-7 using the 128-bit key indicated by the handle from the second operand. It replaces each
> input block in XMM0-7 with its corresponding decrypted block if the operation succeeds (e.g.,
> does not run into a handle violation failure).

## Flags affected

> ZF is set to 0 if the operation succeeded and set to 1 if the operation failed due to a handle
> violation. The other arithmetic flags (OF, SF, AF, PF, CF) are cleared to 0.
