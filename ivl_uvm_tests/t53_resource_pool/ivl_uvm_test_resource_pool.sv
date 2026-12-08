// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_resource_pool.sv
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
// The resource pool (uvm_resource_base, uvm_resource#(T), uvm_resource_pool):
// set and the override variants, lookups by name, type and scope, the precedence
// tie rule, priorities, scope globs, read-only resources, read and write counts and
// the pool errors. Ends with errors on purpose (RNFNAME, a read-only write).
// Prints PASS or FAIL per check and a summary.
module t_resource_pool;
  import ivl_uvm_pkg::*;

  int n_fail;
  int n_chk;
  int wm_done;
  time t0;

  // Sums the read counts (writes = 0) or the write counts (writes = 1) of the
  // access records of rs (1.1d keeps one record for each accessor).
  function int m_total(uvm_resource #(string) rs, bit writes);
    ivl_uvm_ll_node #(string, ivl_uvm_rsrc_access) an;
    ivl_uvm_string_list #(ivl_uvm_rsrc_access) acc;
    ivl_uvm_rsrc_access a;
    int total;
    total = 0;
    acc = rs.access;
    an = acc.first_node();
    while (an != null) begin
      a = an.val;
      if (writes) begin
        total += a.write_count;
      end
      else begin
        total += a.read_count;
      end
      an = an.next;
    end
    return total;
  endfunction : m_total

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
    uvm_resource#(int) r1;
    uvm_resource#(int) r2;
    uvm_resource#(int) r3;
    uvm_resource#(int) r4;
    uvm_resource#(int) r5;
    string sv;
    uvm_resource#(int) g;
    uvm_resource#(string) rs;
    uvm_resource#(int) th;
    uvm_resource_base thb;
    uvm_resource_pool rp;
    ivl_uvm_rsrc_chain q;
    uvm_resource_base rb;
    int v;

    rp = uvm_resource_pool::get();
    r1 = new("p", "ps.*"); r1.write(1); r1.set();
    r2 = new("p", "ps.*"); r2.write(2); r2.set();
    g = uvm_resource#(int)::get_by_name("ps.a", "p");
    chk_i("equal precedence: the first set (back) wins", g.read(), 1);
    r2.precedence = 2000;
    g = uvm_resource#(int)::get_by_name("ps.a", "p");
    chk_i("higher precedence wins", g.read(), 2);
    r2.precedence = 1000;
    r3 = new("p", "ps.*"); r3.write(3); r3.set_override();
    g = uvm_resource#(int)::get_by_name("ps.a", "p");
    chk_i("set_override goes to the front and wins a tie", g.read(), 3);
    rp.set_priority_name(r1, uvm_resource_types::PRI_HIGH);
    g = uvm_resource#(int)::get_by_name("ps.a", "p");
    chk_i("set_priority_name PRI_HIGH moves to the front", g.read(), 1);
    rp.set_priority_name(r1, uvm_resource_types::PRI_LOW);
    g = uvm_resource#(int)::get_by_name("ps.a", "p");
    chk_i("set_priority_name PRI_LOW moves to the back", g.read(), 3);

    // the scope is a glob; the type table is separate from the name table
    g = uvm_resource#(int)::get_by_name("other", "p", 0);
    chk_i("get_by_name outside the scope is null", (g == null), 1);
    g = uvm_resource#(int)::get_by_name("ps.a", "no_such_name");
    chk_i("get_by_name of an unknown name is null (the spell check names p)", (g == null), 1);
    rs = new("p", "ps.*"); rs.write("str"); rs.set();
    g = uvm_resource#(int)::get_by_name("ps.a", "p");
    chk_i("the same name with another type does not hide the int", g.read(), 3);
    th = uvm_resource#(int)::get_type();
    thb = th;
    g = uvm_resource#(int)::get_by_type("ps.a", thb);
    chk_i("get_by_type returns the first of the type", g.read(), 3);

    // lookups return a chain
    q = rp.lookup_name("ps.a", "p", thb, 0);
    chk_i("lookup_name with the int type returns the three resources", q.size(), 3);
    q = rp.lookup_name("ps.a", "p", null, 0);
    chk_i("lookup_name without a type also returns the string", q.size(), 4);
    q = rp.lookup_name("nope", "p", null, 0);
    chk_i("lookup_name outside the scope is empty", q.size(), 0);
    q = rp.lookup_scope("ps.a");
    chk_i("lookup_scope returns the resources of the scope", q.size(), 4);
    rb = rp.get_highest_precedence(q);
    chk_i("get_highest_precedence of the scope chain", (rb != null), 1);
    g = null;
    chk_i("the highest precedence of the scope chain is the int set_override", ($cast(g, rb) && g.read() == 3), 1);
    chk_i("uvm_is_match: a * in the pattern is a wildcard even against a *", uvm_is_match("*b", "*xb"), 1);
    chk_i("uvm_is_match: a ? matches one character", uvm_is_match("a?c", "abc"), 1);
    chk_i("uvm_is_match: no match", uvm_is_match("a*c", "abd"), 0);
    q = new();
    rb = rp.get_highest_precedence(q);
    chk_i("get_highest_precedence of an empty chain is null", (rb == null), 1);

    // a glob in a resource name is matched by lookup_regex_names
    r1 = new("wf*", "wf.*"); r1.write(8); r1.set();
    q = rp.lookup_regex_names("wf.x", "wfoo", thb);
    chk_i("a glob name matches the requested name", q.size(), 1);
    q = rp.lookup_regex_names("wf.x", "xwf", thb);
    chk_i("a glob name does not match xwf", q.size(), 0);

    // sort_by_precedence: highest first, stable
    q = new();
    r1 = new("s", "*"); r1.precedence = 1; q.push_back(r1);
    r2 = new("s", "*"); r2.precedence = 3; q.push_back(r2);
    r3 = new("s", "*"); r3.precedence = 3; q.push_back(r3);
    uvm_resource_pool::sort_by_precedence(q);
    rb = q.get(0);
    chk_i("sort: the highest first", (rb == r2), 1);
    rb = q.get(1);
    chk_i("sort: equal precedence keeps the order", (rb == r3), 1);
    rb = q.get(2);
    chk_i("sort: the lowest last", (rb == r1), 1);

    // read-only resources report an error and keep the value
    rs = new("ro", "ro.*"); rs.write("fixed", null); rs.set(); rs.set_read_only();
    rs.write("changed", rs);
    chk_s("a read-only resource keeps its value", rs.read(), "fixed");
    chk_i("is_read_only", rs.is_read_only(), 1);
    rs.set_read_write();
    rs.write("changed", rs);
    chk_s("a read-write resource is written", rs.read(), "changed");
    rs.write("changed", rs);
    chk_i("write count: only a changing write with an accessor", m_total(rs, 1), 1);
    chk_i("read count", m_total(rs, 0), 2);

    // lookup_scope visits the names from the last to the first (1.1d)
    r1 = new("ls_a", "lsx.*"); r1.write(1); r1.set();
    r2 = new("ls_b", "lsx.*"); r2.write(2); r2.set();
    r3 = new("ls_c", "lsx.*"); r3.write(3); r3.set();
    q = rp.lookup_scope("lsx.y");
    chk_i("lookup_scope finds the three", q.size(), 3);
    rb = q.get(0);
    chk_s("lookup_scope: the last name first", rb.get_name(), "ls_c");
    rb = q.get(2);
    chk_s("lookup_scope: the first name last", rb.get_name(), "ls_a");

    // wait_modified: returns after a changing write, and clears the modified bit
    rs = new("wm", "wm.*"); rs.write("a", null); rs.set();
    t0 = $time;
    rs.wait_modified();
    chk_i("wait_modified returns at once when already modified", ($time == t0), 1);
    fork
      begin
        rs.wait_modified();
        wm_done = 1;
      end
      begin
        #5;
        rs.write("a", rs);
        #1;
        chk_i("an unchanged write does not release wait_modified", wm_done, 0);
        rs.write("b", rs);
      end
    join
    chk_i("a changing write releases wait_modified", wm_done, 1);
    chk_s("the value written is read", rs.read(), "b");

    // unused resources: written with an accessor and never read
    r1 = new("unread", "u.*"); r1.write(5, r1); r1.set();
    q = rp.find_unused_resources();
    chk_i("find_unused_resources lists the written, unread resource", q.size(), 1);
    r2 = new("plain", "u.*"); r2.write(5, null); r2.set();
    q = rp.find_unused_resources();
    chk_i("a write without an accessor is not counted", q.size(), 1);
    v = r1.read();
    q = rp.find_unused_resources();
    chk_i("a read takes it off the list", q.size(), 0);

    // priorities and overrides of the pool, by type and by name
    r1 = new("pt", "pt.*"); r1.write(1); r1.set();
    r2 = new("pt", "pt.*"); r2.write(2); r2.set();
    g = uvm_resource#(int)::get_by_type("pt.x", thb);
    chk_i("pt: the first of the type", g.read(), 1);
    rp.set_priority_type(r2, uvm_resource_types::PRI_HIGH);
    g = uvm_resource#(int)::get_by_type("pt.x", thb);
    chk_i("set_priority_type PRI_HIGH moves to the front of the type", g.read(), 2);
    g = uvm_resource#(int)::get_by_name("pt.x", "pt");
    chk_i("set_priority_type leaves the name order", g.read(), 1);
    rp.set_priority_type(r2, uvm_resource_types::PRI_LOW);
    g = uvm_resource#(int)::get_by_type("pt.x", thb);
    chk_i("set_priority_type PRI_LOW moves to the back of the type", g.read(), 1);
    r2.set_priority(uvm_resource_types::PRI_HIGH);
    g = uvm_resource#(int)::get_by_name("pt.x", "pt");
    chk_i("set_priority moves to the front of the name", g.read(), 2);
    g = uvm_resource#(int)::get_by_type("pt.x", thb);
    chk_i("set_priority moves to the front of the type", g.read(), 2);
    r3 = new("pt", "pt.*"); r3.write(3); rp.set_name_override(r3);
    g = uvm_resource#(int)::get_by_name("pt.x", "pt");
    chk_i("set_name_override: front of the name", g.read(), 3);
    g = uvm_resource#(int)::get_by_type("pt.x", thb);
    chk_i("set_name_override: not the front of the type", g.read(), 2);
    r4 = new("pt", "pt.*"); r4.write(4); rp.set_type_override(r4);
    g = uvm_resource#(int)::get_by_type("pt.x", thb);
    chk_i("set_type_override: front of the type", g.read(), 4);
    g = uvm_resource#(int)::get_by_name("pt.x", "pt");
    chk_i("set_type_override: not the front of the name", g.read(), 3);
    q = rp.lookup_type("pt.x", thb);
    chk_i("lookup_type returns the four in the scope", q.size(), 4);
    q = rp.lookup_regex("p*", "pt.x");
    chk_i("lookup_regex matches the names by glob, in the scope", q.size(), 4);
    r5 = new("pt", "pt.*"); r5.write(5);
    rp.set_priority_name(r5, uvm_resource_types::PRI_HIGH);

    // the scope: an empty scope is global and a ^ is dropped, as in 1.1d
    r1 = new("gl", ""); r1.write(1); r1.set();
    g = uvm_resource#(int)::get_by_name("any.where", "gl");
    chk_i("an empty scope matches every scope", (g != null), 1);
    r2 = new("hat", "^hh.*"); r2.write(2); r2.set();
    g = uvm_resource#(int)::get_by_name("hh.x", "hat");
    chk_i("a ^ at the start of a scope is dropped", (g != null), 1);
    chk_s("get_scope returns the scope", r2.get_scope(), "^hh.*");

    // the global handle of the pool, and the queue-like chain (warnings as uvm_queue)
    chk_i("uvm_resources is the pool", (uvm_resources == rp), 1);
    q = new();
    q.push_back(r1);
    q.push_back(r2);
    rb = q.get(5);
    chk_i("get out of range gives null (QUEUEGET)", (rb == null), 1);
    q.insert(2, r3);
    chk_i("insert out of range is ignored (QUEUEINS)", q.size(), 2);
    q.delete(7);
    chk_i("delete out of range is ignored (QUEUEDEL)", q.size(), 2);
    rb = q.pop_front();
    chk_i("pop_front returns the first", (rb == r1), 1);
    rb = q.pop_back();
    chk_i("pop_back returns the last", (rb == r2), 1);
    rb = q.pop_front();
    chk_i("pop_front of an empty chain is null", (rb == null), 1);

    // audit output
    rs = new("aud", "au.*"); rs.write("v", rs); rs.set();
    sv = rs.read(rs);
    rs.print_accessors();
    rp.dump(1);
    rp.dump_get_records();

    // pool errors and warnings
    rp.set_priority_name(null, uvm_resource_types::PRI_HIGH);
    r1 = new("loose", "*");
    rp.set_priority_name(r1, uvm_resource_types::PRI_HIGH);
    rp.dump();
    `uvm_info("CFG", $sformatf("resource_pool: %s (%0d checks, %0d failed)",
                               (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail), UVM_NONE)
  end
endmodule : t_resource_pool
