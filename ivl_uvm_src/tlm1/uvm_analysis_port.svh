//
//----------------------------------------------------------------------
//   Copyright 2007-2011 Mentor Graphics Corporation
//   Copyright 2007-2011 Cadence Design Systems, Inc. 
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
//----------------------------------------------------------------------

//
// Modified from Accellera UVM 1.1d for Icarus Verilog (IVL_UVM).
// Copyright (c) 2026 AsFigo (https://www.asfigo.com)
// Authors: Srinivasan Venkataramanan, Ajeetha Kumari Venkatesan
// SPDX-License-Identifier: Apache-2.0

`ifdef IVL_UVM
`ifndef IVL_UVM_ANALYSIS_PORT_SVH
`define IVL_UVM_ANALYSIS_PORT_SVH

typedef class ivl_uvm_tlm_analysis_if;

// One connection of an analysis port or export. T has no default type on
// purpose: a default would make Icarus elaborate a default specialization.
class ivl_uvm_tlm_conn_node #(type T);
  ivl_uvm_tlm_analysis_if #(T) provider;
  ivl_uvm_tlm_conn_node #(T) next;
endclass : ivl_uvm_tlm_conn_node

// What an analysis port, export or imp has in common: write sends a value on.
// The port and the export send it to every connection, in the order they were
// made, by calling write directly, as the BCL does (the BCL calls them in the
// order of their full names; there is no mailbox or thread here). The imp ends
// the chain by calling write of its component. It is a component so the ports
// show up in print_topology.
class ivl_uvm_tlm_analysis_if #(type T = int) extends uvm_component;
  protected ivl_uvm_tlm_conn_node #(T) m_ivl_uvm_head;
  protected ivl_uvm_tlm_conn_node #(T) m_ivl_uvm_tail;
  protected int m_ivl_uvm_size;

  // Creates the connection point with the given name below parent.
  extern function new (string name, uvm_component parent);

  // Adds provider to the connections. Connecting to null, to itself or to a
  // provider that is already connected is an error, and so is a provider for
  // another transaction type.
  extern virtual function void connect (ivl_uvm_tlm_analysis_if #(T) provider);

  // Returns the number of connections.
  extern virtual function int size ();

  // Sends t to every connection.
  extern virtual function void write (T t);
endclass : ivl_uvm_tlm_analysis_if

function ivl_uvm_tlm_analysis_if::new (string name, uvm_component parent);
  super.new(name, parent);
  m_ivl_uvm_head = null;
  m_ivl_uvm_tail = null;
  m_ivl_uvm_size = 0;
endfunction : new

function void ivl_uvm_tlm_analysis_if::connect (ivl_uvm_tlm_analysis_if #(T) provider);
  ivl_uvm_tlm_conn_node #(T) n;
  ivl_uvm_tlm_conn_node #(T) last;
  ivl_uvm_tlm_analysis_if #(T) known;
  ivl_uvm_tlm_analysis_if #(T) checked;
  if (provider == null) begin
    this.uvm_report_error("Connection Error",
      {"connect of ", this.get_name(), " was given no provider"}, UVM_NONE);
    return;
  end
  if (provider == this) begin
    this.uvm_report_error("Connection Error",
      {this.get_name(), " cannot be connected to itself"}, UVM_NONE);
    return;
  end
  // Icarus does not check the type parameters of an actual argument, so a
  // provider for another transaction type is caught here
  if ($cast(checked, provider) == 0) begin
    this.uvm_report_error("Connection Error",
      {this.get_name(), " cannot connect to ", provider.get_full_name(),
       ": the transaction types differ"}, UVM_NONE);
    return;
  end
  n = m_ivl_uvm_head;
  while (n != null) begin
    known = n.provider;
    if (known == provider) begin
      this.uvm_report_error("Connection Error",
        {this.get_name(), " is already connected to ", provider.get_full_name()}, UVM_NONE);
      return;
    end
    n = n.next;
  end
  n = new;
  n.provider = provider;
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
endfunction : connect

function int ivl_uvm_tlm_analysis_if::size ();
  return m_ivl_uvm_size;
endfunction : size

function void ivl_uvm_tlm_analysis_if::write (T t);
  ivl_uvm_tlm_conn_node #(T) n;
  ivl_uvm_tlm_analysis_if #(T) p;
  n = m_ivl_uvm_head;
  while (n != null) begin
    p = n.provider;
    p.write(t);
    n = n.next;
  end
endfunction : write

// Broadcasts a value to every connected export or imp. With no connection,
// write does nothing.
class uvm_analysis_port #(type T = int) extends ivl_uvm_tlm_analysis_if #(T);

  // Creates the port called name in the component parent.
  extern function new (string name, uvm_component parent);

  // Returns the type name of this class.
  extern virtual function string get_type_name ();
endclass : uvm_analysis_port

function uvm_analysis_port::new (string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function string uvm_analysis_port::get_type_name ();
  return "uvm_analysis_port";
endfunction : get_type_name

// Passes a value on to every connected export or imp. Used to forward a
// port's value up or down the hierarchy.
class uvm_analysis_export #(type T = int) extends ivl_uvm_tlm_analysis_if #(T);

  // Creates the export called name in the component parent.
  extern function new (string name, uvm_component parent);

  // Returns the type name of this class.
  extern virtual function string get_type_name ();
endclass : uvm_analysis_export

function uvm_analysis_export::new (string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function string uvm_analysis_export::get_type_name ();
  return "uvm_analysis_export";
endfunction : get_type_name

// Ends a chain of connections: write calls the write method of the component
// imp. IMP has no default type on purpose, as for uvm_seq_item_pull_imp.
class uvm_analysis_imp #(type T = int, type IMP) extends ivl_uvm_tlm_analysis_if #(T);
  protected IMP m_ivl_uvm_imp;

  // Creates the imp called name; imp is the component that implements write.
  extern function new (string name, IMP imp);

  // Returns the type name of this class.
  extern virtual function string get_type_name ();

  // An imp is an end point and takes no connections.
  extern virtual function void connect (ivl_uvm_tlm_analysis_if #(T) provider);

  // Calls write of the component.
  extern virtual function void write (T t);
endclass : uvm_analysis_imp

function uvm_analysis_imp::new (string name, IMP imp);
  super.new(name, imp);
  m_ivl_uvm_imp = imp;
endfunction : new

function string uvm_analysis_imp::get_type_name ();
  return "uvm_analysis_imp";
endfunction : get_type_name

function void uvm_analysis_imp::connect (ivl_uvm_tlm_analysis_if #(T) provider);
  this.uvm_report_error("ANAIMPCONN",
    {this.get_name(), " is an imp and cannot be connected to anything"}, UVM_NONE);
endfunction : connect

function void uvm_analysis_imp::write (T t);
  m_ivl_uvm_imp.write(t);
endfunction : write

`endif // IVL_UVM_ANALYSIS_PORT_SVH

`else


//------------------------------------------------------------------------------
// Title: Analysis Ports
//------------------------------------------------------------------------------
//
// This section defines the port, export, and imp classes used for transaction
// analysis.
//
//------------------------------------------------------------------------------


//------------------------------------------------------------------------------
// Class: uvm_analysis_port
//
// Broadcasts a value to all subscribers implementing a <uvm_analysis_imp>.
// 
//| class mon extends uvm_component;
//|   uvm_analysis_port#(trans) ap;
//|
//|   function new(string name = "sb", uvm_component parent = null);
//|      super.new(name, parent);
//|      ap = new("ap", this);
//|   endfunction
//|
//|   task run_phase(uvm_phase phase);
//|       trans t;
//|       ...
//|       ap.write(t);
//|       ...
//|   endfunction
//| endclass
//------------------------------------------------------------------------------

class uvm_analysis_port # (type T = int)
  extends uvm_port_base # (uvm_tlm_if_base #(T,T));

  function new (string name, uvm_component parent);
    super.new (name, parent, UVM_PORT, 0, UVM_UNBOUNDED_CONNECTIONS);
    m_if_mask = `UVM_TLM_ANALYSIS_MASK;  
  endfunction

  virtual function string get_type_name();
    return "uvm_analysis_port";
  endfunction

  // Method: write
  // Send specified value to all connected interface
  function void write (input T t);
    uvm_tlm_if_base # (T, T) tif;
    for (int i = 0; i < this.size(); i++) begin
      tif = this.get_if (i);
      if ( tif == null )
        uvm_report_fatal ("NTCONN", {"No uvm_tlm interface is connected to ", get_full_name(), " for executing write()"}, UVM_NONE);
      tif.write (t);
    end 
  endfunction

endclass



//------------------------------------------------------------------------------
// Class: uvm_analysis_imp
//
// Receives all transactions broadcasted by a <uvm_analysis_port>. It serves as
// the termination point of an analysis port/export/imp connection. The component
// attached to the ~imp~ class--called a ~subscriber~-- implements the analysis
// interface.
//
// Will invoke the ~write(T)~ method in the parent component.
// The implementation of the ~write(T)~ method must not modify
// the value passed to it.
//
//| class sb extends uvm_component;
//|   uvm_analysis_imp#(trans, sb) ap;
//|
//|   function new(string name = "sb", uvm_component parent = null);
//|      super.new(name, parent);
//|      ap = new("ap", this);
//|   endfunction
//|
//|   function void write(trans t);
//|       ...
//|   endfunction
//| endclass
//------------------------------------------------------------------------------

class uvm_analysis_imp #(type T=int, type IMP=int)
  extends uvm_port_base #(uvm_tlm_if_base #(T,T));
  `UVM_IMP_COMMON(`UVM_TLM_ANALYSIS_MASK,"uvm_analysis_imp",IMP)
  function void write (input T t);
    m_imp.write (t);
  endfunction
endclass



//------------------------------------------------------------------------------
// Class: uvm_analysis_export
//
// Exports a lower-level <uvm_analysis_imp> to its parent.
//------------------------------------------------------------------------------

class uvm_analysis_export #(type T=int)
  extends uvm_port_base #(uvm_tlm_if_base #(T,T));

  // Function: new
  // Instantiate the export.
  function new (string name, uvm_component parent = null);
    super.new (name, parent, UVM_EXPORT, 1, UVM_UNBOUNDED_CONNECTIONS);
    m_if_mask = `UVM_TLM_ANALYSIS_MASK;
  endfunction

  virtual function string get_type_name();
    return "uvm_analysis_export";
  endfunction
  
  // analysis port differs from other ports in that it broadcasts
  // to all connected interfaces. Ports only send to the interface
  // at the index specified in a call to set_if (0 by default).
  function void write (input T t);
    uvm_tlm_if_base #(T, T) tif;
    for (int i = 0; i < this.size(); i++) begin
      tif = this.get_if (i);
      if (tif == null)
         uvm_report_fatal ("NTCONN", {"No uvm_tlm interface is connected to ", get_full_name(), " for executing write()"}, UVM_NONE);
      tif.write (t);
    end 
  endfunction

endclass

`endif // IVL_UVM
