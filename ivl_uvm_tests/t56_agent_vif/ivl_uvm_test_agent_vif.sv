// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_agent_vif.sv
// Author(s): Srinivasan Venkataramanan
//            Ajeetha Kumari Venkatesan
//
// Copyright (c) VerifWorks 2016-2020  All Rights Reserved.
// Contact us via: support@verifworks.com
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
// The two uses of uvm_config_db in a typical testbench: a virtual interface handed
// to a driver and a monitor, and uvm_agent reading is_active. As in UVM 1.1d the
// agent reads it as a uvm_bitstream_t only; a setting of another type (enum, int)
// is not seen and the default, UVM_ACTIVE, stays. The setting of the highest
// precedence wins: a test's beats an env's. The passive agents create no driver.
// Prints PASS or FAIL per check and a summary.
interface bus_if(input bit clk);
  logic [7:0] data;
endinterface : bus_if

package agent_vif_pkg;
  import ivl_uvm_pkg::*;

  class drv extends uvm_component;
    `uvm_component_utils(drv)
    virtual bus_if vif;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction : new
    function void build_phase(uvm_phase phase);
      bit ok;
      super.build_phase(phase);
      ok = uvm_config_db#(virtual bus_if)::get(this, "", "vif", vif);
      if (!ok) begin
        `uvm_error("NOVIF", "no virtual interface set for the driver")
      end
    endfunction : build_phase
    task run_phase(uvm_phase phase);
      phase.raise_objection(.obj(this));
      vif.data = 8'h5a;
      #1;
      phase.drop_objection(.obj(this));
    endtask : run_phase
  endclass : drv

  class mon extends uvm_component;
    `uvm_component_utils(mon)
    virtual bus_if vif;
    logic [7:0] seen;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction : new
    function void build_phase(uvm_phase phase);
      bit ok;
      super.build_phase(phase);
      ok = uvm_config_db#(virtual bus_if)::get(this, "", "vif", vif);
      if (!ok) begin
        `uvm_error("NOVIF", "no virtual interface set for the monitor")
      end
    endfunction : build_phase
    task run_phase(uvm_phase phase);
      phase.raise_objection(.obj(this));
      #1;
      seen = vif.data;
      phase.drop_objection(.obj(this));
    endtask : run_phase
  endclass : mon

  class my_agent extends uvm_agent;
    `uvm_component_utils(my_agent)
    drv d;
    mon m;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction : new
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      m = new("m", this);
      if (this.get_is_active() == UVM_ACTIVE) begin
        d = new("d", this);
      end
    endfunction : build_phase
  endclass : my_agent

  // a component between the test and an agent: it sets is_active too, from depth 2
  class my_env extends uvm_env;
    `uvm_component_utils(my_env)
    my_agent a_clash;
    my_agent a_clash2;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction : new
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      // the env asks for an active agent as an int, the test (higher up) for a passive one
      uvm_config_db#(int)::set(this, "a_clash", "is_active", 1);
      uvm_config_db#(uvm_bitstream_t)::set(this, "a_clash2", "is_active", UVM_ACTIVE);
      a_clash = new("a_clash", this);
      a_clash2 = new("a_clash2", this);
    endfunction : build_phase
  endclass : my_env

  class agent_test extends uvm_test;
    `uvm_component_utils(agent_test)
    my_agent a_enum;
    my_agent a_int;
    my_agent a_unset;
    my_agent a_active;
    my_agent a_bits;
    my_env e;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction : new
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      uvm_config_db#(uvm_active_passive_enum)::set(this, "a_enum", "is_active", UVM_PASSIVE);
      uvm_config_db#(int)::set(this, "a_int", "is_active", 0);
      uvm_config_db#(uvm_bitstream_t)::set(this, "a_active", "is_active", UVM_ACTIVE);
      uvm_config_db#(uvm_bitstream_t)::set(this, "a_bits", "is_active", UVM_PASSIVE);
      // the test (depth 1) beats the env (depth 2)
      uvm_config_db#(uvm_bitstream_t)::set(this, "e.a_clash", "is_active", UVM_PASSIVE);
      uvm_config_db#(uvm_bitstream_t)::set(this, "e.a_clash2", "is_active", UVM_PASSIVE);
      a_active = new("a_active", this);
      a_bits = new("a_bits", this);
      e = new("e", this);
      a_enum = new("a_enum", this);
      a_int = new("a_int", this);
      a_unset = new("a_unset", this);
    endfunction : build_phase
  endclass : agent_test
endpackage : agent_vif_pkg

module t_agent_vif;
  import ivl_uvm_pkg::*;
  import agent_vif_pkg::*;
  bit clk;
  bus_if bi(clk);

  int n_fail;
  int n_chk;

  function void chk_i(string what, int got, int exp);
    n_chk++;
    if (got == exp) begin
      `uvm_info("CFG", $sformatf("PASS  %-40s got=%0d", what, got), UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("CFG", $sformatf("FAIL  %-40s got=%0d expected=%0d", what, got, exp))
    end
  endfunction : chk_i

  function void chk_s(string what, string got, string exp);
    n_chk++;
    if (got == exp) begin
      `uvm_info("CFG", $sformatf("PASS  %-40s got='%s'", what, got), UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("CFG", $sformatf("FAIL  %-40s got='%s' expected='%s'", what, got, exp))
    end
  endfunction : chk_s

  initial begin
    uvm_component t;
    agent_test ct;
    my_agent ag;
    mon mo;
    drv dr;
    my_env ev;
    virtual bus_if vi;
    // the interface is set before run_test: one setting for all drivers and monitors
    uvm_config_db#(virtual bus_if)::set(null, "uvm_test_top.*", "vif", bi);
    uvm_top.finish_on_completion = 0;
    run_test(.test_name("agent_test"));
    t = uvm_top.find("uvm_test_top");
    void'($cast(ct, t));
    ag = ct.a_enum;
    // as in 1.1d, uvm_agent reads is_active only as a uvm_bitstream_t: a
    // setting of another type is not seen and the default, active, stays
    chk_i("a_enum (set as an enum) is ignored: active", ag.get_is_active() == UVM_ACTIVE, 1);
    chk_i("a_enum has a driver", (ag.d != null), 1);
    mo = ag.m;
    chk_i("the monitor of a_enum got the interface", (mo.vif != null), 1);
    ag = ct.a_int;
    chk_i("a_int (set as an int) is ignored: active", ag.get_is_active() == UVM_ACTIVE, 1);
    chk_i("a_int has a driver", (ag.d != null), 1);
    ag = ct.a_active;
    chk_i("a_active (set to ACTIVE as a bitstream) is active", ag.get_is_active() == UVM_ACTIVE, 1);
    chk_i("a_active has a driver", (ag.d != null), 1);
    ag = ct.a_bits;
    chk_i("a_bits (set as a uvm_bitstream_t) is passive", ag.get_is_active() == UVM_PASSIVE, 1);
    chk_i("a_bits has no driver", (ag.d == null), 1);
    ev = ct.e;
    ag = ev.a_clash;
    chk_i("an env int ACTIVE is ignored; the test bitstream PASSIVE", ag.get_is_active() == UVM_PASSIVE, 1);
    ag = ev.a_clash2;
    chk_i("test bitstream PASSIVE beats env bitstream ACTIVE", ag.get_is_active() == UVM_PASSIVE, 1);
    ag = ct.a_unset;
    chk_i("a_unset keeps the default, active", ag.get_is_active() == UVM_ACTIVE, 1);
    chk_i("a_unset has a driver", (ag.d != null), 1);
    dr = ag.d;
    mo = ag.m;
    chk_i("the monitor sees what the driver drove (5a)", int'(mo.seen), 8'h5a);
    chk_i("the driver got the interface", (dr.vif != null), 1);
    vi = bi;
    chk_i("the interface is the very instance", (dr.vif == vi), 1);
    `uvm_info("CFG", $sformatf("agent_vif: %s (%0d checks, %0d failed)",
                               (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail), UVM_NONE)
  end
endmodule : t_agent_vif
