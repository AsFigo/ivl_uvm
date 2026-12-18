// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_resource_db.sv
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
// uvm_resource_db: set, set_anonymous, set_default, read
// and write by name and by type. Prints PASS or FAIL per check and a summary.
module t_resource_db;
  import ivl_uvm_pkg::*;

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
    int v;
    bit ok;
    string s;
    real rv;
    uvm_resource#(int) g;
    uvm_resource#(int) r1;

    uvm_resource_db#(int)::set("top.*", "depth", 4);
    ok = uvm_resource_db#(int)::read_by_name("top.a", "depth", v);
    chk_i("read_by_name in a matching scope", ok, 1);
    chk_i("value", v, 4);
    ok = uvm_resource_db#(int)::read_by_name("other", "depth", v, null);
    chk_i("read_by_name outside the scope", ok, 0);
    uvm_resource_db#(string)::set("top.*", "depth", "deep");
    ok = uvm_resource_db#(string)::read_by_name("top.a", "depth", s);
    chk_s("string resource of the same name", s, "deep");

    ok = uvm_resource_db#(int)::write_by_name("top.a", "depth", 9);
    chk_i("write_by_name", ok, 1);
    ok = uvm_resource_db#(int)::read_by_type("top.a", v);
    chk_i("read_by_type", v, 9);
    ok = uvm_resource_db#(int)::write_by_name("nowhere", "depth", 1);
    chk_i("write_by_name outside the scope", ok, 0);
    ok = uvm_resource_db#(int)::write_by_type("top.a", 10);
    ok = uvm_resource_db#(int)::read_by_name("top.a", "depth", v);
    chk_i("write_by_type", v, 10);

    uvm_resource_db#(int)::set_anonymous("anon.*", 77);
    ok = uvm_resource_db#(int)::read_by_type("anon.x", v);
    chk_i("set_anonymous read by type", v, 77);
    ok = uvm_resource_db#(int)::read_by_name("anon.x", "", v);
    chk_i("an empty name finds nothing", ok, 0);

    r1 = uvm_resource_db#(int)::set_default("sd.*", "dflt");
    chk_i("set_default returns the resource", (r1 != null), 1);
    ok = uvm_resource_db#(int)::read_by_name("sd.x", "dflt", v);
    chk_i("set_default creates a readable resource", ok, 1);
    ok = uvm_resource_db#(real)::read_by_type("nowhere", rv);
    chk_i("read_by_type of a type never set is silent and fails", ok, 0);
    g = uvm_resource_db#(int)::get_by_name("x", "no_such_name", 0);
    chk_i("get_by_name without rpterr is silent", (g == null), 1);
    uvm_resource_db#(int)::dump();
    `uvm_info("CFG", $sformatf("resource_db: %s (%0d checks, %0d failed)",
                               (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail), UVM_NONE)
  end
endmodule : t_resource_db
