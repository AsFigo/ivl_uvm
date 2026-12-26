// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: sync_fifo_env.svh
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
class sync_fifo_env extends uvm_env;

  sync_fifo_agent sync_fifo_agent_0;

  `uvm_component_utils(sync_fifo_env)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);

endclass : sync_fifo_env

function sync_fifo_env::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function void sync_fifo_env::build_phase(uvm_phase phase);
  super.build_phase(phase);

  uvm_config_db #(uvm_bitstream_t)::set(this, "sync_fifo_agent", "is_active", UVM_ACTIVE);

  sync_fifo_agent_0 =
      sync_fifo_agent::type_id::create("sync_fifo_agent", this);
endfunction : build_phase
