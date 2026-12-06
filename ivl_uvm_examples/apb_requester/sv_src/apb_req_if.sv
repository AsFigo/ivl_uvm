// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_if.sv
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
// APB requester interface: plain signals, no clocking blocks or modports.
`timescale 1ns / 1ns
interface apb_req_if (
    input logic pclk
);
  logic       pselx;
  logic       presetn;
  logic       pwrite;
  logic       penable;
  logic [7:0] pwdata;
  logic [7:0] paddr;
  logic [7:0] prdata;
endinterface : apb_req_if
