# SHA256RNDS2 -- Perform Two Rounds of SHA256 Operation

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-638.

## Description

> The SHA256RNDS2 instruction performs 2 rounds of SHA256 operation using an initial SHA256 state
> (C,D,G,H) from the first operand, an initial SHA256 state (A,B,E,F) from the second operand, and a
> pre-computed sum of the next 2 round message dwords and the corresponding round constants from
> the implicit operand xmm0. Note that only the two lower dwords of XMM0 are used by the
> instruction.

## Flags affected

> None.
