# SCAS/SCASB/SCASW/SCASD -- Scan String

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-616.

## Description

> In non-64-bit modes and in default 64-bit mode: this instruction compares a byte, word,
> doubleword or quadword specified using a memory operand with the value in AL, AX, or EAX. It then
> sets status flags in EFLAGS recording the results. The memory operand address is read from
> ES:(E)DI register (depending on the address-size attribute of the instruction and the current
> operational mode). Note that ES cannot be overridden with a segment override prefix.

## Flags affected

> The OF, SF, ZF, AF, PF, and CF flags are set according to the temporary result of the
> comparison.
