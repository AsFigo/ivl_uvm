// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_sequence_methods.sv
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
// The methods of sequences and sequencers beyond the basic item flow: the
// order of the sequence hooks with a parent and a child sequence, sequence
// state and priority, create_item, the item methods called from body,
// execute_item, get and peek on a sequencer, and the get_next_item flags.
// Prints PASS or FAIL per check and a final summary line.
package sequence_methods_pkg;
  import ivl_uvm_pkg::*;

  // The hooks of the sequences, in the order they were called.
  string tr;

  int sum_driven;
  int n_driven;
  int n_flags_set;
  int n_flags_clear;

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

  // The sequencer of the driver, for the driver to look at its flags.
  my_sequencer drv_sqr;

  // Records every hook. With a child it starts the child, else it sends one
  // item with the value v.
  class trace_seq extends uvm_sequence #(my_item);
    `uvm_object_utils(trace_seq)

    trace_seq child;
    int v;
    int state_in_body;
    int pri_in_body;

    function new(
      string name = "trace_seq"
    );
      super.new(
        .name(name)
      );
    endfunction : new

    function void note(string what);
      tr = {tr, this.get_name(), ".", what, " "};
    endfunction : note

    task pre_start();
      this.note(
        .what("pre_start")
      );
    endtask : pre_start

    task pre_body();
      this.note(
        .what("pre_body")
      );
    endtask : pre_body

    task pre_do(bit is_item);
      this.note(
        .what($sformatf("pre_do:%0d", is_item))
      );
    endtask : pre_do

    function void mid_do(uvm_sequence_item this_item);
      this.note(
        .what("mid_do")
      );
    endfunction : mid_do

    function void post_do(uvm_sequence_item this_item);
      this.note(
        .what("post_do")
      );
    endfunction : post_do

    task post_body();
      this.note(
        .what("post_body")
      );
    endtask : post_body

    task post_start();
      this.note(
        .what("post_start")
      );
    endtask : post_start

    task body();
      trace_seq c;
      my_item it;
      uvm_sequencer_base s;
      this.note(
        .what("body")
      );
      state_in_body = this.get_sequence_state();
      pri_in_body = this.get_priority();
      c = child;
      if (c != null) begin
        s = this.get_sequencer();
        c.start(
          .sequencer(s),
          .parent_sequence(this),
          .call_pre_post(0)
        );
      end
      else begin
        it = my_item::type_id::create(
          .name("it")
        );
        this.start_item(
          .item(it)
        );
        it.val = v;
        this.finish_item(
          .item(it)
        );
      end
    endtask : body
  endclass : trace_seq

  // Builds its item with create_item and sends it with wait_for_grant,
  // send_request and wait_for_item_done.
  class manual_seq extends uvm_sequence #(my_item);
    `uvm_object_utils(manual_seq)

    function new(
      string name = "manual_seq"
    );
      super.new(
        .name(name)
      );
    endfunction : new

    task body();
      uvm_sequence_item made;
      uvm_sequencer_base s;
      my_item it;
      s = this.get_sequencer();
      made = this.create_item(
        .type_var(my_item::get_type()),
        .l_sequencer(s),
        .name("made")
      );
      if ($cast(it, made)) begin
        it.val = 7;
        this.wait_for_grant();
        this.send_request(
          .request(it)
        );
        this.wait_for_item_done();
      end
    endtask : body
  endclass : manual_seq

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
      my_sequencer s;
      super.run_phase(phase);
      forever begin
        seq_item_port.get_next_item(
          .t(req)
        );
        it = req;
        s = drv_sqr;
        if (s.sequence_item_requested && s.get_next_item_called) begin
          n_flags_set++;
        end
        sum_driven = sum_driven + it.val;
        n_driven++;
        #10;
        seq_item_port.item_done();
        if (!s.sequence_item_requested && !s.get_next_item_called) begin
          n_flags_clear++;
        end
      end
    endtask : run_phase
  endclass : my_driver

  class methods_test extends uvm_test;
    `uvm_component_utils(methods_test)

    my_sequencer sqr;
    // not connected to a driver: the test takes the items with peek and get
    my_sequencer sqr2;
    uvm_virtual_sequencer vsqr;
    my_driver drv;

    string tr_one;
    string tr_nested;
    int state_before;
    int state_in_body;
    int state_after;
    int pri_default;
    int pri_given;
    int pri_child;
    int n_is_item;
    int n_is_child;
    int n_handler;
    int arb_got;
    int num_sent;
    string vsqr_type;
    int n_same_peeked;
    int n_sent_done;
    int requested_after_get;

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
      sqr2 = my_sequencer::type_id::create(
        .name("sqr2"),
        .parent(this)
      );
      vsqr = new(
        .name("vsqr"),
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
      drv_sqr = sqr;
      d.seq_item_port.connect(
        .provider(s.seq_item_export)
      );
    endfunction : connect_phase

    task run_phase(uvm_phase phase);
      trace_seq s1;
      trace_seq p;
      trace_seq c;
      manual_seq m;
      my_sequencer s;
      my_sequencer s2;
      uvm_virtual_sequencer vs;
      my_item ex;
      my_item pk;
      super.run_phase(phase);
      phase.raise_objection(
        .obj(this)
      );
      s = sqr;
      s2 = sqr2;
      vs = vsqr;

      // one sequence with one item
      s1 = trace_seq::type_id::create(
        .name("s1")
      );
      s1.v = 1;
      state_before = s1.get_sequence_state();
      s1.start(
        .sequencer(s)
      );
      tr_one = tr;
      state_in_body = s1.state_in_body;
      state_after = s1.get_sequence_state();
      pri_default = s1.pri_in_body;
      s1.print();

      // a parent sequence that starts a child
      tr = "";
      p = trace_seq::type_id::create(
        .name("p")
      );
      c = trace_seq::type_id::create(
        .name("c")
      );
      c.v = 2;
      p.child = c;
      p.start(
        .sequencer(s),
        .this_priority(200)
      );
      tr_nested = tr;
      pri_given = p.pri_in_body;
      pri_child = c.pri_in_body;
      if (s.is_child(.parent(p), .child(c))) begin
        n_is_child++;
      end
      if (!s.is_child(.parent(c), .child(p))) begin
        n_is_child++;
      end

      // the item methods called by the sequence itself
      m = manual_seq::type_id::create(
        .name("m")
      );
      m.start(
        .sequencer(s)
      );

      // one item without a user sequence
      ex = my_item::type_id::create(
        .name("ex")
      );
      ex.val = 9;
      s.execute_item(
        .item(ex)
      );
      num_sent = s.get_num_reqs_sent();

      if (ex.is_item()) begin
        n_is_item++;
      end
      if (!s1.is_item()) begin
        n_is_item++;
      end
      s1.use_response_handler(
        .enable(1)
      );
      if (s1.get_use_response_handler()) begin
        n_handler++;
      end
      s.set_arbitration(
        .val(SEQ_ARB_RANDOM)
      );
      arb_got = s.get_arbitration();
      vsqr_type = vs.get_type_name();

      // peek leaves the item, get takes it and completes it
      fork
        begin
          my_item e2;
          e2 = my_item::type_id::create(
            .name("e2")
          );
          pk = e2;
          s2.execute_item(
            .item(e2)
          );
          n_sent_done++;
        end
        begin
          my_item a;
          my_item b;
          my_item g;
          s2.peek(
            .t(a)
          );
          s2.peek(
            .t(b)
          );
          s2.get(
            .t(g)
          );
          if ((a == pk) && (b == pk) && (g == pk)) begin
            n_same_peeked++;
          end
          requested_after_get = s2.sequence_item_requested;
        end
      join
      phase.drop_objection(
        .obj(this)
      );
    endtask : run_phase
  endclass : methods_test
endpackage : sequence_methods_pkg

module t_sequence_methods;
  import ivl_uvm_pkg::*;
  import sequence_methods_pkg::*;

  int n_fail;
  int n_chk;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("SEQM",
                $sformatf("PASS  %-30s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("SEQM",
                 $sformatf("FAIL  %-30s got='%s' expected='%s'", what, got, exp))
    end
  endfunction : chk_s

  function void chk_i(
    string what,
    int got,
    int exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("SEQM",
                $sformatf("PASS  %-30s got=%0d", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("SEQM",
                 $sformatf("FAIL  %-30s got=%0d expected=%0d", what, got, exp))
    end
  endfunction : chk_i

  methods_test t;

  initial begin
    uvm_top.finish_on_completion = 0;
    run_test(
      .test_name("methods_test")
    );
    if (!$cast(t, uvm_top.find(.comp_match("uvm_test_top")))) begin
      `uvm_error("SEQM", "FAIL  the test component was not found")
    end

    chk_s(
      .what("hooks of one sequence"),
      .got(t.tr_one),
      .exp({"s1.pre_start s1.pre_body s1.body s1.pre_do:1 s1.mid_do ",
            "s1.post_do s1.post_body s1.post_start "})
    );
    chk_s(
      .what("hooks with a child"),
      .got(t.tr_nested),
      .exp({"p.pre_start p.pre_body p.body c.pre_start p.pre_do:0 p.mid_do ",
            "c.body c.pre_do:1 c.mid_do c.post_do p.post_do c.post_start ",
            "p.post_body p.post_start "})
    );
    chk_i(
      .what("state before start"),
      .got(t.state_before),
      .exp(CREATED)
    );
    chk_i(
      .what("state in body"),
      .got(t.state_in_body),
      .exp(BODY)
    );
    chk_i(
      .what("state after start"),
      .got(t.state_after),
      .exp(FINISHED)
    );
    chk_i(
      .what("default priority"),
      .got(t.pri_default),
      .exp(100)
    );
    chk_i(
      .what("priority given to start"),
      .got(t.pri_given),
      .exp(200)
    );
    chk_i(
      .what("child takes parent priority"),
      .got(t.pri_child),
      .exp(200)
    );
    chk_i(
      .what("is_child both ways"),
      .got(t.n_is_child),
      .exp(2)
    );
    chk_i(
      .what("items driven"),
      .got(n_driven),
      .exp(4)
    );
    chk_i(
      .what("sum of driven values"),
      .got(sum_driven),
      .exp(19)
    );
    chk_i(
      .what("flags set by get_next_item"),
      .got(n_flags_set),
      .exp(4)
    );
    chk_i(
      .what("flags cleared by item_done"),
      .got(n_flags_clear),
      .exp(4)
    );
    chk_i(
      .what("requests sent"),
      .got(t.num_sent),
      .exp(4)
    );
    chk_i(
      .what("is_item"),
      .got(t.n_is_item),
      .exp(2)
    );
    chk_i(
      .what("response handler setting"),
      .got(t.n_handler),
      .exp(1)
    );
    chk_i(
      .what("arbitration setting"),
      .got(t.arb_got),
      .exp(SEQ_ARB_RANDOM)
    );
    chk_s(
      .what("virtual sequencer type"),
      .got(t.vsqr_type),
      .exp("uvm_sequencer")
    );
    chk_i(
      .what("peek and get give the item"),
      .got(t.n_same_peeked),
      .exp(1)
    );
    chk_i(
      .what("get completes the item"),
      .got(t.n_sent_done),
      .exp(1)
    );
    chk_i(
      .what("no request left after get"),
      .got(t.requested_after_get),
      .exp(0)
    );

    `uvm_info("SEQM",
              $sformatf("SEQM: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
  end
endmodule : t_sequence_methods
