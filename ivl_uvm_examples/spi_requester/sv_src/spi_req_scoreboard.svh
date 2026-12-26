// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_scoreboard.svh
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
// Remembers every written register and checks each read against it.
// A read of a never-written register must return 0 (the DUT resets to 0).
class spi_req_scoreboard extends uvm_scoreboard;
  uvm_analysis_imp #(spi_req_xactn, spi_req_scoreboard) in_export;
  int pass_count;
  int fail_count;
  int wr_count;

  `uvm_component_utils(spi_req_scoreboard)

  // Creates the scoreboard and its analysis imp.
  extern function new(string name, uvm_component parent);

  // Called for each frame: stores a write, checks a read.
  extern virtual function void write(spi_req_xactn t);

  // Prints the verdict line.
  extern virtual function void report_phase(uvm_phase phase);
endclass : spi_req_scoreboard

function spi_req_scoreboard::new(string name, uvm_component parent);
  super.new(name, parent);
  in_export = new("in_export", this);
endfunction : new

function void spi_req_scoreboard::write(spi_req_xactn t);
  bit [DATA_WIDTH-1:0] exp;
  if (t.kind == WR) begin
    g_spi_mem[t.addr] = t.data;
    g_spi_written[t.addr] = 1'b1;
    wr_count++;
  end else begin
    exp = g_spi_written[t.addr] ? g_spi_mem[t.addr] : '0;
    if (exp == t.data) begin
      `uvm_info(this.get_name(), $sformatf("PASS read addr=0x%0h data=0x%0h", t.addr, t.data),
                UVM_MEDIUM)
      pass_count++;
    end else begin
      `uvm_error(this.get_name(), $sformatf("FAIL read addr=0x%0h exp_data=0x%0h act_data=0x%0h",
                                            t.addr, exp, t.data))
      fail_count++;
    end
  end
endfunction : write

function void spi_req_scoreboard::report_phase(uvm_phase phase);
  `uvm_info(this.get_name(), $sformatf(
            "SPI: %s (%0d checks, %0d failed) after %0d writes",
            ((fail_count == 0) && (pass_count > 0)) ? "PASS" : "FAIL",
            pass_count + fail_count,
            fail_count,
            wr_count
            ), UVM_NONE)
endfunction : report_phase
