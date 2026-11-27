# PINSRB/PINSRD/PINSRQ -- Insert Byte/Dword/Qword

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-305.

## Description

> Copies a byte/dword/qword from the source operand (second operand) and inserts it in the
> destination operand (first operand) at the location specified with the count operand (third
> operand). (The other elements in the destination register are left untouched.) The source
> operand can be a general-purpose register or a memory location. (When the source operand is a
> general-purpose register, PINSRB copies the low byte of the register.) The destination operand
> is an XMM register. The count operand is an 8-bit immediate. When specifying a qword[dword, byte]
> location in an XMM register, the [2, 4] least-significant bit(s) of the count operand specify the
> location.
