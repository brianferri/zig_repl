# RDRAND -- Read Random Number

From the [Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), revision
093, Volume 2B, page 4-554.

## Description

> Loads a hardware generated random value and store it in the destination register. The size of
> the random value is determined by the destination register size and operating mode. The Carry
> Flag indicates whether a random value is available at the time the instruction is executed.
> CF=1 indicates that the data in the destination is valid. Otherwise CF=0 and the data in the
> destination operand will be returned as zeros for the specified width. All other flags are
> forced to 0 in either situation. Software must check the state of CF=1 for determining if a
> valid random value has been returned, otherwise it is expected to loop and retry execution of
> RDRAND (see Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 1, Section
> 7.3.17, "Random Number Generator Instructions").

## Flags affected

> The CF flag is set according to the result (see the "Operation" section above). The OF, SF, ZF,
> AF, and PF flags are set to 0.
