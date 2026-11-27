# AESDECLAST -- Perform Last Round of an AES Decryption Flow

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-39.

## Description

> This instruction performs the last round of the AES decryption flow using the Equivalent
> Inverse Cipher, using one/two/four (depending on vector length) 128-bit data (state) from the
> first source operand with one/two/four (depending on vector length) round key(s) from the
> second source operand, and stores the result in the destination operand.
