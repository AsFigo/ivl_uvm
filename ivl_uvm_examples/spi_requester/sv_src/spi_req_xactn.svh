// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_xactn.svh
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
// One SPI frame: a register write or read.
class spi_req_xactn extends uvm_sequence_item;
  bit [ADDR_WIDTH-1:0] addr;
  bit [DATA_WIDTH-1:0] data;
  spi_kind_e kind;

  `uvm_object_utils_begin(spi_req_xactn)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
    `uvm_field_enum(spi_kind_e, kind, UVM_ALL_ON)
  `uvm_object_utils_end

  // Creates the transaction with the given name.
  extern function new(string name = "spi_req_xactn");
endclass : spi_req_xactn

function spi_req_xactn::new(string name = "spi_req_xactn");
  super.new(name);
endfunction : new
