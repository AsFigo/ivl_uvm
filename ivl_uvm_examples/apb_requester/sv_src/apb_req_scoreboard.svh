// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_scoreboard.svh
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
// Remembers every written address and checks each read against it.
class apb_req_scoreboard extends uvm_scoreboard;
  uvm_analysis_imp #(apb_req_xactn, apb_req_scoreboard) in_export;
  int pass_count;
  int fail_count;
  int invl_count;

  `uvm_component_utils(apb_req_scoreboard)

  // Creates the scoreboard and its analysis imp.
  extern function new(string name, uvm_component parent);

  // Called by in_export for each transaction: stores a write, checks a read.
  extern virtual function void write(apb_req_xactn t);

  // Prints the verdict line.
  extern virtual function void report_phase(uvm_phase phase);
endclass : apb_req_scoreboard

function apb_req_scoreboard::new(string name, uvm_component parent);
  super.new(name, parent);
  in_export = new("in_export", this);
endfunction : new

function void apb_req_scoreboard::write(apb_req_xactn t);
  if (t.kind == WR) begin
    g_apb_mem[t.addr] = t.data;
    g_apb_written[t.addr] = 1'b1;
  end else begin
    if (g_apb_written[t.addr] == 1'b0) begin
      `uvm_warning(this.get_name(), $sformatf("Reading from unwritten address 0x%0h", t.addr))
      invl_count++;
    end else if (g_apb_mem[t.addr] == t.data) begin
      `uvm_info(this.get_name(), $sformatf("PASS read addr=0x%0h data=0x%0h", t.addr, t.data), UVM_NONE)
      pass_count++;
    end else begin
      `uvm_error(
          this.get_name(), $sformatf(
          "FAIL read addr=0x%0h exp_data=0x%0h act_data=0x%0h", t.addr, g_apb_mem[t.addr], t.data))
      fail_count++;
    end
  end
endfunction : write

function void apb_req_scoreboard::report_phase(uvm_phase phase);
  `uvm_info(this.get_name(), $sformatf(
            "APB: %s (%0d checks, %0d failed)",
            ((fail_count == 0) && (invl_count == 0) && (pass_count > 0)) ? "PASS" : "FAIL",
            pass_count + fail_count + invl_count,
            fail_count + invl_count
            ), UVM_NONE)
endfunction : report_phase
