// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: sync_fifo_scoreboard.svh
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
// Reference memory is kept at package scope for Icarus compatibility.
bit [7:0] g_sync_fifo_model_mem [0:FIFO_DEPTH-1];

class sync_fifo_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(sync_fifo_scoreboard)

  uvm_analysis_imp #(sync_fifo_transaction, sync_fifo_scoreboard) in_export;

  int wr_ptr;
  int rd_ptr;
  int fifo_count;

  int pass_count;
  int fail_count;

  extern function new(string name, uvm_component parent);
  extern virtual function void write(sync_fifo_transaction t);
  extern virtual function void report_phase(uvm_phase phase);

endclass : sync_fifo_scoreboard

function sync_fifo_scoreboard::new(string name, uvm_component parent);
  super.new(name, parent);

  in_export = new("in_export", this);

  wr_ptr = 0;
  rd_ptr = 0;
  fifo_count = 0;

  pass_count = 0;
  fail_count = 0;
endfunction : new

function void sync_fifo_scoreboard::write(sync_fifo_transaction t);

  bit expected_full;
  bit expected_empty;
  bit expected_wr_accepted;
  bit expected_rd_accepted;

  expected_full  = (fifo_count == FIFO_DEPTH);
  expected_empty = (fifo_count == 0);

  expected_wr_accepted = t.wr_en && !expected_full;
  expected_rd_accepted = t.rd_en && !expected_empty;

  // Check FIFO status flags.
  if (t.full == expected_full)
    pass_count++;
  else begin
    `uvm_error(this.get_name(), $sformatf(
      "FULL mismatch: expected=%0b actual=%0b",
      expected_full, t.full))
    fail_count++;
  end

  if (t.empty == expected_empty)
    pass_count++;
  else begin
    `uvm_error(this.get_name(), $sformatf(
      "EMPTY mismatch: expected=%0b actual=%0b",
      expected_empty, t.empty))
    fail_count++;
  end

  // Check whether the DUT accepted or rejected each request correctly.
  if (t.wr_accepted == expected_wr_accepted)
    pass_count++;
  else begin
    `uvm_error(this.get_name(), $sformatf(
      "WRITE acceptance mismatch: expected=%0b actual=%0b",
      expected_wr_accepted, t.wr_accepted))
    fail_count++;
  end

  if (t.rd_accepted == expected_rd_accepted)
    pass_count++;
  else begin
    `uvm_error(this.get_name(), $sformatf(
      "READ acceptance mismatch: expected=%0b actual=%0b",
      expected_rd_accepted, t.rd_accepted))
    fail_count++;
  end

  // Process the read first. This preserves the oldest entry during
  // simultaneous read/write operations.
  if (expected_rd_accepted) begin
    if (g_sync_fifo_model_mem[rd_ptr] == t.rd_data) begin
      `uvm_info(this.get_name(), $sformatf(
        "PASS read data=0x%0h", t.rd_data), UVM_MEDIUM)
      pass_count++;
    end
    else begin
      `uvm_error(this.get_name(), $sformatf(
        "READ data mismatch: expected=0x%0h actual=0x%0h",
        g_sync_fifo_model_mem[rd_ptr], t.rd_data))
      fail_count++;
    end

    rd_ptr = (rd_ptr == FIFO_DEPTH-1) ? 0 : rd_ptr + 1;
    fifo_count--;
  end

  if (expected_wr_accepted) begin
    g_sync_fifo_model_mem[wr_ptr] = t.wr_data;
    wr_ptr = (wr_ptr == FIFO_DEPTH-1) ? 0 : wr_ptr + 1;
    fifo_count++;
  end

endfunction : write

function void sync_fifo_scoreboard::report_phase(uvm_phase phase);
  `uvm_info(this.get_name(), $sformatf(
    "SYNC FIFO: %s (%0d checks, %0d failed)",
    (fail_count == 0 && pass_count > 0) ? "PASS" : "FAIL",
    pass_count + fail_count,
    fail_count), UVM_NONE)
endfunction : report_phase
