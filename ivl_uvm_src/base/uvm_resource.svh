//----------------------------------------------------------------------
//   Copyright 2011 Cypress Semiconductor
//   Copyright 2010 Mentor Graphics Corporation
//   Copyright 2011 Cadence Design Systems, Inc.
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
`ifndef IVL_UVM_RESOURCE_SVH
`define IVL_UVM_RESOURCE_SVH

// The resource pool, as in UVM 1.1d (uvm_resource_types, uvm_resource_options,
// uvm_resource_base, uvm_resource_pool, uvm_resource#(T)). Differences, all
// forced by Icarus:
//  - rsrc_q_t is ivl_uvm_rsrc_chain, rtab and ttab are linked lists and the
//    access records and the get records are class objects (no queue or
//    associative array of class handles, no unpacked struct).
//  - uvm_resource_base has no pure virtual methods (not supported).
//  - Scopes stay globs: there is no uvm_glob_to_re / uvm_re_match (DPI).
//  - convert2string returns "?" (no %p, no $typename).
//  - wait_modified waits on a package event (wait on a class property is not
//    supported).
//  - a call of a function from a static method is made through the pool
//    (m_ivl_uvm_warning), since a call statement is rejected there.

typedef class uvm_resource_base;
typedef class uvm_resource_pool;
typedef class ivl_uvm_rsrc_chain;
typedef class ivl_uvm_rsrc_access;

//----------------------------------------------------------------------
// Class: uvm_resource_types
//
// Provides typedefs and enums used throughout the resources facility.
//----------------------------------------------------------------------
class uvm_resource_types;

  // types uses for setting overrides
  typedef bit[1:0] override_t;
  typedef enum override_t { TYPE_OVERRIDE = 2'b01,
                            NAME_OVERRIDE = 2'b10 } override_e;

  // general purpose queue of resources
  typedef ivl_uvm_rsrc_chain rsrc_q_t;

  // enum for setting resource search priority
  typedef enum { PRI_HIGH, PRI_LOW } priority_e;

  // access record for resources (a class: Icarus has no unpacked struct).
  // One is stored for each accessing object; it is updated for each read/write.
  typedef ivl_uvm_rsrc_access access_t;

endclass : uvm_resource_types

`include "base/ivl_uvm_rsrc_access.svh"

//----------------------------------------------------------------------
// Class: uvm_resource_options
//
// Provides a namespace for managing options for the resources facility.
//----------------------------------------------------------------------
class uvm_resource_options;

  static local bit auditing = 1;

  // Turn on auditing of resource accesses (the default).
  extern static function void turn_on_auditing();

  // Turn off auditing of resource accesses.
  extern static function void turn_off_auditing();

  // Returns 1 if auditing is on.
  extern static function bit is_auditing();

endclass : uvm_resource_options

function void uvm_resource_options::turn_on_auditing();
  auditing = 1;
endfunction : turn_on_auditing

function void uvm_resource_options::turn_off_auditing();
  auditing = 0;
endfunction : turn_off_auditing

function bit uvm_resource_options::is_auditing();
  return auditing;
endfunction : is_auditing

//----------------------------------------------------------------------
// Class: uvm_resource_base
//
// The part of a resource that does not depend on the type of its value.
//----------------------------------------------------------------------
virtual class uvm_resource_base extends uvm_object;

  protected string scope;
  protected bit modified;
  protected bit read_only;

  // 1 if the name has a wildcard
  local bit m_is_regex_name;

  // The access records, by the full name of the accessor.
  ivl_uvm_string_list #(ivl_uvm_rsrc_access) access;

  // The precedence of the resource: among resources found by one lookup the
  // highest wins, the earlier one when equal.
  int unsigned precedence;

  // The precedence given to a new resource.
  static int unsigned default_precedence = 1000;

  // Creates a resource with name s that is visible in scope (a glob).
  extern function new(string name = "", string s = "*");

  // Returns the handle that stands for the type of the resource value (the
  // key of the type table). Pure virtual in 1.1d; null here.
  // Icarus has no pure virtual methods.
  extern virtual function uvm_resource_base get_type_handle();

  // A read-only resource reports an error on write.
  extern function void set_read_only();

  // Makes the resource writable again.
  extern function void set_read_write();

  // Returns 1 if the resource is read only.
  extern function bit is_read_only();

  // Blocks until the resource is modified (a write that changes the value),
  // then clears the modified bit.
  extern task wait_modified();

  // Sets and returns the scope (a glob), and tells if the scope matches s.
  extern function void set_scope(string s);

  // Returns the scope as it is stored.
  extern function string get_scope();

  // Returns 1 if the scope matches s.
  extern function bit match_scope(string s);

  // Changes the search priority of the resource in the pool. Pure virtual in
  // 1.1d; empty here, uvm_resource#(T) implements it.
  // Icarus has no pure virtual methods.
  extern virtual function void set_priority(uvm_resource_types::priority_e pri);

  // Returns "?"; uvm_resource#(T) does not override it (no %p, no $typename).
  extern function string convert2string();

  // Prints name, scope and value.
  extern function void do_print(uvm_printer printer);

  // Record a read or a write by accessor in the access records.
  extern function void record_read_access(uvm_object accessor = null);

  // Records a write by accessor (nothing when accessor is null).
  extern function void record_write_access(uvm_object accessor = null);

  // Prints the access records.
  extern virtual function void print_accessors();

  // Sets all the fields of an access record to 0.
  // ref, not inout as in 1.1d: Icarus rejects inout on a function argument.
  extern function void init_access_record(ref uvm_resource_types::access_t access_record);

  // Returns 1 if the name of the resource has a wildcard.
  extern virtual function bit has_regex_name();

endclass : uvm_resource_base

`include "base/ivl_uvm_rsrc_chain.svh"

// The record of one get in the pool.
class get_t;
  string name;
  string scope;
  uvm_resource_base rsrc;
  time t;
  get_t m_ivl_uvm_next;
endclass : get_t

function uvm_resource_base::new(string name = "", string s = "*");
  super.new(name);
  access = new();
  this.set_scope(s);
  modified = 0;
  read_only = 0;
  precedence = default_precedence;
  if (uvm_has_wildcard(name)) begin
    m_is_regex_name = 1;
  end
endfunction : new

function uvm_resource_base uvm_resource_base::get_type_handle();
  return null;
endfunction : get_type_handle

function void uvm_resource_base::set_read_only();
  read_only = 1;
endfunction : set_read_only

function void uvm_resource_base::set_read_write();
  read_only = 0;
endfunction : set_read_write

function bit uvm_resource_base::is_read_only();
  return read_only;
endfunction : is_read_only

task uvm_resource_base::wait_modified();
  // wait (modified == 1) is not supported on a class property: poll on the
  // event that every changing write triggers
  while (modified == 0) begin
    @(m_ivl_uvm_rsrc_written);
  end
  modified = 0;
endtask : wait_modified

function void uvm_resource_base::set_scope(string s);
  scope = uvm_glob_to_re(s);
endfunction : set_scope

function string uvm_resource_base::get_scope();
  return scope;
endfunction : get_scope

function bit uvm_resource_base::match_scope(string s);
  int err;
  err = uvm_re_match(scope, s);
  return (err == 0);
endfunction : match_scope

function void uvm_resource_base::set_priority(uvm_resource_types::priority_e pri);
endfunction : set_priority

function string uvm_resource_base::convert2string();
  return "?";
endfunction : convert2string

function void uvm_resource_base::do_print(uvm_printer printer);
  $display("%s [%s] : %s", this.get_name(), this.get_scope(), this.convert2string());
endfunction : do_print

function void uvm_resource_base::record_read_access(uvm_object accessor = null);
  string str;
  ivl_uvm_rsrc_access access_record;
  ivl_uvm_ll_node #(string, ivl_uvm_rsrc_access) n;
  if (!uvm_resource_options::is_auditing()) begin
    return;
  end
  if (accessor != null) begin
    str = accessor.get_full_name();
  end
  else begin
    str = "<empty>";
  end
  n = access.find_node(str);
  if (n != null) begin
    access_record = n.val;
  end
  else begin
    access_record = new();
    this.init_access_record(access_record);
    access.set_sorted(str, access_record);
  end
  access_record.read_count++;
  access_record.read_time = $realtime;
endfunction : record_read_access

function void uvm_resource_base::record_write_access(uvm_object accessor = null);
  string str;
  ivl_uvm_rsrc_access access_record;
  ivl_uvm_ll_node #(string, ivl_uvm_rsrc_access) n;
  if (uvm_resource_options::is_auditing()) begin
    if (accessor != null) begin
      str = accessor.get_full_name();
      n = access.find_node(str);
      if (n != null) begin
        access_record = n.val;
      end
      else begin
        access_record = new();
        this.init_access_record(access_record);
        access.set_sorted(str, access_record);
      end
      access_record.write_count++;
      access_record.write_time = $realtime;
    end
  end
endfunction : record_write_access

function void uvm_resource_base::print_accessors();
  string str;
  ivl_uvm_rsrc_access access_record;
  ivl_uvm_ll_node #(string, ivl_uvm_rsrc_access) n;
  if (access.size() == 0) begin
    return;
  end
  $display("  --------");
  n = access.first_node();
  while (n != null) begin
    str = n.key;
    $write("  %s", str);
    access_record = n.val;
    $display(" reads: %0d @ %0t  writes: %0d @ %0t",
             access_record.read_count,
             access_record.read_time,
             access_record.write_count,
             access_record.write_time);
    n = n.next;
  end
  $display();
endfunction : print_accessors

function void uvm_resource_base::init_access_record(ref uvm_resource_types::access_t access_record);
  access_record.read_time = 0;
  access_record.write_time = 0;
  access_record.read_count = 0;
  access_record.write_count = 0;
endfunction : init_access_record

function bit uvm_resource_base::has_regex_name();
  return m_is_regex_name;
endfunction : has_regex_name

//----------------------------------------------------------------------
// Class: uvm_resource_pool
//
// The global resource database: a name table (rtab) and a type table (ttab).
//----------------------------------------------------------------------
class uvm_resource_pool;

  // The name table: names in ascending order, each with its resources.
  ivl_uvm_string_list #(ivl_uvm_rsrc_chain) rtab;

  // The type table: type handles, each with its resources.
  ivl_uvm_linked_list #(uvm_resource_base, ivl_uvm_rsrc_chain) ttab;

  // 1 once a resource with a wildcard in its name was set.
  static bit m_has_wildcard_names;

  // The one pool.
  static local uvm_resource_pool rp = get();

  // The get records, oldest first.
  protected get_t m_ivl_uvm_get_head;
  protected get_t m_ivl_uvm_get_tail;

  // The constructor is local: use get().
  extern local function new();

  // Returns the pool.
  extern static function uvm_resource_pool get();

  // Returns 1 if s is a name in the pool; otherwise lists the names that are
  // close to it (a spell check) and returns 0.
  extern function bit spell_check(string s);

  // Puts rsrc in the pool; override NAME_OVERRIDE and/or TYPE_OVERRIDE puts it
  // in front of the name and/or type table entry instead of behind.
  extern function void set(uvm_resource_base rsrc,
                           uvm_resource_types::override_t override = 0);

  // set with both overrides, with only the name override, with only the type
  // override.
  extern function void set_override(uvm_resource_base rsrc);

  // Puts rsrc in front of the name table entry only.
  extern function void set_name_override(uvm_resource_base rsrc);

  // Puts rsrc in front of the type table entry only.
  extern function void set_type_override(uvm_resource_base rsrc);

  // Records a get (when auditing).
  extern function void push_get_record(string name, string scope,
                                       uvm_resource_base rsrc);

  // Prints the get records.
  extern function void dump_get_records();

  // Returns the resources called name that are visible in scope, of type
  // type_handle when it is not null. With rpterr a name that is not in the
  // pool is spell checked; without it it is only looked up.
  // Return type is the class behind rsrc_q_t: Icarus rejects a class-scoped typedef here.
  extern function ivl_uvm_rsrc_chain lookup_name(string scope = "",
                                                           string name,
                                                           uvm_resource_base type_handle = null,
                                                           bit rpterr = 1);

  // Returns the resource of the highest precedence in q (the first of equals).
  extern function uvm_resource_base get_highest_precedence(ref uvm_resource_types::rsrc_q_t q);

  // Sorts q by precedence, highest first; equal precedences keep their order.
  extern static function void sort_by_precedence(ref uvm_resource_types::rsrc_q_t q);

  // Returns the highest precedence resource called name in scope, or null.
  extern function uvm_resource_base get_by_name(string scope = "",
                                                string name,
                                                uvm_resource_base type_handle,
                                                bit rpterr = 1);

  // Returns the resources of type_handle visible in scope.
  // Return type is the class behind rsrc_q_t: Icarus rejects a class-scoped typedef here.
  extern function ivl_uvm_rsrc_chain lookup_type(string scope = "",
                                                           uvm_resource_base type_handle);

  // Returns the first resource of type_handle visible in scope, or null.
  extern function uvm_resource_base get_by_type(string scope = "",
                                                uvm_resource_base type_handle);

  // Like lookup_name, but a glob in a name in the pool is matched against name.
  // Return type is the class behind rsrc_q_t: Icarus rejects a class-scoped typedef here.
  extern function ivl_uvm_rsrc_chain lookup_regex_names(string scope,
                                                                  string name,
                                                                  uvm_resource_base type_handle = null);

  // Returns the resources whose name matches re (a glob) and that are visible
  // in scope.
  // Return type is the class behind rsrc_q_t: Icarus rejects a class-scoped typedef here.
  extern function ivl_uvm_rsrc_chain lookup_regex(string re, scope);

  // Returns every resource visible in scope.
  // Return type is the class behind rsrc_q_t: Icarus rejects a class-scoped typedef here.
  extern function ivl_uvm_rsrc_chain lookup_scope(string scope);

  // Changes the position of rsrc in the type table, the name table or both.
  extern local function void set_priority_queue(uvm_resource_base rsrc,
                                                ref uvm_resource_types::rsrc_q_t q,
                                                uvm_resource_types::priority_e pri);

  // Moves rsrc to the front (PRI_HIGH) or back (PRI_LOW) of its type queue.
  extern function void set_priority_type(uvm_resource_base rsrc,
                                         uvm_resource_types::priority_e pri);

  // Moves rsrc to the front or back of its name queue.
  extern function void set_priority_name(uvm_resource_base rsrc,
                                         uvm_resource_types::priority_e pri);

  // Moves rsrc in both its type and name queues.
  extern function void set_priority(uvm_resource_base rsrc,
                                    uvm_resource_types::priority_e pri);

  // Returns the resources that were written and never read.
  // Return type is the class behind rsrc_q_t: Icarus rejects a class-scoped typedef here.
  extern function ivl_uvm_rsrc_chain find_unused_resources();

  // Prints the resources of rq, and the accessors with audit.
  extern function void print_resources(uvm_resource_types::rsrc_q_t rq, bit audit = 0);

  // Prints the whole pool.
  extern function void dump(bit audit = 0);

  // Reports a warning. Not in 1.1d: a static method of uvm_resource#(T) cannot
  // call a function as a statement, it can call this method of the pool.
  extern function void m_ivl_uvm_warning(string id, string msg);

  // Returns the chain of the name table entry for name, null when none.
  extern protected function ivl_uvm_rsrc_chain m_ivl_uvm_name_chain(string name, bit create);
  // Returns the chain of the type table entry for th, null when none.
  extern protected function ivl_uvm_rsrc_chain m_ivl_uvm_type_chain(uvm_resource_base th, bit create);

endclass : uvm_resource_pool

function uvm_resource_pool::new();
  rtab = new();
  ttab = new();
endfunction : new

function uvm_resource_pool uvm_resource_pool::get();
  if (rp == null) begin
    rp = new();
  end
  return rp;
endfunction : get

function ivl_uvm_rsrc_chain uvm_resource_pool::m_ivl_uvm_name_chain(string name, bit create);
  ivl_uvm_ll_node #(string, ivl_uvm_rsrc_chain) n;
  ivl_uvm_rsrc_chain rq;
  n = rtab.find_node(name);
  if (n != null) begin
    rq = n.val;
    return rq;
  end
  if (!create) begin
    return null;
  end
  rq = new();
  rtab.set_sorted(name, rq);
  return rq;
endfunction : m_ivl_uvm_name_chain

function ivl_uvm_rsrc_chain uvm_resource_pool::m_ivl_uvm_type_chain(uvm_resource_base th, bit create);
  ivl_uvm_ll_node #(uvm_resource_base, ivl_uvm_rsrc_chain) n;
  ivl_uvm_rsrc_chain rq;
  n = ttab.find_node(th);
  if (n != null) begin
    rq = n.val;
    return rq;
  end
  if (!create) begin
    return null;
  end
  rq = new();
  ttab.set(th, rq);
  return rq;
endfunction : m_ivl_uvm_type_chain

function void uvm_resource_pool::m_ivl_uvm_warning(string id, string msg);
  uvm_report_warning(id, msg);
endfunction : m_ivl_uvm_warning

function bit uvm_resource_pool::spell_check(string s);
  bit ok;
  ok = uvm_spell_chkr #(ivl_uvm_rsrc_chain)::check(rtab, s);
  return ok;
endfunction : spell_check

function void uvm_resource_pool::set(uvm_resource_base rsrc,
                                     uvm_resource_types::override_t override = 0);
  ivl_uvm_rsrc_chain rq;
  string name;
  uvm_resource_base type_handle;

  // If resource handle is null then there is nothing to do.
  if (rsrc == null) begin
    return;
  end

  // insert into the name map. Resources with empty names are anonymous
  // resources and are only entered into the type map.
  name = rsrc.get_name();
  if (name != "") begin
    rq = m_ivl_uvm_name_chain(name, 1);
    if (override & uvm_resource_types::NAME_OVERRIDE) begin
      rq.push_front(rsrc);
    end
    else begin
      rq.push_back(rsrc);
    end
  end

  // insert into the type map
  type_handle = rsrc.get_type_handle();
  rq = m_ivl_uvm_type_chain(type_handle, 1);
  if (override & uvm_resource_types::TYPE_OVERRIDE) begin
    rq.push_front(rsrc);
  end
  else begin
    rq.push_back(rsrc);
  end

  // if the resource name has a wildcard, remember it
  if (rsrc.has_regex_name()) begin
    m_has_wildcard_names = 1;
  end
endfunction : set

function void uvm_resource_pool::set_override(uvm_resource_base rsrc);
  this.set(rsrc, (uvm_resource_types::NAME_OVERRIDE |
                  uvm_resource_types::TYPE_OVERRIDE));
endfunction : set_override

function void uvm_resource_pool::set_name_override(uvm_resource_base rsrc);
  this.set(rsrc, uvm_resource_types::NAME_OVERRIDE);
endfunction : set_name_override

function void uvm_resource_pool::set_type_override(uvm_resource_base rsrc);
  this.set(rsrc, uvm_resource_types::TYPE_OVERRIDE);
endfunction : set_type_override

function void uvm_resource_pool::push_get_record(string name, string scope,
                                                 uvm_resource_base rsrc);
  get_t impt;
  get_t last;
  if (!uvm_resource_options::is_auditing()) begin
    return;
  end
  impt = new();
  impt.name = name;
  impt.scope = scope;
  impt.rsrc = rsrc;
  impt.t = $realtime;
  last = m_ivl_uvm_get_tail;
  if (last == null) begin
    m_ivl_uvm_get_head = impt;
  end
  else begin
    last.m_ivl_uvm_next = impt;
  end
  m_ivl_uvm_get_tail = impt;
endfunction : push_get_record

function void uvm_resource_pool::dump_get_records();
  get_t record;
  bit success;
  $display("--- resource get records ---");
  record = m_ivl_uvm_get_head;
  while (record != null) begin
    success = (record.rsrc != null);
    $display("get: name=%s  scope=%s  %s @ %0t",
             record.name, record.scope,
             ((success) ? "success" : "fail"),
             record.t);
    record = record.m_ivl_uvm_next;
  end
endfunction : dump_get_records

function ivl_uvm_rsrc_chain uvm_resource_pool::lookup_name(string scope = "",
                                                                     string name,
                                                                     uvm_resource_base type_handle = null,
                                                                     bit rpterr = 1);
  ivl_uvm_rsrc_chain rq;
  ivl_uvm_rsrc_chain q;
  uvm_resource_base r;
  uvm_resource_base rth;
  bit known;
  int i;

  q = new();

  // resources with empty names are anonymous and cannot be looked up by name
  if (name == "") begin
    return q;
  end

  // Does an entry with that name exist? (A spell check when rpterr.)
  if (rpterr) begin
    known = this.spell_check(name);
  end
  else begin
    known = (rtab.find_node(name) != null);
  end
  if (!known) begin
    return q;
  end

  rq = m_ivl_uvm_name_chain(name, 0);
  for (i = 0; i < rq.size(); i++) begin
    r = rq.get(i);
    rth = r.get_type_handle();
    if (((type_handle == null) || (rth == type_handle)) &&
        r.match_scope(scope)) begin
      q.push_back(r);
    end
  end
  return q;
endfunction : lookup_name

function uvm_resource_base uvm_resource_pool::get_highest_precedence(ref uvm_resource_types::rsrc_q_t q);
  uvm_resource_base rsrc;
  uvm_resource_base r;
  int unsigned prec;
  int unsigned i;

  if (q.size() == 0) begin
    return null;
  end

  // get the first resources in the queue
  rsrc = q.get(0);
  prec = rsrc.precedence;

  // start searching from the second resource
  for (i = 1; i < q.size(); i++) begin
    r = q.get(i);
    if (r.precedence > prec) begin
      rsrc = r;
      prec = r.precedence;
    end
  end
  return rsrc;
endfunction : get_highest_precedence

function void uvm_resource_pool::sort_by_precedence(ref uvm_resource_types::rsrc_q_t q);
  ivl_uvm_rsrc_chain sorted;
  uvm_resource_base r;
  uvm_resource_base other;
  int i;
  int j;
  // 1.1d sorts through an associative array indexed by precedence, which Icarus
  // does not have: insert each resource behind the last one that has a
  // precedence not lower, so equals keep their order.
  sorted = new();
  for (i = 0; i < q.size(); i++) begin
    r = q.get(i);
    j = sorted.size();
    while (j > 0) begin
      other = sorted.get(j - 1);
      if (other.precedence >= r.precedence) begin
        break;
      end
      j--;
    end
    if (j == sorted.size()) begin
      sorted.push_back(r);
    end
    else begin
      sorted.insert(j, r);
    end
  end
  q.delete();
  for (i = 0; i < sorted.size(); i++) begin
    r = sorted.get(i);
    q.push_back(r);
  end
endfunction : sort_by_precedence

function uvm_resource_base uvm_resource_pool::get_by_name(string scope = "",
                                                          string name,
                                                          uvm_resource_base type_handle,
                                                          bit rpterr = 1);
  ivl_uvm_rsrc_chain q;
  uvm_resource_base rsrc;

  q = lookup_name(scope, name, type_handle, rpterr);

  if (q.size() == 0) begin
    this.push_get_record(name, scope, null);
    return null;
  end

  rsrc = this.get_highest_precedence(q);
  this.push_get_record(name, scope, rsrc);
  return rsrc;
endfunction : get_by_name

function ivl_uvm_rsrc_chain uvm_resource_pool::lookup_type(string scope = "",
                                                                     uvm_resource_base type_handle);
  ivl_uvm_rsrc_chain q;
  ivl_uvm_rsrc_chain rq;
  uvm_resource_base r;
  int i;

  q = new();

  if (type_handle == null || m_ivl_uvm_type_chain(type_handle, 0) == null) begin
    return q;
  end

  rq = m_ivl_uvm_type_chain(type_handle, 0);
  for (i = 0; i < rq.size(); i++) begin
    r = rq.get(i);
    if (r.match_scope(scope)) begin
      q.push_back(r);
    end
  end
  return q;
endfunction : lookup_type

function uvm_resource_base uvm_resource_pool::get_by_type(string scope = "",
                                                          uvm_resource_base type_handle);
  ivl_uvm_rsrc_chain q;
  uvm_resource_base rsrc;

  q = lookup_type(scope, type_handle);

  if (q.size() == 0) begin
    this.push_get_record("<type>", scope, null);
    return null;
  end

  rsrc = q.get(0);
  this.push_get_record("<type>", scope, rsrc);
  return rsrc;
endfunction : get_by_type

function ivl_uvm_rsrc_chain uvm_resource_pool::lookup_regex_names(string scope,
                                                                            string name,
                                                                            uvm_resource_base type_handle = null);
  ivl_uvm_rsrc_chain rq;
  ivl_uvm_rsrc_chain result_q;
  ivl_uvm_ll_node #(string, ivl_uvm_rsrc_chain) n;
  uvm_resource_base r;
  uvm_resource_base rth;
  string re;
  int unsigned i;

  // if no resource has a wildcard in its name this is a plain lookup
  if (!m_has_wildcard_names) begin
    result_q = lookup_name(scope, name, type_handle, 0);
    return result_q;
  end

  result_q = new();

  n = rtab.first_node();
  while (n != null) begin
    re = n.key;
    rq = n.val;
    for (i = 0; i < rq.size(); i++) begin
      r = rq.get(i);
      if (uvm_re_match(uvm_glob_to_re(re), name) == 0) begin
        rth = r.get_type_handle();
        if (((type_handle == null) || (rth == type_handle)) &&
            r.match_scope(scope)) begin
          result_q.push_back(r);
        end
      end
    end
    n = n.next;
  end
  return result_q;
endfunction : lookup_regex_names

function ivl_uvm_rsrc_chain uvm_resource_pool::lookup_regex(string re, scope);
  ivl_uvm_rsrc_chain rq;
  ivl_uvm_rsrc_chain result_q;
  ivl_uvm_ll_node #(string, ivl_uvm_rsrc_chain) n;
  uvm_resource_base r;
  string name;
  int unsigned i;

  re = uvm_glob_to_re(re);
  result_q = new();

  n = rtab.first_node();
  while (n != null) begin
    name = n.key;
    if (uvm_re_match(re, name) == 0) begin
      rq = n.val;
      for (i = 0; i < rq.size(); i++) begin
        r = rq.get(i);
        if (r.match_scope(scope)) begin
          result_q.push_back(r);
        end
      end
    end
    n = n.next;
  end
  return result_q;
endfunction : lookup_regex

function ivl_uvm_rsrc_chain uvm_resource_pool::lookup_scope(string scope);
  ivl_uvm_rsrc_chain q;
  ivl_uvm_rsrc_chain blk;
  ivl_uvm_rsrc_chain rq;
  ivl_uvm_ll_node #(string, ivl_uvm_rsrc_chain) n;
  uvm_resource_base r;
  int i;

  // 1.1d walks the name table from the last name to the first and adds the
  // matching resources of each name at the back; here each name's block is
  // put in front of those already found, which gives the same order.
  q = new();
  n = rtab.first_node();
  while (n != null) begin
    rq = n.val;
    blk = new();
    for (i = 0; i < rq.size(); i++) begin
      r = rq.get(i);
      if (r.match_scope(scope)) begin
        blk.push_back(r);
      end
    end
    for (i = 0; i < q.size(); i++) begin
      r = q.get(i);
      blk.push_back(r);
    end
    q = blk;
    n = n.next;
  end
  return q;
endfunction : lookup_scope

function void uvm_resource_pool::set_priority_queue(uvm_resource_base rsrc,
                                                    ref uvm_resource_types::rsrc_q_t q,
                                                    uvm_resource_types::priority_e pri);
  uvm_resource_base r;
  int unsigned i;
  string msg;
  string name;

  name = rsrc.get_name();

  for (i = 0; i < q.size(); i++) begin
    r = q.get(i);
    if (r == rsrc) begin
      break;
    end
  end

  if (r != rsrc) begin
    $sformat(msg, "Handle for resource named %s is not in the name name; cannot change its priority", name);
    uvm_report_error("NORSRC", msg);
    return;
  end

  q.delete(i);

  case (pri)
    uvm_resource_types::PRI_HIGH: q.push_front(rsrc);
    uvm_resource_types::PRI_LOW:  q.push_back(rsrc);
  endcase
endfunction : set_priority_queue

function void uvm_resource_pool::set_priority_type(uvm_resource_base rsrc,
                                                   uvm_resource_types::priority_e pri);
  uvm_resource_base type_handle;
  string msg;
  uvm_resource_types::rsrc_q_t q;

  if (rsrc == null) begin
    uvm_report_warning("NULLRASRC", "attempting to change the serach priority of a null resource");
    return;
  end

  type_handle = rsrc.get_type_handle();
  q = m_ivl_uvm_type_chain(type_handle, 0);
  if (q == null) begin
    $sformat(msg, "Type handle for resrouce named %s not found in type map; cannot change its search priority", rsrc.get_name());
    uvm_report_error("RNFTYPE", msg);
    return;
  end

  set_priority_queue(rsrc, q, pri);
endfunction : set_priority_type

function void uvm_resource_pool::set_priority_name(uvm_resource_base rsrc,
                                                   uvm_resource_types::priority_e pri);
  string name;
  string msg;
  uvm_resource_types::rsrc_q_t q;

  if (rsrc == null) begin
    uvm_report_warning("NULLRASRC", "attempting to change the serach priority of a null resource");
    return;
  end

  name = rsrc.get_name();
  q = m_ivl_uvm_name_chain(name, 0);
  if (q == null) begin
    $sformat(msg, "Resrouce named %s not found in name map; cannot change its search priority", name);
    uvm_report_error("RNFNAME", msg);
    return;
  end

  set_priority_queue(rsrc, q, pri);
endfunction : set_priority_name

function void uvm_resource_pool::set_priority(uvm_resource_base rsrc,
                                              uvm_resource_types::priority_e pri);
  set_priority_type(rsrc, pri);
  set_priority_name(rsrc, pri);
endfunction : set_priority

function ivl_uvm_rsrc_chain uvm_resource_pool::find_unused_resources();
  ivl_uvm_rsrc_chain rq;
  ivl_uvm_rsrc_chain q;
  ivl_uvm_ll_node #(string, ivl_uvm_rsrc_chain) n;
  ivl_uvm_ll_node #(string, ivl_uvm_rsrc_access) an;
  uvm_resource_base r;
  ivl_uvm_rsrc_access a;
  ivl_uvm_string_list #(ivl_uvm_rsrc_access) acc;
  int reads;
  int writes;
  int i;

  q = new();

  n = rtab.first_node();
  while (n != null) begin
    rq = n.val;
    for (i = 0; i < rq.size(); i++) begin
      r = rq.get(i);
      reads = 0;
      writes = 0;
      acc = r.access;
      an = acc.first_node();
      while (an != null) begin
        a = an.val;
        reads += a.read_count;
        writes += a.write_count;
        an = an.next;
      end
      if (writes > 0 && reads == 0) begin
        q.push_back(r);
      end
    end
    n = n.next;
  end
  return q;
endfunction : find_unused_resources

function void uvm_resource_pool::print_resources(uvm_resource_types::rsrc_q_t rq, bit audit = 0);
  uvm_resource_base r;
  int unsigned i;

  if (rq == null || rq.size() == 0) begin
    $display("<none>");
    return;
  end

  for (i = 0; i < rq.size(); i++) begin
    r = rq.get(i);
    r.do_print(null);
    if (audit == 1) begin
      r.print_accessors();
    end
  end
endfunction : print_resources

function void uvm_resource_pool::dump(bit audit = 0);
  ivl_uvm_rsrc_chain rq;
  ivl_uvm_ll_node #(string, ivl_uvm_rsrc_chain) n;

  $display("\n=== resource pool ===");
  n = rtab.first_node();
  while (n != null) begin
    rq = n.val;
    this.print_resources(rq, audit);
    n = n.next;
  end
  $display("=== end of resource pool ===");
endfunction : dump

//----------------------------------------------------------------------
// Class: uvm_resource #(T)
//
// A resource that holds a value of type T.
//----------------------------------------------------------------------
class uvm_resource #(type T = int) extends uvm_resource_base;

  typedef uvm_resource #(T) this_type;

  // The type handle of this specialization.
  static this_type my_type = get_type();

  protected T val;

  // Creates a resource; it is not in the pool until set* is called.
  extern function new(string name = "", scope = "");

  // Returns my_type, creating it on first use.
  extern static function uvm_resource #(T) get_type();

  // Returns the type handle of this specialization.
  extern function uvm_resource_base get_type_handle();

  // Puts the resource in the pool; set_override puts it in front of the other
  // resources of its name and of its type (the default override), or by name
  // or type as given.
  extern function void set();

  // Puts the resource in front of the name and/or type entry (both by default).
  extern function void set_override(uvm_resource_types::override_t override = 2'b11);

  // Returns the highest precedence resource called name in scope with this
  // type; null when there is none (the spell check lists the names close to an unknown name when rpterr).
  extern static function uvm_resource #(T) get_by_name(string scope,
                                               string name,
                                               bit rpterr = 1);

  // Returns the first resource of type_handle in scope; null when none.
  extern static function uvm_resource #(T) get_by_type(string scope = "",
                                               uvm_resource_base type_handle);

  // Returns the value, and records the read by accessor.
  extern function T read(uvm_object accessor = null);

  // Changes the value. A read-only resource reports an error; an unchanged
  // value is ignored.
  extern function void write(T t, uvm_object accessor = null);

  // Moves the resource to the front or back of its name and type queues.
  extern function void set_priority(uvm_resource_types::priority_e pri);

  // Returns the highest precedence resource of q that has this type (the
  // earlier one when equal); null when none.
  extern static function uvm_resource #(T) get_highest_precedence(ref uvm_resource_types::rsrc_q_t q);

endclass : uvm_resource

function uvm_resource::new(string name = "", scope = "");
  super.new(name, scope);
endfunction : new

function uvm_resource #(T) uvm_resource::get_type();
  if (my_type == null) begin
    my_type = new();
  end
  return my_type;
endfunction : get_type

function uvm_resource_base uvm_resource::get_type_handle();
  this_type th;
  th = get_type();
  return th;
endfunction : get_type_handle

function void uvm_resource::set();
  uvm_resource_pool rp;
  rp = uvm_resource_pool::get();
  rp.set(this);
endfunction : set

function void uvm_resource::set_override(uvm_resource_types::override_t override = 2'b11);
  uvm_resource_pool rp;
  rp = uvm_resource_pool::get();
  rp.set(this, override);
endfunction : set_override

function uvm_resource #(T) uvm_resource::get_by_name(string scope,
                                                           string name,
                                                           bit rpterr = 1);
  uvm_resource_pool rp;
  uvm_resource_base rsrc_base;
  this_type rsrc;
  string msg;

  rp = uvm_resource_pool::get();
  rsrc_base = rp.get_by_name(scope, name, my_type, rpterr);
  if (rsrc_base == null) begin
    return null;
  end

  if (!$cast(rsrc, rsrc_base)) begin
    if (rpterr) begin
      $sformat(msg, "Resource with name %s in scope %s has incorrect type", name, scope);
      rp.m_ivl_uvm_warning("RSRCTYPE", msg);
    end
    return null;
  end
  return rsrc;
endfunction : get_by_name

function uvm_resource #(T) uvm_resource::get_by_type(string scope = "",
                                                           uvm_resource_base type_handle);
  uvm_resource_pool rp;
  uvm_resource_base rsrc_base;
  this_type rsrc;
  string msg;

  rp = uvm_resource_pool::get();
  if (type_handle == null) begin
    return null;
  end

  rsrc_base = rp.get_by_type(scope, type_handle);
  if (rsrc_base == null) begin
    return null;
  end

  if (!$cast(rsrc, rsrc_base)) begin
    $sformat(msg, "Resource with specified type handle in scope %s was not located", scope);
    rp.m_ivl_uvm_warning("RSRCNF", msg);
    return null;
  end
  return rsrc;
endfunction : get_by_type

function T uvm_resource::read(uvm_object accessor = null);
  record_read_access(accessor);
  return val;
endfunction : read

function void uvm_resource::write(T t, uvm_object accessor = null);
  if (this.is_read_only()) begin
    uvm_report_error("resource", $sformatf("resource %s is read only -- cannot modify", this.get_name()));
    return;
  end

  // Set the modified bit and record the transaction only if the value
  // has actually changed.
  if (val == t) begin
    return;
  end

  record_write_access(accessor);

  // set the value and set the dirty bit
  val = t;
  modified = 1;
  ->m_ivl_uvm_rsrc_written;
endfunction : write

function void uvm_resource::set_priority(uvm_resource_types::priority_e pri);
  uvm_resource_pool rp;
  rp = uvm_resource_pool::get();
  rp.set_priority(this, pri);
endfunction : set_priority

function uvm_resource #(T) uvm_resource::get_highest_precedence(ref uvm_resource_types::rsrc_q_t q);
  this_type rsrc;
  this_type r;
  uvm_resource_base rb;
  int unsigned i;
  int unsigned prec;
  int unsigned first;

  if (q.size() == 0) begin
    return null;
  end

  // Get the first resource in the queue that is of this type.
  rsrc = null;
  prec = 0;
  first = 0;
  while (first < q.size() && rsrc == null) begin
    rb = q.get(first);
    if (!$cast(rsrc, rb)) begin
      first++;
    end
  end
  if (rsrc == null) begin
    return null;
  end
  prec = rsrc.precedence;

  // Start searching from the next resource after the first.
  for (i = first + 1; i < q.size(); i++) begin
    rb = q.get(i);
    if ($cast(r, rb)) begin
      if (r.precedence > prec) begin
        rsrc = r;
        prec = r.precedence;
      end
    end
  end
  return rsrc;
endfunction : get_highest_precedence

// The global handle to the pool (UVM 1.1d).
const uvm_resource_pool uvm_resources = uvm_resource_pool::get();

`endif // IVL_UVM_RESOURCE_SVH
`else

//----------------------------------------------------------------------
// Title: Resources
//
// Topic: Intro
//
// A resource is a parameterized container that holds arbitrary data.
// Resources can be used to configure components, supply data to
// sequences, or enable sharing of information across disparate parts of
// a testbench.  They are stored using scoping information so their
// visibility can be constrained to certain parts of the testbench.
// Resource containers can hold any type of data, constrained only by
// the data types available in SystemVerilog.  Resources can contain
// scalar objects, class handles, queues, lists, or even virtual
// interfaces.
//
// Resources are stored in a resource database so that each resource can
// be retrieved by name or by type. The databse has both a name table
// and a type table and each resource is entered into both. The database
// is globally accessible.
//
// Each resource has a set of scopes over which it is visible.  The set
// of scopes is represented as a regular expression.  When a resource is
// looked up the scope of the entity doing the looking up is supplied to
// the lookup function.  This is called the ~current scope~.  If the
// current scope is in the set of scopes over which a resource is
// visible then the resource can be retuned in the lookup.
//
// Resources can be looked up by name or by type. To support type lookup
// each resource has a static type handle that uniquely identifies the
// type of each specialized resource container.
//
// Mutliple resources that have the same name are stored in a queue.
// Each resource is pushed into a queue with the first one at the front
// of the queue and each subsequent one behind it.  The same happens for
// multiple resources that have the same type.  The resource queues are
// searched front to back, so those placed earlier in the queue have
// precedence over those placed later.
//
// The precedence of resources with the same name or same type can be
// altered.  One way is to set the ~precedence~ member of the resource
// container to any arbitrary value.  The search algorithm will return
// the resource with the highest precedence.  In the case where there
// are multiple resources that match the search criteria and have the
// same (highest) precedence, the earliest one located in the queue will
// be one returned.  Another way to change the precedence is to use the
// set_priority function to move a resource to either the front or back
// of the queue.
//
// The classes defined here form the low level layer of the resource
// database.  The classes include the resource container and the database
// that holds the containers.  The following set of classes are defined
// here:
//
// <uvm_resource_types>: A class without methods or members, only
// typedefs and enums. These types and enums are used throughout the
// resources facility.  Putting the types in a class keeps them confined
// to a specific name space.
//
// <uvm_resource_options>: policy class for setting options, such
// as auditing, which effect resources.
//
// <uvm_resource_base>: the base (untyped) resource class living in the
// resource database.  This class includes the interface for setting a
// resource as read-only, notification, scope management, altering
// search priority, and managing auditing.
//
// <uvm_resource#(T)>: parameterized resource container.  This class
// includes the interfaces for reading and writing each resource.
// Because the class is parameterized, all the access functions are type
// sace.
//
// <uvm_resource_pool>: the resource database. This is a singleton
// class object.
//----------------------------------------------------------------------

typedef class uvm_resource_base; // forward reference


//----------------------------------------------------------------------
// Class: uvm_resource_types
//
// Provides typedefs and enums used throughout the resources facility.
// This class has no members or methods, only typedefs.  It's used in
// lieu of package-scope types.  When needed, other classes can use
// these types by prefixing their usage with uvm_resource_types::.  E.g.
//
//|  uvm_resource_types::rsrc_q_t queue;
//
//----------------------------------------------------------------------
class uvm_resource_types;

  // types uses for setting overrides
  typedef bit[1:0] override_t;
  typedef enum override_t { TYPE_OVERRIDE = 2'b01,
                            NAME_OVERRIDE = 2'b10 } override_e;

   // general purpose queue of resourcex
  typedef uvm_queue#(uvm_resource_base) rsrc_q_t;

  // enum for setting resource search priority
  typedef enum { PRI_HIGH, PRI_LOW } priority_e;

  // access record for resources.  A set of these is stored for each
  // resource by accessing object.  It's updated for each read/write.
  typedef struct
  {
    time read_time;
    time write_time;
    int unsigned read_count;
    int unsigned write_count;
  } access_t;

endclass

//----------------------------------------------------------------------
// Class: uvm_resource_options
//
// Provides a namespace for managing options for the
// resources facility.  The only thing allowed in this class is static
// local data members and static functions for manipulating and
// retrieving the value of the data members.  The static local data
// members represent options and settings that control the behavior of
// the resources facility.

// Options include:
//
//  * auditing:  on/off
//
//    The default for auditing is on.  You may wish to turn it off to
//    for performance reasons.  With auditing off memory is not
//    consumed for storage of auditing information and time is not
//    spent collecting and storing auditing information.  Of course,
//    during the period when auditing is off no audit trail information
//    is available
//
//----------------------------------------------------------------------
class uvm_resource_options;

  static local bit auditing = 1;

  // Function: turn_on_auditing
  //
  // Turn auditing on for the resource database. This causes all
  // reads and writes to the database to store information about
  // the accesses. Auditing is turned on by default.

  static function void turn_on_auditing();
    auditing = 1;
  endfunction

  // Function: turn_off_auditing
  //
  // Turn auditing off for the resource database. If auditing is turned off,
  // it is not possible to get extra information about resource
  // database accesses.

  static function void turn_off_auditing();
    auditing = 0;
  endfunction

  // Function: is_auditing
  //
  // Returns 1 if the auditing facility is on and 0 if it is off.

  static function bit is_auditing();
    return auditing;
  endfunction
endclass

//----------------------------------------------------------------------
// Class: uvm_resource_base
//
// Non-parameterized base class for resources.  Supports interfaces for
// scope matching, and virtual functions for printing the resource and
// for printing the accessor list
//----------------------------------------------------------------------

virtual class uvm_resource_base extends uvm_object;

  protected string scope;
  protected bit modified;
  protected bit read_only;

  local bit m_is_regex_name;

  uvm_resource_types::access_t access[string];

  // variable: precedence
  //
  // This variable is used to associate a precedence that a resource
  // has with respect to other resources which match the same scope
  // and name. Resources are set to the <default_precedence> initially,
  // and may be set to a higher or lower precedence as desired.

  int unsigned precedence;

  // variable: default_precedence
  //
  // The default precedence for an resource that has been created.
  // When two resources have the same precedence, the first resource
  // found has precedence.
  //

  static int unsigned default_precedence = 1000;

  // Function: new
  //
  // constructor for uvm_resource_base.  The constructor takes two
  // arguments, the name of the resource and a resgular expression which
  // represents the set of scopes over which this resource is visible.

  function new(string name = "", string s = "*");
    super.new(name);
    set_scope(s);
    modified = 0;
    read_only = 0;
    precedence = default_precedence;
    if(uvm_has_wildcard(name))
      m_is_regex_name = 1;
  endfunction

  // Function: get_type_handle
  //
  // Pure virtual function that returns the type handle of the resource
  // container.

  pure virtual function uvm_resource_base get_type_handle();


  //---------------------------
  // Group: Read-only Interface
  //---------------------------

  // Function: set_read_only
  //
  // Establishes this resource as a read-only resource.  An attempt
  // to call <uvm_resource#(T)::write> on the resource will cause an error.

  function void set_read_only();
    read_only = 1;
  endfunction

  // function set_read_write
  //
  // Returns the resource to normal read-write capability.
  
  // Implementation question: Not sure if this function is necessary.  
  // Once a resource is set to read_only no one should be able to change 
  // that.  If anyone can flip the read_only bit then the resource is not 
  // truly read_only.

  function void set_read_write();
    read_only = 0;
  endfunction

  // Function: is_read_only
  //
  // Retruns one if this resource has been set to read-only, zero
  // otherwise
  function bit is_read_only();
    return read_only;
  endfunction


  //--------------------
  // Group: Notification
  //--------------------

  // Task: wait_modified
  //
  // This task blocks until the resource has been modified -- that is, a
  // <uvm_resource#(T)::write> operation has been performed.  When a 
  // <uvm_resource#(T)::write> is performed the modified bit is set which 
  // releases the block.  Wait_modified() then clears the modified bit so 
  // it can be called repeatedly.

  task wait_modified();
    wait (modified == 1);
    modified = 0;
  endtask

  //-----------------------
  // Group: Scope Interface
  //-----------------------
  //
  // Each resource has a name, a value and a set of scopes over which it
  // is visible. A scope is a hierarchical entity or a context.  A scope
  // name is a multi-element string that identifies a scope.  Each
  // element refers to a scope context and the elements are separated by
  // dots (.).
  // 
  //|    top.env.agent.monitor
  // 
  // Consider the example above of a scope name.  It consists of four
  // elements: "top", "env", "agent", and "monitor".  The elements are
  // strung together with a dot separating each element.  ~top.env.agent~
  // is the parent of ~top.env.agent.monitor~, ~top.env~ is the parent of
  // ~top.env.agent~, and so on.  A set of scopes can be represented by a
  // set of scope name strings.  A very straightforward way to represent
  // a set of strings is to use regular expressions.  A regular
  // expression is a special string that contains placeholders which can
  // be substituted in various ways to generate or recognize a
  // particular set of strings.  Here are a few simple examples:
  // 
  //|     top\..*	                all of the scopes whose top-level component
  //|                            is top
  //|    top\.env\..*\.monitor	all of the scopes in env that end in monitor;
  //|                            i.e. all the monitors two levels down from env
  //|    .*\.monitor	            all of the scopes that end in monitor; i.e.
  //|                            all the monitors (assuming a naming convention
  //|                            was used where all monitors are named "monitor")
  //|    top\.u[1-5]\.*	        all of the scopes rooted and named u1, u2, u3,
  //                             u4, or u5, and any of their subscopes.
  // 
  // The examples above use posix regular expression notation.  This is
  // a very general and expressive notation.  It is not always the case
  // that so much expressiveness is required.  Sometimes an expression
  // syntax that is easy to read and easy to write is useful, even if
  // the syntax is not as expressive as the full power of posix regular
  // expressions.  A popular substitute for regular expressions is
  // globs.  A glob is a simplified regular expression. It only has
  // three metacharacters -- *, +, and ?.  Character ranges are not
  // allowed and dots are not a metacharacter in globs as they are in
  // regular expressions.  The following table shows glob
  // metacharacters.
  // 
  //|      char	meaning	                regular expression
  //|                                    equivalent
  //|      *	    0 or more characters	.*
  //|      +	    1 or more characters	.+
  //|      ?	    exactly one character	.
  // 
  // Of the examples above, the first three can easily be translated
  // into globs.  The last one cannot.  It relies on notation that is
  // not available in glob syntax.
  // 
  //|    regular expression	    glob equivalent
  //|    ---------------------      ------------------
  //|    top\..*	            top.*
  //|    top\.env\..*\.monitor	    top.env.*.monitor
  //|    .*\.monitor	            *.monitor
  // 
  // The resource facility supports both regular expression and glob
  // syntax.  Regular expressions are identified as such when they 
  // surrounded by '/' characters. For example, ~/^top\.*/~ is
  // interpreted as the regular expression ~^top\.*~, where the
  // surrounding '/' characters have been removed. All other expressions
  // are treated as glob expressions. They are converted from glob 
  // notation to regular expression notation internally.  Regular expression 
  // compilation and matching as well as glob-to-regular expression 
  // conversion are handled by three DPI functions:
  // 
  //|    function int uvm_re_match(string re, string str);
  //|    function string uvm_glob_to_re(string glob);
  // 
  // uvm_re_match both compiles and matches the regular expression.
  // of the matching is done using regular expressions, so globs are
  // converted to regular expressions and then processed.


  // Function: set_scope
  //
  // Set the value of the regular expression that identifies the set of
  // scopes over which this resource is visible.  If the supplied
  // argument is a glob it will be converted to a regular expression
  // before it is stored.
  //
  function void set_scope(string s);
    scope = uvm_glob_to_re(s);
  endfunction

  // Function: get_scope
  //
  // Retrieve the regular expression string that identifies the set of
  // scopes over which this resource is visible.
  //
  function string get_scope();
    return scope;
  endfunction

  // Function: match_scope
  //
  // Using the regular expression facility, determine if this resource
  // is visible in a scope.  Return one if it is, zero otherwise.
  //
  function bit match_scope(string s);
    int err = uvm_re_match(scope, s);
    return (err == 0);
  endfunction

  //----------------
  // Group: Priority
  //----------------
  //
  // Functions for manipulating the search priority of resources.  The
  // function definitions here are pure virtual and are implemented in
  // derived classes.  The definitons serve as a priority management
  // interface.

  // Function: set priority
  //
  // Change the search priority of the resource based on the value of
  // the priority enum argument.
  //
  pure virtual function void set_priority (uvm_resource_types::priority_e pri);

  //-------------------------
  // Group: Utility Functions
  //-------------------------

  // function convert2string
  //
  // Create a string representation of the resource value.  By default
  // we don't know how to do this so we just return a "?".  Resource
  // specializations are expected to override this function to produce a
  // proper string representation of the resource value.

  function string convert2string();
    return "?";
  endfunction

  // Function: do_print
  //
  // Implementation of do_print which is called by print().

  function void do_print (uvm_printer printer);
    $display("%s [%s] : %s", get_name(), get_scope(), convert2string());
  endfunction

  //-------------------
  // Group: Audit Trail
  //-------------------
  //
  // To find out what is happening as the simulation proceeds, an audit 
  // trail of each read and write is kept. The read and write methods
  // in uvm_resource#(T) each take an accessor argument.  This is a
  // handle to the object that performed that resource access.
  //
  //|    function T read(uvm_object accessor = null);
  //|    function void write(T t, uvm_object accessor = null);
  //
  // The accessor can by anything as long as it is derived from
  // uvm_object.  The accessor object can be a component or a sequence
  // or whatever object from which a read or write was invoked.
  // Typically the ~this~ handle is used as the
  // accessor.  For example:
  //
  //|    uvm_resource#(int) rint;
  //|    int i;
  //|    ...
  //|    rint.write(7, this);
  //|    i = rint.read(this);
  //
  // The accessor's ~get_full_name()~ is stored as part of the audit trail. 
  // This way you can find out what object performed each resource access.
  // Each audit record also includes the time of the access (simulation time)
  // and the particular operation performed (read or write).
  //
  // Auditting is controlled through the <uvm_resource_options> class.

  // function: record_read_access

  function void record_read_access(uvm_object accessor = null);

    string str;
    uvm_resource_types::access_t access_record;

    // If an accessor object is supplied then get the accessor record.
    // Otherwise create a new access record.  In either case populate
    // the access record with information about this access.  Check
    // first to make sure that auditing is turned on.

    if(!uvm_resource_options::is_auditing())
      return;

    // If an accessor is supplied, then use its name
	// as the database entry for the accessor record.
	// Otherwise, use "<empty>" as the database entry.
    if(accessor != null)
      str = accessor.get_full_name();
    else
      str = "<empty>";

    // Create a new accessor record if one does not exist
    if(access.exists(str))
      access_record = access[str];
    else
      init_access_record(access_record);

    // Update the accessor record
    access_record.read_count++;
    access_record.read_time = $realtime;
    access[str] = access_record;

  endfunction

  // function: record_write_access

  function void record_write_access(uvm_object accessor = null);

    string str;

    // If an accessor object is supplied then get the accessor record.
    // Otherwise create a new access record.  In either case populate
    // the access record with information about this access.  Check
    // first that auditing is turned on

    if(uvm_resource_options::is_auditing()) begin
      if(accessor != null) begin
        uvm_resource_types::access_t access_record;
        string str;
        str = accessor.get_full_name();
        if(access.exists(str))
          access_record = access[str];
        else
          init_access_record(access_record);
        access_record.write_count++;
        access_record.write_time = $realtime;
        access[str] = access_record;
      end
    end
  endfunction

  // Function: print_accessors
  //
  // Dump the access records for this resource
  //
  virtual function void print_accessors();

    string str;
    uvm_component comp;
    uvm_resource_types::access_t access_record;

    if(access.num() == 0)
      return;

    $display("  --------");

    foreach (access[i]) begin
      str = i;
      $write("  %s", str);
      access_record = access[str];
      $display(" reads: %0d @ %0t  writes: %0d @ %0t",
               access_record.read_count,
               access_record.read_time,
               access_record.write_count,
               access_record.write_time);
    end

    $display();

  endfunction


  // Function: init_access_record
  //
  // Initalize a new access record
  //
  function void init_access_record (inout uvm_resource_types::access_t access_record);
    access_record.read_time = 0;
    access_record.write_time = 0;
    access_record.read_count = 0;
    access_record.write_count = 0;
  endfunction

  virtual function bit has_regex_name();
  	return m_is_regex_name;
  endfunction
endclass


//----------------------------------------------------------------------
// Class - get_t
//
// Instances of get_t are stored in the history list as a record of each
// get.  Failed gets are indicated with rsrc set to null.  This is part
// of the audit trail facility for resources.
//----------------------------------------------------------------------
class get_t;
  string name;
  string scope;
  uvm_resource_base rsrc;
  time t;
endclass

//----------------------------------------------------------------------
// Class: uvm_resource_pool
//
// The global (singleton) resource database.
//
// Each resource is stored both by primary name and by type handle.  The
// resource pool contains two associative arrays, one with name as the
// key and one with the type handle as the key.  Each associative array
// contains a queue of resources.  Each resource has a regular
// expression that represents the set of scopes over with it is visible.
//
//|  +------+------------+                          +------------+------+
//|  | name | rsrc queue |                          | rsrc queue | type |
//|  +------+------------+                          +------------+------+
//|  |      |            |                          |            |      |
//|  +------+------------+                  +-+-+   +------------+------+
//|  |      |            |                  | | |<--+---*        |  T   |
//|  +------+------------+   +-+-+          +-+-+   +------------+------+
//|  |  A   |        *---+-->| | |           |      |            |      |
//|  +------+------------+   +-+-+           |      +------------+------+
//|  |      |            |      |            |      |            |      |
//|  +------+------------+      +-------+  +-+      +------------+------+
//|  |      |            |              |  |        |            |      |
//|  +------+------------+              |  |        +------------+------+
//|  |      |            |              V  V        |            |      |
//|  +------+------------+            +------+      +------------+------+
//|  |      |            |            | rsrc |      |            |      |
//|  +------+------------+            +------+      +------------+------+
//
// The above diagrams illustrates how a resource whose name is A and
// type is T is stored in the pool.  The pool contains an entry in the
// type map for type T and an entry in the name map for name A.  The
// queues in each of the arrays each contain an entry for the resource A
// whose type is T.  The name map can contain in its queue other
// resources whose name is A which may or may not have the same type as
// our resource A.  Similarly, the type map can contain in its queue
// other resources whose type is T and whose name may or may not be A.
//
// Resources are added to the pool by calling <set>; they are retrieved
// from the pool by calling <get_by_name> or <get_by_type>.  When an object 
// creates a new resource and calls <set> the resource is made available to be
// retrieved by other objects outside of itsef; an object gets a
// resource when it wants to access a resource not currently available
// in its scope.
//
// The scope is stored in the resource itself (not in the pool) so
// whether you get by name or by type the resource's visibility is
// the same.
//
// As an auditing capability, the pool contains a history of gets.  A
// record of each get, whether by <get_by_type> or <get_by_name>, is stored 
// in the audit record.  Both successful and failed gets are recorded. At
// the end of simulation, or any time for that matter, you can dump the
// history list.  This will tell which resources were successfully
// located and which were not.  You can use this information
// to determine if there is some error in name, type, or
// scope that has caused a resource to not be located or to be incorrrectly
// located (i.e. the wrong resource is located).
//
//----------------------------------------------------------------------

class uvm_resource_pool;

  static bit m_has_wildcard_names;
  static local uvm_resource_pool rp = get();

  uvm_resource_types::rsrc_q_t rtab [string];
  uvm_resource_types::rsrc_q_t ttab [uvm_resource_base];

  get_t get_record [$];  // history of gets

  local function new();
  endfunction


  // Function: get
  //
  // Returns the singleton handle to the resource pool

  static function uvm_resource_pool get();
    if(rp == null)
      rp = new();
    return rp;
  endfunction


  // Function: spell_check
  //
  // Invokes the spell checker for a string s.  The universe of
  // correctly spelled strings -- i.e. the dictionary -- is the name
  // map.

  function bit spell_check(string s);
    return uvm_spell_chkr#(uvm_resource_types::rsrc_q_t)::check(rtab, s);
  endfunction


  //-----------
  // Group: Set
  //-----------

  // Function: set
  //
  // Add a new resource to the resource pool.  The resource is inserted
  // into both the name map and type map so it can be located by
  // either.
  //
  // An object creates a resources and ~sets~ it into the resource pool.
  // Later, other objects that want to access the resource must ~get~ it
  // from the pool
  //
  // Overrides can be specified using this interface.  Either a name
  // override, a type override or both can be specified.  If an
  // override is specified then the resource is entered at the front of
  // the queue instead of at the back.  It is not recommended that users
  // specify the override paramterer directly, rather they use the
  // <set_override>, <set_name_override>, or <set_type_override>
  // functions.
  //
  function void set (uvm_resource_base rsrc, 
                     uvm_resource_types::override_t override = 0);

    uvm_resource_types::rsrc_q_t rq;
    string name;
    uvm_resource_base type_handle;

    // If resource handle is null then there is nothing to do.
    if(rsrc == null)
      return;

    // insert into the name map.  Resources with empty names are
    // anonymous resources and are not entered into the name map
    name = rsrc.get_name();
    if(name != "") begin
      if(rtab.exists(name))
        rq = rtab[name];
      else
        rq = new();

      // Insert the resource into the queue associated with its name.
      // If we are doing a name override then insert it in the front of
      // the queue, otherwise insert it in the back.
      if(override & uvm_resource_types::NAME_OVERRIDE)
        rq.push_front(rsrc);
      else
        rq.push_back(rsrc);

      rtab[name] = rq;
    end

    // insert into the type map
    type_handle = rsrc.get_type_handle();
    if(ttab.exists(type_handle))
      rq = ttab[type_handle];
    else
      rq = new();

    // insert the resource into the queue associated with its type.  If
    // we are doing a type override then insert it in the front of the
    // queue, otherwise insert it in the back of the queue.
    if(override & uvm_resource_types::TYPE_OVERRIDE)
      rq.push_front(rsrc);
    else
      rq.push_back(rsrc);
    ttab[type_handle] = rq;

    //optimization for name lookups. Since most environments never
    //use wildcarded names, don't want to incurr a search penalty
    //unless a wildcarded name has been used.
    if(rsrc.has_regex_name())
      m_has_wildcard_names = 1;
  endfunction

  // Function: set_override
  //
  // The resource provided as an argument will be entered into the pool
  // and will override both by name and type.

  function void set_override(uvm_resource_base rsrc);
    set(rsrc, (uvm_resource_types::NAME_OVERRIDE |
               uvm_resource_types::TYPE_OVERRIDE));
  endfunction


  // Function: set_name_override
  //
  // The resource provided as an argument will entered into the pool
  // using normal precedence in the type map and will override the name.

  function void set_name_override(uvm_resource_base rsrc);
    set(rsrc, uvm_resource_types::NAME_OVERRIDE);
  endfunction


  // Function: set_type_override
  //
  // The resource provided as an argument will be entered into the pool
  // using noraml precedence in the name map and will override the type.

  function void set_type_override(uvm_resource_base rsrc);
    set(rsrc, uvm_resource_types::TYPE_OVERRIDE);
  endfunction


  // function - push_get_record
  //
  // Insert a new record into the get history list.

  function void push_get_record(string name, string scope,
                                  uvm_resource_base rsrc);
    get_t impt;

    // if auditing is turned off then there is no reason
    // to save a get record
    if(!uvm_resource_options::is_auditing())
      return;

    impt = new();

    impt.name  = name;
    impt.scope = scope;
    impt.rsrc  = rsrc;
    impt.t     = $realtime;

    get_record.push_back(impt);
  endfunction

  // function - dump_get_records
  //
  // Format and print the get history list.

  function void dump_get_records();

    get_t record;
    bit success;

    $display("--- resource get records ---");
    foreach (get_record[i]) begin
      record = get_record[i];
      success = (record.rsrc != null);
      $display("get: name=%s  scope=%s  %s @ %0t",
               record.name, record.scope,
               ((success)?"success":"fail"),
               record.t);
    end
  endfunction

  //--------------
  // Group: Lookup
  //--------------
  //
  // This group of functions is for finding resources in the resource database.  
  //
  // <lookup_name> and <lookup_type> locate the set of resources that
  // matches the name or type (respectively) and is visible in the
  // current scope.  These functions return a queue of resources.
  //
  // <get_highest_precedence> traverese a queue of resources and
  // returns the one with the highest precedence -- i.e. the one whose
  // precedence member has the highest value.
  //
  // <get_by_name> and <get_by_type> use <lookup_name> and <lookup_type>
  // (respectively) and <get_highest_precedence> to find the resource with
  // the highest priority that matches the other search criteria.


  // Function: lookup_name
  //
  // Lookup resources by ~name~.  Returns a queue of resources that
  // match the ~name~, ~scope~, and ~type_handle~.  If no resources
  // match the queue is returned empty. If ~rpterr~ is set then a
  // warning is issued if no matches are found, and the spell checker is
  // invoked on ~name~.  If ~type_handle~ is null then a type check is
  // not made and resources are returned that match only ~name~ and
  // ~scope~.

  function uvm_resource_types::rsrc_q_t lookup_name(string scope = "",
                                                    string name,
                                                    uvm_resource_base type_handle = null,
                                                    bit rpterr = 1);
    uvm_resource_types::rsrc_q_t rq;
    uvm_resource_types::rsrc_q_t q = new();
    uvm_resource_base rsrc;
    uvm_resource_base r;

    // resources with empty names are anonymous and do not exist in the name map
    if(name == "")
      return q;

    // Does an entry in the name map exist with the specified name?
    // If not, then we're done
    if((rpterr && !spell_check(name)) || (!rpterr && !rtab.exists(name))) begin
      return q;
    end

    rsrc = null;
    rq = rtab[name];
    for(int i=0; i<rq.size(); ++i) begin 
      r = rq.get(i);
      // does the type and scope match?
      if(((type_handle == null) || (r.get_type_handle() == type_handle)) &&
          r.match_scope(scope))
        q.push_back(r);
    end

    return q;

  endfunction

  // Function: get_highest_precedence
  //
  // Traverse a queue, ~q~, of resources and return the one with the highest
  // precedence.  In the case where there exists more than one resource
  // with the highest precedence value, the first one that has that
  // precedence will be the one that is returned.

  function uvm_resource_base get_highest_precedence(ref uvm_resource_types::rsrc_q_t q);

    uvm_resource_base rsrc;
    uvm_resource_base r;
    int unsigned i;
    int unsigned prec;

    if(q.size() == 0)
      return null;

    // get the first resources in the queue
    rsrc = q.get(0);
    prec = rsrc.precedence;

    // start searching from the second resource
    for(int i = 1; i < q.size(); ++i) begin
      r = q.get(i);
      if(r.precedence > prec) begin
        rsrc = r;
        prec = r.precedence;
      end
    end

    return rsrc;

  endfunction

  // Function: sort_by_precedence
  //
  // Given a list of resources, obtained for example from <lookup_scope>,
  // sort the resources in  precedence order. The highest precedence
  // resource will be first in the list and the lowest precedence will
  // be last. Resources that have the same precedence and the same name
  // will be ordered by most recently set first.

  static function void sort_by_precedence(ref uvm_resource_types::rsrc_q_t q);
    uvm_resource_types::rsrc_q_t all[int];
    uvm_resource_base r;
    for(int i=0; i<q.size(); ++i) begin
      r = q.get(i);
      if(!all.exists(r.precedence))
         all[r.precedence] = new;
      all[r.precedence].push_front(r); //since we will push_front in the final
    end
    q.delete();
    foreach(all[i]) begin
      for(int j=0; j<all[i].size(); ++j) begin
        r = all[i].get(j);
        q.push_front(r);
      end
    end
  endfunction


  // Function: get_by_name
  //
  // Lookup a resource by ~name~, ~scope~, and ~type_handle~.  Whether
  // the get succeeds or fails, save a record of the get attempt.  The
  // ~rpterr~ flag indicates whether to report errors or not.
  // Essentially, it serves as a verbose flag.  If set then the spell
  // checker will be invoked and warnings about multiple resources will
  // be produced.

  function uvm_resource_base get_by_name(string scope = "",
                                         string name,
                                         uvm_resource_base type_handle,
                                         bit rpterr = 1);

    uvm_resource_types::rsrc_q_t q;
    uvm_resource_base rsrc;

    q = lookup_name(scope, name, type_handle, rpterr);

    if(q.size() == 0) begin
      push_get_record(name, scope, null);
      return null;
    end

    rsrc = get_highest_precedence(q);
    push_get_record(name, scope, rsrc);
    return rsrc;
    
  endfunction


  // Function: lookup_type
  //
  // Lookup resources by type. Return a queue of resources that match
  // the ~type_handle~ and ~scope~.  If no resources match then the returned
  // queue is empty.

  function uvm_resource_types::rsrc_q_t lookup_type(string scope = "",
                                                    uvm_resource_base type_handle);

    uvm_resource_types::rsrc_q_t q = new();
    uvm_resource_types::rsrc_q_t rq;
    uvm_resource_base r;
    int unsigned i;

    if(type_handle == null || !ttab.exists(type_handle)) begin
      return q;
    end

    rq = ttab[type_handle];
    for(int i = 0; i < rq.size(); ++i) begin 
      r = rq.get(i);
      if(r.match_scope(scope))
        q.push_back(r);
    end

    return q;

  endfunction

  // Function: get_by_type
  //
  // Lookup a resource by ~type_handle~ and ~scope~.  Insert a record into
  // the get history list whether or not the get succeeded.

  function uvm_resource_base get_by_type(string scope = "",
                                         uvm_resource_base type_handle);

    uvm_resource_types::rsrc_q_t q;
    uvm_resource_base rsrc;

    q = lookup_type(scope, type_handle);

    if(q.size() == 0) begin
      push_get_record("<type>", scope, null);
      return null;
    end

    rsrc = q.get(0);
    push_get_record("<type>", scope, rsrc);
    return rsrc;
    
  endfunction

  // Function: lookup_regex_names
  //
  // This utility function answers the question, for a given ~name~,
  // ~scope~,and ~type_handle~, what are all of the resources with a
  // matching name (where the resource name may be a regular
  // expression), a matching scope (where the resoucre scope may be a
  // regular expression), and a matching type? ~name~ and ~scope~ are
  // explicit values.

  function uvm_resource_types::rsrc_q_t lookup_regex_names(string scope,
                                                           string name,
                                                           uvm_resource_base type_handle = null);

    uvm_resource_types::rsrc_q_t rq;
    uvm_resource_types::rsrc_q_t result_q;
    int unsigned i;
    uvm_resource_base r;

    //For the simple case where no wildcard names exist, then we can
    //just return the queue associated with name.
    if(!m_has_wildcard_names) begin
      result_q = lookup_name(scope, name, type_handle, 0);
      return result_q;
    end

    result_q = new();

    foreach (rtab[re]) begin
      rq = rtab[re];
      for(i = 0; i < rq.size(); i++) begin
        r = rq.get(i);
        if(uvm_re_match(uvm_glob_to_re(re),name) == 0)
          // does the type and scope match?
          if(((type_handle == null) || (r.get_type_handle() == type_handle)) &&
             r.match_scope(scope))
            result_q.push_back(r);
      end
    end
    return result_q;
  endfunction

  // Function: lookup_regex
  //
  // Looks for all the resources whose name matches the regular
  // expression argument and whose scope matches the current scope.

  function uvm_resource_types::rsrc_q_t lookup_regex(string re, scope);

    uvm_resource_types::rsrc_q_t rq;
    uvm_resource_types::rsrc_q_t result_q;
    int unsigned i;
    uvm_resource_base r;

    re = uvm_glob_to_re(re);
    result_q = new();

    foreach (rtab[name]) begin
      if(uvm_re_match(re, name))
        continue;
      rq = rtab[name];
      for(i = 0; i < rq.size(); i++) begin
        r = rq.get(i);
        if(r.match_scope(scope))
          result_q.push_back(r);
      end
    end

    return result_q;

  endfunction

  // Function: lookup_scope
  //
  // This is a utility function that answers the question: For a given
  // ~scope~, what resources are visible to it?  Locate all the resources
  // that are visible to a particular scope.  This operation could be
  // quite expensive, as it has to traverse all of the resources in the
  // database.

  function uvm_resource_types::rsrc_q_t lookup_scope(string scope);

    uvm_resource_types::rsrc_q_t rq;
    uvm_resource_base r;
    int unsigned i;

    int unsigned err;
    uvm_resource_types::rsrc_q_t q = new();

    //iterate in reverse order for the special case of autoconfig
    //of arrays. The array name with no [] needs to be higher priority.
    //This has no effect an manual accesses.
    string name;
    if(rtab.last(name)) begin
    do begin
      rq = rtab[name];
      for(int i = 0; i < rq.size(); ++i) begin
        r = rq.get(i);
        if(r.match_scope(scope)) begin
          q.push_back(r);
        end
      end
    end while(rtab.prev(name));
    end

    return q;
    
  endfunction

  //--------------------
  // Group: Set Priority
  //--------------------
  //
  // Functions for altering the search priority of resources.  Resources
  // are stored in queues in the type and name maps.  When retrieving
  // resoures, either by type or by name, the resource queue is search
  // from front to back.  The first one that matches the search criteria
  // is the one that is returned.  The ~set_priority~ functions let you
  // change the order in which resources are searched.  For any
  // particular resource, you can set its priority to UVM_HIGH, in which
  // case the resource is moved to the front of the queue, or to UVM_LOW in
  // which case the resource is moved to the back of the queue.

  // function- set_priority_queue
  //
  // This function handles the mechanics of moving a resource to either
  // the front or back of the queue.

  local function void set_priority_queue(uvm_resource_base rsrc,
                                         ref uvm_resource_types::rsrc_q_t q,
                                         uvm_resource_types::priority_e pri);

    uvm_resource_base r;
    int unsigned i;

    string msg;
    string name = rsrc.get_name();

    for(i = 0; i < q.size(); i++) begin
      r = q.get(i);
      if(r == rsrc) break;
    end

    if(r != rsrc) begin
      $sformat(msg, "Handle for resource named %s is not in the name name; cannot change its priority", name);
      uvm_report_error("NORSRC", msg);
      return;
    end

    q.delete(i);

    case(pri)
      uvm_resource_types::PRI_HIGH: q.push_front(rsrc);
      uvm_resource_types::PRI_LOW:  q.push_back(rsrc);
    endcase

  endfunction


  // Function: set_priority_type
  //
  // Change the priority of the ~rsrc~ based on the value of ~pri~, the
  // priority enum argument.  This function changes the priority only in
  // the type map, leavint the name map untouched.

  function void set_priority_type(uvm_resource_base rsrc,
                                  uvm_resource_types::priority_e pri);

    uvm_resource_base type_handle;
    string msg;
    uvm_resource_types::rsrc_q_t q;

    if(rsrc == null) begin
      uvm_report_warning("NULLRASRC", "attempting to change the serach priority of a null resource");
      return;
    end

    type_handle = rsrc.get_type_handle();
    if(!ttab.exists(type_handle)) begin
      $sformat(msg, "Type handle for resrouce named %s not found in type map; cannot change its search priority", rsrc.get_name());
      uvm_report_error("RNFTYPE", msg);
      return;
    end

    q = ttab[type_handle];
    set_priority_queue(rsrc, q, pri);
  endfunction


  // Function: set_priority_name
  //
  // Change the priority of the ~rsrc~ based on the value of ~pri~, the
  // priority enum argument.  This function changes the priority only in
  // the name map, leaving the type map untouched.

  function void set_priority_name(uvm_resource_base rsrc,
                                  uvm_resource_types::priority_e pri);

    string name;
    string msg;
    uvm_resource_types::rsrc_q_t q;

    if(rsrc == null) begin
      uvm_report_warning("NULLRASRC", "attempting to change the serach priority of a null resource");
      return;
    end

    name = rsrc.get_name();
    if(!rtab.exists(name)) begin
      $sformat(msg, "Resrouce named %s not found in name map; cannot change its search priority", name);
      uvm_report_error("RNFNAME", msg);
      return;
    end

    q = rtab[name];
    set_priority_queue(rsrc, q, pri);

  endfunction


  // Function: set_priority
  //
  // Change the search priority of the ~rsrc~ based on the value of ~pri~,
  // the priority enum argument.  This function changes the priority in
  // both the name and type maps.

  function void set_priority (uvm_resource_base rsrc,
                              uvm_resource_types::priority_e pri);
    set_priority_type(rsrc, pri);
    set_priority_name(rsrc, pri);
  endfunction

  //--------------------------------------------------------------------
  // Group: Debug
  //--------------------------------------------------------------------

  // Function: find_unused_resources
  //
  // Locate all the resources that have at least one write and no reads

  function uvm_resource_types::rsrc_q_t find_unused_resources();

    uvm_resource_types::rsrc_q_t rq;
    uvm_resource_types::rsrc_q_t q = new;
    int unsigned i;
    uvm_resource_base r;
    uvm_resource_types::access_t a;
    int reads;
    int writes;

    foreach (rtab[name]) begin
      rq = rtab[name];
      for(int i=0; i<rq.size(); ++i) begin
        r = rq.get(i);
        reads = 0;
        writes = 0;
        foreach(r.access[str]) begin
          a = r.access[str];
          reads += a.read_count;
          writes += a.write_count;
        end
        if(writes > 0 && reads == 0)
          q.push_back(r);
      end
    end

    return q;

  endfunction


  // Function: print_resources
  //
  // Print the resources that are in a single queue, ~rq~.  This is a utility
  // function that can be used to print any collection of resources
  // stored in a queue.  The ~audit~ flag determines whether or not the
  // audit trail is printed for each resource along with the name,
  // value, and scope regular expression.

  function void print_resources(uvm_resource_types::rsrc_q_t rq, bit audit = 0);

    int unsigned i;
    uvm_resource_base r;
    static uvm_line_printer printer = new();

    printer.knobs.separator="";
    printer.knobs.full_name=0;
    printer.knobs.identifier=0;
    printer.knobs.type_name=0;
    printer.knobs.reference=0;

    if(rq == null || rq.size() == 0) begin
      $display("<none>");
      return;
    end

    for(int i=0; i<rq.size(); ++i) begin
      r = rq.get(i);
      r.print(printer);
      if(audit == 1)
        r.print_accessors();
    end

  endfunction


  // Function: dump
  //
  // dump the entire resource pool.  The resource pool is traversed and
  // each resource is printed.  The utility function print_resources()
  // is used to initiate the printing. If the ~audit~ bit is set then
  // the audit trail is dumped for each resource.

  function void dump(bit audit = 0);

    uvm_resource_types::rsrc_q_t rq;
    string name;

    $display("\n=== resource pool ===");

    foreach (rtab[name]) begin
      rq = rtab[name];
      print_resources(rq, audit);
    end

    $display("=== end of resource pool ===");

  endfunction
  
endclass

`ifdef UVM_USE_RESOURCE_CONVERTER
typedef class m_uvm_resource_converter;
`endif

//----------------------------------------------------------------------
// Class: uvm_resource #(T)
//
// Parameterized resource.  Provides essential access methods to read
// from and write to the resource database. 
//----------------------------------------------------------------------

class uvm_resource #(type T=int) extends uvm_resource_base;

  typedef uvm_resource#(T) this_type;

  // singleton handle that represents the type of this resource
  static this_type my_type = get_type();

  // Can't be rand since things like rand strings are not legal.
  protected T val;

`ifdef UVM_USE_RESOURCE_CONVERTER

  // Singleton used to convert this resource to a string
  local static m_uvm_resource_converter#(T) m_r2s;

  // Function- m_get_converter
  // Get the conversion policy class that specifies how to convert the value
  // of a resource of this type to a string
  //
  static function m_uvm_resource_converter#(T) m_get_converter();
    if (m_r2s==null) m_r2s = new();
    return m_r2s;
  endfunction
    

  // Function- m_set_converter
  // Specify how to convert the value of a resource of this type to a string
  //
  // If not specified (or set to ~null~),
  // a default converter that display the name of the resource type is used.
  // Default conversion policies are specified for the built-in type.
  //
  static function void m_set_converter(m_uvm_resource_converter#(T) r2s);
    m_r2s = r2s;
  endfunction
   
`endif

  function new(string name="", scope="");
    super.new(name, scope);
  endfunction

  function string convert2string();
`ifdef UVM_USE_RESOURCE_CONVERTER
    void'(m_get_converter());
    return m_r2s.convert2string(val);
`else
  	return $sformatf("(%s) %0p", `uvm_typename(val), val);
`endif
  endfunction


  //----------------------
  // Group: Type Interface
  //----------------------
  //
  // Resources can be identified by type using a static type handle.
  // The parent class provides the virtual function interface
  // <get_type_handle>.  Here we implement it by returning the static type
  // handle.

  // Function: get_type
  //
  // Static function that returns the static type handle.  The return
  // type is this_type, which is the type of the parameterized class.

  static function this_type get_type();
    if(my_type == null)
      my_type = new();
    return my_type;
  endfunction

  // Function: get_type_handle
  //
  // Returns the static type handle of this resource in a polymorphic
  // fashion.  The return type of get_type_handle() is
  // uvm_resource_base.  This function is not static and therefore can
  // only be used by instances of a parameterized resource.

  function uvm_resource_base get_type_handle();
    return get_type();
  endfunction

  //-------------------------
  // Group: Set/Get Interface
  //-------------------------
  //
  // uvm_resource#(T) provides an interface for setting and getting a
  // resources.  Specifically, a resource can insert itself into the
  // resource pool.  It doesn't make sense for a resource to get itself,
  // since you can't call a funtion on a handle you don't have.
  // However, a static get interface is provided as a convenience.  This
  // obviates the need for the user to get a handle to the global
  // resource pool as this is done for him here.

  // Function: set
  //
  // Simply put this resource into the global resource pool

  function void set();
    uvm_resource_pool rp = uvm_resource_pool::get();
    rp.set(this);
  endfunction

  
  // Function: set_override
  //
  // Put a resource into the global resource pool as an override.  This
  // means it gets put at the head of the list and is searched before
  // other existing resources that occupy the same position in the name
  // map or the type map.  The default is to override both the name and
  // type maps.  However, using the ~override~ argument you can specify
  // that either the name map or type map is overridden.

  function void set_override(uvm_resource_types::override_t override = 2'b11);
    uvm_resource_pool rp = uvm_resource_pool::get();
    rp.set(this, override);
  endfunction

  // Function: get_by_name
  //
  // looks up a resource by ~name~ in the name map. The first resource
  // with the specified nam, whose type is the current type, and is
  // visible in the specified ~scope~ is returned, if one exists.  The
  // ~rpterr~ flag indicates whether or not an error should be reported
  // if the search fails.  If ~rpterr~ is set to one then a failure
  // message is issued, including suggested spelling alternatives, based
  // on resource names that exist in the database, gathered by the spell
  // checker.

  static function this_type get_by_name(string scope,
                                        string name,
                                        bit rpterr = 1);

    uvm_resource_pool rp = uvm_resource_pool::get();
    uvm_resource_base rsrc_base;
    this_type rsrc;
    string msg;

    rsrc_base = rp.get_by_name(scope, name, my_type, rpterr);
    if(rsrc_base == null)
      return null;

    if(!$cast(rsrc, rsrc_base)) begin
      if(rpterr) begin
        $sformat(msg, "Resource with name %s in scope %s has incorrect type", name, scope);
        `uvm_warning("RSRCTYPE", msg);
      end
      return null;
    end

    return rsrc;
    
  endfunction

  // Function: get_by_type
  //
  // looks up a resource by ~type_handle~ in the type map. The first resource
  // with the specified ~type_handle~ that is visible in the specified ~scope~ is
  // returned, if one exists. Null is returned if there is no resource matching
  // the specifications.

  static function this_type get_by_type(string scope = "",
                                        uvm_resource_base type_handle);

    uvm_resource_pool rp = uvm_resource_pool::get();
    uvm_resource_base rsrc_base;
    this_type rsrc;
    string msg;

    if(type_handle == null)
      return null;

    rsrc_base = rp.get_by_type(scope, type_handle);
    if(rsrc_base == null)
      return null;

    if(!$cast(rsrc, rsrc_base)) begin
      $sformat(msg, "Resource with specified type handle in scope %s was not located", scope);
      `uvm_warning("RSRCNF", msg);
      return null;
    end

    return rsrc;

  endfunction
  
  //----------------------------
  // Group: Read/Write Interface
  //----------------------------
  //
  // <read> and <write> provide a type-safe interface for getting and
  // setting the object in the resource container.  The interface is
  // type safe because the value argument for <write> and the return
  // value of <read> are T, the type supplied in the class parameter.
  // If either of these functions is used in an incorrect type context
  // the compiler will complain.

  // Function: read
  //
  // Return the object stored in the resource container.  If an ~accessor~
  // object is supplied then also update the accessor record for this
  // resource.

  function T read(uvm_object accessor = null);
    record_read_access(accessor);
    return val;
  endfunction

  // Function: write
  // Modify the object stored in this resource container.  If the
  // resource is read-only then issue an error message and return
  // without modifying the object in the container.  If the resource is
  // not read-only and an ~accessor~ object has been supplied then also
  // update the accessor record.  Lastly, replace the object value in
  // the container with the value supplied as the argument, ~t~, and
  // release any processes blocked on
  // <uvm_resource_base::wait_modified>.  If the value to be written is
  // the same as the value already present in the resource then the
  // write is not done.  That also means that the accessor record is not
  // updated and the modified bit is not set.

  function void write(T t, uvm_object accessor = null);

    if(is_read_only()) begin
      uvm_report_error("resource", $sformatf("resource %s is read only -- cannot modify", get_name()));
      return;
    end

    // Set the modified bit and record the transaction only if the value
    // has actually changed.
    if(val == t)
      return;

    record_write_access(accessor);

    // set the value and set the dirty bit
    val = t;
    modified = 1;
  endfunction

  //----------------
  // Group: Priority
  //----------------
  //
  // Functions for manipulating the search priority of resources.  These
  // implementations of the interface defined in the base class delegate
  // to the resource pool. 


  // Function: set priority
  //
  // Change the search priority of the resource based on the value of
  // the priority enum argument, ~pri~.

  function void set_priority (uvm_resource_types::priority_e pri);
    uvm_resource_pool rp = uvm_resource_pool::get();
    rp.set_priority(this, pri);
  endfunction


  // Function: get_highest_precedence
  //
  // In a queue of resources, locate the first one with the highest
  // precedence whose type is T.  This function is static so that it can
  // be called from anywhere.

  static function this_type get_highest_precedence(ref uvm_resource_types::rsrc_q_t q);

    this_type rsrc;
    this_type r;
    int unsigned i;
    int unsigned prec;
    int unsigned first;

    if(q.size() == 0)
      return null;

    first = 0;
    rsrc = null;
    prec = 0;

    // Locate first resources in the queue whose type is T
    for(first = 0; first < q.size() && !$cast(rsrc, q.get(first)); first++);

    // no resource in the queue whose type is T
    if(rsrc == null)
      return null;

    prec = rsrc.precedence;

    // start searching from the next resource after the first resource
    // whose type is T
    for(int i = first+1; i < q.size(); ++i) begin
      if($cast(r, q.get(i))) begin
        if(r.precedence > prec) begin
          rsrc = r;
          prec = r.precedence;
        end
      end
    end

    return rsrc;

  endfunction

endclass

//----------------------------------------------------------------------
// static global resource pool handle
//----------------------------------------------------------------------
const uvm_resource_pool uvm_resources = uvm_resource_pool::get();
`endif // IVL_UVM
