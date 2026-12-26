// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: sync_fifo_transaction.svh
// Author(s): Divakar Anandevanahalli, VerifWorks, India
//
// Copyright (c) 2026 Divakar Anandevanahalli, VerifWorks, India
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
class sync_fifo_transaction extends uvm_sequence_item;

  bit       wr_en;
  bit       rd_en;
  bit       wr_accepted;
  bit       rd_accepted;
  bit       full;
  bit       empty;
  bit [7:0] wr_data;
  bit [7:0] rd_data;

  `uvm_object_utils_begin(sync_fifo_transaction)
    `uvm_field_int(wr_en, UVM_ALL_ON)
    `uvm_field_int(rd_en, UVM_ALL_ON)
    `uvm_field_int(wr_accepted, UVM_ALL_ON)
    `uvm_field_int(rd_accepted, UVM_ALL_ON)
    `uvm_field_int(full, UVM_ALL_ON)
    `uvm_field_int(empty, UVM_ALL_ON)
    `uvm_field_int(wr_data, UVM_ALL_ON)
    `uvm_field_int(rd_data, UVM_ALL_ON)
  `uvm_object_utils_end

  extern function new(string name = "sync_fifo_transaction");

endclass : sync_fifo_transaction

function sync_fifo_transaction::new(string name = "sync_fifo_transaction");
  super.new(name);
endfunction : new
