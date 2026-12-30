class async_fifo_write_seq extends uvm_sequence #(async_fifo_transaction);

  `uvm_object_utils(async_fifo_write_seq)

  int cycle_id;
  int transfer_count;
  bit boundary_test;
  bit wait_for_space;
  virtual async_fifo_if vif;

  extern function new(string name = "async_fifo_write_seq");
  extern virtual task send(bit [31:0] data);
  extern virtual task body();

endclass : async_fifo_write_seq

function async_fifo_write_seq::new(string name = "async_fifo_write_seq");
  super.new(name);
  cycle_id = 0;
  transfer_count = FIFO_DEPTH;
  boundary_test = 1'b1;
  wait_for_space = 1'b0;
endfunction : new

task async_fifo_write_seq::send(bit [31:0] data);
  async_fifo_transaction tr;

  tr = async_fifo_transaction::type_id::create("tr");

  start_item(tr);
  tr.wr_en = 1'b1;
  tr.rd_en = 1'b0;
  tr.wr_data = data;
  finish_item(tr);
endtask : send

task async_fifo_write_seq::body();
  int i;
  int wait_cycles;

  `uvm_info(get_name(), "Async FIFO write sequence started", UVM_MEDIUM)

  for (i = 0; i < transfer_count; i++) begin
    if (wait_for_space) begin
      wait_cycles = 0;

      while ((vif.wr_full !== 1'b0) && (wait_cycles < 100)) begin
        @(negedge vif.wr_clk);
        wait_cycles++;
      end

      if (vif.wr_full !== 1'b0)
        `uvm_fatal(get_name(), "Timeout waiting for FIFO write space")
    end

    send(32'h1000_0000 + (cycle_id * FIFO_DEPTH) + i);
  end

  if (boundary_test)
    send(32'hFFFF_FFFF);

  `uvm_info(get_name(), "Async FIFO write sequence completed", UVM_MEDIUM)
endtask : body
