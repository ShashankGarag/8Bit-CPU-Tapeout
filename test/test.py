# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer, RisingEdge, FallingEdge

SCLK = 1 << 0
CS_N = 1 << 1
MOSI = 1 << 2
MISO = 1 << 0


async def spi_transfer(dut, send_byte):
    """Transfer one byte MSB first with CS_N held low."""
    rec_byte = 0

    for i in range(7, -1, -1):
        mosi = MOSI if ((send_byte >> i) & 1) else 0

        dut.ui_in.value = mosi  # SCLK=0, CS_N=0
        await Timer(100, unit="ns")

        dut.ui_in.value = mosi | SCLK
        await Timer(1, unit="ns")

        miso = int(dut.uo_out.value) & MISO
        rec_byte |= miso << i

        await Timer(99, unit="ns")
        dut.ui_in.value = mosi  # SCLK=0, CS_N=0

    return rec_byte


async def run_program(dut, test_name, inst0, inst1, inst2, inst3,
                      expected_result):
    dut._log.info(f"Running: {test_name}")

    # LOAD: send all four instructions in one SPI transaction.
    dut.ui_in.value = 0
    await Timer(200, unit="ns")

    for instruction in (inst0, inst1, inst2, inst3):
        await spi_transfer(dut, instruction)

    await Timer(100, unit="ns")
    dut.ui_in.value = CS_N

    # Allow CPU execution and transition to READOUT.
    await Timer(400, unit="ns")

    # READOUT: send a dummy byte to clock the result out via MISO.
    dut.ui_in.value = 0
    await Timer(200, unit="ns")

    received_byte = await spi_transfer(dut, 0x00)

    await Timer(100, unit="ns")
    dut.ui_in.value = CS_N
    await Timer(200, unit="ns")

    assert received_byte == expected_result, (
        f"{test_name}: Expected {expected_result:02X}, "
        f"got {received_byte:02X}"
    )
    dut._log.info(f"PASSED: {test_name}")

@cocotb.test()
async def test_project(dut):
    # Reset once, just as in tb_top.sv.
    dut.ena.value = 1
    dut.rst_n.value = 0
    dut.ui_in.value = CS_N
    dut.uio_in.value = 0
    dut.clk.value = 0

    # 20 ns period = 50 MHz system clock.
    clock = Clock(dut.clk, 20, unit="ns")
    clock.start(start_high=False)

    for _ in range(2):
        await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 1

    await Timer(200, unit="ns")

    # Run consecutive programs without resetting.
    await run_program(dut, "Addition",
                      0x85, 0x8B, 0x02, 0xC0, 0x08)

    await run_program(dut, "Subtraction",
                      0x87, 0x89, 0x22, 0xC0, 0x06)

    await run_program(dut, "OR",
                      0x85, 0x8A, 0x42, 0xC0, 0x07)

    await run_program(dut, "XOR",
                      0x87, 0x8B, 0x62, 0xC0, 0x04)

    await run_program(dut, "AND",
                      0x87, 0x8A, 0xE2, 0xC0, 0x02)

    await run_program(dut, "Immediate addition",
                      0x85, 0x07, 0xC0, 0xA8, 0x08)

    await run_program(dut, "Load and store",
                      0x85, 0xC3, 0xAB, 0xC8, 0x05)

    dut._log.info("ALL TOP LEVEL TESTS PASSED")