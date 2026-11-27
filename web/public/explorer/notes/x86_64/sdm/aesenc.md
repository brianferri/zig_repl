# AESENC -- Perform One Round of an AES Encryption Flow

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-45.

## Description

> This instruction performs a single round of an AES encryption flow using one/two/four
> (depending on vector length) 128-bit data (state) from the first source operand with
> one/two/four (depending on vector length) round key(s) from the second source operand, and
> stores the result in the destination operand.
