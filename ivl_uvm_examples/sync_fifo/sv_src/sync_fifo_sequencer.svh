// ========== Copyright Header Begin ==========================
//
// Project: IVL_UVM
// File: sync_fifo_sequencer.svh
// Author(s): Divakar Anandevanahalli, VerifWorks, India
//
// Copyright (c) 2026 Divakar Anandevanahalli, VerifWorks, India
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
class sync_fifo_sequencer extends uvm_sequencer #(sync_fifo_transaction);

  `uvm_component_utils(sync_fifo_sequencer)

  extern function new(string name = "sync_fifo_sequencer",
                      uvm_component parent = null);

endclass : sync_fifo_sequencer

function sync_fifo_sequencer::new(string name = "sync_fifo_sequencer",
                                  uvm_component parent = null);
  super.new(name, parent);
endfunction : new
