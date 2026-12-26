class sync_fifo_sequencer extends uvm_sequencer #(sync_fifo_transaction);

  `uvm_component_utils(sync_fifo_sequencer)

  extern function new(string name = "sync_fifo_sequencer",
                      uvm_component parent = null);

endclass : sync_fifo_sequencer

function sync_fifo_sequencer::new(string name = "sync_fifo_sequencer",
                                  uvm_component parent = null);
  super.new(name, parent);
endfunction : new
