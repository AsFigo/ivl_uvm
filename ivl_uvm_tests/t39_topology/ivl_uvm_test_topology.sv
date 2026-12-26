// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_topology.sv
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
// Topology of a small testbench: a test with an env that has two agents.
// agt0 is active (a driver and a monitor) and agt1 is passive (a monitor
// only). The test prints the topology at the end of elaboration; the printed
// tree is checked through the golden log. The names, types and active or
// passive setting are checked with uvm_top.find and find_all. Prints PASS or
// FAIL per check and a final summary line.
package topology_pkg;
  import ivl_uvm_pkg::*;

  // Dummy driver: only a place in the tree.
  class my_driver extends uvm_component;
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
  endclass : my_driver

  // Dummy monitor: only a place in the tree.
  class my_monitor extends uvm_component;
    `uvm_component_utils(my_monitor)

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new
  endclass : my_monitor

  class my_agent extends uvm_agent;
    `uvm_component_utils(my_agent)

    my_driver drv;
    my_monitor mon;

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
      if (this.get_is_active() == UVM_ACTIVE) begin
        drv = my_driver::type_id::create(
          .name("drv"),
          .parent(this)
        );
      end
    endfunction : build_phase
  endclass : my_agent

  class top_env extends uvm_env;
    `uvm_component_utils(top_env)

    my_agent agt0;
    my_agent agt1;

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
      my_agent a;
      super.build_phase(phase);
      agt0 = my_agent::type_id::create(
        .name("agt0"),
        .parent(this)
      );
      a = my_agent::type_id::create(
        .name("agt1"),
        .parent(this)
      );
      // set before the agent's own build_phase runs
      a.is_active = UVM_PASSIVE;
      agt1 = a;
    endfunction : build_phase
  endclass : top_env

  class topo_test extends uvm_test;
    `uvm_component_utils(topo_test)

    top_env env;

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
      env = top_env::type_id::create(
        .name("env"),
        .parent(this)
      );
    endfunction : build_phase

    function void end_of_elaboration_phase(uvm_phase phase);
      super.end_of_elaboration_phase(phase);
      uvm_top.print_topology();
    endfunction : end_of_elaboration_phase
  endclass : topo_test
endpackage : topology_pkg

module t_topology;
  import ivl_uvm_pkg::*;
  import topology_pkg::*;

  int n_fail;
  int n_chk;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("TOPO",
                $sformatf("PASS  %-30s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("TOPO",
                 $sformatf("FAIL  %-30s got='%s' expected='%s'", what, got, exp))
    end
  endfunction : chk_s

  // The full names matching pattern, in name order, each followed by a blank.
  function string names_matching(string pattern);
    ivl_uvm_string_list #(uvm_component) hits;
    ivl_uvm_ll_node #(string, uvm_component) n;
    string s;
    s = "";
    hits = new;
    uvm_top.find_all(
      .comp_match(pattern),
      .comps(hits)
    );
    n = hits.first_node();
    while (n != null) begin
      s = {s, n.key, " "};
      n = n.next;
    end
    return s;
  endfunction : names_matching

  // The type name of the component with this full name.
  function string type_of(string path);
    uvm_component c;
    c = uvm_top.find(
      .comp_match(path)
    );
    if (c == null) begin
      return "<null>";
    end
    return c.get_type_name();
  endfunction : type_of

  // The active or passive setting of the agent with this full name.
  function string mode_of(string path);
    uvm_component c;
    uvm_agent a;
    c = uvm_top.find(
      .comp_match(path)
    );
    if (!$cast(a, c)) begin
      return "<not an agent>";
    end
    if (a.get_is_active() == UVM_ACTIVE) begin
      return "UVM_ACTIVE";
    end
    return "UVM_PASSIVE";
  endfunction : mode_of

  string got;

  initial begin
    uvm_top.finish_on_completion = 0;
    run_test(
      .test_name("topo_test")
    );

    got = names_matching(
      .pattern("uvm_test_top*")
    );
    chk_s(
      .what("all components"),
      .got(got),
      .exp({"uvm_test_top ",
            "uvm_test_top.env ",
            "uvm_test_top.env.agt0 ",
            "uvm_test_top.env.agt0.drv ",
            "uvm_test_top.env.agt0.mon ",
            "uvm_test_top.env.agt1 ",
            "uvm_test_top.env.agt1.mon "})
    );
    got = names_matching(
      .pattern("*.drv")
    );
    chk_s(
      .what("drivers"),
      .got(got),
      .exp("uvm_test_top.env.agt0.drv ")
    );
    got = names_matching(
      .pattern("*.mon")
    );
    chk_s(
      .what("monitors"),
      .got(got),
      .exp("uvm_test_top.env.agt0.mon uvm_test_top.env.agt1.mon ")
    );

    got = type_of(
      .path("uvm_test_top.env")
    );
    chk_s(
      .what("env type"),
      .got(got),
      .exp("top_env")
    );
    got = type_of(
      .path("uvm_test_top.env.agt0")
    );
    chk_s(
      .what("agt0 type"),
      .got(got),
      .exp("my_agent")
    );
    got = type_of(
      .path("uvm_test_top.env.agt1")
    );
    chk_s(
      .what("agt1 type"),
      .got(got),
      .exp("my_agent")
    );
    got = type_of(
      .path("uvm_test_top.env.agt0.drv")
    );
    chk_s(
      .what("agt0 driver type"),
      .got(got),
      .exp("my_driver")
    );
    got = type_of(
      .path("uvm_test_top.env.agt0.mon")
    );
    chk_s(
      .what("agt0 monitor type"),
      .got(got),
      .exp("my_monitor")
    );
    got = type_of(
      .path("uvm_test_top.env.agt1.mon")
    );
    chk_s(
      .what("agt1 monitor type"),
      .got(got),
      .exp("my_monitor")
    );

    got = mode_of(
      .path("uvm_test_top.env.agt0")
    );
    chk_s(
      .what("agt0 mode"),
      .got(got),
      .exp("UVM_ACTIVE")
    );
    got = mode_of(
      .path("uvm_test_top.env.agt1")
    );
    chk_s(
      .what("agt1 mode"),
      .got(got),
      .exp("UVM_PASSIVE")
    );

    `uvm_info("TOPO",
              $sformatf("TOPO: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
  end
endmodule : t_topology
