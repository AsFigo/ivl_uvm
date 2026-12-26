// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_finish_on_completion.sv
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
// run_test ends the simulation by itself (uvm_root finish_on_completion, default 1),
// as in the BCL, although a clock keeps running. The test counts 20 clock
// cycles in its run phase, checks the count in check_phase, and does not call
// $finish. The report summary is printed once, then "$finish called" appears.
// The watchdog only fires if run_test fails to end the simulation.
module t_finish_on_completion;
  import ivl_uvm_pkg::*;

  bit clk;
  int cycles;

  always #5 clk = ~clk;

  class fin_test extends uvm_test;
    `uvm_component_utils(fin_test)

    function new(
      string name,
      uvm_component parent
    );
      super.new(name, parent);
    endfunction : new

    virtual task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      repeat (20) begin
        @(posedge clk);
        cycles++;
      end
      phase.drop_objection(this);
    endtask : run_phase

    virtual function void check_phase(uvm_phase phase);
      if (cycles == 20) begin
        `uvm_info("FINISH", "PASS  20 clock cycles seen in the run phase", UVM_NONE)
      end
      else begin
        `uvm_error("FINISH", $sformatf("FAIL  %0d clock cycles seen, expected 20", cycles))
      end
    endfunction : check_phase
  endclass : fin_test

  initial begin
    run_test("fin_test");
  end

  initial begin
    #10000;
    `uvm_error("FINISH", "FAIL  run_test did not end the simulation")
    $finish;
  end
endmodule : t_finish_on_completion
