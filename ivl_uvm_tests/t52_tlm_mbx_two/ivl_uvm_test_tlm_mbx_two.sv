// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_tlm_mbx_two.sv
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
// Two ivl_uvm_tlm_mbx objects used at the same time. Each mailbox has its own
// change event, so a put or get on one mailbox must not satisfy or release a
// waiter of the other: a getter waits for its own mailbox only, a putter
// blocked on a full mailbox waits for a get on its own mailbox only, and
// waiters on both mailboxes are served at the right times. Prints PASS or FAIL
// per check and a final summary line.
module t_tlm_mbx_two;
  import ivl_uvm_pkg::*;

  int n_fail;
  int n_chk;

  // Filled in by the waiting processes.
  string log_a;
  string log_b;
  string log_put_a;
  string log_put_b;

  function void chk_s(
    string what,
    string got,
    string exp
  );
    n_chk++;
    if (got == exp) begin
      `uvm_info("MBX2",
                $sformatf("PASS  %-30s got='%s'", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("MBX2",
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
      `uvm_info("MBX2",
                $sformatf("PASS  %-30s got=%0d", what, got),
                UVM_NONE)
    end
    else begin
      n_fail++;
      `uvm_error("MBX2",
                 $sformatf("FAIL  %-30s got=%0d expected=%0d", what, got, exp))
    end
  endfunction : chk_i

  // One getter per mailbox. B is filled first, then A. The getter of A must
  // stay blocked while B gets its entry.
  task automatic test_getters();
    ivl_uvm_tlm_mbx #(int) mbx_a;
    ivl_uvm_tlm_mbx #(int) mbx_b;
    time t0;
    mbx_a = new();
    mbx_b = new();
    t0 = $time;
    fork
      begin
        int v;
        mbx_a.get(v);
        log_a = $sformatf("A got %0d at %0d", v, $time - t0);
      end
      begin
        int v;
        mbx_b.get(v);
        log_b = $sformatf("B got %0d at %0d", v, $time - t0);
      end
      begin
        #10;
        mbx_b.put(22);
        #10;
        mbx_a.put(11);
      end
    join
    chk_s(
      .what("getter of B served by put to B"),
      .got(log_b),
      .exp("B got 22 at 10")
    );
    chk_s(
      .what("getter of A not served by B"),
      .got(log_a),
      .exp("A got 11 at 20")
    );
    chk_i(
      .what("both mailboxes empty"),
      .got(mbx_a.num() + mbx_b.num()),
      .exp(0)
    );
  endtask : test_getters

  // Two full mailboxes of bound 1, one blocked putter on each. A get on B
  // releases the putter of B only; the putter of A waits for its own get.
  task automatic test_putters();
    ivl_uvm_tlm_mbx #(int) mbx_a;
    ivl_uvm_tlm_mbx #(int) mbx_b;
    int v;
    time t0;
    mbx_a = new(1);
    mbx_b = new(1);
    void'(mbx_a.try_put(1));
    void'(mbx_b.try_put(2));
    t0 = $time;
    fork
      begin
        mbx_a.put(3);
        log_put_a = $sformatf("put A done at %0d", $time - t0);
      end
      begin
        mbx_b.put(4);
        log_put_b = $sformatf("put B done at %0d", $time - t0);
      end
      begin
        int w;
        #10;
        mbx_b.get(w);
        #10;
        mbx_a.get(w);
      end
    join
    chk_s(
      .what("putter of B released by get on B"),
      .got(log_put_b),
      .exp("put B done at 10")
    );
    chk_s(
      .what("putter of A not released by B"),
      .got(log_put_a),
      .exp("put A done at 20")
    );
    void'(mbx_a.try_get(v));
    chk_i(
      .what("A holds the entry put last"),
      .got(v),
      .exp(3)
    );
    void'(mbx_b.try_get(v));
    chk_i(
      .what("B holds the entry put last"),
      .got(v),
      .exp(4)
    );
  endtask : test_putters

  initial begin
    test_getters();
    test_putters();

    `uvm_info("MBX2",
              $sformatf("MBX2: %s (%0d checks, %0d failed)",
                        (n_fail == 0) ? "PASS" : "FAIL", n_chk, n_fail),
              UVM_NONE)
    $finish;
  end
endmodule : t_tlm_mbx_two
