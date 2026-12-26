// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_subscriber.sv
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
// Test of uvm_subscriber: two subscribers in an env, one for int and one for a
// class item, built through run_test. The test calls write through handles of
// the base class during the run phase and checks what each subclass received.
// Prints PASS or FAIL per check and a final summary line.
package subscriber_pkg;
  import ivl_uvm_pkg::*;

  class my_item extends uvm_object;
    `uvm_object_utils(my_item)

    int data;

    function new(string name = "my_item");
      super.new(
        .name(name)
      );
    endfunction : new
  endclass : my_item

  class int_subscriber extends uvm_subscriber #(int);
    `uvm_component_utils(int_subscriber)

    int n_written;
    int sum;

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new

    virtual function void write(int t);
      n_written++;
      sum = sum + t;
    endfunction : write
  endclass : int_subscriber

  class item_subscriber extends uvm_subscriber #(my_item);
    `uvm_component_utils(item_subscriber)

    int n_written;
    int last_data;

    function new(
      string name,
      uvm_component parent
    );
      super.new(
        .name(name),
        .parent(parent)
      );
    endfunction : new

    virtual function void write(my_item t);
      n_written++;
      last_data = t.data;
    endfunction : write
  endclass : item_subscriber

  // The subscribers and env built by the test, kept for the checks.
  int_subscriber built_int;
  item_subscriber built_item;
  uvm_component built_env;

  class sub_env extends uvm_env;
    `uvm_component_utils(sub_env)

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
      built_int = int_subscriber::type_id::create(
        .name("int_sub"),
        .parent(this)
      );
      built_item = item_subscriber::type_id::create(
        .name("item_sub"),
        .parent(this)
      );
    endfunction : build_phase
  endclass : sub_env

  class sub_test extends uvm_test;
    `uvm_component_utils(sub_test)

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
      sub_env e;
      super.build_phase(phase);
      e = sub_env::type_id::create(
        .name("env"),
        .parent(this)
      );
      built_env = e;
    endfunction : build_phase

    task run_phase(uvm_phase phase);
      uvm_subscriber #(int) int_base;
      uvm_subscriber #(my_item) item_base;
      my_item it;
      super.run_phase(phase);
      phase.raise_objection(
        .obj(this)
      );
      int_base = built_int;
      item_base = built_item;
      #10;
      int_base.write(
        .t(3)
      );
      #10;
      int_base.write(
        .t(5)
      );
      it = my_item::type_id::create(
        .name("it")
      );
      it.data = 42;
      item_base.write(
        .t(it)
      );
      phase.drop_objection(
        .obj(this)
      );
    endtask : run_phase
  endclass : sub_test
endpackage : subscriber_pkg

module t_subscriber;
  import ivl_uvm_pkg::*;
  import subscriber_pkg::*;

  int n_fail;
  int n_chk;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("SUBSCRIBER",
                $sformatf("PASS  %-28s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("SUBSCRIBER",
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
      `uvm_info("SUBSCRIBER",
                $sformatf("PASS  %-28s got=%0d", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("SUBSCRIBER",
                 $sformatf("FAIL  %-28s got=%0d expected=%0d", what, got, exp))
    end
  endfunction : chk_i

  int_subscriber i_sub;
  item_subscriber o_sub;
  uvm_subscriber #(int) as_int_sub;
  uvm_component by_name;
  string nm;

  initial begin
    uvm_top.finish_on_completion = 0;
    run_test(
      .test_name("sub_test")
    );

    i_sub = built_int;
    nm = i_sub.get_full_name();
    chk_s(
      .what("int subscriber full name"),
      .got(nm),
      .exp("uvm_test_top.env.int_sub")
    );
    nm = i_sub.get_type_name();
    chk_s(
      .what("int subscriber type name"),
      .got(nm),
      .exp("int_subscriber")
    );
    chk_i(
      .what("int parent is env"),
      .got(i_sub.get_parent() == built_env),
      .exp(1)
    );
    chk_i(
      .what("int writes"),
      .got(i_sub.n_written),
      .exp(2)
    );
    chk_i(
      .what("int sum"),
      .got(i_sub.sum),
      .exp(8)
    );

    o_sub = built_item;
    nm = o_sub.get_type_name();
    chk_s(
      .what("item subscriber type name"),
      .got(nm),
      .exp("item_subscriber")
    );
    chk_i(
      .what("item writes"),
      .got(o_sub.n_written),
      .exp(1)
    );
    chk_i(
      .what("item data"),
      .got(o_sub.last_data),
      .exp(42)
    );

    // by type name through the factory
    by_name = factory.create_component_by_name(
      .requested_type_name("int_subscriber"),
      .name("by_name"),
      .parent(null)
    );
    chk_i(
      .what("by name is a subscriber"),
      .got($cast(as_int_sub, by_name)),
      .exp(1)
    );

    `uvm_info("SUBSCRIBER",
              $sformatf("SUBSCRIBER: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
  end
endmodule : t_subscriber
