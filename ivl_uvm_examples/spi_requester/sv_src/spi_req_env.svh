// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_env.svh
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
class spi_req_env extends uvm_env;
  spi_req_agent spi_req_agent_0;

  `uvm_component_utils(spi_req_env)

  // Creates the env with the given name below parent.
  extern function new(string name, uvm_component parent);

  // Makes the agent active through uvm_config_db, then creates it.
  extern virtual function void build_phase(uvm_phase phase);
endclass : spi_req_env

function spi_req_env::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function void spi_req_env::build_phase(uvm_phase phase);
  super.build_phase(phase);
  uvm_config_db #(uvm_bitstream_t)::set(this, "spi_req_agent", "is_active", UVM_ACTIVE);
  spi_req_agent_0 = spi_req_agent::type_id::create("spi_req_agent", this);
endfunction : build_phase
