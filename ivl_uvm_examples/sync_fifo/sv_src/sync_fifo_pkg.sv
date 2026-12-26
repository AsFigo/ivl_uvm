// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: sync_fifo_pkg.sv
// Author(s): Divakar Anandevanahalli, VerifWorks, India
//
// Copyright (c) 2026 Divakar Anandevanahalli, VerifWorks, India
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
package sync_fifo_pkg;

  import ivl_uvm_pkg::*;

  parameter DATA_WIDTH = 8;
  parameter FIFO_DEPTH = 16;
  parameter ADDR_WIDTH = 4;


  `include "sync_fifo_transaction.svh"
  `include "sync_fifo_sequencer.svh"
  `include "sync_fifo_driver.svh"
  `include "sync_fifo_monitor.svh"
  `include "sync_fifo_scoreboard.svh"
  `include "sync_fifo_agent.svh"
  `include "sync_fifo_env.svh"
  `include "sync_fifo_directed_seq.svh"
  `include "sync_fifo_directed_test.svh"

endpackage : sync_fifo_pkg
