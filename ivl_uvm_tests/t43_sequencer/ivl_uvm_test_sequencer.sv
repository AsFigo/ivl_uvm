// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_sequencer.sv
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
// A uvm_driver takes items from a uvm_sequencer through its seq_item_port,
// which the test connects to the sequencer's seq_item_export. The driver has
// no handle to the sequencer. The test calls the sequence side of the
// sequencer directly: wait_for_grant, send_request and wait_for_item_done.
// First one sequence sends three items, then two sequences send one item each
// at the same time. The driver holds every item for 10 time units, so the
// times show who waited for whom. Prints PASS or FAIL per check and a final
// summary line.
package sequencer_test_pkg;
  import ivl_uvm_pkg::*;

  // Times at which the sender got a grant, the driver got an item and the
  // sender saw the item done.
  string tr_grant;
  string tr_recv;
  string tr_done;
  // Transaction ids of the items, in the order they finished.
  string tr_tid;

  string sqr_type;
  string sqr_path;

  int sum_driven;
  int n_same_object;
  int n_seq_id_ok;
  int n_sqr_ok;
  int n_ids_distinct;

  class my_item extends uvm_sequence_item;
    int val;
    int n_driven;

    function new(
      string name = "my_item"
    );
      super.new(
        .name(name)
      );
    endfunction : new
  endclass : my_item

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
      repeat (5) begin
        seq_item_port.get_next_item(
          .t(req)
        );
        // a local handle: the fields cannot be reached through req directly
        it = req;
        tr_recv = {tr_recv, $sformatf("%0d ", $time)};
        sum_driven = sum_driven + it.val;
        it.n_driven++;
        #10;
        seq_item_port.item_done();
      end
    endtask : run_phase
  endclass : my_driver

  class sqr_test extends uvm_test;
    `uvm_component_utils(sqr_test)

    uvm_sequencer #(my_item) sqr;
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
      sqr = new(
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
      uvm_sequencer #(my_item) s;
      super.connect_phase(phase);
      // local handles: Icarus cannot reach through two class handles
      d = drv;
      s = sqr;
      d.seq_item_port.connect(
        .provider(s.seq_item_export)
      );
    endfunction : connect_phase

    // Sends one item with the given value on behalf of seq_ptr and returns
    // once the driver is done with it.
    task send_one(
      uvm_sequence_base seq_ptr,
      int val
    );
      my_item item;
      uvm_sequencer_base got_sqr;
      uvm_sequencer_base exp_sqr;
      item = new(
        .name("item")
      );
      item.val = val;
      sqr.wait_for_grant(
        .sequence_ptr(seq_ptr)
      );
      tr_grant = {tr_grant, $sformatf("%0d ", $time)};
      sqr.send_request(
        .sequence_ptr(seq_ptr),
        .t(item)
      );
      sqr.wait_for_item_done(
        .sequence_ptr(seq_ptr),
        .transaction_id(item.get_transaction_id())
      );
      tr_done = {tr_done, $sformatf("%0d ", $time)};
      tr_tid = {tr_tid, $sformatf("%0d ", item.get_transaction_id())};
      if (item.n_driven == 1) begin
        n_same_object++;
      end
      if ((item.get_sequence_id() > 0) &&
          (item.get_sequence_id() == seq_ptr.get_sequence_id())) begin
        n_seq_id_ok++;
      end
      got_sqr = item.get_sequencer();
      exp_sqr = sqr;
      if (got_sqr == exp_sqr) begin
        n_sqr_ok++;
      end
    endtask : send_one

    task run_phase(uvm_phase phase);
      uvm_sequence_base s0;
      uvm_sequence_base sa;
      uvm_sequence_base sb;
      super.run_phase(phase);
      phase.raise_objection(
        .obj(this)
      );
      sqr_type = sqr.get_type_name();
      sqr_path = sqr.get_full_name();
      s0 = new(
        .name("s0")
      );
      sa = new(
        .name("sa")
      );
      sb = new(
        .name("sb")
      );
      // the driver is already waiting in get_next_item
      #5;
      for (int i = 1; i <= 3; i++) begin
        send_one(
          .seq_ptr(s0),
          .val(i)
        );
      end
      fork
        begin
          send_one(
            .seq_ptr(sa),
            .val(10)
          );
        end
        begin
          send_one(
            .seq_ptr(sb),
            .val(20)
          );
        end
      join
      if ((s0.get_sequence_id() != sa.get_sequence_id()) &&
          (s0.get_sequence_id() != sb.get_sequence_id()) &&
          (sa.get_sequence_id() != sb.get_sequence_id())) begin
        n_ids_distinct = 1;
      end
      phase.drop_objection(
        .obj(this)
      );
    endtask : run_phase
  endclass : sqr_test
endpackage : sequencer_test_pkg

module t_sequencer;
  import ivl_uvm_pkg::*;
  import sequencer_test_pkg::*;

  int n_fail;
  int n_chk;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("SQR",
                $sformatf("PASS  %-30s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("SQR",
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
      `uvm_info("SQR",
                $sformatf("PASS  %-30s got=%0d", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("SQR",
                 $sformatf("FAIL  %-30s got=%0d expected=%0d", what, got, exp))
    end
  endfunction : chk_i

  initial begin
    uvm_top.finish_on_completion = 0;
    run_test(
      .test_name("sqr_test")
    );

    chk_s(
      .what("sequencer type name"),
      .got(sqr_type),
      .exp("uvm_sequencer")
    );
    chk_s(
      .what("sequencer full name"),
      .got(sqr_path),
      .exp("uvm_test_top.sqr")
    );
    chk_s(
      .what("grant times"),
      .got(tr_grant),
      .exp("5 15 25 35 45 ")
    );
    chk_s(
      .what("item receive times"),
      .got(tr_recv),
      .exp("5 15 25 35 45 ")
    );
    chk_s(
      .what("item done times"),
      .got(tr_done),
      .exp("15 25 35 45 55 ")
    );
    chk_s(
      .what("transaction ids"),
      .got(tr_tid),
      .exp("1 2 3 1 1 ")
    );
    chk_i(
      .what("sum of driven values"),
      .got(sum_driven),
      .exp(36)
    );
    chk_i(
      .what("driver got the sent object"),
      .got(n_same_object),
      .exp(5)
    );
    chk_i(
      .what("item has its sequence id"),
      .got(n_seq_id_ok),
      .exp(5)
    );
    chk_i(
      .what("item knows its sequencer"),
      .got(n_sqr_ok),
      .exp(5)
    );
    chk_i(
      .what("sequence ids differ"),
      .got(n_ids_distinct),
      .exp(1)
    );

    `uvm_info("SQR",
              $sformatf("SQR: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
  end
endmodule : t_sequencer
