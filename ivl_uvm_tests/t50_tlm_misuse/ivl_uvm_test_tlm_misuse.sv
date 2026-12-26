// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_tlm_misuse.sv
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
// Misuse of the TLM connections is reported, not ignored: connecting an
// analysis port to null or to itself, an export to a port, anything to an
// analysis imp, a second seq_item_port.connect, a provider of other item
// types, an analysis port of another transaction type, an analysis export that
// reaches no imp, and a try_next_item that is blocked by a slow sequence. Each report is an error, so the
// run ends with UVM_ERROR counts (the expected failure in
// expected_fail.list). A connection made twice is accepted silently, one made
// after end_of_elaboration is a warning and ignored (as in the BCL). Checks
// that the first connection still works afterwards, that an imp reached by
// two paths and by a loop of ports gets one write, and that the writes go in
// the order of the imp full names. Prints PASS or FAIL per check and a final
// summary line.
package tlm_misuse_test_pkg;
  import ivl_uvm_pkg::*;

  int n_pass;
  int n_fail;
  int got;
  int got_s;
  int got_a0;
  string first_tag;

  class my_tr extends uvm_sequence_item;
    `uvm_object_utils(my_tr)
    function new(string name = "my_tr");
      super.new(name);
    endfunction
  endclass

  class other_tr extends uvm_sequence_item;
    `uvm_object_utils(other_tr)
    function new(string name = "other_tr");
      super.new(name);
    endfunction
  endclass

  class sub extends uvm_subscriber #(my_tr);
    `uvm_component_utils(sub)
    string tag;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void write(my_tr t);
      got++;
      if (tag == "s") got_s++; else got_a0++;
      if (got == 1) first_tag = tag;
    endfunction
  endclass

  // takes the sequencer and sends its item only after a delay
  class slow_seq extends uvm_sequence #(my_tr);
    `uvm_object_utils(slow_seq)
    function new(string name = "slow_seq");
      super.new(name);
    endfunction
    task body();
      my_tr t;
      t = my_tr::type_id::create("t");
      start_item(t);
      #5;
      finish_item(t);
    endtask
  endclass

  // runs the slow sequence in parallel with the test (fork/join_none in a class
  // task stops vvp, so a component does it)
  class starter extends uvm_component;
    `uvm_component_utils(starter)
    uvm_sequencer #(my_tr) target;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
      slow_seq q;
      q = slow_seq::type_id::create("q");
      #0;
      q.start(target);
    endtask
  endclass

  class tst extends uvm_test;
    `uvm_component_utils(tst)
    uvm_analysis_port #(my_tr) ap;
    sub s;
    uvm_sequencer #(my_tr) sq;
    uvm_sequencer #(other_tr) sq_other;
    uvm_seq_item_pull_port #(my_tr, my_tr) pp;
    uvm_analysis_port #(my_tr) ap2;
    uvm_analysis_port #(other_tr) ap_other;
    uvm_analysis_export #(my_tr) ex;
    uvm_analysis_export #(my_tr) ex_lone;
    sub s2;
    starter st;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      ap = new("ap", this);
      s = sub::type_id::create("s", this);
      s.tag = "s";
      sq = uvm_sequencer #(my_tr)::type_id::create("sq", this);
      sq_other = uvm_sequencer #(other_tr)::type_id::create("sq_other", this);
      pp = new("pp", this);
      ap2 = new("ap2", this);
      ap_other = new("ap_other", this);
      st = starter::type_id::create("st", this);
      ex = new("ex", this);
      ex_lone = new("ex_lone", this);
      s2 = sub::type_id::create("a0", this);
      s2.tag = "a0";
    endfunction

    function void connect_phase(uvm_phase phase);
      uvm_sequencer #(my_tr) sqh;
      sub sh;
      sub sh2;
      sqh = sq; sh = s; sh2 = s2;
      st.target = sqh;
      ap.connect(sh.analysis_export);
      ap.connect(null);                     // error 1
      ap.connect(ap);                       // error 2
      ap.connect(sh.analysis_export);       // twice: accepted, no error
      sh.analysis_export.connect(ap);       // error 3 (imp)
      ex.connect(sh.analysis_export);       // diamond: ap reaches s twice
      ap.connect(ex);
      ex.connect(ap);                       // error 4 (export to port)
      ap.connect(ap2);                      // a loop of ports
      ap2.connect(ap);
      ap2.connect(sh2.analysis_export);     // a0 sorts before s
      ap.connect(ap_other);                 // error 5 (other transaction type)
      pp.connect(sqh.seq_item_export);
      pp.connect(sqh.seq_item_export);      // error 6 (second connect)
      pp.connect(null);                     // error 7
      // ex_lone reaches no imp: error 8 at end_of_elaboration
    endfunction

    task run_phase(uvm_phase phase);
      my_tr t;
      my_tr t2;
      uvm_sequencer #(other_tr) sqoh;
      sub sh2;
      phase.raise_objection(this);
      sqoh = sq_other;
      sh2 = s2;
      ap.connect(sh2.analysis_export);       // late: warning, ignored
      t = new("t");
      ap.write(t);
      if (got == 2 && got_s == 1 && got_a0 == 1 && ap.size() == 2 && ex_lone.size() == 0)
        begin n_pass++; $display("PASS: each imp written once, ex_lone reaches none"); end
      else begin n_fail++; $display("FAIL: got %0d writes (s %0d, a0 %0d), size %0d", got, got_s, got_a0, ap.size()); end
      if (first_tag == "a0")
        begin n_pass++; $display("PASS: writes in the order of the full names"); end
      else begin n_fail++; $display("FAIL: first write went to %s", first_tag); end
      // a sequence has the sequencer but sends its item 5 ns later: the driver's
      // try_next_item reports TRY_NEXT_BLOCKED (error 9) and returns null
      #1;
      pp.try_next_item(t2);
      if (t2 == null) begin n_pass++; $display("PASS: try_next_item returns null while a sequence is slow"); end
      else begin n_fail++; $display("FAIL: try_next_item returned an item"); end
      #10;
      begin
        uvm_seq_item_pull_port #(other_tr, other_tr) pp2;
        pp2 = new("pp2", this);
        pp2.connect(sqoh.seq_item_export);  // right types, no error
      end
      $display("tlm_misuse: %0d passed, %0d failed", n_pass, n_fail);
      phase.drop_objection(this);
    endtask
  endclass
endpackage

module t_tlm_misuse;
  import ivl_uvm_pkg::*;
  import tlm_misuse_test_pkg::*;
  initial begin
    uvm_top.finish_on_completion = 0;
    run_test("tst");
  end
endmodule
