# `adcx` -- Unsigned Integer **Ad**dition With **C**arry Flag (**X**)

[ADCX -- Unsigned Integer Addition of Two Operands With Carry Flag](sdm/adcx.md)

## Opcodes

| Opcode                 | Instruction       | CPUID | Description                                                |
| ---------------------- | ----------------- | ----- | ---------------------------------------------------------- |
| `66 0F 38 F6 /r`       | `ADCX r32, r/m32` | ADX   | Unsigned addition of r32 with CF, r/m32 to r32, writes CF. |
| `66 REX.w 0F 38 F6 /r` | `ADCX r64, r/m64` | ADX   | Unsigned addition of r64 with CF, r/m64 to r64, writes CF. |

The entry title gives Addition With Carry Flag; the SDM doesn't spell out the X. Its flags section
says it updates CF and leaves OF, SF, ZF, AF and PF unmodified, which lets a chain of ADCX run
beside a chain of [`adox`](adox.md), which carries through OF.

Starting from CF=1 and OF=0, with `ebx = 0` and `edx = 1`, one ADCX and one ADOX each carry through
their own flag:

```
                         eax          ecx    CF   OF
before            0xffffffff   0xffffffff     1    0
adcx eax, ebx     0x00000000                  1    0
adox ecx, edx                  0x00000000     1    1
```

ADCX adds CF in and writes its carry out of bit 31 back to CF, and OF stays as it was for the ADOX
beside it.

## Related

- [`adox`](adox.md) -- adds with the carry in OF.
- [`adc`](adc.md) -- adds with CF, writing all the arithmetic flags.
- [`mulx`](mulx.md) -- multiplies, leaving the flags unaffected, to interleave with these.
