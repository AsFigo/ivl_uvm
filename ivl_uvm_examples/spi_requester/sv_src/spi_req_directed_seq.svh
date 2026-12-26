// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_directed_seq.svh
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
// Directed: corner addresses and data patterns, read back, then an
// overwrite and a read of a never-written register.
class spi_req_directed_seq extends uvm_sequence #(spi_req_xactn);
  `uvm_object_utils(spi_req_directed_seq)

  // Creates the sequence with the given name.
  extern function new(string name = "spi_req_directed_seq");

  // Sends one read or write frame to the driver.
  extern virtual task send(spi_kind_e kind, bit [ADDR_WIDTH-1:0] addr,
                           bit [DATA_WIDTH-1:0] data = 0);

  extern virtual task body();
endclass : spi_req_directed_seq

function spi_req_directed_seq::new(string name = "spi_req_directed_seq");
  super.new(name);
endfunction : new

task spi_req_directed_seq::send(spi_kind_e kind, bit [ADDR_WIDTH-1:0] addr,
                                bit [DATA_WIDTH-1:0] data = 0);
  spi_req_xactn tr;
  tr = spi_req_xactn::type_id::create("tr");
  this.start_item(tr);
  tr.kind = kind;
  tr.addr = addr;
  tr.data = data;
  this.finish_item(tr);
endtask : send

task spi_req_directed_seq::body();
  `uvm_info(this.get_name(), "Sequence is running", UVM_MEDIUM)
  this.send(WR, 7'h00, 8'hA5);
  this.send(WR, 7'h7F, 8'h5A);
  this.send(WR, 7'h01, 8'hFF);
  this.send(WR, 7'h40, 8'h00);
  this.send(WR, 7'h2A, 8'h81);
  this.send(RD, 7'h00);
  this.send(RD, 7'h7F);
  this.send(RD, 7'h01);
  this.send(RD, 7'h40);
  this.send(RD, 7'h2A);
  this.send(WR, 7'h2A, 8'h3C);  // overwrite
  this.send(RD, 7'h2A);
  this.send(RD, 7'h55);  // never written: expect 0
  `uvm_info(this.get_name(), "Sequence is complete", UVM_MEDIUM)
endtask : body
