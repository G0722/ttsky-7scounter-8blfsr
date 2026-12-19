# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

SEG = [0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x6F]


def lfsr_step(v):
    fb = ((v >> 7) ^ (v >> 5) ^ (v >> 4) ^ (v >> 3)) & 1
    return ((v << 1) & 0xFF) | fb


@cocotb.test()
async def test_project(dut):
    clock = Clock(dut.clk, 100, unit="ns")  # 10 MHz
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0  # fastest setting: one step every 1024 clocks
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)

    assert int(dut.uio_oe.value) == 0xFF
    lfsr = 0x01
    period = 1024

    # Step through two full 0..9 cycles and check display, decimal point and LFSR
    for step in range(21):
        digit = step % 10
        uo = int(dut.uo_out.value)
        assert uo & 0x7F == SEG[digit], f"step {step}: segments {uo & 0x7F:#04x}"
        assert (uo >> 7) == (step & 1), f"step {step}: decimal point"
        assert int(dut.uio_out.value) == lfsr, f"step {step}: lfsr"
        await ClockCycles(dut.clk, period)
        lfsr = lfsr_step(lfsr)

    dut._log.info("Counter, decimal point and LFSR all match")
