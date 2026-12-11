// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_tb_dut_top.sv
// Author(s): Srinivasan Venkataramanan
//            Ajeetha Kumari Venkatesan
//
// Copyright (c) 2026 AsFigo (https://www.asfigo.com)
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
////////////////////////////////////////////////////////////////////////
// Inspired by the APB2 Master UVC of Go2UVM (https://github.com/go2uvm/go2uvm).
// Testbench top: clock, interface, DUT; puts the interface in uvm_config_db for
// the agent and runs the test.
`timescale 1ns / 1ns
module apb_req_tb_dut_top;
  import ivl_uvm_pkg::*;
  import apb_req_pkg::*;

  logic pclk = 0;
  always #4 pclk = ~pclk;

  apb_req_if apb_req_if_0 (.pclk(pclk));

  apb_completer_dut DUT (
      .PCLK(pclk),
      .PRESETn(apb_req_if_0.presetn),
      .PSELx(apb_req_if_0.pselx),
      .PENABLE(apb_req_if_0.penable),
      .PWRITE(apb_req_if_0.pwrite),
      .PADDR(apb_req_if_0.paddr),
      .PWDATA(apb_req_if_0.pwdata),
      .PRDATA(apb_req_if_0.prdata)
  );

  // Waves of the interface and the DUT, written to run_dir.
  initial begin
    $dumpfile("apb_requester.vcd");
    $dumpvars(0, apb_req_tb_dut_top);
  end

  initial begin
    $timeformat(-9, 0, " ns", 0);
    uvm_config_db #(virtual apb_req_if)::set(null, "uvm_test_top.*", "vif", apb_req_if_0);
    run_test("apb_req_directed_test");
    $finish;
  end
endmodule : apb_req_tb_dut_top
