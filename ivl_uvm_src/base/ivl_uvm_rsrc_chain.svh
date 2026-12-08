// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: ivl_uvm_rsrc_chain.svh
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
`ifdef IVL_UVM
`ifndef IVL_UVM_RSRC_CHAIN_SVH
`define IVL_UVM_RSRC_CHAIN_SVH

typedef class uvm_resource_base;

`include "base/ivl_uvm_rsrc_node.svh"

// An ordered list of resources: the IVL_UVM stand-in for the BCL queue
// uvm_resource_types::rsrc_q_t (a uvm_queue of uvm_resource_base, whose methods
// size, get, push_front, push_back, insert, delete, pop_front and pop_back it
// has, with the same warnings), because Icarus
// does not support a queue of class handles. Index 0 is the front.
//
// Notes for Icarus: a member of a class-handle property (m_head.next) is not
// supported, so handles are copied to locals before the member is selected.
class ivl_uvm_rsrc_chain;
  protected ivl_uvm_rsrc_node m_ivl_uvm_head;
  protected ivl_uvm_rsrc_node m_ivl_uvm_tail;
  protected int m_ivl_uvm_size;

  // Creates an empty chain.
  extern function new();

  // Returns the number of resources.
  extern virtual function int size();

  // Adds r at the front.
  extern virtual function void push_front(uvm_resource_base r);

  // Adds r at the back.
  extern virtual function void push_back(uvm_resource_base r);

  // Returns the resource at index (0 is the front); a QUEUEGET warning and
  // null when out of range, as uvm_queue::get.
  extern virtual function uvm_resource_base get(int index);

  // Inserts r before index; a QUEUEINS warning and no insert when index is out
  // of range (index == size() too), as uvm_queue::insert.
  extern virtual function void insert(int index, uvm_resource_base r);

  // Removes the resource at index; every resource when index is -1 (the default);
  // a QUEUEDEL warning when out of range, as uvm_queue::delete.
  extern virtual function void delete(int index = -1);

  // Remove and return the first (last) resource, null when empty.
  extern virtual function uvm_resource_base pop_front();

  // Removes and returns the last resource, null when empty.
  extern virtual function uvm_resource_base pop_back();
endclass : ivl_uvm_rsrc_chain

function ivl_uvm_rsrc_chain::new();
  m_ivl_uvm_head = null;
  m_ivl_uvm_tail = null;
  m_ivl_uvm_size = 0;
endfunction : new

function int ivl_uvm_rsrc_chain::size();
  return m_ivl_uvm_size;
endfunction : size

function void ivl_uvm_rsrc_chain::push_front(uvm_resource_base r);
  ivl_uvm_rsrc_node n;
  n = new;
  n.rsrc = r;
  n.next = m_ivl_uvm_head;
  m_ivl_uvm_head = n;
  if (m_ivl_uvm_tail == null) begin
    m_ivl_uvm_tail = n;
  end
  m_ivl_uvm_size++;
endfunction : push_front

function void ivl_uvm_rsrc_chain::push_back(uvm_resource_base r);
  ivl_uvm_rsrc_node n;
  ivl_uvm_rsrc_node last;
  n = new;
  n.rsrc = r;
  n.next = null;
  last = m_ivl_uvm_tail;
  if (last == null) begin
    m_ivl_uvm_head = n;
  end
  else begin
    last.next = n;
  end
  m_ivl_uvm_tail = n;
  m_ivl_uvm_size++;
endfunction : push_back

function uvm_resource_base ivl_uvm_rsrc_chain::get(int index);
  ivl_uvm_rsrc_node n;
  int i;
  if (index < 0 || index >= m_ivl_uvm_size) begin
    uvm_report_warning("QUEUEGET",
      $sformatf("get: given index out of range for queue of size %0d. Ignoring get request", m_ivl_uvm_size));
    return null;
  end
  n = m_ivl_uvm_head;
  i = 0;
  while (n != null && i < index) begin
    n = n.next;
    i++;
  end
  return n.rsrc;
endfunction : get

function void ivl_uvm_rsrc_chain::insert(int index, uvm_resource_base r);
  ivl_uvm_rsrc_node n;
  ivl_uvm_rsrc_node prev;
  ivl_uvm_rsrc_node cur;
  int i;
  if (index < 0 || index >= m_ivl_uvm_size) begin
    uvm_report_warning("QUEUEINS",
      $sformatf("insert: given index out of range for queue of size %0d. Ignoring insert request", m_ivl_uvm_size));
    return;
  end
  if (index == 0) begin
    this.push_front(r);
    return;
  end
  prev = m_ivl_uvm_head;
  for (i = 1; i < index; i++) begin
    prev = prev.next;
  end
  cur = prev.next;
  n = new;
  n.rsrc = r;
  n.next = cur;
  prev.next = n;
  m_ivl_uvm_size++;
endfunction : insert

function void ivl_uvm_rsrc_chain::delete(int index = -1);
  ivl_uvm_rsrc_node n;
  ivl_uvm_rsrc_node prev;
  int i;
  if (index == -1) begin
    m_ivl_uvm_head = null;
    m_ivl_uvm_tail = null;
    m_ivl_uvm_size = 0;
    return;
  end
  if (index >= m_ivl_uvm_size || index < -1) begin
    uvm_report_warning("QUEUEDEL",
      $sformatf("delete: given index out of range for queue of size %0d. Ignoring delete request", m_ivl_uvm_size));
    return;
  end
  prev = null;
  n = m_ivl_uvm_head;
  for (i = 0; i < index; i++) begin
    prev = n;
    n = n.next;
  end
  if (prev == null) begin
    m_ivl_uvm_head = n.next;
  end
  else begin
    prev.next = n.next;
  end
  if (m_ivl_uvm_tail == n) begin
    m_ivl_uvm_tail = prev;
  end
  m_ivl_uvm_size--;
endfunction : delete

function uvm_resource_base ivl_uvm_rsrc_chain::pop_front();
  uvm_resource_base r;
  if (m_ivl_uvm_size == 0) begin
    return null;
  end
  r = this.get(0);
  this.delete(0);
  return r;
endfunction : pop_front

function uvm_resource_base ivl_uvm_rsrc_chain::pop_back();
  uvm_resource_base r;
  if (m_ivl_uvm_size == 0) begin
    return null;
  end
  r = this.get(m_ivl_uvm_size - 1);
  this.delete(m_ivl_uvm_size - 1);
  return r;
endfunction : pop_back

`endif // IVL_UVM_RSRC_CHAIN_SVH
`endif // IVL_UVM
