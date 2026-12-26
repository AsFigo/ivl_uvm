// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: sync_fifo_directed_test.svh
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
class sync_fifo_directed_test extends uvm_test;

  sync_fifo_env sync_fifo_env_0;

  `uvm_component_utils(sync_fifo_directed_test)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);

endclass : sync_fifo_directed_test

function sync_fifo_directed_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function void sync_fifo_directed_test::build_phase(uvm_phase phase);
  super.build_phase(phase);

  sync_fifo_env_0 =
      sync_fifo_env::type_id::create("sync_fifo_env", this);
endfunction : build_phase

task sync_fifo_directed_test::run_phase(uvm_phase phase);
  sync_fifo_directed_seq seq;
  sync_fifo_env env;
  sync_fifo_agent agt;
  sync_fifo_sequencer sqr;

  phase.raise_objection(this);

  seq = sync_fifo_directed_seq::type_id::create("sync_fifo_directed_seq");

  // Local handles for Icarus compatibility.
  env = sync_fifo_env_0;
  agt = env.sync_fifo_agent_0;
  sqr = agt.sync_fifo_sequencer_0;

  seq.start(sqr);

  phase.drop_objection(this);
endtask : run_phase
