// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: sync_fifo_agent.svh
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
class sync_fifo_agent extends uvm_agent;

  sync_fifo_sequencer  sync_fifo_sequencer_0;
  sync_fifo_driver     sync_fifo_driver_0;
  sync_fifo_monitor    sync_fifo_monitor_0;
  sync_fifo_scoreboard sync_fifo_scoreboard_0;
  virtual sync_fifo_if sync_fifo_if_0;

  `uvm_component_utils(sync_fifo_agent)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void connect_phase(uvm_phase phase);

endclass : sync_fifo_agent

function sync_fifo_agent::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function void sync_fifo_agent::build_phase(uvm_phase phase);
  bit ok;
  super.build_phase(phase);

  ok = uvm_config_db #(virtual sync_fifo_if)::get(this, "", "vif", sync_fifo_if_0);
  if (!ok) begin
    `uvm_fatal("NOVIF", "no virtual interface set for the agent")
  end

  sync_fifo_monitor_0 =
      sync_fifo_monitor::type_id::create("sync_fifo_monitor", this);

  sync_fifo_scoreboard_0 =
      sync_fifo_scoreboard::type_id::create("sync_fifo_scoreboard", this);

  if (this.is_active == UVM_ACTIVE) begin
    sync_fifo_driver_0 =
        sync_fifo_driver::type_id::create("sync_fifo_driver", this);

    sync_fifo_sequencer_0 =
        sync_fifo_sequencer::type_id::create("sync_fifo_sequencer", this);
  end
endfunction : build_phase

function void sync_fifo_agent::connect_phase(uvm_phase phase);
  sync_fifo_driver drv;
  sync_fifo_sequencer sqr;
  sync_fifo_monitor mon;
  sync_fifo_scoreboard sb;

  uvm_seq_item_pull_port #(sync_fifo_transaction, sync_fifo_transaction) sip;
  uvm_analysis_port #(sync_fifo_transaction) ap;
  uvm_analysis_imp #(sync_fifo_transaction, sync_fifo_scoreboard) aimp;

  mon = sync_fifo_monitor_0;
  sb = sync_fifo_scoreboard_0;

  mon.vif = sync_fifo_if_0;
  ap = mon.ap;
  aimp = sb.in_export;
  ap.connect(aimp);

  if (this.is_active == UVM_ACTIVE) begin
    drv = sync_fifo_driver_0;
    sqr = sync_fifo_sequencer_0;
    drv.vif = sync_fifo_if_0;

    sip = drv.seq_item_port;
    sip.connect(sqr.seq_item_export);
  end
endfunction : connect_phase
