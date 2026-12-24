![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# 8-Bit CPU Tapeout

A custom 8-bit, single-cycle CPU implemented in SystemVerilog for the Digital Tapeout Fall Capstone. Programs are loaded through SPI, executed by the CPU, and their results are returned to an external microcontroller over the same interface.

- [Read the documentation for project](docs/info.md)

## Design Overview

| Feature | Implementation |
|---|---|
| Instruction and data width | 8 bits |
| CPU architecture | Single-cycle, no branching |
| Instruction set | 5 arithmetic/logic operations; register and immediate forms; LDI, LD, ST |
| Register file | 4 general-purpose 8-bit registers |
| Instruction memory | 4 × 8 bits |
| Data memory | 8 × 8 bits |
| Program counter | 2 bits |
| External interface | SPI Mode 0, MSB first |
| System clock target | 50 MHz (20 ns period) |
| SPI test clock | 5 MHz |
| Physical target | 1 × 1 Tiny Tapeout tile, SKY130 |

**Microarchitecture Diagram**

![Microarchitecture schematic](images/Microarchitecture_Diagram.jpg)

## Instruction Set Architecture (ISA)

All instructions are exactly eight bits. There are eight primary opcodes and thirteen instruction forms. The general-purpose registers are R0–R3.

| Register | Encoding |
|---|---|
| R0 | `00` |
| R1 | `01` |
| R2 | `10` |
| R3 | `11` |

**R-Type Instruction (Arithmetic and Logic)**

| Bits | [7:5] | [4:3] | [2:1] | [0] |
|:--|:--:|:--:|:--:|:--:|
| **Field** | Opcode | Rd | Rs2 / imm2 | M |
| **Width** | 3 bits | 2 bits | 2 bits | 1 bit |

- Rd is both the first operand and destination.
- M = 0: bits [2:1] select the second register.
- M = 1: bits [2:1] represent an unsigned immediate from 0 to 3, zero-extended to eight bits.

| Opcode [7:5] | Mnemonic | M = 0 (register) | M = 1 (immediate) |
|---|---|---|---|
| `000` | ADD | Rd ← Rd + Rs2 | Rd ← Rd + imm2 |
| `001` | SUB | Rd ← Rd − Rs2 | Rd ← Rd − imm2 |
| `010` | OR | Rd ← Rd OR Rs2 | Rd ← Rd OR imm2 |
| `011` | XOR | Rd ← Rd XOR Rs2 | Rd ← Rd XOR imm2 |
| `111` | AND | Rd ← Rd AND Rs2 | Rd ← Rd AND imm2 |

Addition and subtraction wrap modulo 256. The ISA does not include condition flags, branching, or a dedicated NOP.

**I-Type Instruction (LDI, LD, ST)**

| Bits | [7:5] | [4:3] | [2:0] |
|:--|:--:|:--:|:--:|
| **Field** | Opcode | Rd / Rs | imm3 / addr |
| **Width** | 3 bits | 2 bits | 3 bits |

| Opcode [7:5] | Instruction | Behavior |
|---|---|---|
| `100` | LDI Rd, imm3 | Rd ← zero-extended immediate (0–7) |
| `101` | LD Rd, addr | Rd ← DMEM[addr] |
| `110` | ST Rs, addr | DMEM[addr] ← Rs |

LD and ST use direct addressing, with memory addresses ranging from 0 to 7. LDI passes the immediate through the ALU to the register file.

## Verification

The design was verified incrementally using SystemVerilog testbenches and then using Cocotb through the standardized Tiny Tapeout GPIO interface.
- Datapath verification: register and memory results for the supported instructions.
- SPI slave verification: receive/transmit behavior and chip-select handling.
- FSM verification: memory loading, execution duration, and return to LOAD.
- End-to-end verification: instructions loaded through MOSI and result checked through MISO.
- Consecutive programs: multiple programs executed without resetting the CPU between tests.

All seven directed end-to-end tests passed. The GitHub Actions test and GDS workflows, including Tiny Tapeout prechecks, also passed according to the recorded project results.

Run the Cocotb regression from the repository root with Cocotb and Icarus Verilog installed:
```
cd test
make -B
```

## Physical design (PnR) and static timing analysis

The design was synthesized and routed using the Tiny Tapeout LibreLane flow with the SKY130A process and sky130_fd_sc_hd standard cell library. The results below are from the archived GDS build at the 20 ns target clock period, rather than an estimate from RTL simulation.

| Metric | Setup | Hold |
|---|---:|---:|
| Worst slack (WS) | +4.9702 ns | +0.1103 ns |
| Worst negative slack (WNS) | 0 ns | 0 ns |
| Total negative slack (TNS) | 0 ns | 0 ns |
| Failing endpoints (FEP) | 0 | 0 |
| Worst corner | `max_ss_100C_1v60` | `min_ff_n40C_1v95` |

All nine analyzed corners meet both setup and hold timing. LibreLane reports WNS as zero when no negative slack exists, and separately reports positive margin as WS.

| Corner | Setup WS (ns) | Hold WS (ns) | Setup violations | Hold violations | Max slew violations |
|---|---:|---:|---:|---:|---:|
| nom_tt_025C_1v80 | +12.3716 | +0.3260 | 0 | 0 | 11 |
| nom_ss_100C_1v60 | +5.1497 | +0.9030 | 0 | 0 | 171 |
| nom_ff_n40C_1v95 | +14.6324 | +0.1124 | 0 | 0 | 0 |
| min_tt_025C_1v80 | +12.4596 | +0.3223 | 0 | 0 | 11 |
| min_ss_100C_1v60 | +5.3122 | +0.8962 | 0 | 0 | 162 |
| min_ff_n40C_1v95 | +14.6518 | +0.1103 | 0 | 0 | 0 |
| max_tt_025C_1v80 | +12.2778 | +0.3296 | 0 | 0 | 11 |
| max_ss_100C_1v60 | +4.9702 | +0.9090 | 0 | 0 | 204 |
| max_ff_n40C_1v95 | +14.6113 | +0.1148 | 0 | 0 | 0 |

SS, TT and FF denote slow, typical and fast transistor process conditions. The min, nom and max prefixes denote interconnect parasitic corners. As expected, the slow corner limits setup timing, while the fast corner limits hold timing.

**Area and Utilization**

| Metric | Result |
|---|---:|
| Tile allocation | 1 × 1 |
| Die dimensions | 161 × 111.52 µm |
| Die area | 17,954.7 µm² |
| Core area | 16,493.3 µm² |
| Synthesized cell area | 8,866.00 µm² |
| Final standard cell area | 12,751 µm² |
| Core utilization | 77.31% |
| Final standard cell count (reported) | 1,196 |
| Sequential cell count | 165 |
| Clock buffer count | 61 |

**Hold Buffer Insertion**

During timing repair after clock tree synthesis, OpenROAD identified short paths that required additional delay to meet the hold margin.

| Repair metric | Result |
|---|---:|
| Endpoints flagged for hold repair | 156 |
| Initial repair slack | −0.043 ns |
| Hold buffers inserted | 194 |
| Setup buffers inserted | 0 |
| Final repair slack | +0.100 ns |
| Final post-routing worst hold slack | +0.1103 ns |
| Area increase during repair step | 18.4% |

**Power Consumption**

Estimated power at the nominal TT corner (25°C, 1.80 V):

| Power group | Power (mW) | Percentage |
|---|---:|---:|
| Clock network | 0.5352 | 57.2% |
| Sequential logic | 0.3571 | 38.1% |
| Combinational logic | 0.0441 | 4.7% |
| **Total** | **0.9363** | **100%** |

The total is also the sum of internal power (0.74943 mW), switching power (0.18690 mW), and leakage power (0.00000882 mW). The highest total power estimate across the analyzed corners is approximately 1.0965 mW at max_ff_n40C_1v95.

## Credits
- UCLA Tapeout Capstone Skeleton: https://github.com/BruinTapeout/capstone-skeleton-code
- TinyTapeout Template: https://github.com/TinyTapeout/ttsky-verilog-template





