// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_tlm_mbx.svh
// Authors: Srinivasan Venkataramanan, Ajeetha Kumari Venkatesan
// Copyright (c) 2026 AsFigo (https://www.asfigo.com)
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
`ifdef IVL_UVM
`ifndef IVL_UVM_TLM_MBX_SVH
`define IVL_UVM_TLM_MBX_SVH

// Triggered whenever an ivl_uvm_tlm_mbx gains or loses an entry. Icarus has no
// event in a class and no wait on a class property, so every mailbox shares
// this event and each waiter rechecks its own mailbox after it wakes up.
event m_ivl_uvm_tlm_mbx_changed;

// One entry of an ivl_uvm_tlm_mbx. T has no default type on purpose: a default
// would make Icarus elaborate a default specialization.
class ivl_uvm_tlm_mbx_node #(type T);
  T val;
  ivl_uvm_tlm_mbx_node #(T) next;
endclass : ivl_uvm_tlm_mbx_node

// A typed FIFO mailbox for the TLM ports. It stands in for the SystemVerilog
// mailbox and the UVM tlm_fifo, which Icarus does not support yet. A bound of 0
// makes it unbounded; a bound of n makes put wait while n entries are held.
// T has no default type on purpose: use ivl_uvm_tlm_mbx #(T).
//
// The blocking calls do not advance simulation time while they wait; they
// resume in the time step in which another process puts or gets an entry.
class ivl_uvm_tlm_mbx #(type T);
  protected ivl_uvm_tlm_mbx_node #(T) m_ivl_uvm_head;
  protected ivl_uvm_tlm_mbx_node #(T) m_ivl_uvm_tail;
  protected int m_ivl_uvm_size;
  protected int m_ivl_uvm_bound;

  // Creates an empty mailbox that holds at most bound entries (0 or less: no
  // limit).
  extern function new (int bound = 0);

  // Returns the number of entries held.
  extern virtual function int num ();

  // Returns the most entries the mailbox holds (0: no limit).
  extern virtual function int bound ();

  // Returns 1 when the mailbox holds no entry.
  extern virtual function bit is_empty ();

  // Returns 1 when the mailbox holds as many entries as its bound.
  extern virtual function bit is_full ();

  // Adds item at the end and returns 1, or returns 0 when the mailbox is full.
  extern virtual function bit try_put (T item);

  // Blocks while the mailbox is full, then adds item at the end.
  extern virtual task put (T item);

  // Removes the first entry into item and returns 1, or returns 0 when empty.
  extern virtual function bit try_get (ref T item);

  // Blocks while the mailbox is empty, then removes the first entry into item.
  extern virtual task get (output T item);

  // Copies the first entry into item and returns 1, or returns 0 when empty.
  extern virtual function bit try_peek (ref T item);

  // Blocks while the mailbox is empty, then copies the first entry into item.
  extern virtual task peek (output T item);
endclass : ivl_uvm_tlm_mbx

function ivl_uvm_tlm_mbx::new (int bound = 0);
  m_ivl_uvm_head = null;
  m_ivl_uvm_tail = null;
  m_ivl_uvm_size = 0;
  m_ivl_uvm_bound = (bound > 0) ? bound : 0;
endfunction : new

function int ivl_uvm_tlm_mbx::num ();
  return m_ivl_uvm_size;
endfunction : num

function int ivl_uvm_tlm_mbx::bound ();
  return m_ivl_uvm_bound;
endfunction : bound

function bit ivl_uvm_tlm_mbx::is_empty ();
  return (m_ivl_uvm_size == 0);
endfunction : is_empty

function bit ivl_uvm_tlm_mbx::is_full ();
  return (m_ivl_uvm_bound > 0 && m_ivl_uvm_size >= m_ivl_uvm_bound);
endfunction : is_full

function bit ivl_uvm_tlm_mbx::try_put (T item);
  ivl_uvm_tlm_mbx_node #(T) n;
  ivl_uvm_tlm_mbx_node #(T) last;
  if (this.is_full()) begin
    return 0;
  end
  n = new;
  n.val = item;
  n.next = null;
  // a member of a class-handle property is not supported: use a local
  last = m_ivl_uvm_tail;
  if (last == null) begin
    m_ivl_uvm_head = n;
  end
  else begin
    last.next = n;
  end
  m_ivl_uvm_tail = n;
  m_ivl_uvm_size++;
  -> m_ivl_uvm_tlm_mbx_changed;
  return 1;
endfunction : try_put

task ivl_uvm_tlm_mbx::put (T item);
  while (this.is_full()) begin
    @(m_ivl_uvm_tlm_mbx_changed);
  end
  void'(this.try_put(item));
endtask : put

function bit ivl_uvm_tlm_mbx::try_get (ref T item);
  ivl_uvm_tlm_mbx_node #(T) n;
  if (m_ivl_uvm_size == 0) begin
    return 0;
  end
  n = m_ivl_uvm_head;
  item = n.val;
  m_ivl_uvm_head = n.next;
  if (m_ivl_uvm_head == null) begin
    m_ivl_uvm_tail = null;
  end
  m_ivl_uvm_size--;
  -> m_ivl_uvm_tlm_mbx_changed;
  return 1;
endfunction : try_get

task ivl_uvm_tlm_mbx::get (output T item);
  while (m_ivl_uvm_size == 0) begin
    @(m_ivl_uvm_tlm_mbx_changed);
  end
  void'(this.try_get(item));
endtask : get

function bit ivl_uvm_tlm_mbx::try_peek (ref T item);
  ivl_uvm_tlm_mbx_node #(T) n;
  if (m_ivl_uvm_size == 0) begin
    return 0;
  end
  n = m_ivl_uvm_head;
  item = n.val;
  return 1;
endfunction : try_peek

task ivl_uvm_tlm_mbx::peek (output T item);
  while (m_ivl_uvm_size == 0) begin
    @(m_ivl_uvm_tlm_mbx_changed);
  end
  void'(this.try_peek(item));
endtask : peek

`endif // IVL_UVM_TLM_MBX_SVH
`endif // IVL_UVM
