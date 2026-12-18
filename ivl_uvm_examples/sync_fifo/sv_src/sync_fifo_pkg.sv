package sync_fifo_pkg;

  import ivl_uvm_pkg::*;

  parameter DATA_WIDTH = 8;
  parameter FIFO_DEPTH = 16;
  parameter ADDR_WIDTH = 4;

  // Virtual interface handle assigned by the testbench top.
  virtual sync_fifo_if g_sync_fifo_vif;

  `include "sync_fifo_transaction.svh"
  `include "sync_fifo_sequencer.svh"
  `include "sync_fifo_driver.svh"
  `include "sync_fifo_monitor.svh"
  `include "sync_fifo_scoreboard.svh"
  `include "sync_fifo_agent.svh"
  `include "sync_fifo_env.svh"
  `include "sync_fifo_directed_seq.svh"
  `include "sync_fifo_directed_test.svh"

endpackage : sync_fifo_pkg
