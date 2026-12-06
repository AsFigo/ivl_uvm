// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_pkg.sv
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
// Inspired by the APB2 Master UVC of Go2UVM (https://github.com/go2uvm/go2uvm).
// Package of the APB requester UVC: transaction, sequencer, driver, monitor,
// scoreboard, agent, env, a directed sequence and a directed test.
package apb_req_pkg;
  import ivl_uvm_pkg::*;

  parameter ADDR_WIDTH = 8;
  parameter DATA_WIDTH = 8;

  typedef enum {
    RD,
    WR
  } apb_kind_e;

  // The scoreboard memory. A fixed-size array inside a class collapses to one
  // element on current Icarus, so it lives in the package.
  bit                           [DATA_WIDTH-1:0] g_apb_mem[0:255];
  bit g_apb_written                                       [0:255];

  // Where the testbench top hands the interface to the agent (stands in for
  // uvm_config_db, which is not available yet).
  virtual apb_req_if g_apb_vif;

  `include "apb_req_xactn.svh"
  `include "apb_req_sequencer.svh"
  `include "apb_req_driver.svh"
  `include "apb_req_input_monitor.svh"
  `include "apb_req_scoreboard.svh"
  `include "apb_req_agent.svh"
  `include "apb_req_env.svh"
  `include "apb_req_directed_seq.svh"
  `include "apb_req_directed_test.svh"
endpackage : apb_req_pkg
