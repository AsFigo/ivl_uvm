// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_monitor.svh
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
// Rebuilds every frame from the pins (MOSI and MISO sampled on rising SCLK)
// and writes it to its analysis port. Uses no driver state.
class spi_req_monitor extends uvm_monitor;
  virtual spi_req_if                 vif;
  uvm_analysis_port #(spi_req_xactn) aport;

  `uvm_component_utils(spi_req_monitor)

  // Creates the monitor and its analysis port.
  extern function new(string name, uvm_component parent);

  // Collects each frame between CS_N falling and 16 rising SCLK edges.
  extern virtual task run_phase(uvm_phase phase);
endclass : spi_req_monitor

function spi_req_monitor::new(string name, uvm_component parent);
  super.new(name, parent);
  aport = new("aport", this);
endfunction : new

task spi_req_monitor::run_phase(uvm_phase phase);
  spi_req_xactn x0;
  bit [7:0] cmd;
  bit [7:0] mosi_b;
  bit [7:0] miso_b;
  forever begin : loop_1
    @(negedge vif.cs_n);
    for (int i = 0; i < 8; i++) begin
      @(posedge vif.sclk);
      cmd = {cmd[6:0], vif.mosi};
    end
    for (int i = 0; i < 8; i++) begin
      @(posedge vif.sclk);
      mosi_b = {mosi_b[6:0], vif.mosi};
      miso_b = {miso_b[6:0], vif.miso};
    end
    x0 = spi_req_xactn::type_id::create("x0");
    x0.addr = cmd[6:0];
    if (cmd[7]) begin
      x0.kind = WR;
      x0.data = mosi_b;
    end else begin
      x0.kind = RD;
      x0.data = miso_b;
    end
    `uvm_info(this.get_name(), $sformatf("MONITOR:\n%s", x0.sprint()), UVM_HIGH)
    aport.write(x0);
  end : loop_1
endtask : run_phase
