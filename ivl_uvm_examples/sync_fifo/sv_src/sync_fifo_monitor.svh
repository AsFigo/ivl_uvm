// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: sync_fifo_monitor.svh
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
class sync_fifo_monitor extends uvm_monitor;

  virtual sync_fifo_if vif;

  `uvm_component_utils(sync_fifo_monitor)

  uvm_analysis_port #(sync_fifo_transaction) ap;

  extern function new(string name = "sync_fifo_monitor",
                      uvm_component parent = null);
  extern task run_phase(uvm_phase phase);

endclass : sync_fifo_monitor

function sync_fifo_monitor::new(string name = "sync_fifo_monitor",
                                uvm_component parent = null);
  super.new(name, parent);
  ap = new("ap", this);
endfunction : new

task sync_fifo_monitor::run_phase(uvm_phase phase);
  sync_fifo_transaction tr;

  forever begin
    @(posedge vif.clk);

    if (!vif.rst && (vif.wr_en || vif.rd_en)) begin
      tr = sync_fifo_transaction::type_id::create("tr");

      // Capture requests and FIFO status before the DUT updates.
      tr.wr_en = vif.wr_en;
      tr.rd_en = vif.rd_en;
      tr.full  = vif.full;
      tr.empty = vif.empty;
      tr.wr_data = vif.din;

      tr.wr_accepted = vif.wr_en && !vif.full;
      tr.rd_accepted = vif.rd_en && !vif.empty;

      // Allow the registered DUT output to update after an accepted read.
      if (tr.rd_accepted) begin
        #1;
        tr.rd_data = vif.dout;
      end

      ap.write(tr);
    end
  end
endtask : run_phase
