// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_seq_item_channel.svh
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
`ifndef IVL_UVM_SEQ_ITEM_CHANNEL_SVH
`define IVL_UVM_SEQ_ITEM_CHANNEL_SVH

// A one item mailbox between a sequencer and its driver, used until the TLM
// ports are available. The sequencer puts the item in; the driver reads it
// with get_next_item and removes it with item_done.
class ivl_uvm_seq_item_channel #(type REQ = uvm_sequence_item,
                                 type RSP = REQ);
  protected uvm_sequencer_base m_ivl_uvm_sqr;
  protected REQ m_ivl_uvm_item;
  protected bit m_ivl_uvm_full;
  // Set from get_next_item until item_done.
  protected bit m_ivl_uvm_requested;

  // Creates an empty channel belonging to the sequencer sqr.
  extern function new (uvm_sequencer_base sqr);

  // Stores t and returns 1, or returns 0 if an item is already there.
  extern function bit try_put (REQ t);

  // Removes the item into t and returns 1, or returns 0 if there is none.
  extern function bit try_get (ref REQ t);

  // Blocks until an item is there and returns it without removing it.
  extern virtual task peek (output REQ t);

  // Blocks until an item is there and returns it to the driver.
  extern virtual task get_next_item (output REQ t);

  // Removes the item and tells the sequencer that the driver is done with it.
  extern virtual function void item_done (RSP item = null);
endclass : ivl_uvm_seq_item_channel

function ivl_uvm_seq_item_channel::new (uvm_sequencer_base sqr);
  m_ivl_uvm_sqr = sqr;
  m_ivl_uvm_full = 0;
  m_ivl_uvm_requested = 0;
endfunction : new

function bit ivl_uvm_seq_item_channel::try_put (REQ t);
  if (m_ivl_uvm_full) begin
    return 0;
  end
  m_ivl_uvm_item = t;
  m_ivl_uvm_full = 1;
  -> m_ivl_uvm_req_changed;
  return 1;
endfunction : try_put

function bit ivl_uvm_seq_item_channel::try_get (ref REQ t);
  if (!m_ivl_uvm_full) begin
    return 0;
  end
  t = m_ivl_uvm_item;
  m_ivl_uvm_item = null;
  m_ivl_uvm_full = 0;
  return 1;
endfunction : try_get

task ivl_uvm_seq_item_channel::peek (output REQ t);
  while (!m_ivl_uvm_full) begin
    @(m_ivl_uvm_req_changed);
  end
  t = m_ivl_uvm_item;
endtask : peek

task ivl_uvm_seq_item_channel::get_next_item (output REQ t);
  if (m_ivl_uvm_requested) begin
    m_ivl_uvm_sqr.uvm_report_error(m_ivl_uvm_sqr.get_full_name(),
      "Get_next_item called twice without item_done or get in between", UVM_NONE);
  end
  m_ivl_uvm_requested = 1;
  this.peek(t);
endtask : get_next_item

function void ivl_uvm_seq_item_channel::item_done (RSP item = null);
  REQ t;
  m_ivl_uvm_requested = 0;
  if (item != null) begin
    m_ivl_uvm_sqr.uvm_report_error(m_ivl_uvm_sqr.get_full_name(),
      "item_done with a response is not supported yet", UVM_NONE);
  end
  if (this.try_get(t) == 0) begin
    m_ivl_uvm_sqr.uvm_report_fatal(m_ivl_uvm_sqr.get_full_name(),
      {"Item_done() called with no outstanding requests.",
       " Each call to item_done() must be paired with a previous call to get_next_item()."},
      UVM_NONE);
  end
  else begin
    m_ivl_uvm_sqr.m_ivl_uvm_item_done(t.get_sequence_id(),
                                      t.get_transaction_id());
  end
endfunction : item_done

`endif // IVL_UVM_SEQ_ITEM_CHANNEL_SVH
