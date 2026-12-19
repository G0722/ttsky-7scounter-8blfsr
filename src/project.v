/*
 * Tiny Tapeout demo: 7-segment decimal counter + 8-bit LFSR
 * SPDX-License-Identifier: Apache-2.0
 *
 * - The digit on uo_out[6:0] (segments a..g, active high) advances 0..9
 *   every (ui_in + 1) * 1024 clock cycles.
 * - uo_out[7] (decimal point) toggles on every step.
 * - uio_out[7:0] shows an 8-bit maximal-length LFSR that steps with the digit.
 */

`default_nettype none

module tt_um_demo_counter (
    input  wire [7:0] ui_in,    // Dedicated inputs: step period
    output wire [7:0] uo_out,   // Dedicated outputs: 7-segment display
    input  wire [7:0] uio_in,   // IOs: Input path (unused)
    output wire [7:0] uio_out,  // IOs: Output path (LFSR)
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  reg [17:0] prescaler;
  reg [3:0]  digit;
  reg        dp;
  reg [7:0]  lfsr;

  wire [17:0] limit = {ui_in, 10'h3FF};
  wire        tick  = (prescaler >= limit);

  always @(posedge clk) begin
    if (!rst_n) begin
      prescaler <= 18'd0;
      digit     <= 4'd0;
      dp        <= 1'b0;
      lfsr      <= 8'h01;
    end else if (tick) begin
      prescaler <= 18'd0;
      digit     <= (digit == 4'd9) ? 4'd0 : digit + 4'd1;
      dp        <= ~dp;
      // x^8 + x^6 + x^5 + x^4 + 1
      lfsr      <= {lfsr[6:0], lfsr[7] ^ lfsr[5] ^ lfsr[4] ^ lfsr[3]};
    end else begin
      prescaler <= prescaler + 18'd1;
    end
  end

  reg [6:0] seg;  // {g, f, e, d, c, b, a}
  always @(*) begin
    case (digit)
      4'd0:    seg = 7'b0111111;
      4'd1:    seg = 7'b0000110;
      4'd2:    seg = 7'b1011011;
      4'd3:    seg = 7'b1001111;
      4'd4:    seg = 7'b1100110;
      4'd5:    seg = 7'b1101101;
      4'd6:    seg = 7'b1111101;
      4'd7:    seg = 7'b0000111;
      4'd8:    seg = 7'b1111111;
      4'd9:    seg = 7'b1101111;
      default: seg = 7'b0000000;
    endcase
  end

  assign uo_out  = {dp, seg};
  assign uio_out = lfsr;
  assign uio_oe  = 8'hFF;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, uio_in, 1'b0};

endmodule
