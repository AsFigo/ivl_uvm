package async_fifo_pkg;

  import ivl_uvm_pkg::*;

  parameter DATA_WIDTH = 32;
  parameter FIFO_DEPTH = 16;
  parameter ADDR_WIDTH = 4;

  `include "async_fifo_transaction.svh"

  `include "async_fifo_write_sequencer.svh"
  `include "async_fifo_read_sequencer.svh"

  `include "async_fifo_write_driver.svh"
  `include "async_fifo_read_driver.svh"

  `include "async_fifo_write_monitor.svh"
  `include "async_fifo_read_monitor.svh"

  `include "async_fifo_scoreboard.svh"

  `include "async_fifo_write_agent.svh"
  `include "async_fifo_read_agent.svh"

  `include "async_fifo_env.svh"

  `include "async_fifo_write_seq.svh"
  `include "async_fifo_read_seq.svh"
  `include "async_fifo_directed_test.svh"

endpackage : async_fifo_pkg
