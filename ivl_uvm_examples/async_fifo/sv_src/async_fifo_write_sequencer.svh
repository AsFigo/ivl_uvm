class async_fifo_write_sequencer extends uvm_sequencer #(async_fifo_transaction);

  `uvm_component_utils(async_fifo_write_sequencer)

  extern function new(string name = "async_fifo_write_sequencer",
                      uvm_component parent = null);

endclass : async_fifo_write_sequencer

function async_fifo_write_sequencer::new(
    string name,
    uvm_component parent);
  super.new(name, parent);
endfunction : new
