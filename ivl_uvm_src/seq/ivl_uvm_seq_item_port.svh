// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_seq_item_port.svh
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
`ifndef IVL_UVM_SEQ_ITEM_PORT_SVH
`define IVL_UVM_SEQ_ITEM_PORT_SVH

// The name the driver's port had before the TLM ports were ported. Kept so
// that existing code compiles; new code uses uvm_seq_item_pull_port.
class ivl_uvm_seq_item_port #(type REQ = uvm_sequence_item,
                              type RSP = REQ) extends uvm_seq_item_pull_port #(REQ, RSP);

  // Creates the unconnected port called name in the component parent.
  extern function new (string name,
                       uvm_component parent);

  // Returns the type name of this class.
  extern virtual function string get_type_name ();
endclass : ivl_uvm_seq_item_port

function ivl_uvm_seq_item_port::new (string name,
                                     uvm_component parent);
  super.new(name, parent);
endfunction : new

function string ivl_uvm_seq_item_port::get_type_name ();
  return "ivl_uvm_seq_item_port";
endfunction : get_type_name

`endif // IVL_UVM_SEQ_ITEM_PORT_SVH
