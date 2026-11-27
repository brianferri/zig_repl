# CBW/CWDE/CDQE -- Convert Byte to Word/Convert Word to Doubleword/Convert Doubleword to Quadword

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2A, page 3-138.

## Description

> Double the size of the source operand by means of sign extension. The CBW (convert byte to word)
> instruction copies the sign (bit 7) in the source operand into every bit in the AH register. The
> CWDE (convert word to double-word) instruction copies the sign (bit 15) of the word in the AX
> register into the high 16 bits of the EAX register.

## Flags affected

> None.
