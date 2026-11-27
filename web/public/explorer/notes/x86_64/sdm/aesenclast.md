# AESENCLAST -- Perform Last Round of an AES Encryption Flow

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-51.

## Description

> This instruction performs the last round of an AES encryption flow using one/two/four
> (depending on vector length) 128-bit data (state) from the first source operand with
> one/two/four (depending on vector length) round key(s) from the second source operand, and
> stores the result in the destination operand.
