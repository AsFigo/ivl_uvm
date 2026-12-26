// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_sequence.sv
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
// A small testbench as a UVM user writes it: a test, an env, an agent, a
// sequencer and a driver. The test prints the topology and starts a sequence
// of three items on the sequencer; the driver reports each item it gets.
// The result is checked through the golden log.
package sequence_test_pkg;
  import ivl_uvm_pkg::*;

  class my_item extends uvm_sequence_item;
    `uvm_object_utils(my_item)

    int val;

    function new(
      string name = "my_item"
    );
      super.new(
        .name(name)
      );
    endfunction : new
  endclass : my_item

  typedef uvm_sequencer #(my_item) my_sequencer;

  class my_seq extends uvm_sequence #(my_item);
    `uvm_object_utils(my_seq)

    function new(
      string name = "my_seq"
    );
      super.new(
        .name(name)
      );
    endfunction : new

    task pre_body();
      `uvm_info("SEQ_T", "pre_body", UVM_LOW)
    endtask : pre_body

    task body();
      my_item it;
      for (int i = 1; i <= 3; i++) begin
        it = my_item::type_id::create(
          .name("it")
        );
        this.start_item(
          .item(it)
        );
        it.val = i;
        this.finish_item(
          .item(it)
        );
        `uvm_info("SEQ_T", $sformatf("item %0d done", i), UVM_LOW)
      end
    endtask : body

    task post_body();
      `uvm_info("SEQ_T", "post_body", UVM_LOW)
    endtask : post_body
  endclass : my_seq

  class my_driver extends uvm_driver #(my_item);
    `uvm_component_utils(my_driver)

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new

    task run_phase(uvm_phase phase);
      my_item it;
      super.run_phase(phase);
      forever begin
        seq_item_port.get_next_item(
          .t(req)
        );
        it = req;
        `uvm_info("SEQ_T", $sformatf("driving val=%0d", it.val), UVM_LOW)
        #10;
        seq_item_port.item_done();
      end
    endtask : run_phase
  endclass : my_driver

  class my_agent extends uvm_agent;
    `uvm_component_utils(my_agent)

    my_sequencer sqr;
    my_driver drv;

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      sqr = my_sequencer::type_id::create(
        .name("sqr"),
        .parent(this)
      );
      drv = my_driver::type_id::create(
        .name("drv"),
        .parent(this)
      );
    endfunction : build_phase

    function void connect_phase(uvm_phase phase);
      my_driver d;
      my_sequencer s;
      super.connect_phase(phase);
      d = drv;
      s = sqr;
      d.seq_item_port.connect(
        .provider(s.seq_item_export)
      );
    endfunction : connect_phase
  endclass : my_agent

  class my_env extends uvm_env;
    `uvm_component_utils(my_env)

    my_agent agt;

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      agt = my_agent::type_id::create(
        .name("agt"),
        .parent(this)
      );
    endfunction : build_phase
  endclass : my_env

  class seq_test extends uvm_test;
    `uvm_component_utils(seq_test)

    my_env env;

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env = my_env::type_id::create(
        .name("env"),
        .parent(this)
      );
    endfunction : build_phase

    function void end_of_elaboration_phase(uvm_phase phase);
      super.end_of_elaboration_phase(phase);
      uvm_top.print_topology();
    endfunction : end_of_elaboration_phase

    task run_phase(uvm_phase phase);
      my_seq seq;
      my_env e;
      my_agent a;
      my_sequencer s;
      super.run_phase(phase);
      phase.raise_objection(
        .obj(this)
      );
      seq = my_seq::type_id::create(
        .name("seq")
      );
      e = env;
      a = e.agt;
      s = a.sqr;
      seq.start(
        .sequencer(s)
      );
      `uvm_info("SEQ_T", "sequence finished", UVM_LOW)
      phase.drop_objection(
        .obj(this)
      );
    endtask : run_phase
  endclass : seq_test
endpackage : sequence_test_pkg

module t_sequence;
  import ivl_uvm_pkg::*;
  import sequence_test_pkg::*;

  initial begin
    uvm_top.finish_on_completion = 0;
    run_test(
      .test_name("seq_test")
    );
  end
endmodule : t_sequence
