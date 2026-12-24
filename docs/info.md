## How it works

This project implements a custom 8-bit, single-cycle CPU
with a serial SPI interface.

The CPU features:
- 8-bit instructions and data
- Four 8-bit general-purpose registers
- Four-instruction instruction memory
- Eight-byte data memory
- ADD, SUB, AND, OR, and XOR operations
- Register and immediate arithmetic
- Direct-addressed load and store instructions

An SPI slave enables communication between the CPU and
an external microcontroller. A finite state machine
controls three operating states:

- LOAD: Receives and stores four instructions via SPI.
- EXECUTE: Executes the four instructions sequentially.
- READOUT: Returns the value stored at data memory
  address zero through SPI.

After readout, the CPU returns to LOAD and accepts
another program without requiring a reset.

The design targets a system clock frequency of 50 MHz
and occupies one Tiny Tapeout tile.

## How to test

1. Supply a 50 MHz system clock.
2. Initialize SCLK low and CS_N high.
3. Assert the active-low reset for several clock cycles,
   then release it.
4. Pull CS_N low.
5. Transmit four instruction bytes through MOSI using
   SPI Mode 0, MSB first, at 5 MHz.
6. Pull CS_N high and wait at least 400 ns.
7. Pull CS_N low again.
8. Transmit a dummy byte (0x00) while reading MISO.
9. Verify that the received result is correct.
10. Pull CS_N high.

