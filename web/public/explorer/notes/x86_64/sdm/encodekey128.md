# ENCODEKEY128 -- Encode 128-Bit Key With Key Locker

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-283.

## Description

> The ENCODEKEY128 instruction wraps a 128-bit AES key from the implicit operand XMM0 into a key
> handle that is then stored in the implicit destination operands XMM0-2.

## Flags affected

> All arithmetic flags (OF, SF, ZF, AF, PF, CF) are cleared to 0. Although they are cleared for
> the currently defined operations, future extensions may report information in the flags.
