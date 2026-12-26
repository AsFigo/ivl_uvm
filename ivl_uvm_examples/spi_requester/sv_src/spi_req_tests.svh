// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_tests.svh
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
// Base test builds the env and runs the sequence from make_seq();
// each test picks its sequence. Select with +UVM_TESTNAME=<test>.
class spi_req_base_test extends uvm_test;
  spi_req_env spi_req_env_0;

  `uvm_component_utils(spi_req_base_test)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);

  // Returns the sequence to run; the base runs the directed one.
  extern virtual function spi_req_directed_seq make_seq();

  // Starts the sequence on the agent's sequencer between objections.
  extern virtual task run_phase(uvm_phase phase);
endclass : spi_req_base_test

function spi_req_base_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function void spi_req_base_test::build_phase(uvm_phase phase);
  super.build_phase(phase);
  spi_req_env_0 = spi_req_env::type_id::create("spi_req_env", this);
endfunction : build_phase

function spi_req_directed_seq spi_req_base_test::make_seq();
  spi_req_directed_seq s;
  s = spi_req_directed_seq::type_id::create("spi_req_directed_seq");
  return s;
endfunction : make_seq

task spi_req_base_test::run_phase(uvm_phase phase);
  spi_req_directed_seq seq;
  spi_req_env          env;
  spi_req_agent        agt;
  spi_req_sequencer    sqr;
  phase.raise_objection(this);
  seq = this.make_seq();
  // local handles: Icarus does not take env.agt.sqr in one go
  env = spi_req_env_0;
  agt = env.spi_req_agent_0;
  sqr = agt.spi_req_sequencer_0;
  seq.start(sqr);
  #100;
  phase.drop_objection(this);
endtask : run_phase

class spi_req_directed_test extends spi_req_base_test;
  `uvm_component_utils(spi_req_directed_test)
  extern function new(string name, uvm_component parent);
endclass : spi_req_directed_test

function spi_req_directed_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

class spi_req_urandom_test extends spi_req_base_test;
  `uvm_component_utils(spi_req_urandom_test)
  extern function new(string name, uvm_component parent);
  extern virtual function spi_req_directed_seq make_seq();
endclass : spi_req_urandom_test

function spi_req_urandom_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function spi_req_directed_seq spi_req_urandom_test::make_seq();
  spi_req_urandom_seq s;
  s = spi_req_urandom_seq::type_id::create("spi_req_urandom_seq");
  return s;
endfunction : make_seq
