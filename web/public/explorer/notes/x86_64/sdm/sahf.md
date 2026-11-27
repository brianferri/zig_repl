# SAHF -- Store AH Into Flags

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-601.

## Description

> Loads the SF, ZF, AF, PF, and CF flags of the EFLAGS register with values from the
> corresponding bits in the AH register (bits 7, 6, 4, 2, and 0, respectively). Bits 1, 3, and 5
> of register AH are ignored; the corresponding reserved bits (1, 3, and 5) in the EFLAGS
> register remain as shown in the "Operation" section below.

## Flags affected

> The SF, ZF, AF, PF, and CF flags are loaded with values from the AH register. Bits 1, 3, and 5
> of the EFLAGS register are unaffected, with the values remaining 1, 0, and 0, respectively.
