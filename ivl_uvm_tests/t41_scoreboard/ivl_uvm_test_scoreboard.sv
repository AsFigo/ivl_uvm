// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_scoreboard.sv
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
// Test of uvm_scoreboard: the type name, and a scoreboard inside an env built
// through run_test. The test hands value pairs to the scoreboard by a method
// call during the run phase; the scoreboard counts matches and mismatches and
// looks at them in check_phase and report_phase. Prints PASS or FAIL per
// check and a final summary line.
package scoreboard_pkg;
  import ivl_uvm_pkg::*;

  // Has no factory macro, so it reports the type name of uvm_scoreboard.
  class default_scoreboard extends uvm_scoreboard;
    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new
  endclass : default_scoreboard

  class my_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(my_scoreboard)

    int n_match;
    int n_mismatch;
    int checked_total;
    string tr_phase;

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new

    function void compare_value(
      int exp,
      int got
    );
      if (got == exp) begin
        n_match++;
      end
      else begin
        n_mismatch++;
      end
    endfunction : compare_value

    function void check_phase(uvm_phase phase);
      super.check_phase(phase);
      checked_total = n_match + n_mismatch;
      tr_phase = {tr_phase, "check "};
    endfunction : check_phase

    function void report_phase(uvm_phase phase);
      super.report_phase(phase);
      tr_phase = {tr_phase, "report "};
    endfunction : report_phase
  endclass : my_scoreboard

  // The scoreboard and env built by the test, kept for the checks.
  my_scoreboard built_sb;
  uvm_component built_env;

  class sb_env extends uvm_env;
    `uvm_component_utils(sb_env)

    my_scoreboard sb;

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
      sb = my_scoreboard::type_id::create(
        .name("sb"),
        .parent(this)
      );
      built_sb = sb;
    endfunction : build_phase
  endclass : sb_env

  class sb_test extends uvm_test;
    `uvm_component_utils(sb_test)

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
      sb_env e;
      super.build_phase(phase);
      e = sb_env::type_id::create(
        .name("env"),
        .parent(this)
      );
      built_env = e;
    endfunction : build_phase

    task run_phase(uvm_phase phase);
      my_scoreboard s;
      super.run_phase(phase);
      phase.raise_objection(
        .obj(this)
      );
      s = built_sb;
      #10;
      s.compare_value(
        .exp(17),
        .got(17)
      );
      #10;
      s.compare_value(
        .exp(34),
        .got(34)
      );
      #10;
      s.compare_value(
        .exp(51),
        .got(50)
      );
      phase.drop_objection(
        .obj(this)
      );
    endtask : run_phase
  endclass : sb_test
endpackage : scoreboard_pkg

module t_scoreboard;
  import ivl_uvm_pkg::*;
  import scoreboard_pkg::*;

  int n_fail;
  int n_chk;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("SCOREBOARD",
                $sformatf("PASS  %-28s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("SCOREBOARD",
                 $sformatf("FAIL  %-28s got='%s' expected='%s'", what, got, exp))
    end
  endfunction : chk_s

  function void chk_i(
    string what,
    int got,
    int exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("SCOREBOARD",
                $sformatf("PASS  %-28s got=%0d", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("SCOREBOARD",
                 $sformatf("FAIL  %-28s got=%0d expected=%0d", what, got, exp))
    end
  endfunction : chk_i

  default_scoreboard d_sb;
  my_scoreboard m_sb;
  uvm_scoreboard as_sb;
  uvm_component as_comp;
  uvm_component by_name;
  string nm;

  initial begin
    d_sb = new(
      .name("dflt"),
      .parent(null)
    );
    nm = d_sb.get_type_name();
    chk_s(
      .what("uvm_scoreboard type name"),
      .got(nm),
      .exp("uvm_scoreboard")
    );
    chk_i(
      .what("null parent is uvm_top"),
      .got(d_sb.get_parent() == uvm_top),
      .exp(1)
    );
    as_comp = d_sb;
    chk_i(
      .what("component casts to sb"),
      .got($cast(as_sb, as_comp)),
      .exp(1)
    );

    uvm_top.finish_on_completion = 0;

    run_test(
      .test_name("sb_test")
    );

    m_sb = built_sb;
    nm = m_sb.get_full_name();
    chk_s(
      .what("scoreboard full name"),
      .got(nm),
      .exp("uvm_test_top.env.sb")
    );
    nm = m_sb.get_type_name();
    chk_s(
      .what("scoreboard type name"),
      .got(nm),
      .exp("my_scoreboard")
    );
    chk_i(
      .what("scoreboard parent is env"),
      .got(m_sb.get_parent() == built_env),
      .exp(1)
    );
    chk_i(
      .what("matches"),
      .got(m_sb.n_match),
      .exp(2)
    );
    chk_i(
      .what("mismatches"),
      .got(m_sb.n_mismatch),
      .exp(1)
    );
    chk_i(
      .what("total seen in check_phase"),
      .got(m_sb.checked_total),
      .exp(3)
    );
    nm = m_sb.tr_phase;
    chk_s(
      .what("check before report"),
      .got(nm),
      .exp("check report ")
    );

    // by type name through the factory
    by_name = factory.create_component_by_name(
      .requested_type_name("my_scoreboard"),
      .name("by_name"),
      .parent(null)
    );
    chk_i(
      .what("by name is a uvm_scoreboard"),
      .got($cast(as_sb, by_name)),
      .exp(1)
    );

    `uvm_info("SCOREBOARD",
              $sformatf("SCOREBOARD: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
  end
endmodule : t_scoreboard
