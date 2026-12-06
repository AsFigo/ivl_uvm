// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_directed_test.svh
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
class apb_req_directed_test extends uvm_test;
  apb_req_env apb_req_env_0;

  `uvm_component_utils(apb_req_directed_test)

  // Creates the test with the given name below parent.
  extern function new(string name, uvm_component parent);

  // Creates the env.
  extern virtual function void build_phase(uvm_phase phase);

  // Starts the directed sequence on the agent's sequencer.
  extern virtual task run_phase(uvm_phase phase);
endclass : apb_req_directed_test

function apb_req_directed_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function void apb_req_directed_test::build_phase(uvm_phase phase);
  super.build_phase(phase);
  apb_req_env_0 = apb_req_env::type_id::create("apb_req_env", this);
endfunction : build_phase

task apb_req_directed_test::run_phase(uvm_phase phase);
  apb_req_directed_seq seq;
  apb_req_env          env;
  apb_req_agent        agt;
  apb_req_sequencer    sqr;
  phase.raise_objection(this);
  seq = apb_req_directed_seq::type_id::create("apb_req_directed_seq");
  // local handles: Icarus does not take env.agt.sqr in one go
  env = apb_req_env_0;
  agt = env.apb_req_agent_0;
  sqr = agt.apb_req_sequencer_0;
  seq.start(sqr);
  phase.drop_objection(this);
endtask : run_phase
