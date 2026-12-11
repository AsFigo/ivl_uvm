// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_agent.svh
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
// Builds the monitor and scoreboard always, and the driver and sequencer when
// the agent is active. The agent gets the virtual interface from uvm_config_db
// and hands it to the monitor and the driver by assignment.
class apb_req_agent extends uvm_agent;
  apb_req_sequencer     apb_req_sequencer_0;
  apb_req_driver        apb_req_driver_0;
  apb_req_input_monitor apb_req_input_monitor_0;
  apb_req_scoreboard    apb_req_scoreboard_0;
  virtual apb_req_if    apb_req_if_0;

  `uvm_component_utils(apb_req_agent)

  // Creates the agent with the given name below parent.
  extern function new(string name, uvm_component parent);

  // Gets the virtual interface from uvm_config_db (a fatal error when none is set), then
  // creates the monitor and scoreboard, and the driver and sequencer if active.
  extern virtual function void build_phase(uvm_phase phase);

  // Hands the interface to the monitor and the driver, and connects the monitor to the
  // scoreboard and the driver to the sequencer.
  extern virtual function void connect_phase(uvm_phase phase);
endclass : apb_req_agent

function apb_req_agent::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function void apb_req_agent::build_phase(uvm_phase phase);
  bit ok;
  super.build_phase(phase);
  ok = uvm_config_db #(virtual apb_req_if)::get(this, "", "vif", apb_req_if_0);
  if (!ok) begin
    `uvm_fatal("NOVIF", "no virtual interface set for the agent")
  end
  apb_req_input_monitor_0 = apb_req_input_monitor::type_id::create("apb_req_input_monitor", this);
  apb_req_scoreboard_0 = apb_req_scoreboard::type_id::create("apb_req_scoreboard", this);
  if (this.is_active == UVM_ACTIVE) begin
    apb_req_driver_0 = apb_req_driver::type_id::create("apb_req_driver", this);
    apb_req_sequencer_0 = apb_req_sequencer::type_id::create("apb_req_sequencer", this);
  end
endfunction : build_phase

function void apb_req_agent::connect_phase(uvm_phase phase);
  // local handles: Icarus does not take a.b.c.connect(...) in one go
  apb_req_driver drv;
  apb_req_sequencer sqr;
  apb_req_input_monitor mon;
  apb_req_scoreboard sb;
  uvm_seq_item_pull_port #(apb_req_xactn, apb_req_xactn) sip;
  uvm_analysis_port #(apb_req_xactn) ap;
  uvm_analysis_imp #(apb_req_xactn, apb_req_scoreboard) aimp;
  mon = apb_req_input_monitor_0;
  sb = apb_req_scoreboard_0;
  mon.vif = apb_req_if_0;
  ap = mon.in_aport;
  aimp = sb.in_export;
  ap.connect(aimp);
  if (this.is_active == UVM_ACTIVE) begin
    drv = apb_req_driver_0;
    sqr = apb_req_sequencer_0;
    drv.vif = apb_req_if_0;
    sip = drv.seq_item_port;
    sip.connect(sqr.seq_item_export);
  end
endfunction : connect_phase
