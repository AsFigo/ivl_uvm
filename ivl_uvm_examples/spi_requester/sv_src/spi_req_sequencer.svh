// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_sequencer.svh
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
class spi_req_sequencer extends uvm_sequencer #(spi_req_xactn);
  `uvm_component_utils(spi_req_sequencer)

  // Creates the sequencer with the given name below parent.
  extern function new(string name, uvm_component parent);
endclass : spi_req_sequencer

function spi_req_sequencer::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new
