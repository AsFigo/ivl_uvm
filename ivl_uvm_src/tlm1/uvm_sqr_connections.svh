//
//-----------------------------------------------------------------------------
//   Copyright 2007-2011 Mentor Graphics Corporation
//   Copyright 2007-2010 Cadence Design Systems, Inc.
//   Copyright 2010 Synopsys, Inc.
//   All Rights Reserved Worldwide
//
//   Licensed under the Apache License, Version 2.0 (the
//   "License"); you may not use this file except in
//   compliance with the License.  You may obtain a copy of
//   the License at
//
//       http://www.apache.org/licenses/LICENSE-2.0
//
//   Unless required by applicable law or agreed to in
//   writing, software distributed under the License is
//   distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR
//   CONDITIONS OF ANY KIND, either express or implied.  See
//   the License for the specific language governing
//   permissions and limitations under the License.
//-----------------------------------------------------------------------------

//
// Modified from Accellera UVM 1.1d for Icarus Verilog (IVL_UVM).
// Copyright (c) 2026 AsFigo (https://www.asfigo.com)
// Authors: Srinivasan Venkataramanan, Ajeetha Kumari Venkatesan
// SPDX-License-Identifier: Apache-2.0

`ifdef IVL_UVM
`ifndef IVL_UVM_SQR_CONNECTIONS_SVH
`define IVL_UVM_SQR_CONNECTIONS_SVH

// Deviations from the BCL (the BCL text is kept in the else branch below):
// - The port and the imp are components with the BCL's connect, get_next_item,
//   try_next_item, item_done, get, peek and has_do_available. They do not
//   extend uvm_port_base, uvm_port_component or uvm_sqr_if_base, because those
//   classes are not ported (Icarus cannot build them yet). ivl_uvm_sqr_if stands
//   in for uvm_sqr_if_base.
// - There is no uvm_seq_item_pull_export, no hierarchical connection through an
//   export, no resolve_bindings, and no rsp_port, put_response or get_response.
// - The sequencer-driver request goes through ivl_uvm_tlm_mbx, not a tlm_fifo.

// The calls a driver's seq_item_port makes on a sequencer's seq_item_export.
// The bodies only report an error, as uvm_sqr_if_base does; the imp overrides
// them. It is a component so the ports show up in print_topology.
class ivl_uvm_sqr_if #(type REQ = uvm_sequence_item,
                       type RSP = REQ) extends uvm_component;

  // Creates the connection point with the given name below parent.
  extern function new (string name, uvm_component parent);

  // Blocks until the sequencer has an item and returns it.
  extern virtual task get_next_item (output REQ t);

  // Returns the next item, or null when no sequence has one for the driver.
  extern virtual task try_next_item (output REQ t);

  // Tells the sequencer that the driver is done with the item.
  extern virtual function void item_done (RSP item = null);

  // Blocks until there is an item, returns it and calls item_done.
  extern virtual task get (output REQ t);

  // Blocks until there is an item and returns it, leaving it in place.
  extern virtual task peek (output REQ t);

  // Returns 1 when a sequence has an item, or is about to send one.
  extern virtual function bit has_do_available ();
endclass : ivl_uvm_sqr_if

function ivl_uvm_sqr_if::new (string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

task ivl_uvm_sqr_if::get_next_item (output REQ t);
  this.uvm_report_error("get_next_item", "get_next_item is not implemented here", UVM_NONE);
endtask : get_next_item

task ivl_uvm_sqr_if::try_next_item (output REQ t);
  this.uvm_report_error("try_next_item", "try_next_item is not implemented here", UVM_NONE);
endtask : try_next_item

function void ivl_uvm_sqr_if::item_done (RSP item = null);
  this.uvm_report_error("item_done", "item_done is not implemented here", UVM_NONE);
endfunction : item_done

task ivl_uvm_sqr_if::get (output REQ t);
  this.uvm_report_error("get", "get is not implemented here", UVM_NONE);
endtask : get

task ivl_uvm_sqr_if::peek (output REQ t);
  this.uvm_report_error("peek", "peek is not implemented here", UVM_NONE);
endtask : peek

function bit ivl_uvm_sqr_if::has_do_available ();
  this.uvm_report_error("has_do_available", "has_do_available is not implemented here", UVM_NONE);
  return 0;
endfunction : has_do_available

// The driver's side of the sequencer connection. connect stores the
// sequencer's seq_item_export; the other calls are passed on to it. The
// response calls (put_response, rsp_port) are not available yet.
class uvm_seq_item_pull_port #(type REQ = uvm_sequence_item,
                               type RSP = REQ) extends uvm_component;
  protected ivl_uvm_sqr_if #(REQ, RSP) m_ivl_uvm_provider;

  // Creates the unconnected port called name in the component parent.
  extern function new (string name, uvm_component parent);

  // Returns the type name of this class.
  extern virtual function string get_type_name ();

  // Connects the port to a sequencer's seq_item_export. A second connect, a
  // null provider and a provider for other item types are errors.
  extern virtual function void connect (ivl_uvm_sqr_if #(REQ, RSP) provider);

  // Blocks until the sequencer has an item and returns it.
  extern virtual task get_next_item (output REQ t);

  // Returns the next item, or null when no sequence has one for the driver.
  extern virtual task try_next_item (output REQ t);

  // Tells the sequencer that the driver is done with the item.
  extern virtual function void item_done (RSP item = null);

  // Blocks until there is an item, returns it and calls item_done.
  extern virtual task get (output REQ t);

  // Blocks until there is an item and returns it, leaving it in place.
  extern virtual task peek (output REQ t);

  // Returns 1 when a sequence has an item, or is about to send one.
  extern virtual function bit has_do_available ();

  // Ends the simulation if the port was never connected.
  extern protected function void m_ivl_uvm_check_connected ();
endclass : uvm_seq_item_pull_port

function uvm_seq_item_pull_port::new (string name, uvm_component parent);
  super.new(name, parent);
  m_ivl_uvm_provider = null;
endfunction : new

function string uvm_seq_item_pull_port::get_type_name ();
  return "uvm_seq_item_pull_port";
endfunction : get_type_name

function void uvm_seq_item_pull_port::connect (ivl_uvm_sqr_if #(REQ, RSP) provider);
  ivl_uvm_sqr_if #(REQ, RSP) checked;
  if (provider == null) begin
    this.uvm_report_error("Connection Error",
      {"connect of ", this.get_name(), " was given no provider"}, UVM_NONE);
    return;
  end
  if (m_ivl_uvm_provider != null) begin
    this.uvm_report_error("Connection Error",
      {"connection count of 2 exceeds the maximum of 1 for ", this.get_name()}, UVM_NONE);
    return;
  end
  // Icarus does not check the type parameters of an actual argument, so a
  // provider made for other item types is caught here
  if ($cast(checked, provider) == 0) begin
    this.uvm_report_error("Connection Error",
      {this.get_name(), " cannot connect to ", provider.get_full_name(),
       ": the request and response types differ"}, UVM_NONE);
    return;
  end
  m_ivl_uvm_provider = provider;
endfunction : connect

task uvm_seq_item_pull_port::get_next_item (output REQ t);
  this.m_ivl_uvm_check_connected();
  m_ivl_uvm_provider.get_next_item(t);
endtask : get_next_item

task uvm_seq_item_pull_port::try_next_item (output REQ t);
  this.m_ivl_uvm_check_connected();
  m_ivl_uvm_provider.try_next_item(t);
endtask : try_next_item

function void uvm_seq_item_pull_port::item_done (RSP item = null);
  this.m_ivl_uvm_check_connected();
  m_ivl_uvm_provider.item_done(item);
endfunction : item_done

task uvm_seq_item_pull_port::get (output REQ t);
  this.m_ivl_uvm_check_connected();
  m_ivl_uvm_provider.get(t);
endtask : get

task uvm_seq_item_pull_port::peek (output REQ t);
  this.m_ivl_uvm_check_connected();
  m_ivl_uvm_provider.peek(t);
endtask : peek

function bit uvm_seq_item_pull_port::has_do_available ();
  this.m_ivl_uvm_check_connected();
  return m_ivl_uvm_provider.has_do_available();
endfunction : has_do_available

function void uvm_seq_item_pull_port::m_ivl_uvm_check_connected ();
  if (m_ivl_uvm_provider == null) begin
    this.uvm_report_fatal("NOCONN",
      {this.get_name(), " is not connected to a sequencer"}, UVM_NONE);
  end
endfunction : m_ivl_uvm_check_connected

// The sequencer's side of the connection (its seq_item_export). Every call is
// passed on to the sequencer imp. IMP has no default type on purpose: a
// default would make Icarus elaborate a default specialization.
class uvm_seq_item_pull_imp #(type REQ = uvm_sequence_item,
                              type RSP = REQ,
                              type IMP) extends ivl_uvm_sqr_if #(REQ, RSP);
  protected IMP m_ivl_uvm_imp;

  // Creates the imp called name; imp is the sequencer that implements the calls.
  extern function new (string name, IMP imp);

  // Returns the type name of this class.
  extern virtual function string get_type_name ();

  // Blocks until the sequencer has an item and returns it.
  extern virtual task get_next_item (output REQ t);

  // Returns the next item, or null when no sequence has one for the driver.
  extern virtual task try_next_item (output REQ t);

  // Tells the sequencer that the driver is done with the item.
  extern virtual function void item_done (RSP item = null);

  // Blocks until there is an item, returns it and calls item_done.
  extern virtual task get (output REQ t);

  // Blocks until there is an item and returns it, leaving it in place.
  extern virtual task peek (output REQ t);

  // Returns 1 when a sequence has an item, or is about to send one.
  extern virtual function bit has_do_available ();
endclass : uvm_seq_item_pull_imp

function uvm_seq_item_pull_imp::new (string name, IMP imp);
  super.new(name, imp);
  m_ivl_uvm_imp = imp;
endfunction : new

function string uvm_seq_item_pull_imp::get_type_name ();
  return "uvm_seq_item_pull_imp";
endfunction : get_type_name

task uvm_seq_item_pull_imp::get_next_item (output REQ t);
  m_ivl_uvm_imp.get_next_item(t);
endtask : get_next_item

task uvm_seq_item_pull_imp::try_next_item (output REQ t);
  m_ivl_uvm_imp.try_next_item(t);
endtask : try_next_item

function void uvm_seq_item_pull_imp::item_done (RSP item = null);
  m_ivl_uvm_imp.item_done(item);
endfunction : item_done

task uvm_seq_item_pull_imp::get (output REQ t);
  m_ivl_uvm_imp.get(t);
endtask : get

task uvm_seq_item_pull_imp::peek (output REQ t);
  m_ivl_uvm_imp.peek(t);
endtask : peek

function bit uvm_seq_item_pull_imp::has_do_available ();
  return m_ivl_uvm_imp.has_do_available();
endfunction : has_do_available

`endif // IVL_UVM_SQR_CONNECTIONS_SVH

`else

//-----------------------------------------------------------------------------
// Title: Sequence Item Pull Ports
//
// This section defines the port, export, and imp port classes for
// communicating sequence items between <uvm_sequencer #(REQ,RSP)> and
// <uvm_driver #(REQ,RSP)>.
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
//
// Class: uvm_seq_item_pull_port #(REQ,RSP)
//
// UVM provides a port, export, and imp connector for use in sequencer-driver
// communication. All have standard port connector constructors, except that
// uvm_seq_item_pull_port's default min_size argument is 0; it can be left
// unconnected.
//
//-----------------------------------------------------------------------------

class uvm_seq_item_pull_port #(type REQ=int, type RSP=REQ)
  extends uvm_port_base #(uvm_sqr_if_base #(REQ, RSP));
  `UVM_SEQ_PORT(`UVM_SEQ_ITEM_PULL_MASK, "uvm_seq_item_pull_port")
  `UVM_SEQ_ITEM_PULL_IMP(this.m_if, REQ, RSP, t, t)

  bit print_enabled;
    
endclass


//-----------------------------------------------------------------------------
//
// Class: uvm_seq_item_pull_export #(REQ,RSP)
//
// This export type is used in sequencer-driver communication. It has the
// standard constructor for exports.
//
//-----------------------------------------------------------------------------

class uvm_seq_item_pull_export #(type REQ=int, type RSP=REQ)
  extends uvm_port_base #(uvm_sqr_if_base #(REQ, RSP));
  `UVM_EXPORT_COMMON(`UVM_SEQ_ITEM_PULL_MASK, "uvm_seq_item_pull_export")
  `UVM_SEQ_ITEM_PULL_IMP(this.m_if, REQ, RSP, t, t)
endclass


//-----------------------------------------------------------------------------
//
// Class: uvm_seq_item_pull_imp #(REQ,RSP,IMP)
//
// This imp type is used in sequencer-driver communication. It has the
// standard constructor for imp-type ports.
//
//-----------------------------------------------------------------------------

class uvm_seq_item_pull_imp #(type REQ=int, type RSP=REQ, type IMP=int)
  extends uvm_port_base #(uvm_sqr_if_base #(REQ, RSP));
   // Function: new
  `UVM_IMP_COMMON(`UVM_SEQ_ITEM_PULL_MASK, "uvm_seq_item_pull_imp",IMP)
  `UVM_SEQ_ITEM_PULL_IMP(m_imp, REQ, RSP, t, t)

endclass

`endif // IVL_UVM
