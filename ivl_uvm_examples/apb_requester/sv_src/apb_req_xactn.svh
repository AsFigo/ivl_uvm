// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_xactn.svh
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
// One APB2 read or write.
class apb_req_xactn extends uvm_sequence_item;
  bit [ADDR_WIDTH-1:0] addr;
  bit [DATA_WIDTH-1:0] data;
  apb_kind_e kind;

  `uvm_object_utils_begin(apb_req_xactn)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
    `uvm_field_enum(apb_kind_e, kind, UVM_ALL_ON)
  `uvm_object_utils_end

  // Creates the transaction with the given name.
  extern function new(string name = "apb_req_xactn");
endclass : apb_req_xactn

function apb_req_xactn::new(string name = "apb_req_xactn");
  super.new(name);
endfunction : new
