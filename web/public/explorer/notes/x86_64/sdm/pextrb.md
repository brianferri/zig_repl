# PEXTRB/PEXTRD/PEXTRQ -- Extract Byte/Dword/Qword

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-286.

## Description

> Extract a byte/dword/qword integer value from the source XMM register at a byte/dword/qword
> offset determined from imm8[3:0]. The destination can be a register or byte/dword/qword memory
> location. If the destination is a register, the upper bits of the register are zero extended.
