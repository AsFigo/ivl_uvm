// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: sync_fifo_tb_dut_top.sv
// Author(s): Divakar Anandevanahalli, VerifWorks, India
//
// Copyright (c) 2026 Divakar Anandevanahalli, VerifWorks, India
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
`timescale 1ns / 1ns

module sync_fifo_tb_dut_top;

  import ivl_uvm_pkg::*;
  import sync_fifo_pkg::*;

  logic g_sync_fifo_clk;

  initial g_sync_fifo_clk = 1'b0;
  always #4 g_sync_fifo_clk = ~g_sync_fifo_clk;

  sync_fifo_if sync_fifo_if_0 (.clk(g_sync_fifo_clk));

  sync_fifo_dut #(
    .DATA_WIDTH(DATA_WIDTH),
    .FIFO_DEPTH(FIFO_DEPTH),
    .ADDR_WIDTH(ADDR_WIDTH)
  ) DUT (
    .clk(g_sync_fifo_clk),
    .rst(sync_fifo_if_0.rst),
    .wr_en(sync_fifo_if_0.wr_en),
    .rd_en(sync_fifo_if_0.rd_en),
    .din(sync_fifo_if_0.din),
    .dout(sync_fifo_if_0.dout),
    .full(sync_fifo_if_0.full),
    .empty(sync_fifo_if_0.empty)
  );

  initial begin
    $dumpfile("sync_fifo.vcd");
    $dumpvars(0, sync_fifo_tb_dut_top);
  end

  initial begin
    $timeformat(-9, 0, " ns", 0);
    uvm_config_db #(virtual sync_fifo_if)::set(null, "uvm_test_top.*", "vif", sync_fifo_if_0);
    run_test("sync_fifo_directed_test");
    $finish;
  end

endmodule : sync_fifo_tb_dut_top
