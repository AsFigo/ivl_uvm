// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_analysis_port.sv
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
// A monitor broadcasts transactions through a uvm_analysis_port. Two
// subscribers receive them through their analysis_export, and a third one
// through a uvm_analysis_export in the test, which is connected after them.
// Checks that every subscriber gets every transaction, that the order is the
// order of the connections, that all of them get the same object, that a port
// with no connection does nothing, and the type names and paths of the
// connection points. The topology printed at the end of elaboration shows
// them. Prints PASS or FAIL per check and a final summary line.
package analysis_port_test_pkg;
  import ivl_uvm_pkg::*;

  // What the subscribers saw, in the order it happened.
  string log_all;
  string log_a;
  string log_b;
  string log_c;
  int n_same_object;

  string port_type;
  string port_path;
  string imp_type;
  string imp_path;
  string exp_type;
  string exp_path;
  int port_size;
  int lonely_size;

  class my_tr extends uvm_sequence_item;
    `uvm_object_utils(my_tr)

    int val;

    function new(
      string name = "my_tr"
    );
      super.new(
        .name(name)
      );
    endfunction : new
  endclass : my_tr

  // The last transaction sent, to see that every subscriber gets the object.
  my_tr last_sent;

  class my_sub extends uvm_subscriber #(my_tr);
    `uvm_component_utils(my_sub)

    string tag;

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new

    function void write(my_tr t);
      log_all = {log_all, $sformatf("%s%0d ", tag, t.val)};
      if (t == last_sent) begin
        n_same_object++;
      end
      if (tag == "A") begin
        log_a = {log_a, $sformatf("%0d ", t.val)};
      end
      else if (tag == "B") begin
        log_b = {log_b, $sformatf("%0d ", t.val)};
      end
      else begin
        log_c = {log_c, $sformatf("%0d ", t.val)};
      end
    endfunction : write
  endclass : my_sub

  class my_monitor extends uvm_monitor;
    `uvm_component_utils(my_monitor)

    uvm_analysis_port #(my_tr) ap;
    uvm_analysis_port #(my_tr) lonely_ap;

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
      ap = new("ap", this);
      lonely_ap = new("lonely_ap", this);
    endfunction : new

    // Sends one transaction on both ports.
    task send(
      int v
    );
      my_tr t;
      t = my_tr::type_id::create(
        .name("t")
      );
      t.val = v;
      last_sent = t;
      ap.write(t);
      lonely_ap.write(t);
    endtask : send
  endclass : my_monitor

  class ap_test extends uvm_test;
    `uvm_component_utils(ap_test)

    my_monitor mon;
    my_sub sub_a;
    my_sub sub_b;
    my_sub sub_c;
    uvm_analysis_export #(my_tr) exp;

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
      mon = my_monitor::type_id::create(
        .name("mon"),
        .parent(this)
      );
      sub_a = my_sub::type_id::create(
        .name("sub_a"),
        .parent(this)
      );
      sub_b = my_sub::type_id::create(
        .name("sub_b"),
        .parent(this)
      );
      sub_c = my_sub::type_id::create(
        .name("sub_c"),
        .parent(this)
      );
      sub_a.tag = "A";
      sub_b.tag = "B";
      sub_c.tag = "C";
      exp = new("exp", this);
    endfunction : build_phase

    function void connect_phase(uvm_phase phase);
      my_monitor m;
      my_sub a;
      my_sub b;
      my_sub c;
      super.connect_phase(phase);
      m = mon;
      a = sub_a;
      b = sub_b;
      c = sub_c;
      m.ap.connect(
        .provider(a.analysis_export)
      );
      m.ap.connect(
        .provider(b.analysis_export)
      );
      m.ap.connect(
        .provider(exp)
      );
      exp.connect(
        .provider(c.analysis_export)
      );
      port_type = m.ap.get_type_name();
      port_path = m.ap.get_full_name();
      imp_type = a.analysis_export.get_type_name();
      imp_path = a.analysis_export.get_full_name();
      exp_type = exp.get_type_name();
      exp_path = exp.get_full_name();
      port_size = m.ap.size();
      lonely_size = m.lonely_ap.size();
    endfunction : connect_phase

    function void end_of_elaboration_phase(uvm_phase phase);
      super.end_of_elaboration_phase(phase);
      uvm_top.print_topology();
    endfunction : end_of_elaboration_phase

    task run_phase(uvm_phase phase);
      my_monitor m;
      super.run_phase(phase);
      phase.raise_objection(
        .obj(this)
      );
      m = mon;
      m.send(
        .v(1)
      );
      #10;
      m.send(
        .v(2)
      );
      #10;
      m.send(
        .v(3)
      );
      phase.drop_objection(
        .obj(this)
      );
    endtask : run_phase
  endclass : ap_test
endpackage : analysis_port_test_pkg

module t_analysis_port;
  import ivl_uvm_pkg::*;
  import analysis_port_test_pkg::*;

  int n_fail;
  int n_chk;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("ANA",
                $sformatf("PASS  %-30s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("ANA",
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
      `uvm_info("ANA",
                $sformatf("PASS  %-30s got=%0d", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("ANA",
                 $sformatf("FAIL  %-30s got=%0d expected=%0d", what, got, exp))
    end
  endfunction : chk_i

  initial begin
    uvm_top.finish_on_completion = 0;
    run_test(
      .test_name("ap_test")
    );

    chk_s(
      .what("delivery order"),
      .got(log_all),
      .exp("A1 B1 C1 A2 B2 C2 A3 B3 C3 ")
    );
    chk_s(
      .what("subscriber A"),
      .got(log_a),
      .exp("1 2 3 ")
    );
    chk_s(
      .what("subscriber B"),
      .got(log_b),
      .exp("1 2 3 ")
    );
    chk_s(
      .what("subscriber C through the export"),
      .got(log_c),
      .exp("1 2 3 ")
    );
    chk_i(
      .what("every copy is the sent object"),
      .got(n_same_object),
      .exp(9)
    );
    chk_i(
      .what("connections of the port"),
      .got(port_size),
      .exp(3)
    );
    chk_i(
      .what("connections of the idle port"),
      .got(lonely_size),
      .exp(0)
    );
    chk_s(
      .what("port type name"),
      .got(port_type),
      .exp("uvm_analysis_port")
    );
    chk_s(
      .what("port full name"),
      .got(port_path),
      .exp("uvm_test_top.mon.ap")
    );
    chk_s(
      .what("imp type name"),
      .got(imp_type),
      .exp("uvm_analysis_imp")
    );
    chk_s(
      .what("imp full name"),
      .got(imp_path),
      .exp("uvm_test_top.sub_a.analysis_imp")
    );
    chk_s(
      .what("export type name"),
      .got(exp_type),
      .exp("uvm_analysis_export")
    );
    chk_s(
      .what("export full name"),
      .got(exp_path),
      .exp("uvm_test_top.exp")
    );

    `uvm_info("ANA",
              $sformatf("ANA: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
  end
endmodule : t_analysis_port
