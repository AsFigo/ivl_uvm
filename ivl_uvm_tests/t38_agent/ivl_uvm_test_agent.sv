// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_agent.sv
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
// Test of uvm_agent: the active default, the type name, a passive setting by
// assignment, an override of get_is_active, and an env with an active and a
// passive agent built through run_test. Each agent builds a driver only when
// it is active. Prints PASS or FAIL per check and a final summary line.
package agent_pkg;
  import ivl_uvm_pkg::*;

  // Has no factory macro, so it reports the type name of uvm_agent.
  class default_agent extends uvm_agent;
    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new
  endclass : default_agent

  // Always passive, whatever is_active says.
  class monitor_only_agent extends uvm_agent;
    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new

    virtual function uvm_active_passive_enum get_is_active();
      return UVM_PASSIVE;
    endfunction : get_is_active
  endclass : monitor_only_agent

  // Stands in for a driver or a monitor.
  class stub_comp extends uvm_component;
    `uvm_component_utils(stub_comp)

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new
  endclass : stub_comp

  class my_agent extends uvm_agent;
    `uvm_component_utils(my_agent)

    stub_comp mon;
    stub_comp drv;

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
      mon = stub_comp::type_id::create(
        .name("mon"),
        .parent(this)
      );
      if (this.get_is_active() == UVM_ACTIVE) begin
        drv = stub_comp::type_id::create(
          .name("drv"),
          .parent(this)
        );
      end
    endfunction : build_phase
  endclass : my_agent

  // The agents built by the env, kept for the checks after run_test.
  my_agent built_act;
  my_agent built_pas;

  class agent_env extends uvm_env;
    `uvm_component_utils(agent_env)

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
      built_act = my_agent::type_id::create(
        .name("act_agt"),
        .parent(this)
      );
      a = my_agent::type_id::create(
        .name("pas_agt"),
        .parent(this)
      );
      // set before the agent's own build_phase runs
      a.is_active = UVM_PASSIVE;
      built_pas = a;
    endfunction : build_phase
  endclass : agent_env

  class agent_test extends uvm_test;
    `uvm_component_utils(agent_test)

    agent_env env;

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
      env = agent_env::type_id::create(
        .name("env"),
        .parent(this)
      );
    endfunction : build_phase
  endclass : agent_test
endpackage : agent_pkg

module t_agent;
  import ivl_uvm_pkg::*;
  import agent_pkg::*;

  int n_fail;
  int n_chk;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("AGENT",
                $sformatf("PASS  %-28s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("AGENT",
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
      `uvm_info("AGENT",
                $sformatf("PASS  %-28s got=%0d", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("AGENT",
                 $sformatf("FAIL  %-28s got=%0d expected=%0d", what, got, exp))
    end
  endfunction : chk_i

  default_agent d_agt;
  monitor_only_agent m_agt;
  my_agent a_agt;
  uvm_agent as_agt;
  uvm_component as_comp;
  uvm_component by_name;
  string nm;
  int n;

  initial begin
    // a new agent is active
    d_agt = new(
      .name("dflt"),
      .parent(null)
    );
    n = d_agt.is_active;
    chk_i(
      .what("default is_active"),
      .got(n),
      .exp(UVM_ACTIVE)
    );
    n = d_agt.get_is_active();
    chk_i(
      .what("default get_is_active"),
      .got(n),
      .exp(UVM_ACTIVE)
    );
    nm = d_agt.get_type_name();
    chk_s(
      .what("uvm_agent type name"),
      .got(nm),
      .exp("uvm_agent")
    );
    as_comp = d_agt;
    chk_i(
      .what("component casts to agent"),
      .got($cast(as_agt, as_comp)),
      .exp(1)
    );

    // passive by assignment
    d_agt.is_active = UVM_PASSIVE;
    n = d_agt.get_is_active();
    chk_i(
      .what("assigned passive"),
      .got(n),
      .exp(UVM_PASSIVE)
    );

    // an override is used through a base class handle
    m_agt = new(
      .name("mon_only"),
      .parent(null)
    );
    as_agt = m_agt;
    n = as_agt.get_is_active();
    chk_i(
      .what("override through base"),
      .got(n),
      .exp(UVM_PASSIVE)
    );
    n = m_agt.is_active;
    chk_i(
      .what("override keeps is_active"),
      .got(n),
      .exp(UVM_ACTIVE)
    );

    uvm_top.finish_on_completion = 0;

    run_test(
      .test_name("agent_test")
    );

    a_agt = built_act;
    nm = a_agt.get_full_name();
    chk_s(
      .what("active full name"),
      .got(nm),
      .exp("uvm_test_top.env.act_agt")
    );
    nm = a_agt.get_type_name();
    chk_s(
      .what("active type name"),
      .got(nm),
      .exp("my_agent")
    );
    n = a_agt.get_is_active();
    chk_i(
      .what("active stays active"),
      .got(n),
      .exp(UVM_ACTIVE)
    );
    chk_i(
      .what("active has mon and drv"),
      .got(a_agt.get_num_children()),
      .exp(2)
    );

    a_agt = built_pas;
    n = a_agt.get_is_active();
    chk_i(
      .what("passive kept by build"),
      .got(n),
      .exp(UVM_PASSIVE)
    );
    chk_i(
      .what("passive has only mon"),
      .got(a_agt.get_num_children()),
      .exp(1)
    );

    // by type name through the factory
    by_name = factory.create_component_by_name(
      .requested_type_name("my_agent"),
      .name("by_name"),
      .parent(null)
    );
    chk_i(
      .what("by name is a uvm_agent"),
      .got($cast(as_agt, by_name)),
      .exp(1)
    );

    `uvm_info("AGENT",
              $sformatf("AGENT: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
  end
endmodule : t_agent
