// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: apb_req_sequencer.svh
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
class apb_req_sequencer extends uvm_sequencer #(apb_req_xactn);
  `uvm_component_utils(apb_req_sequencer)

  // Creates the sequencer with the given name below parent.
  extern function new(string name, uvm_component parent);
endclass : apb_req_sequencer

function apb_req_sequencer::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new
