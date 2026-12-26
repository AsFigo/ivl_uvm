// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_config_db_core.sv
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
// uvm_config_db set, get and exists: precedence (by depth during the build phase,
// last set wins otherwise), reuse of a setting, glob scopes and field names, types,
// null context, objects, read counts. Prints PASS or FAIL per check and a summary.
package config_db_core_pkg;
  import ivl_uvm_pkg::*;

  class cfg_obj extends uvm_object;
    int a;
    function new(string name = "cfg_obj");
      super.new(name);
    endfunction : new
    virtual function uvm_object create(string name = "");
      cfg_obj c;
      c = new(name);
      return c;
    endfunction : create
    virtual function void do_copy(uvm_object rhs);
      cfg_obj r;
      super.do_copy(rhs);
      if ($cast(r, rhs)) begin
        a = r.a;
      end
    endfunction : do_copy
  endclass : cfg_obj

  class leaf extends uvm_component;
    `uvm_component_utils(leaf)
    int last_x;
    string last_s;
    function new(string name, uvm_component parent);
      super.new(name, parent);
      last_x = -1;
    endfunction : new
  endclass : leaf

  class mid extends uvm_component;
    `uvm_component_utils(mid)
    leaf l;
    leaf l2;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction : new
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      uvm_config_db#(int)::set(this, "l", "x", 20);
      l = new("l", this);
      l2 = new("l2", this);
    endfunction : build_phase
  endclass : mid

  class cfg_test extends uvm_test;
    `uvm_component_utils(cfg_test)
    mid m;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction : new
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      uvm_config_db#(int)::set(this, "m.l", "x", 10);
      uvm_config_db#(int)::set(this, "m.l", "pre", 2);
      uvm_config_db#(string)::set(this, "m.*", "msg", "hello");
      m = new("m", this);
    endfunction : build_phase
  endclass : cfg_test
endpackage : config_db_core_pkg

module t_config_db_core;
  import ivl_uvm_pkg::*;
  import config_db_core_pkg::*;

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

  function automatic bit is_in(string hay, string needle);
    for (int i = 0; i + needle.len() <= hay.len(); i++) begin
      if (hay.substr(i, i + needle.len() - 1) == needle) begin
        return 1;
      end
    end
    return 0;
  endfunction : is_in

  function automatic bit unused_has(string nm);
    uvm_resource_pool rp;
    ivl_uvm_rsrc_chain q;
    uvm_resource_base r;
    rp = uvm_resource_pool::get();
    q = rp.find_unused_resources();
    for (int i = 0; i < q.size(); i++) begin
      r = q.get(i);
      if (r.get_name() == nm) begin
        return 1;
      end
    end
    return 0;
  endfunction : unused_has

  // after the run: every check is made here, on the finished testbench
  task automatic do_checks();
    uvm_component t;
    cfg_test ct;
    mid mm;
    leaf lf;
    leaf lf2;
    uvm_bitstream_t bv;
    int iv;
    string sv;
    bit ok;
    cfg_obj o1;
    uvm_resource #(int) ri;
    ivl_uvm_ll_node #(string, ivl_uvm_rsrc_access) an;
    ivl_uvm_rsrc_access ac;
    ivl_uvm_string_list #(ivl_uvm_rsrc_access) acc;
    cfg_obj o2;
    cfg_obj o3;
    uvm_object uo;
    uvm_object uo2;
    uvm_object_wrapper uw;
    uvm_object_wrapper uw2;
    t = uvm_top.find("uvm_test_top");
    void'($cast(ct, t));
    mm = ct.m;
    lf = mm.l;
    lf2 = mm.l2;

    // precedence during the build phase: the test (depth 1) beats mid (depth 2)
    ok = uvm_config_db#(int)::get(lf, "", "x", iv);
    chk_i("get by the leaf (ok)", ok, 1);
    chk_i("depth precedence: higher component wins", iv, 10);
    ok = uvm_config_db#(int)::get(lf2, "", "x", iv);
    chk_i("sibling l2 sees no x", ok, 0);
    ok = uvm_config_db#(string)::get(lf, "", "msg", sv);
    chk_s("glob scope m.* reaches l", sv, "hello");
    ok = uvm_config_db#(string)::get(lf2, "", "msg", sv);
    chk_s("glob scope m.* reaches l2", sv, "hello");
    ok = uvm_config_db#(string)::get(ct, "", "msg", sv);
    chk_i("scope m.* does not match the test itself", ok, 0);

    // outside the build phase the last set wins, even from a lower component
    uvm_config_db#(int)::set(ct, "m.l", "late", 1);
    uvm_config_db#(int)::set(mm, "l", "late", 2);
    ok = uvm_config_db#(int)::get(lf, "", "late", iv);
    chk_i("last set wins after the build phase", iv, 2);
    // the same context, scope and field: the setting is reused and moves to the front
    uvm_config_db#(int)::set(ct, "m.l", "late", 3);
    ok = uvm_config_db#(int)::get(lf, "", "late", iv);
    chk_i("set again from the same context wins", iv, 3);

    // types: the same name with another type is another setting
    uvm_config_db#(int)::set(ct, "m.l", "typed", 5);
    ok = uvm_config_db#(string)::get(lf, "", "typed", sv);
    chk_i("type mismatch: string get of an int", ok, 0);
    ok = uvm_config_db#(int)::get(lf, "", "typed", iv);
    chk_i("int get of an int", ok, 1);
    chk_i("value of the int", iv, 5);
    iv = 77;
    ok = uvm_config_db#(int)::get(lf, "", "missing", iv);
    chk_i("get of an unknown field", ok, 0);
    chk_i("value untouched when get fails", iv, 77);
    chk_i("exists (set)", uvm_config_db#(int)::exists(lf, "", "typed"), 1);
    chk_i("exists (not set)", uvm_config_db#(int)::exists(lf, "", "missing"), 0);
    chk_i("exists (wrong type)", uvm_config_db#(string)::exists(lf, "", "typed"), 0);

    // exists with the spell check names the close field
    chk_i("exists (typo, spell check)", uvm_config_db#(int)::exists(lf, "", "typd", 1), 0);

    // a set from the null context with an empty instance name is global (an
    // empty scope matches every scope, as in 1.1d)
    uvm_config_db#(int)::set(null, "", "everywhere", 7);
    iv = 0;
    ok = uvm_config_db#(int)::get(lf, "", "everywhere", iv);
    chk_i("an empty instance name from null is seen below", ok, 1);
    chk_i("value of the global setting", iv, 7);

    // the same value set again keeps the setting
    uvm_config_db#(int)::set(ct, "m.l", "typed", 5);
    ok = uvm_config_db#(int)::get(lf, "", "typed", iv);
    chk_i("the same value set again is still seen", ok, 1);
    chk_i("and has the value", iv, 5);

    // a get records the reader by its full name; a set records the setter
    ri = uvm_resource_db#(int)::get_by_name(lf.get_full_name(), "typed", 0);
    acc = ri.access;
    an = acc.find_node(lf.get_full_name());
    chk_i("the get is recorded under the reader", (an != null), 1);
    ac = an.val;
    chk_i("the reader read count (two gets of typed by lf)", ac.read_count, 2);
    an = acc.find_node(ct.get_full_name());
    chk_i("the set is recorded under the setter", (an != null), 1);

    // one field name with two types: each get sees its own type, whichever was set last
    uvm_config_db#(int)::set(ct, "m.l", "dual", 11);
    uvm_config_db#(string)::set(ct, "m.l", "dual", "eleven");
    ok = uvm_config_db#(int)::get(lf, "", "dual", iv);
    chk_i("same name, int get finds the int", ok, 1);
    chk_i("same name, int value", iv, 11);
    ok = uvm_config_db#(string)::get(lf, "", "dual", sv);
    chk_s("same name, string value", sv, "eleven");

    // a glob in a field name matches the names that are asked for
    uvm_config_db#(int)::set(ct, "m.*", "wf*", 3);
    ok = uvm_config_db#(int)::get(lf, "", "wfoo", iv);
    chk_i("glob field name matches", ok, 1);
    chk_i("glob field value", iv, 3);
    ok = uvm_config_db#(int)::get(lf, "", "xwf", iv);
    chk_i("glob field name does not match xwf", ok, 0);

    // null context is uvm_top, the instance name is then absolute
    uvm_config_db#(int)::set(null, "uvm_test_top.m.l", "rootf", 9);
    ok = uvm_config_db#(int)::get(null, "uvm_test_top.m.l", "rootf", iv);
    chk_i("null context get", ok, 1);
    chk_i("null context value", iv, 9);
    ok = uvm_config_db#(int)::get(lf, "", "rootf", iv);
    chk_i("visible from the component", ok, 1);
    ok = uvm_config_db#(int)::get(lf2, "", "rootf", iv);
    chk_i("not visible from another component", ok, 0);
    ok = uvm_config_db#(int)::get(mm, "l", "rootf", iv);
    chk_i("get with a relative instance name", ok, 1);

    // a set from the top module before run_test beats the test's set made in the build phase
    ok = uvm_config_db#(int)::get(lf, "", "pre", iv);
    chk_i("set from the top module beats a build-phase set", iv, 1);

    // exists follows 1.1d: the exact name; a glob field name is not matched
    chk_i("exists: the exact name", uvm_config_db#(int)::exists(lf, "", "wf*"), 1);
    chk_i("exists: a name that only a glob field matches", uvm_config_db#(int)::exists(lf, "", "wfoo"), 0);

    // glob scope with a field name set for several components
    uvm_config_db#(int)::set(ct, "m.*", "gl", 4);
    ok = uvm_config_db#(int)::get(lf2, "", "gl", iv);
    chk_i("glob scope reaches l2", ok, 1);
    ok = uvm_config_db#(int)::get(mm, "", "gl", iv);
    chk_i("glob scope m.* does not match m", ok, 0);

    // objects are stored as the handle (no cloning in the db itself)
    o1 = new("o1");
    o1.a = 42;
    uo = o1;
    uvm_config_db#(uvm_object)::set(ct, "m.l", "obj", uo);
    uo = null;
    ok = uvm_config_db#(uvm_object)::get(lf, "", "obj", uo);
    chk_i("object get returns the same handle", (ok && uo == o1), 1);

    // the typedefs uvm_config_int, uvm_config_string, uvm_config_object and uvm_config_wrapper
    uvm_config_int::set(ct, "m.l", "tdi", 6);
    ok = uvm_config_int::get(lf, "", "tdi", bv);
    chk_i("uvm_config_int get", ok, 1);
    chk_i("uvm_config_int value", int'(bv), 6);
    ok = uvm_config_db#(uvm_bitstream_t)::get(lf, "", "tdi", bv);
    chk_i("uvm_config_int is uvm_config_db#(uvm_bitstream_t)", ok, 1);
    uvm_config_string::set(ct, "m.l", "tds", "typedef");
    ok = uvm_config_string::get(lf, "", "tds", sv);
    chk_i("uvm_config_string get", ok, 1);
    chk_s("uvm_config_string value", sv, "typedef");
    o2 = new("o2");
    uo = o2;
    uvm_config_object::set(ct, "m.l", "tdo", uo);
    uo = null;
    ok = uvm_config_object::get(lf, "", "tdo", uo);
    chk_i("uvm_config_object get returns the handle", (ok && uo == o2), 1);
    uw = leaf::get_type();
    uvm_config_wrapper::set(ct, "m.l", "tdw", uw);
    uw2 = null;
    ok = uvm_config_wrapper::get(lf, "", "tdw", uw2);
    chk_i("uvm_config_wrapper get returns the wrapper", (ok && uw2 == uw), 1);

    // the read counts: a get counts as a read, a set that changes the value as a write
    uvm_config_db#(int)::set(ct, "m.l", "never", 1);
    uvm_config_db#(int)::set(null, "nowhere", "never_null", 7);
    chk_i("a set from the null context is counted as a write", unused_has("never_null"), 1);
    chk_i("a field that was read is not unused", unused_has("typed"), 0);
    chk_i("a field that was never read is unused", unused_has("never"), 1);
  endtask : do_checks

  initial begin
    // a set from the top module, before run_test, has the default precedence (1000)
    uvm_config_db#(int)::set(null, "uvm_test_top.m.l", "pre", 1);
    uvm_top.finish_on_completion = 0;
    run_test(.test_name("cfg_test"));
    do_checks();
    `uvm_info("CFG", $sformatf("config_db_core: %s (%0d checks, %0d failed)",
                               (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail), UVM_NONE)
  end
endmodule : t_config_db_core
