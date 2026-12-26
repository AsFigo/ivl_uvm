// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_tb_dut_top.sv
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
// Testbench top: clock, interface, DUT; puts the interface in uvm_config_db for
// the agent and runs the test (+UVM_TESTNAME picks another).
`timescale 1ns / 1ns
module spi_req_tb_dut_top;
  import ivl_uvm_pkg::*;
  import spi_req_pkg::*;

  logic clk = 0;
  always #5 clk = ~clk;

  spi_req_if spi_req_if_0 (.clk(clk));

  spi_target_dut DUT (
      .sclk(spi_req_if_0.sclk),
      .cs_n(spi_req_if_0.cs_n),
      .mosi(spi_req_if_0.mosi),
      .miso(spi_req_if_0.miso)
  );

  initial begin
    $dumpfile("spi_requester.vcd");
    $dumpvars(0, spi_req_tb_dut_top);
  end

  initial begin
    $timeformat(-9, 0, " ns", 0);
    uvm_config_db #(virtual spi_req_if)::set(null, "uvm_test_top.*", "vif", spi_req_if_0);
    run_test("spi_req_directed_test");
    $finish;
  end
endmodule : spi_req_tb_dut_top
