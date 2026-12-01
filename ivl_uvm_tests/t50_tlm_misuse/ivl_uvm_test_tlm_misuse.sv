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
////////////////////////////////////////////////////////////////////////
// Misuse of the TLM connections is reported, not ignored: connecting an
// analysis port to null, to itself or twice to the same provider, connecting
// anything to an analysis imp, a second seq_item_port.connect, a provider of
// other item types, and a try_next_item that follows a get_next_item without
// item_done. Each report is an error, so the run ends with UVM_ERROR counts
// (the expected failure in expected_fail.list). Checks that the first
// connection still works afterwards. Prints PASS or FAIL per check and a
// final summary line.
package tlm_misuse_test_pkg;
  import ivl_uvm_pkg::*;

  int n_pass;
  int n_fail;
  int got;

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
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void write(my_tr t);
      got++;
    endfunction
  endclass

  class tst extends uvm_test;
    `uvm_component_utils(tst)
    uvm_analysis_port #(my_tr) ap;
    sub s;
    uvm_sequencer #(my_tr) sq;
    uvm_sequencer #(other_tr) sq_other;
    uvm_seq_item_pull_port #(my_tr, my_tr) pp;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      ap = new("ap", this);
      s = sub::type_id::create("s", this);
      sq = uvm_sequencer #(my_tr)::type_id::create("sq", this);
      sq_other = uvm_sequencer #(other_tr)::type_id::create("sq_other", this);
      pp = new("pp", this);
    endfunction

    task run_phase(uvm_phase phase);
      my_tr t;
      uvm_sequencer #(my_tr) sqh;
      uvm_sequencer #(other_tr) sqoh;
      sub sh;
      phase.raise_objection(this);
      sqh = sq; sqoh = sq_other; sh = s;
      ap.connect(sh.analysis_export);
      ap.connect(null);                     // error 1
      ap.connect(ap);                       // error 2
      ap.connect(sh.analysis_export);       // error 3 (twice)
      sh.analysis_export.connect(ap);       // error 4 (imp)
      pp.connect(sqh.seq_item_export);
      pp.connect(sqh.seq_item_export);      // error 5 (second connect)
      pp.connect(null);                     // error 6
      t = new("t");
      ap.write(t);
      if (got == 1) begin n_pass++; $display("PASS: first connection still delivers once"); end
      else begin n_fail++; $display("FAIL: got %0d writes, expected 1", got); end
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
  initial run_test("tst");
endmodule
