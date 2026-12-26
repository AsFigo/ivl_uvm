// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_target_dut.sv
// Author(s): Ben Cohen, VHDLCohen Publishing (www.systemverilog.us)
//
// Copyright (c) 2026 Ben Cohen, VHDLCohen Publishing (www.systemverilog.us)
// DO NOT ALTER OR REMOVE COPYRIGHT NOTICES.
//
// SPDX-License-Identifier: Apache-2.0
//
// Licensed under the Apache License, Version 2.0 (the
// "License"); you may not use this file except in
// compliance with the License.  You may obtain a copy of
// the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in
// writing, software distributed under the License is
// distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR
// CONDITIONS OF ANY KIND, either express or implied.  See
// the License for the specific language governing
// permissions and limitations under the License.
// ========== Copyright Header End ============================
// SPI mode 0 target with a 128 x 8 register file, for the SPI requester UVC.
//
// Timing (CPOL = 0, CPHA = 0, MSB first):
//   CS_N falling starts a frame; CS_N high resets the bit counter.
//   MOSI is sampled on each rising SCLK edge: bits 0-7 are the command
//   {wr, addr[6:0]}, bits 8-15 the write data.
//   A write is committed on the 16th rising edge.
//   For a read, the falling edge after the 8th rising edge loads the register
//   and drives its MSB on MISO; each later falling edge shifts the next bit,
//   so the requester samples data bits on rising edges 9-16.
// Define SPI_BUG to flip bit 0 of read data (bug injection for the checker).
////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ns
module spi_target_dut (
    input  logic sclk,
    input  logic cs_n,
    input  logic mosi,
    output logic miso
);

  logic [7:0] mem[0:127];
  logic [4:0] bitcnt;  // rising edges seen in this frame (0..16)
  logic [7:0] cmd;
  logic [7:0] wdata;
  logic [7:0] rshift;

  initial begin
    for (int i = 0; i < 128; i++) mem[i] = '0;
  end

  // Sample MOSI on rising SCLK; commit a write on the 16th edge.
  always @(posedge sclk or posedge cs_n) begin
    if (cs_n) begin
      bitcnt <= '0;
    end else begin
      if (bitcnt < 8) cmd <= {cmd[6:0], mosi};
      else wdata <= {wdata[6:0], mosi};
      if ((bitcnt == 15) && cmd[7]) mem[cmd[6:0]] <= {wdata[6:0], mosi};
      bitcnt <= bitcnt + 1'b1;
    end
  end

  // Drive MISO on falling SCLK during the data byte of a read.
  always @(negedge sclk or posedge cs_n) begin
    if (cs_n) begin
      miso   <= 1'b0;
      rshift <= '0;
    end else if ((bitcnt == 8) && !cmd[7]) begin
`ifdef SPI_BUG
      rshift <= {mem[cmd[6:0]][6:1], ~mem[cmd[6:0]][0], 1'b0};
`else
      rshift <= {mem[cmd[6:0]][6:0], 1'b0};
`endif
      miso <= mem[cmd[6:0]][7];
    end else if ((bitcnt > 8) && !cmd[7]) begin
      miso   <= rshift[7];
      rshift <= {rshift[6:0], 1'b0};
    end
  end

endmodule : spi_target_dut
