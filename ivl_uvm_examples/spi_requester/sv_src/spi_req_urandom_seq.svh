// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: spi_req_urandom_seq.svh
// Author(s): Ben Cohen, VHDLCohen Publishing (www.systemverilog.us)
//
// Copyright (c) 2026 Ben Cohen, VHDLCohen Publishing (www.systemverilog.us)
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
// Random mix of writes and reads with $urandom (Icarus has no class
// randomize() or constraints). Reads favour written addresses so most reads
// check real data. +SPI_SEED=<n> repeats a run; +SPI_N=<n> sets the count.
class spi_req_urandom_seq extends spi_req_directed_seq;
  `uvm_object_utils(spi_req_urandom_seq)

  // Creates the sequence with the given name.
  extern function new(string name = "spi_req_urandom_seq");

  extern virtual task body();
endclass : spi_req_urandom_seq

function spi_req_urandom_seq::new(string name = "spi_req_urandom_seq");
  super.new(name);
endfunction : new

task spi_req_urandom_seq::body();
  int unsigned seed;
  int n;
  bit [ADDR_WIDTH-1:0] last_addr[0:7];
  int nlast;
  bit [ADDR_WIDTH-1:0] a;
  bit [DATA_WIDTH-1:0] d;
  if (!$value$plusargs("SPI_SEED=%d", seed)) seed = 1;
  if (!$value$plusargs("SPI_N=%d", n)) n = 40;
  `uvm_info(this.get_name(), $sformatf("seed=%0d frames=%0d", seed, n), UVM_LOW)
  d = $urandom(seed);  // seeds this thread's generator
  nlast = 0;
  for (int i = 0; i < n; i++) begin
    if (($urandom % 2 == 0) || (nlast == 0)) begin
      a = $urandom;
      d = $urandom;
      this.send(WR, a, d);
      last_addr[nlast%8] = a;
      nlast++;
    end else if ($urandom % 4 == 0) begin
      a = $urandom;  // any address, written or not
      this.send(RD, a);
    end else begin
      a = last_addr[$urandom % ((nlast < 8) ? nlast : 8)];
      this.send(RD, a);
    end
  end
endtask : body
