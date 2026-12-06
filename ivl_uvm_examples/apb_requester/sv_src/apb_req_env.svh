// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_env.svh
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
class apb_req_env extends uvm_env;
  apb_req_agent apb_req_agent_0;

  `uvm_component_utils(apb_req_env)

  // Creates the env with the given name below parent.
  extern function new(string name, uvm_component parent);

  // Creates the agent and makes it active.
  extern virtual function void build_phase(uvm_phase phase);
endclass : apb_req_env

function apb_req_env::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function void apb_req_env::build_phase(uvm_phase phase);
  super.build_phase(phase);
  apb_req_agent_0 = apb_req_agent::type_id::create("apb_req_agent", this);
  // set by assignment (no set_config / uvm_config_db yet), before the
  // agent's build_phase runs
  apb_req_agent_0.is_active = UVM_ACTIVE;
endfunction : build_phase
