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

// The driver's side of the sequencer connection, used until the TLM ports are
// available. connect stores the sequencer's seq_item_export; the other calls
// are passed on to it.
class ivl_uvm_seq_item_port #(type REQ = uvm_sequence_item,
                              type RSP = REQ);
  protected uvm_component m_ivl_uvm_parent;
  protected string m_ivl_uvm_name;
  protected ivl_uvm_seq_item_channel #(REQ, RSP) m_ivl_uvm_channel;

  // Creates the unconnected port called name in the component parent.
  extern function new (string name,
                       uvm_component parent);

  // Connects the port to a sequencer's seq_item_export.
  extern virtual function void connect (ivl_uvm_seq_item_channel #(REQ, RSP) provider);

  // Blocks until the sequencer has an item and returns it.
  extern virtual task get_next_item (output REQ t);

  // Tells the sequencer that the driver is done with the item.
  extern virtual function void item_done (RSP item = null);

  // Ends the simulation if the port was never connected.
  extern protected function void m_ivl_uvm_check_connected ();
endclass : ivl_uvm_seq_item_port

function ivl_uvm_seq_item_port::new (string name,
                                     uvm_component parent);
  m_ivl_uvm_name = name;
  m_ivl_uvm_parent = parent;
endfunction : new

function void ivl_uvm_seq_item_port::connect (ivl_uvm_seq_item_channel #(REQ, RSP) provider);
  m_ivl_uvm_channel = provider;
endfunction : connect

task ivl_uvm_seq_item_port::get_next_item (output REQ t);
  this.m_ivl_uvm_check_connected();
  m_ivl_uvm_channel.get_next_item(t);
endtask : get_next_item

function void ivl_uvm_seq_item_port::item_done (RSP item = null);
  this.m_ivl_uvm_check_connected();
  m_ivl_uvm_channel.item_done(item);
endfunction : item_done

function void ivl_uvm_seq_item_port::m_ivl_uvm_check_connected ();
  if (m_ivl_uvm_channel == null) begin
    m_ivl_uvm_parent.uvm_report_fatal("NOCONN",
      {m_ivl_uvm_name, " is not connected to a sequencer"}, UVM_NONE);
  end
endfunction : m_ivl_uvm_check_connected

`endif // IVL_UVM_SEQ_ITEM_PORT_SVH
