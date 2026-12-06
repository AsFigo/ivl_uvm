// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_completer_dut.sv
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
// AMBA APB2 completer with a 256 x 8 memory, for the APB requester UVC.
//
// Transfer timing as in the APB specification:
//   setup  cycle: PSELx = 1, PENABLE = 0, address, direction and write data valid
//   access cycle: PSELx = 1, PENABLE = 1, signals unchanged; the transfer
//                 completes at the clock edge that ends this cycle
// A write is committed at the edge that ends the access cycle. A read
// returns its data in the access cycle: PRDATA is loaded at the edge that
// ends the setup cycle. There is no wait state (APB2 has no PREADY) and no
// error response (no PSLVERR).
////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ns
module apb_completer_dut #(
    parameter int ADDR_WIDTH = 8,
    parameter int DATA_WIDTH = 8
) (
    input  logic                  PCLK,
    input  logic                  PRESETn,
    input  logic                  PSELx,
    input  logic                  PENABLE,
    input  logic                  PWRITE,
    input  logic [ADDR_WIDTH-1:0] PADDR,
    input  logic [DATA_WIDTH-1:0] PWDATA,
    output logic [DATA_WIDTH-1:0] PRDATA
);

  logic [DATA_WIDTH-1:0] mem[0:(2**ADDR_WIDTH)-1];

  // Memory starts at zero, so a read of an address never written is defined.
  initial begin
    for (int i = 0; i < 2 ** ADDR_WIDTH; i++) begin
      mem[i] = '0;
    end
  end

  // Write: commit at the edge that ends the access cycle.
  always @(posedge PCLK) begin
    if (PSELx && PENABLE && PWRITE) begin
      mem[PADDR] <= PWDATA;
    end
  end

  // Read: load PRDATA at the edge that ends the setup cycle, so the data is
  // valid throughout the access cycle. Reset clears it.
  always @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
      PRDATA <= '0;
    end else begin
      if (PSELx && !PENABLE && !PWRITE) begin
        PRDATA <= mem[PADDR];
      end
    end
  end

endmodule : apb_completer_dut
