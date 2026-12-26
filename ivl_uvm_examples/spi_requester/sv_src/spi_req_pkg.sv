// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_pkg.sv
// Author(s): Ben Cohen, VHDLCohen Publishing (www.systemverilog.us)
//
// Copyright (c) 2026 Ben Cohen, VHDLCohen Publishing (www.systemverilog.us)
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
// Package of the SPI requester UVC: transaction, sequencer, driver, monitor,
// scoreboard, agent, env, a directed and a $urandom sequence, and their tests.
//
// Frame (SPI mode 0, MSB first, 16 SCLK cycles while CS_N is low):
//   byte 0 (MOSI): {wr, addr[6:0]}   wr = 1 write, 0 read
//   byte 1       : write -> data on MOSI; read -> data on MISO
package spi_req_pkg;
  import ivl_uvm_pkg::*;

  parameter ADDR_WIDTH = 7;
  parameter DATA_WIDTH = 8;

  typedef enum {
    RD,
    WR
  } spi_kind_e;

  // Scoreboard memory: fixed-size arrays collapse inside a class on Icarus,
  // so they live in the package.
  bit [DATA_WIDTH-1:0] g_spi_mem    [0:(2**ADDR_WIDTH)-1];
  bit                  g_spi_written[0:(2**ADDR_WIDTH)-1];

  `include "spi_req_xactn.svh"
  `include "spi_req_sequencer.svh"
  `include "spi_req_driver.svh"
  `include "spi_req_monitor.svh"
  `include "spi_req_scoreboard.svh"
  `include "spi_req_agent.svh"
  `include "spi_req_env.svh"
  `include "spi_req_directed_seq.svh"
  `include "spi_req_urandom_seq.svh"
  `include "spi_req_tests.svh"
endpackage : spi_req_pkg
