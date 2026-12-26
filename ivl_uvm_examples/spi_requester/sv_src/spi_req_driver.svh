// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_driver.svh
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
// Drives SPI mode 0 frames. SCLK idles low; each bit takes two clk cycles:
// MOSI changes with SCLK low, then SCLK rises (target samples), then falls
// (target shifts MISO).
class spi_req_driver extends uvm_driver #(spi_req_xactn);
  virtual spi_req_if vif;
  spi_req_xactn      item;

  `uvm_component_utils(spi_req_driver)

  // Creates the driver with the given name below parent.
  extern function new(string name, uvm_component parent);

  // Idles the bus, then drives every item the sequencer sends.
  extern virtual task run_phase(uvm_phase phase);

  // CS_N high, SCLK low, MOSI low for four clocks.
  extern virtual task idle_bus();

  // Drives one 16-bit frame: command byte, then data byte (0 for a read).
  extern virtual task send_frame(spi_req_xactn item);

  // Shifts one byte out on MOSI, MSB first.
  extern virtual task shift_byte(bit [7:0] b);
endclass : spi_req_driver

function spi_req_driver::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

task spi_req_driver::run_phase(uvm_phase phase);
  this.idle_bus();
  forever begin : b1
    this.seq_item_port.get_next_item(this.item);
    this.send_frame(this.item);
    this.seq_item_port.item_done();
  end : b1
endtask : run_phase

task spi_req_driver::idle_bus();
  vif.cs_n <= 1'b1;
  vif.sclk <= 1'b0;
  vif.mosi <= 1'b0;
  repeat (4) @(posedge vif.clk);
endtask : idle_bus

task spi_req_driver::send_frame(spi_req_xactn item);
  bit [7:0] cmd;
  cmd = {(item.kind == WR), item.addr};
  `uvm_info(this.get_name(), $sformatf("Driving %s addr=0x%0h data=0x%0h",
            (item.kind == WR) ? "WR" : "RD", item.addr, item.data), UVM_HIGH)
  @(posedge vif.clk);
  vif.cs_n <= 1'b0;
  this.shift_byte(cmd);
  this.shift_byte((item.kind == WR) ? item.data : 8'h00);
  @(posedge vif.clk);
  vif.cs_n <= 1'b1;
  vif.mosi <= 1'b0;
  repeat (2) @(posedge vif.clk);
endtask : send_frame

task spi_req_driver::shift_byte(bit [7:0] b);
  for (int i = 7; i >= 0; i--) begin
    @(posedge vif.clk);
    vif.mosi <= b[i];
    @(posedge vif.clk);
    vif.sclk <= 1'b1;
    @(posedge vif.clk);
    vif.sclk <= 1'b0;
  end
endtask : shift_byte
