// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_input_monitor.svh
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
// Watches the interface and sends every read and write to its analysis port.
class apb_req_input_monitor extends uvm_monitor;
  virtual apb_req_if                 vif;
  uvm_analysis_port #(apb_req_xactn) in_aport;

  `uvm_component_utils(apb_req_input_monitor)

  // Creates the monitor and its analysis port.
  extern function new(string name, uvm_component parent);

  // Collects each read and write seen on the interface and writes it to in_aport.
  extern virtual task run_phase(uvm_phase phase);
endclass : apb_req_input_monitor

function apb_req_input_monitor::new(string name, uvm_component parent);
  super.new(name, parent);
  in_aport = new("in_aport", this);
endfunction : new

task apb_req_input_monitor::run_phase(uvm_phase phase);
  apb_req_xactn x0;
  forever begin : loop_1
    @(posedge vif.pclk);
    if (vif.penable === 1'b1) begin
      x0 = apb_req_xactn::type_id::create("x0");
      if (vif.pwrite === 1'b1) begin : write
        x0.kind = WR;
        x0.addr = vif.paddr;
        x0.data = vif.pwdata;
        `uvm_info(this.get_name(), $sformatf("MONITOR_WRITE:\n%s", x0.sprint()), UVM_HIGH)
        in_aport.write(x0);
        repeat (2) @(posedge vif.pclk);
      end : write
      else begin : read
        x0.kind = RD;
        x0.addr = vif.paddr;
        repeat (2) @(posedge vif.pclk);
        x0.data = vif.prdata;
        `uvm_info(this.get_name(), $sformatf("MONITOR_READ:\n%s", x0.sprint()), UVM_HIGH)
        in_aport.write(x0);
      end : read
    end
  end : loop_1
endtask : run_phase
