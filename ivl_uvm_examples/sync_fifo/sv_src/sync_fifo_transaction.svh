class sync_fifo_transaction extends uvm_sequence_item;

  bit       wr_en;
  bit       rd_en;
  bit       wr_accepted;
  bit       rd_accepted;
  bit       full;
  bit       empty;
  bit [7:0] wr_data;
  bit [7:0] rd_data;

  `uvm_object_utils_begin(sync_fifo_transaction)
    `uvm_field_int(wr_en, UVM_ALL_ON)
    `uvm_field_int(rd_en, UVM_ALL_ON)
    `uvm_field_int(wr_accepted, UVM_ALL_ON)
    `uvm_field_int(rd_accepted, UVM_ALL_ON)
    `uvm_field_int(full, UVM_ALL_ON)
    `uvm_field_int(empty, UVM_ALL_ON)
    `uvm_field_int(wr_data, UVM_ALL_ON)
    `uvm_field_int(rd_data, UVM_ALL_ON)
  `uvm_object_utils_end

  extern function new(string name = "sync_fifo_transaction");

endclass : sync_fifo_transaction

function sync_fifo_transaction::new(string name = "sync_fifo_transaction");
  super.new(name);
endfunction : new
