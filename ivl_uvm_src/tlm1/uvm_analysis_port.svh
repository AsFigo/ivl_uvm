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

// Deviations from the BCL (the BCL text is kept in the else branch below):
// - uvm_analysis_port, uvm_analysis_export and uvm_analysis_imp are components
//   built on ivl_uvm_tlm_analysis_if. They do not extend uvm_port_base,
//   uvm_port_component or uvm_tlm_if_base, because those classes are not ported
//   (Icarus cannot build them yet). The user calls are the BCL's: connect,
//   write, size.
// - The connections are not resolved by resolve_bindings. write walks the
//   connections the first time it is called after a connect, and caches the
//   imps it reaches. The BCL's connection rules, the minimum count and the late
//   connection check are kept; there is no maximum count.
// - There is no uvm_tlm_analysis_fifo or uvm_tlm_fifo.

typedef class ivl_uvm_tlm_analysis_if;

// the kinds of connection point, set by the subclasses
`define IVL_UVM_TLM_KIND_PORT   0
`define IVL_UVM_TLM_KIND_EXPORT 1
`define IVL_UVM_TLM_KIND_IMP    2

// One connection of an analysis port or export, or one entry of a list of
// connections. T has no default type on purpose: a default would make Icarus
// elaborate a default specialization.
class ivl_uvm_tlm_conn_node #(type T);
  ivl_uvm_tlm_analysis_if #(T) provider;
  ivl_uvm_tlm_conn_node #(T) next;
endclass : ivl_uvm_tlm_conn_node

// The state of one walk over the connections of a port: the connection points
// met so far (so a loop is walked once) and the imps found, as a list in the
// order of their full names, each once. Icarus has no queue of class handles,
// hence the linked lists.
class ivl_uvm_tlm_walk #(type T);
  ivl_uvm_tlm_conn_node #(T) m_seen;
  ivl_uvm_tlm_conn_node #(T) m_imps;
  int m_n_imps;

  // Returns 1 if p was met already.
  extern function bit seen (ivl_uvm_tlm_analysis_if #(T) p);

  // Remembers that p was met.
  extern function void add_seen (ivl_uvm_tlm_analysis_if #(T) p);

  // Adds the imp p to the list of imps, in the order of the full names.
  extern function void add_imp (ivl_uvm_tlm_analysis_if #(T) p);
endclass : ivl_uvm_tlm_walk

function bit ivl_uvm_tlm_walk::seen (ivl_uvm_tlm_analysis_if #(T) p);
  ivl_uvm_tlm_conn_node #(T) n;
  ivl_uvm_tlm_analysis_if #(T) q;
  n = m_seen;
  while (n != null) begin
    q = n.provider;
    if (q == p) return 1;
    n = n.next;
  end
  return 0;
endfunction : seen

function void ivl_uvm_tlm_walk::add_seen (ivl_uvm_tlm_analysis_if #(T) p);
  ivl_uvm_tlm_conn_node #(T) n;
  n = new;
  n.provider = p;
  n.next = m_seen;
  m_seen = n;
endfunction : add_seen

function void ivl_uvm_tlm_walk::add_imp (ivl_uvm_tlm_analysis_if #(T) p);
  ivl_uvm_tlm_conn_node #(T) n;
  ivl_uvm_tlm_conn_node #(T) cur;
  ivl_uvm_tlm_conn_node #(T) prev;
  ivl_uvm_tlm_analysis_if #(T) q;
  string pname;
  string qname;
  n = new;
  n.provider = p;
  n.next = null;
  pname = p.get_full_name();
  cur = m_imps;
  prev = null;
  while (cur != null) begin
    q = cur.provider;
    qname = q.get_full_name();
    if (qname > pname) break;
    prev = cur;
    cur = cur.next;
  end
  n.next = cur;
  if (prev == null) begin
    m_imps = n;
  end
  else begin
    prev.next = n;
  end
  m_n_imps++;
endfunction : add_imp

// What an analysis port, export or imp has in common. A port or an export is
// connected to other connection points; write sends a value to every imp that
// can be reached from it, once each, in the order of the full names of the
// imps, as the BCL does (there is no mailbox or thread here). The imp ends the
// chain by calling write of its component. It is a component so the ports show
// up in print_topology.
//
// The kind rules of the BCL: a port connects to a port, an export or an imp; an
// export connects to an export or an imp (not to a port); an imp connects to
// nothing. A connection made after end_of_elaboration is ignored with a
// warning. An export must reach at least one imp, checked at
// end_of_elaboration.
class ivl_uvm_tlm_analysis_if #(type T = int) extends uvm_component;
  protected ivl_uvm_tlm_conn_node #(T) m_ivl_uvm_head;
  protected ivl_uvm_tlm_conn_node #(T) m_ivl_uvm_tail;
  protected int m_ivl_uvm_kind;
  protected int m_ivl_uvm_min_size;
  protected bit m_ivl_uvm_late;
  // The imps reached, kept until any connection is made anywhere (g_gen counts them).
  protected ivl_uvm_tlm_walk #(T) m_ivl_uvm_cache;
  protected int m_ivl_uvm_cache_gen;
  protected static int g_ivl_uvm_gen = 0;

  // Creates the connection point with the given name below parent.
  extern function new (string name, uvm_component parent);

  // Adds provider to the connections. Connecting to null, to itself, an export
  // to a port, a provider for another transaction type, or after
  // end_of_elaboration is reported and ignored. Connecting twice to the same
  // provider is silently accepted once, as in the BCL.
  extern virtual function void connect (ivl_uvm_tlm_analysis_if #(T) provider);

  // Returns the number of imps this point reaches.
  extern virtual function int size ();

  // Sends t to every imp reached, once each.
  extern virtual function void write (T t);

  // Internal: returns the walk of the imps reached, made again after a connection.
  extern virtual function ivl_uvm_tlm_walk #(T) m_ivl_resolve ();

  // Internal: walks the connections and adds the imps found to w.
  extern virtual function void m_ivl_walk (ivl_uvm_tlm_walk #(T) w);

  // Checks the minimum number of connections, then closes the connections.
  extern virtual function void end_of_elaboration_phase (uvm_phase phase);
endclass : ivl_uvm_tlm_analysis_if

function ivl_uvm_tlm_analysis_if::new (string name, uvm_component parent);
  super.new(name, parent);
  m_ivl_uvm_head = null;
  m_ivl_uvm_tail = null;
  m_ivl_uvm_kind = `IVL_UVM_TLM_KIND_PORT;
  m_ivl_uvm_min_size = 0;
  m_ivl_uvm_late = 0;
endfunction : new

function void ivl_uvm_tlm_analysis_if::connect (ivl_uvm_tlm_analysis_if #(T) provider);
  ivl_uvm_tlm_conn_node #(T) n;
  ivl_uvm_tlm_conn_node #(T) last;
  ivl_uvm_tlm_analysis_if #(T) known;
  ivl_uvm_tlm_analysis_if #(T) checked;
  if (m_ivl_uvm_late) begin
    this.uvm_report_warning("Late Connection",
      {"Attempt to connect ", this.get_full_name(), " (of type ", this.get_type_name(),
       ") at or after end_of_elaboration phase. The connection is ignored."}, UVM_NONE);
    return;
  end
  if (provider == null) begin
    this.uvm_report_error("Connection Error",
      {"Cannot connect ", this.get_full_name(), " to a null provider"}, UVM_NONE);
    return;
  end
  if (provider == this) begin
    this.uvm_report_error("Connection Error",
      {"Cannot connect ", this.get_full_name(), " to itself"}, UVM_NONE);
    return;
  end
  // Icarus does not check the type parameters of an actual argument, so a
  // provider for another transaction type is caught here
  if ($cast(checked, provider) == 0) begin
    this.uvm_report_error("Connection Error",
      {"Cannot connect ", this.get_full_name(), " to ", provider.get_full_name(),
       ": the transaction types differ"}, UVM_NONE);
    return;
  end
  if (m_ivl_uvm_kind == `IVL_UVM_TLM_KIND_EXPORT && provider.m_ivl_uvm_kind == `IVL_UVM_TLM_KIND_PORT) begin
    this.uvm_report_error("Connection Error",
      {"Cannot connect exports to ports: ", this.get_full_name(), " (export) to ",
       provider.get_full_name(), " (port). Connect the port to the export instead."}, UVM_NONE);
    return;
  end
  n = m_ivl_uvm_head;
  while (n != null) begin
    known = n.provider;
    if (known == provider) return;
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
  g_ivl_uvm_gen++;
endfunction : connect

function void ivl_uvm_tlm_analysis_if::m_ivl_walk (ivl_uvm_tlm_walk #(T) w);
  ivl_uvm_tlm_conn_node #(T) n;
  ivl_uvm_tlm_analysis_if #(T) p;
  if (w.seen(this)) return;
  w.add_seen(this);
  if (m_ivl_uvm_kind == `IVL_UVM_TLM_KIND_IMP) begin
    w.add_imp(this);
    return;
  end
  n = m_ivl_uvm_head;
  while (n != null) begin
    p = n.provider;
    p.m_ivl_walk(w);
    n = n.next;
  end
endfunction : m_ivl_walk

function ivl_uvm_tlm_walk #(T) ivl_uvm_tlm_analysis_if::m_ivl_resolve ();
  if (m_ivl_uvm_cache == null || m_ivl_uvm_cache_gen != g_ivl_uvm_gen) begin
    m_ivl_uvm_cache = new;
    this.m_ivl_walk(m_ivl_uvm_cache);
    m_ivl_uvm_cache_gen = g_ivl_uvm_gen;
  end
  return m_ivl_uvm_cache;
endfunction : m_ivl_resolve

function int ivl_uvm_tlm_analysis_if::size ();
  ivl_uvm_tlm_walk #(T) w;
  w = this.m_ivl_resolve();
  return w.m_n_imps;
endfunction : size

function void ivl_uvm_tlm_analysis_if::write (T t);
  ivl_uvm_tlm_walk #(T) w;
  ivl_uvm_tlm_conn_node #(T) n;
  ivl_uvm_tlm_analysis_if #(T) p;
  w = this.m_ivl_resolve();
  n = w.m_imps;
  while (n != null) begin
    p = n.provider;
    p.write(t);
    n = n.next;
  end
endfunction : write

function void ivl_uvm_tlm_analysis_if::end_of_elaboration_phase (uvm_phase phase);
  int n;
  super.end_of_elaboration_phase(phase);
  if (m_ivl_uvm_kind != `IVL_UVM_TLM_KIND_IMP && m_ivl_uvm_min_size > 0) begin
    n = this.size();
    if (n < m_ivl_uvm_min_size) begin
      this.uvm_report_error("Connection Error",
        $sformatf("connection count of %0d does not meet required minimum of %0d for %s",
                  n, m_ivl_uvm_min_size, this.get_full_name()), UVM_NONE);
    end
  end
  m_ivl_uvm_late = 1;
endfunction : end_of_elaboration_phase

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
  m_ivl_uvm_kind = `IVL_UVM_TLM_KIND_PORT;
endfunction : new

function string uvm_analysis_port::get_type_name ();
  return "uvm_analysis_port";
endfunction : get_type_name

// Passes a value on to every imp it reaches. Used to forward a port's value
// up or down the hierarchy. It must reach at least one imp.
class uvm_analysis_export #(type T = int) extends ivl_uvm_tlm_analysis_if #(T);

  // Creates the export called name in the component parent.
  extern function new (string name, uvm_component parent = null);

  // Returns the type name of this class.
  extern virtual function string get_type_name ();
endclass : uvm_analysis_export

function uvm_analysis_export::new (string name, uvm_component parent = null);
  super.new(name, parent);
  m_ivl_uvm_kind = `IVL_UVM_TLM_KIND_EXPORT;
  m_ivl_uvm_min_size = 1;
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
  m_ivl_uvm_kind = `IVL_UVM_TLM_KIND_IMP;
endfunction : new

function string uvm_analysis_imp::get_type_name ();
  return "uvm_analysis_imp";
endfunction : get_type_name

function void uvm_analysis_imp::connect (ivl_uvm_tlm_analysis_if #(T) provider);
  this.uvm_report_error("Connection Error",
    {"Cannot connect ", this.get_full_name(), ": an imp is an end point and takes no connections"},
    UVM_NONE);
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
