class async_fifo_read_seq extends uvm_sequence #(async_fifo_transaction);

  `uvm_object_utils(async_fifo_read_seq)

  int transfer_count;
  bit boundary_test;
  bit wait_for_data;
  virtual async_fifo_if vif;

  extern function new(string name = "async_fifo_read_seq");
  extern virtual task send();
  extern virtual task body();

endclass : async_fifo_read_seq

function async_fifo_read_seq::new(string name = "async_fifo_read_seq");
  super.new(name);
  transfer_count = FIFO_DEPTH;
  boundary_test = 1'b1;
  wait_for_data = 1'b0;
endfunction : new

task async_fifo_read_seq::send();
  async_fifo_transaction tr;

  tr = async_fifo_transaction::type_id::create("tr");

  start_item(tr);
  tr.wr_en = 1'b0;
  tr.rd_en = 1'b1;
  tr.wr_data = '0;
  finish_item(tr);
endtask : send

task async_fifo_read_seq::body();
  int i;
  int wait_cycles;

  `uvm_info(get_name(), "Starting FIFO drain", UVM_MEDIUM)

  for (i = 0; i < transfer_count; i++) begin
    if (wait_for_data) begin
      wait_cycles = 0;

      while ((vif.rd_empty !== 1'b0) && (wait_cycles < 100)) begin
        @(negedge vif.rd_clk);
        wait_cycles++;
      end

      if (vif.rd_empty !== 1'b0)
        `uvm_fatal(get_name(), "Timeout waiting for FIFO read data")
    end

    send();
  end

  if (boundary_test)
    send();

  `uvm_info(get_name(), "Async FIFO read sequence completed", UVM_MEDIUM)
endtask : body
