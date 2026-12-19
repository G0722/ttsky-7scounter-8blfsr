<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

A prescaler counts clock cycles. Every (ui_in + 1) × 1024 cycles it produces a tick. Each tick advances a
decimal digit (0 to 9, then wraps), toggles the decimal point, and steps an 8-bit maximal-length LFSR
(x^8 + x^6 + x^5 + x^4 + 1).

- uo_out[6:0]: 7-segment display, segments a to g, active high
- uo_out[7]: decimal point, toggles on every step
- uio_out[7:0]: LFSR value (all bidirectional pins are outputs)

## How to test

Hold rst_n low, then release it. With a 10 MHz clock and ui_in = 0, the digit advances about every 0.1 ms.
Set ui_in = 255 for the slowest rate, about one step every 26 ms.

## External hardware

A 7-segment display Pmod on the output pins, and optionally LEDs on the bidirectional pins.
