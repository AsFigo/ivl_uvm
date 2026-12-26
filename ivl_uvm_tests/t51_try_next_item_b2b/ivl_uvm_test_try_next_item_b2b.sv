// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_try_next_item_b2b.sv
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
// A driver that polls with try_next_item and calls item_done, while a
// sequence sends five items without delay, finds every item with no idle
// poll between them. The scoreboard also uses `uvm_analysis_imp_decl to take
// two analysis streams. Prints PASS or FAIL per check and a final summary
// line.
package try_b2b_test_pkg;
  import ivl_uvm_pkg::*;

  `uvm_analysis_imp_decl(_exp)
  `uvm_analysis_imp_decl(_act)

  int n_pass;
  int n_fail;
  string log;
  int idle_after_first;
  int seen_first;
  int n_items;
  int n_exp;
  int n_act;

  class my_tr extends uvm_sequence_item;
    `uvm_object_utils(my_tr)
    int v;
    function new(string name = "my_tr");
      super.new(name);
    endfunction
  endclass

  class my_seq extends uvm_sequence #(my_tr);
    `uvm_object_utils(my_seq)
    function new(string name = "my_seq");
      super.new(name);
    endfunction
    task body();
      my_tr t;
      for (int i = 0; i < 5; i++) begin
        t = my_tr::type_id::create("t");
        start_item(t);
        t.v = i;
        finish_item(t);
      end
    endtask
  endclass

  class my_drv extends uvm_driver #(my_tr);
    `uvm_component_utils(my_drv)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
      my_tr t;
      #1;
      forever begin
        seq_item_port.try_next_item(t);
        if (t == null) begin
          if (seen_first == 1 && n_items < 5) idle_after_first++;
          #1;
        end
        else begin
          seen_first = 1;
          n_items++;
          log = {log, $sformatf(" v%0d", t.v)};
          seq_item_port.item_done();
        end
      end
    endtask
  endclass

  class sb extends uvm_scoreboard;
    `uvm_component_utils(sb)
    uvm_analysis_imp_exp #(my_tr, sb) exp_imp;
    uvm_analysis_imp_act #(my_tr, sb) act_imp;
    function new(string name, uvm_component parent);
      super.new(name, parent);
      exp_imp = new("exp_imp", this);
      act_imp = new("act_imp", this);
    endfunction
    function void write_exp(my_tr t);
      n_exp++;
    endfunction
    function void write_act(my_tr t);
      n_act++;
    endfunction
  endclass

  class tst extends uvm_test;
    `uvm_component_utils(tst)
    uvm_sequencer #(my_tr) sq;
    my_drv d;
    sb sc;
    uvm_analysis_port #(my_tr) a_exp;
    uvm_analysis_port #(my_tr) a_act;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      sq = uvm_sequencer #(my_tr)::type_id::create("sq", this);
      d = my_drv::type_id::create("d", this);
      sc = sb::type_id::create("sc", this);
      a_exp = new("a_exp", this);
      a_act = new("a_act", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      my_drv dh; uvm_sequencer #(my_tr) sqh; sb sch;
      dh = d; sqh = sq; sch = sc;
      dh.seq_item_port.connect(sqh.seq_item_export);
      a_exp.connect(sch.exp_imp);
      a_act.connect(sch.act_imp);
    endfunction

    task run_phase(uvm_phase phase);
      my_seq q;
      my_tr t;
      uvm_sequencer #(my_tr) sqh;
      phase.raise_objection(this);
      sqh = sq;
      #3;
      q = my_seq::type_id::create("q");
      q.start(sqh);
      #2;
      t = new("t");
      a_exp.write(t); a_exp.write(t); a_act.write(t);
      if (log == " v0 v1 v2 v3 v4") begin n_pass++; $display("PASS: items in order: %s", log); end
      else begin n_fail++; $display("FAIL: items '%s'", log); end
      if (idle_after_first == 0) begin n_pass++; $display("PASS: no idle poll between the five items"); end
      else begin n_fail++; $display("FAIL: %0d idle polls between items", idle_after_first); end
      if (n_exp == 2 && n_act == 1) begin n_pass++; $display("PASS: imp_decl routes write_exp and write_act"); end
      else begin n_fail++; $display("FAIL: exp=%0d act=%0d", n_exp, n_act); end
      $display("try_next_item_b2b: %0d passed, %0d failed", n_pass, n_fail);
      phase.drop_objection(this);
    endtask
  endclass
endpackage

module t_try_b2b;
  import ivl_uvm_pkg::*;
  import try_b2b_test_pkg::*;
  initial begin
    uvm_top.finish_on_completion = 0;
    run_test("tst");
  end
endmodule
