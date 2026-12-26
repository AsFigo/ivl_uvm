// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_monitor.sv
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
// Test of uvm_monitor: the type name, and a monitor inside a passive agent
// built through run_test. The monitor samples in a forever loop; the test
// holds the run phase open for 25 time units, so the monitor takes two
// samples and is then stopped. Prints PASS or FAIL per check and a final
// summary line.
package monitor_pkg;
  import ivl_uvm_pkg::*;

  // Has no factory macro, so it reports the type name of uvm_monitor.
  class default_monitor extends uvm_monitor;
    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new
  endclass : default_monitor

  class my_monitor extends uvm_monitor;
    `uvm_component_utils(my_monitor)

    int n_samples;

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
      super.run_phase(phase);
      forever begin
        #10;
        n_samples++;
      end
    endtask : run_phase
  endclass : my_monitor

  // The monitor and agent built by the test, kept for the checks.
  my_monitor built_mon;
  uvm_component built_agt;

  class my_agent extends uvm_agent;
    `uvm_component_utils(my_agent)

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
      built_mon = my_monitor::type_id::create(
        .name("mon"),
        .parent(this)
      );
    endfunction : build_phase
  endclass : my_agent

  class monitor_test extends uvm_test;
    `uvm_component_utils(monitor_test)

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
      a = my_agent::type_id::create(
        .name("agt"),
        .parent(this)
      );
      a.is_active = UVM_PASSIVE;
      built_agt = a;
    endfunction : build_phase

    task run_phase(uvm_phase phase);
      super.run_phase(phase);
      phase.raise_objection(
        .obj(this)
      );
      #25;
      phase.drop_objection(
        .obj(this)
      );
    endtask : run_phase
  endclass : monitor_test
endpackage : monitor_pkg

module t_monitor;
  import ivl_uvm_pkg::*;
  import monitor_pkg::*;

  int n_fail;
  int n_chk;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("MONITOR",
                $sformatf("PASS  %-26s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("MONITOR",
                 $sformatf("FAIL  %-26s got='%s' expected='%s'", what, got, exp))
    end
  endfunction : chk_s

  function void chk_i(
    string what,
    int got,
    int exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("MONITOR",
                $sformatf("PASS  %-26s got=%0d", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("MONITOR",
                 $sformatf("FAIL  %-26s got=%0d expected=%0d", what, got, exp))
    end
  endfunction : chk_i

  default_monitor d_mon;
  my_monitor m_mon;
  uvm_monitor as_mon;
  uvm_component as_comp;
  uvm_component by_name;
  string nm;
  int t_end;

  initial begin
    d_mon = new(
      .name("dflt"),
      .parent(null)
    );
    nm = d_mon.get_type_name();
    chk_s(
      .what("uvm_monitor type name"),
      .got(nm),
      .exp("uvm_monitor")
    );
    chk_i(
      .what("null parent is uvm_top"),
      .got(d_mon.get_parent() == uvm_top),
      .exp(1)
    );
    as_comp = d_mon;
    chk_i(
      .what("component casts to monitor"),
      .got($cast(as_mon, as_comp)),
      .exp(1)
    );

    uvm_top.finish_on_completion = 0;

    run_test(
      .test_name("monitor_test")
    );
    t_end = $time;

    m_mon = built_mon;
    nm = m_mon.get_full_name();
    chk_s(
      .what("monitor full name"),
      .got(nm),
      .exp("uvm_test_top.agt.mon")
    );
    nm = m_mon.get_type_name();
    chk_s(
      .what("monitor type name"),
      .got(nm),
      .exp("my_monitor")
    );
    chk_i(
      .what("monitor parent is agent"),
      .got(m_mon.get_parent() == built_agt),
      .exp(1)
    );
    chk_i(
      .what("run_test end time"),
      .got(t_end),
      .exp(25)
    );
    chk_i(
      .what("samples in run phase"),
      .got(m_mon.n_samples),
      .exp(2)
    );

    // the forever loop was stopped with the run phase
    #50;
    chk_i(
      .what("no samples afterwards"),
      .got(m_mon.n_samples),
      .exp(2)
    );

    // by type name through the factory
    by_name = factory.create_component_by_name(
      .requested_type_name("my_monitor"),
      .name("by_name"),
      .parent(null)
    );
    chk_i(
      .what("by name is a uvm_monitor"),
      .got($cast(as_mon, by_name)),
      .exp(1)
    );

    `uvm_info("MONITOR",
              $sformatf("MONITOR: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
  end
endmodule : t_monitor
