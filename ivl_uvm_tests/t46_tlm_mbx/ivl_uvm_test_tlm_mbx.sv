// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_tlm_mbx.sv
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
// Checks ivl_uvm_tlm_mbx, the typed mailbox behind the TLM ports: first in,
// first out order for an int and for a class payload, the bound, the try_
// calls on an empty and on a full mailbox, a get that waits for a put, a put
// that waits for a get, and two getters that wait for the same mailbox (each
// gets one entry; which of them is served first is not defined). Prints PASS
// or FAIL per check and a final summary line.
package tlm_mbx_test_pkg;
  import ivl_uvm_pkg::*;

  class my_item extends uvm_sequence_item;
    int val;

    function new(
      string name = "my_item"
    );
      super.new(
        .name(name)
      );
    endfunction : new
  endclass : my_item
endpackage : tlm_mbx_test_pkg

module t_tlm_mbx;
  import ivl_uvm_pkg::*;
  import tlm_mbx_test_pkg::*;

  int n_fail;
  int n_chk;

  // Filled in by the waiting processes.
  string log_get;
  string log_put;
  string log_two;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("MBX",
                $sformatf("PASS  %-30s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("MBX",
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
      `uvm_info("MBX",
                $sformatf("PASS  %-30s got=%0d", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("MBX",
                 $sformatf("FAIL  %-30s got=%0d expected=%0d", what, got, exp))
    end
  endfunction : chk_i

  // One int mailbox without a bound: order and the try_ calls.
  task automatic test_int_fifo();
    ivl_uvm_tlm_mbx #(int) mbx;
    int v;
    string order;
    mbx = new();
    chk_i(
      .what("new mailbox is empty"),
      .got(mbx.is_empty()),
      .exp(1)
    );
    chk_i(
      .what("unbounded is never full"),
      .got(mbx.is_full()),
      .exp(0)
    );
    chk_i(
      .what("try_get on empty returns 0"),
      .got(mbx.try_get(v)),
      .exp(0)
    );
    chk_i(
      .what("try_peek on empty returns 0"),
      .got(mbx.try_peek(v)),
      .exp(0)
    );
    repeat (4) begin
      chk_i(
        .what("try_put returns 1"),
        .got(mbx.try_put(10 + mbx.num())),
        .exp(1)
      );
    end
    chk_i(
      .what("num after four puts"),
      .got(mbx.num()),
      .exp(4)
    );
    void'(mbx.try_peek(v));
    chk_i(
      .what("peek leaves the entry"),
      .got(v * 100 + mbx.num()),
      .exp(1004)
    );
    order = "";
    while (mbx.try_get(v)) begin
      order = {order, $sformatf("%0d ", v)};
    end
    chk_s(
      .what("int values come out in order"),
      .got(order),
      .exp("10 11 12 13 ")
    );
    chk_i(
      .what("empty again after the gets"),
      .got(mbx.is_empty()),
      .exp(1)
    );
  endtask : test_int_fifo

  // A bound of 2 with class payloads: the same handle comes out.
  task automatic test_bound_class();
    ivl_uvm_tlm_mbx #(my_item) mbx;
    my_item a;
    my_item b;
    my_item c;
    my_item r;
    mbx = new(2);
    a = new("a");
    b = new("b");
    c = new("c");
    chk_i(
      .what("bound is reported"),
      .got(mbx.bound()),
      .exp(2)
    );
    chk_i(
      .what("first put fits"),
      .got(mbx.try_put(a)),
      .exp(1)
    );
    chk_i(
      .what("second put fits"),
      .got(mbx.try_put(b)),
      .exp(1)
    );
    chk_i(
      .what("mailbox is full at the bound"),
      .got(mbx.is_full()),
      .exp(1)
    );
    chk_i(
      .what("third put is refused"),
      .got(mbx.try_put(c)),
      .exp(0)
    );
    void'(mbx.try_get(r));
    chk_i(
      .what("first out is the first in"),
      .got(r == a),
      .exp(1)
    );
    chk_i(
      .what("put fits after a get"),
      .got(mbx.try_put(c)),
      .exp(1)
    );
    void'(mbx.try_get(r));
    chk_i(
      .what("second out is the second in"),
      .got(r == b),
      .exp(1)
    );
    void'(mbx.try_get(r));
    chk_i(
      .what("third out is the third in"),
      .got(r == c),
      .exp(1)
    );
  endtask : test_bound_class

  // A get that waits for a put, and a put that waits for a get.
  task automatic test_blocking();
    ivl_uvm_tlm_mbx #(int) free_mbx;
    ivl_uvm_tlm_mbx #(int) one_mbx;
    free_mbx = new();
    one_mbx = new(1);
    fork
      begin
        int v;
        free_mbx.get(v);
        log_get = $sformatf("got %0d at %0d", v, $time);
      end
      begin
        #25;
        free_mbx.put(7);
      end
    join
    chk_s(
      .what("get waits for the put"),
      .got(log_get),
      .exp("got 7 at 25")
    );
    void'(one_mbx.try_put(1));
    fork
      begin
        one_mbx.put(2);
        log_put = $sformatf("put done at %0d", $time);
      end
      begin
        int v;
        #40;
        one_mbx.get(v);
      end
    join
    chk_s(
      .what("put waits for the get"),
      .got(log_put),
      .exp("put done at 65")
    );
  endtask : test_blocking

  // Two getters wait for one mailbox; two puts at different times. Each value
  // goes to exactly one getter. Which getter is served first is not defined:
  // every waiter wakes on the same event and the simulator picks the order.
  task automatic test_two_getters();
    ivl_uvm_tlm_mbx #(int) mbx;
    time t0;
    int va;
    int vb;
    mbx = new();
    t0 = $time;
    va = 0;
    vb = 0;
    fork
      begin
        mbx.get(va);
        log_two = {log_two, $sformatf("%0d ", $time - t0)};
      end
      begin
        #1;
        mbx.get(vb);
        log_two = {log_two, $sformatf("%0d ", $time - t0)};
      end
      begin
        #10;
        mbx.put(1);
        #10;
        mbx.put(2);
      end
    join
    chk_i(
      .what("both getters got a value"),
      .got(va * vb),
      .exp(2)
    );
    chk_i(
      .what("each value went to one getter"),
      .got(va + vb),
      .exp(3)
    );
    chk_s(
      .what("getters were served at 10, 20"),
      .got(log_two),
      .exp("10 20 ")
    );
    chk_i(
      .what("nothing is left"),
      .got(mbx.num()),
      .exp(0)
    );
  endtask : test_two_getters

  initial begin
    test_int_fifo();
    test_bound_class();
    test_blocking();
    test_two_getters();

    `uvm_info("MBX",
              $sformatf("MBX: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
    $finish;
  end
endmodule : t_tlm_mbx
