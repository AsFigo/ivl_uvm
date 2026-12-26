// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_seq_item_pull_port.sv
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
// A uvm_driver takes items from a uvm_sequencer through its seq_item_port, a
// uvm_seq_item_pull_port, with every call the port offers: has_do_available
// and try_next_item with nothing to do, get_next_item with item_done, peek and
// get, try_next_item polled until an item arrives, and has_do_available polled
// before get_next_item. A sequence of four items, with pauses between them,
// supplies the items. The topology printed at the end of elaboration shows the
// port and the export. Prints PASS or FAIL per check and a final summary line.
package pull_port_test_pkg;
  import ivl_uvm_pkg::*;

  // What the driver saw, in the order it happened.
  string log_idle;
  string log_get_next;
  string log_peek_get;
  string log_try_poll;
  string log_avail_poll;

  string port_type;
  string port_path;
  string export_type;
  string export_path;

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

    task send_item(
      int v
    );
      my_item it;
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
    endtask : send_item

    task body();
      this.send_item(
        .v(1)
      );
      this.send_item(
        .v(2)
      );
      #7;
      this.send_item(
        .v(3)
      );
      #5;
      this.send_item(
        .v(4)
      );
    endtask : body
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
      my_item it2;
      my_item it3;
      int n_poll;
      super.run_phase(phase);

      // nothing to do yet
      log_idle = $sformatf("avail=%0d", seq_item_port.has_do_available());
      seq_item_port.try_next_item(
        .t(it)
      );
      log_idle = {log_idle, (it == null) ? " try=null" : " try=item"};

      #20;

      // item 1: get_next_item and item_done
      seq_item_port.get_next_item(
        .t(it)
      );
      log_get_next = $sformatf("val=%0d at %0d", it.val, $time);
      seq_item_port.item_done();

      // item 2: peek twice, then get; it is the same object each time
      seq_item_port.peek(
        .t(it)
      );
      seq_item_port.peek(
        .t(it2)
      );
      seq_item_port.get(
        .t(it3)
      );
      log_peek_get = $sformatf("peek=%0d same=%0d get=%0d same=%0d",
                               it.val, (it == it2), it3.val, (it == it3));

      // item 3: try_next_item polled once per time unit
      n_poll = 0;
      it = null;
      while (it == null) begin
        seq_item_port.try_next_item(
          .t(it)
        );
        if (it == null) begin
          n_poll++;
          #1;
        end
      end
      log_try_poll = $sformatf("val=%0d after %0d empty polls at %0d",
                               it.val, n_poll, $time);
      seq_item_port.item_done();

      // item 4: has_do_available polled, then get_next_item
      // (has_do_available only looks, so wait until the sequences of this time
      // step have run before each look)
      n_poll = 0;
      uvm_wait_for_nba_region();
      while (seq_item_port.has_do_available() == 0) begin
        n_poll++;
        #1;
        uvm_wait_for_nba_region();
      end
      seq_item_port.get_next_item(
        .t(it)
      );
      log_avail_poll = $sformatf("val=%0d after %0d polls at %0d",
                                 it.val, n_poll, $time);
      seq_item_port.item_done();
    endtask : run_phase
  endclass : my_driver

  class pull_test extends uvm_test;
    `uvm_component_utils(pull_test)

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
      port_type = d.seq_item_port.get_type_name();
      port_path = d.seq_item_port.get_full_name();
      export_type = s.seq_item_export.get_type_name();
      export_path = s.seq_item_export.get_full_name();
    endfunction : connect_phase

    function void end_of_elaboration_phase(uvm_phase phase);
      super.end_of_elaboration_phase(phase);
      uvm_top.print_topology();
    endfunction : end_of_elaboration_phase

    task run_phase(uvm_phase phase);
      my_seq seq;
      my_sequencer s;
      super.run_phase(phase);
      phase.raise_objection(
        .obj(this)
      );
      #10;
      seq = my_seq::type_id::create(
        .name("seq")
      );
      s = sqr;
      seq.start(
        .sequencer(s)
      );
      #5;
      phase.drop_objection(
        .obj(this)
      );
    endtask : run_phase
  endclass : pull_test
endpackage : pull_port_test_pkg

module t_seq_item_pull_port;
  import ivl_uvm_pkg::*;
  import pull_port_test_pkg::*;

  int n_fail;
  int n_chk;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("PULL",
                $sformatf("PASS  %-30s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("PULL",
                 $sformatf("FAIL  %-30s got='%s' expected='%s'", what, got, exp))
    end
  endfunction : chk_s

  initial begin
    uvm_top.finish_on_completion = 0;
    run_test(
      .test_name("pull_test")
    );

    chk_s(
      .what("idle driver"),
      .got(log_idle),
      .exp("avail=0 try=null")
    );
    chk_s(
      .what("get_next_item"),
      .got(log_get_next),
      .exp("val=1 at 20")
    );
    chk_s(
      .what("peek then get"),
      .got(log_peek_get),
      .exp("peek=2 same=1 get=2 same=1")
    );
    chk_s(
      .what("try_next_item polled"),
      .got(log_try_poll),
      .exp("val=3 after 7 empty polls at 27")
    );
    chk_s(
      .what("has_do_available polled"),
      .got(log_avail_poll),
      .exp("val=4 after 5 polls at 32")
    );
    chk_s(
      .what("port type name"),
      .got(port_type),
      .exp("uvm_seq_item_pull_port")
    );
    chk_s(
      .what("port full name"),
      .got(port_path),
      .exp("uvm_test_top.drv.seq_item_port")
    );
    chk_s(
      .what("export type name"),
      .got(export_type),
      .exp("uvm_seq_item_pull_imp")
    );
    chk_s(
      .what("export full name"),
      .got(export_path),
      .exp("uvm_test_top.sqr.seq_item_export")
    );

    `uvm_info("PULL",
              $sformatf("PULL: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
  end
endmodule : t_seq_item_pull_port
