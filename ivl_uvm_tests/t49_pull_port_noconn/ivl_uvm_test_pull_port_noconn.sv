// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_test_pull_port_noconn.sv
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
// A uvm_driver whose seq_item_port is never connected to a sequencer asks for
// an item. The port ends the run with the NOCONN fatal error, which is the
// expected result of this test (see expected_fail.list).
package noconn_test_pkg;
  import ivl_uvm_pkg::*;

  class my_item extends uvm_sequence_item;
    function new(
      string name = "my_item"
    );
      super.new(
        .name(name)
      );
    endfunction : new
  endclass : my_item

  class my_driver extends uvm_driver #(my_item);
    `uvm_component_utils(my_driver)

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
      seq_item_port.get_next_item(
        .t(req)
      );
      `uvm_error("NOCONN_T", "get_next_item returned on an unconnected port")
    endtask : run_phase
  endclass : my_driver

  class noconn_test extends uvm_test;
    `uvm_component_utils(noconn_test)

    my_driver drv;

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
      drv = my_driver::type_id::create(
        .name("drv"),
        .parent(this)
      );
    endfunction : build_phase

    task run_phase(uvm_phase phase);
      super.run_phase(phase);
      phase.raise_objection(
        .obj(this)
      );
      #10;
      phase.drop_objection(
        .obj(this)
      );
    endtask : run_phase
  endclass : noconn_test
endpackage : noconn_test_pkg

module t_pull_port_noconn;
  import ivl_uvm_pkg::*;
  import noconn_test_pkg::*;

  initial begin
    uvm_top.finish_on_completion = 0;
    run_test(
      .test_name("noconn_test")
    );
  end
endmodule : t_pull_port_noconn
