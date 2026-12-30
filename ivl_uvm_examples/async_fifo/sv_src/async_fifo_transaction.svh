class async_fifo_transaction extends uvm_sequence_item;

  bit                 wr_en;
  bit                 rd_en;

  bit [31:0]          wr_data;
  bit [31:0]          rd_data;

  bit                 wr_accepted;
  bit                 rd_accepted;

  bit                 wr_full;
  bit                 rd_empty;

  `uvm_object_utils_begin(async_fifo_transaction)
    `uvm_field_int(wr_en, UVM_ALL_ON)
    `uvm_field_int(rd_en, UVM_ALL_ON)
    `uvm_field_int(wr_data, UVM_ALL_ON)
    `uvm_field_int(rd_data, UVM_ALL_ON)
    `uvm_field_int(wr_accepted, UVM_ALL_ON)
    `uvm_field_int(rd_accepted, UVM_ALL_ON)
    `uvm_field_int(wr_full, UVM_ALL_ON)
    `uvm_field_int(rd_empty, UVM_ALL_ON)
  `uvm_object_utils_end

  extern function new(string name = "async_fifo_transaction");

endclass : async_fifo_transaction

function async_fifo_transaction::new(string name = "async_fifo_transaction");
  super.new(name);
endfunction : new
