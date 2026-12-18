//
//------------------------------------------------------------------------------
//   Copyright 2011 Mentor Graphics Corporation
//   Copyright 2011 Cadence Design Systems, Inc.
//   Copyright 2011 Synopsys, Inc.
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
//------------------------------------------------------------------------------

//
// Modified from Accellera UVM 1.1d for Icarus Verilog (IVL_UVM).
// Copyright (c) 2026 AsFigo (https://www.asfigo.com)
// Authors: Srinivasan Venkataramanan, Ajeetha Kumari Venkatesan
// SPDX-License-Identifier: Apache-2.0

`ifdef IVL_UVM
`ifndef IVL_UVM_SPELL_CHKR_SVH
`define IVL_UVM_SPELL_CHKR_SVH

//----------------------------------------------------------------------
// Class: uvm_spell_chkr
//
// Looks a string up in a table of names; when it is not there, prints the
// names that are the closest to it (the smallest Levenshtein distance).
// 1.1d takes an associative array indexed by string; Icarus has none for a
// class handle value, so the table here is an ivl_uvm_string_list (names in
// ascending order, the order a foreach over the array visits them).
//----------------------------------------------------------------------
class uvm_spell_chkr #(type T = int);

  // "const static", not 1.1d's "static const": Icarus rejects that order.
  const static int unsigned max = '1;

  // Returns 1 if s is a name in strtab; otherwise prints the closest names
  // and returns 0.
  // Takes a linked list: Icarus has no associative arrays.
  extern static function bit check(ivl_uvm_string_list #(T) strtab, string s);

  // Not local as in 1.1d: Icarus rejects "extern local static".
  extern static function int levenshtein_distance(string s, string t);

  // Returns the smallest of a, b and c.
  // Not local as in 1.1d: Icarus rejects "extern local static".
  extern static function int minimum(int a, int b, int c);

endclass : uvm_spell_chkr

function bit uvm_spell_chkr::check(ivl_uvm_string_list #(T) strtab, string s);
  ivl_uvm_ll_node #(string, T) n;
  string key;
  int distance;
  int unsigned min;
  string min_key[$];
  int i;

  if (strtab.find_node(s) != null) begin
    return 1;
  end

  min = max;

  n = strtab.first_node();
  while (n != null) begin
    key = n.key;
    distance = levenshtein_distance(key, s);

    // don't consider ""
    if (distance >= 0) begin
      if (distance < min) begin
        min = distance;
        min_key.delete();
        min_key.push_back(key);
      end
      else if (distance == min) begin
        min_key.push_back(key);
      end
    end
    n = n.next;
  end

  $display("%s not located", s);
  if (min == max) begin
    $display("  no alternatives to suggest");
    return 0;
  end

  for (i = 0; i < min_key.size(); i++) begin
    $display("  did you mean %s?", min_key[i]);
  end
  return 0;
endfunction : check

function int uvm_spell_chkr::levenshtein_distance(string s, string t);
  int k, i, j, n, m, cost, distance;
  int d[];

  n = s.len() + 1;
  m = t.len() + 1;

  // a negative return value means that one or both strings are empty
  if (n == 1 || m == 1) begin
    return -1;
  end

  d = new[m*n];

  for (k = 0; k < n; k++) begin
    d[k] = k;
  end
  for (k = 0; k < m; k++) begin
    d[k*n] = k;
  end

  for (i = 1; i < n; i++) begin
    for (j = 1; j < m; j++) begin
      cost = !(s[i-1] == t[j-1]);
      d[j*n+i] = minimum(d[(j-1)*n+i]+1, d[j*n+i-1]+1, d[(j-1)*n+i-1]+cost);
    end
  end

  distance = d[n*m-1];
  return distance;
endfunction : levenshtein_distance

function int uvm_spell_chkr::minimum(int a, int b, int c);
  int min = a;
  if (b < min) begin
    min = b;
  end
  if (c < min) begin
    min = c;
  end
  return min;
endfunction : minimum

`endif // IVL_UVM_SPELL_CHKR_SVH
`else



//----------------------------------------------------------------------
// class uvm_spell_chkr
//----------------------------------------------------------------------
class uvm_spell_chkr #(type T=int);

  typedef T tab_t[string];
  static const int unsigned max = '1;
   
  //--------------------------------------------------------------------
  // check
  //
  // primary interface to the spell checker.  The function takes two
  // arguments, a table of strings and a string to check.  The table is
  // organized as an associative array of type T.  E.g.
  //
  //    T strtab[string]
  //
  // It doesn't matter what T is since we are only concerned with the
  // string keys. However, we need T in order to make argument types
  // match.
  //
  // First, we do the simple thing and see if the string already is in
  // the string table by calling the exists() method.  If it does exist
  // then there is a match and we're done.  If the string doesn't exist
  // in the table then we invoke the spell checker algorithm to see if
  // our string is a misspelled variation on a string that does exist in
  // the table.
  //
  // The main loop traverses the string table computing the levenshtein
  // distance between each string and the string we are checking.  The
  // strings in the table with the minimum distance are considered
  // possible alternatives.  There may be more than one string in the
  // table with a minimum distance. So all the alternatives are stored
  // in a queue.
  //
  // Note: This is not a particularly efficient algorithm.  It requires
  // computing the levenshtein distance for every string in the string
  // table.  If that list were very large the run time could be long.
  // For the resources application in UVM probably the size of the
  // string table is not excessive and run times will be fast enough.
  // If, on average, that proves to be an invalid assumption then we'll
  // have to find ways to optimize this algorithm.
  //--------------------------------------------------------------------
  static function bit check (tab_t strtab, string s);

    string key;
    int distance;
    int unsigned min;
    string min_key[$];

    if(strtab.exists(s)) begin
      return 1;
    end

    min = max;
    foreach(strtab[key]) begin
      distance = levenshtein_distance(key, s);

      // A distance < 0 means either key, s, or both are empty.  This
      // should never happen here but we check for that condition just
      // in case.
      if(distance < 0)
        continue;

      if(distance < min) begin
        // set a new minimum.  Clean out the queue since previous
        // alternatives are now invalidated.
        min = distance;
        min_key.delete();
        min_key.push_back(key);
        continue;
      end

      if(distance == min) begin
        min_key.push_back(key);
      end

    end

    $display("%s not located", s);

    // if (min == max) then the string table is empty
    if(min == max) begin
      $display("  no alternatives to suggest");
      return 0;
    end

    // dump all the alternatives with the minimum distance    
    foreach(min_key[i]) begin
      $display("  did you mean %s?", min_key[i]);
    end
    
    return 0;

  endfunction


  //--------------------------------------------------------------------
  // levenshtein_distance
  //
  // Compute levenshtein distance between s and t
  // The Levenshtein distance is defined as The smallest number of
  // insertions, deletions, and substitutions required to change one
  // string into another.  There is a tremendous amount of information
  // available on Levenshtein distance on the internet.  Two good
  // sources are wikipedia and nist.gov.  A nice, simple explanation of
  // the algorithm is at
  // http://www.codeproject.com/KB/recipes/Levenshtein.aspx.  Use google
  // to find others.
  //
  // This implementation of the Levenshtein
  // distance computation algorithm is a SystemVerilog adaptation of the
  // C implementatiion located at http://www.merriampark.com/ldc.htm.
  //--------------------------------------------------------------------
  static local function int levenshtein_distance(string s, string t);

    int k, i, j, n, m, cost, distance;
    int d[];

    //Step 1
    n = s.len() + 1;
    m = t.len() + 1;

    if(n == 1 || m == 1)
      return -1; //a negative return value means that one or both strings are empty.

    d = new[m*n];

    //Step 2	
    for(k = 0; k < n; k++)
      d[k] = k;

    for(k = 0; k < m; k++)
      d[k*n] = k;

    //Steps 3 and 4	
    for(i = 1; i < n; i++) begin
      for(j = 1; j < m; j++) begin

        //Step 5
        cost = !(s[i-1] == t[j-1]);

        //Step 6			 
        d[j*n+i] = minimum(d[(j-1)*n+i]+1, d[j*n+i-1]+1, d[(j-1)*n+i-1]+cost);

      end
    end

    distance = d[n*m-1];
    return distance;

  endfunction

  //--------------------------------------------------------------------
  // Gets the minimum of three values
  //--------------------------------------------------------------------
  static local function int minimum(int a, int b, int c);

    int min = a;

    if(b < min)
      min = b;
    if(c < min)
      min = c;

    return min;

  endfunction

endclass
`endif // IVL_UVM
