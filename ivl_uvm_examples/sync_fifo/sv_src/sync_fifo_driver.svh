// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: sync_fifo_driver.svh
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
class sync_fifo_driver extends uvm_driver #(sync_fifo_transaction);

  virtual sync_fifo_if vif;

  `uvm_component_utils(sync_fifo_driver)

  extern function new(string name = "sync_fifo_driver",
                      uvm_component parent = null);
  extern task run_phase(uvm_phase phase);

endclass : sync_fifo_driver

function sync_fifo_driver::new(string name = "sync_fifo_driver",
                               uvm_component parent = null);
  super.new(name, parent);
endfunction : new

task sync_fifo_driver::run_phase(uvm_phase phase);
  sync_fifo_transaction req;

  vif.wr_en <= 1'b0;
  vif.rd_en <= 1'b0;
  vif.din   <= '0;
  vif.rst   <= 1'b1;

  repeat (2) @(posedge vif.clk);

  @(negedge vif.clk);
  vif.rst <= 1'b0;

  forever begin
    seq_item_port.get_next_item(req);

    vif.wr_en <= req.wr_en;
    vif.rd_en <= req.rd_en;
    vif.din   <= req.wr_data;

    @(posedge vif.clk);

    @(negedge vif.clk);
    vif.wr_en <= 1'b0;
    vif.rd_en <= 1'b0;

    seq_item_port.item_done();
  end
endtask : run_phase
