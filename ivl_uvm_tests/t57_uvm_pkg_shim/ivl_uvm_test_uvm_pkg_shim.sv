// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_uvm_pkg_shim.sv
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
// The BCL spelling: import uvm_pkg::*, `include "uvm_macros.svh" and the
// package-qualified run_test. Compiled through uvm_pkg.sv. As in the BCL,
// run_test ends the simulation (finish_on_completion), so the check that the
// run phase ran is made in check_phase and prints PASS or an error.
`include "uvm_macros.svh"

module t_uvm_pkg_shim;
  import uvm_pkg::*;

  bit ran;

  class shim_test extends uvm_test;
    `uvm_component_utils(shim_test)

    function new(
      string name,
      uvm_component parent
    );
      super.new(name, parent);
    endfunction : new

    virtual task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      `uvm_info("SHIM", "run phase of a test written for the BCL", UVM_NONE)
      ran = 1;
      phase.drop_objection(this);
    endtask : run_phase

    virtual function void check_phase(uvm_phase phase);
      if (ran) begin
        `uvm_info("SHIM", "PASS  run phase ran through uvm_pkg", UVM_NONE)
      end
      else begin
        `uvm_error("SHIM", "FAIL  run phase did not run")
      end
    endfunction : check_phase
  endclass : shim_test

  initial begin
    uvm_pkg::run_test("shim_test");
  end
endmodule : t_uvm_pkg_shim
