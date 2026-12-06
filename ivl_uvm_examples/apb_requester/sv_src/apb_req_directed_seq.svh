// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_directed_seq.svh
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
// Eight writes, then eight reads of the same addresses.
class apb_req_directed_seq extends uvm_sequence #(apb_req_xactn);
  `uvm_object_utils(apb_req_directed_seq)

  // Creates the sequence with the given name.
  extern function new(string name = "apb_req_directed_seq");

  // Sends one read or write item to the driver.
  extern virtual task send(apb_kind_e kind, bit [ADDR_WIDTH-1:0] addr,
                           bit [DATA_WIDTH-1:0] data = 0);

  // Eight writes, a pause, eight reads, a pause.
  extern virtual task body();
endclass : apb_req_directed_seq

function apb_req_directed_seq::new(string name = "apb_req_directed_seq");
  super.new(name);
endfunction : new

task apb_req_directed_seq::send(apb_kind_e kind, bit [ADDR_WIDTH-1:0] addr,
                                bit [DATA_WIDTH-1:0] data = 0);
  apb_req_xactn tr;
  tr = apb_req_xactn::type_id::create("tr");
  this.start_item(tr);
  tr.kind = kind;
  tr.addr = addr;
  tr.data = data;
  this.finish_item(tr);
endtask : send

task apb_req_directed_seq::body();
  `uvm_info(this.get_name(), "Sequence is running", UVM_MEDIUM)
  this.send(WR, 8'h03, 8'd1);
  this.send(WR, 8'h09, 8'd3);
  this.send(WR, 8'h06, 8'd2);
  this.send(WR, 8'h20, 8'd104);
  this.send(WR, 8'h1D, 8'd200);
  this.send(WR, 8'h1E, 8'd40);
  this.send(WR, 8'h1F, 8'd50);
  this.send(WR, 8'h11, 8'd100);
  #100;
  this.send(RD, 8'h03);
  this.send(RD, 8'h06);
  this.send(RD, 8'h09);
  this.send(RD, 8'h20);
  this.send(RD, 8'h1D);
  this.send(RD, 8'h1E);
  this.send(RD, 8'h1F);
  this.send(RD, 8'h11);
  #100;
  `uvm_info(this.get_name(), "Sequence is complete", UVM_MEDIUM)
endtask : body
