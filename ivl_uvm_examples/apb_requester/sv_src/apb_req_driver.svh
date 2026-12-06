// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_driver.svh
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
// Resets the DUT, then drives each item from the sequencer on the interface.
class apb_req_driver extends uvm_driver #(apb_req_xactn);
  virtual apb_req_if vif;
  apb_req_xactn      item;

  `uvm_component_utils(apb_req_driver)

  // Creates the driver with the given name below parent.
  extern function new(string name, uvm_component parent);

  // Resets the DUT, then drives every item the sequencer sends.
  extern virtual task run_phase(uvm_phase phase);

  // Holds the DUT in reset for ten clocks, then releases it.
  extern virtual task reset_dut();

  // Drives one item as a read or a write.
  extern virtual task send_to_dut(apb_req_xactn item);

  // Drives one APB2 write: setup, enable, idle.
  extern virtual task apb_write(bit [ADDR_WIDTH-1:0] addr, bit [DATA_WIDTH-1:0] data);

  // Drives one APB2 read: setup, enable, idle, then two clocks for the data.
  extern virtual task apb_read(bit [ADDR_WIDTH-1:0] addr);
endclass : apb_req_driver

function apb_req_driver::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

task apb_req_driver::run_phase(uvm_phase phase);
  this.reset_dut();
  forever begin : b1
    this.seq_item_port.get_next_item(this.item);
    this.send_to_dut(this.item);
    this.seq_item_port.item_done();
  end : b1
endtask : run_phase

task apb_req_driver::reset_dut();
  `uvm_info(this.get_name(), "Start of reset", UVM_HIGH)
  vif.presetn <= 1'b0;
  vif.penable <= 1'b0;
  vif.pselx   <= 1'b0;
  vif.pwdata  <= 'b0;
  vif.paddr   <= 'b0;
  vif.pwrite  <= 1'b0;
  repeat (10) @(posedge vif.pclk);
  vif.presetn <= 1'b1;
  `uvm_info(this.get_name(), "End of reset", UVM_HIGH)
endtask : reset_dut

task apb_req_driver::send_to_dut(apb_req_xactn item);
  `uvm_info(this.get_name(), $sformatf("Driving item: %s addr=0x%0h data=0x%0h",
            (item.kind == WR) ? "WR" : "RD", item.addr, item.data), UVM_HIGH)
  case (item.kind)
    RD: begin
      this.apb_read(item.addr);
    end
    WR: begin
      this.apb_write(item.addr, item.data);
    end
  endcase
endtask : send_to_dut

task apb_req_driver::apb_write(bit [ADDR_WIDTH-1:0] addr, bit [DATA_WIDTH-1:0] data);
  @(posedge vif.pclk);
  vif.pwdata  <= data;
  vif.pselx   <= 1'b1;
  vif.penable <= 1'b0;
  vif.pwrite  <= 1'b1;
  vif.paddr   <= addr;
  @(posedge vif.pclk);
  vif.penable <= 1'b1;
  @(posedge vif.pclk);
  vif.penable <= 1'b0;
  vif.pselx   <= 1'b0;
endtask : apb_write

task apb_req_driver::apb_read(bit [ADDR_WIDTH-1:0] addr);
  @(posedge vif.pclk);
  vif.pselx   <= 1'b1;
  vif.penable <= 1'b0;
  vif.pwrite  <= 1'b0;
  vif.paddr   <= addr;
  @(posedge vif.pclk);
  vif.penable <= 1'b1;
  @(posedge vif.pclk);
  vif.penable <= 1'b0;
  vif.pselx   <= 1'b0;
  repeat (2) @(posedge vif.pclk);
endtask : apb_read
