class sync_fifo_directed_seq extends uvm_sequence #(sync_fifo_transaction);

  `uvm_object_utils(sync_fifo_directed_seq)

  extern function new(string name = "sync_fifo_directed_seq");
  extern virtual task send(bit wr_en, bit rd_en,
                           bit [7:0] data = 0);
  extern virtual task body();

endclass : sync_fifo_directed_seq

function sync_fifo_directed_seq::new(string name = "sync_fifo_directed_seq");
  super.new(name);
endfunction : new

task sync_fifo_directed_seq::send(bit wr_en, bit rd_en,
                                  bit [7:0] data = 0);
  sync_fifo_transaction tr;

  tr = sync_fifo_transaction::type_id::create("tr");

  this.start_item(tr);
  tr.wr_en = wr_en;
  tr.rd_en = rd_en;
  tr.wr_data = data;
  this.finish_item(tr);
endtask : send

task sync_fifo_directed_seq::body();
  int i;

  `uvm_info(this.get_name(), "FIFO directed sequence started", UVM_MEDIUM)

  // Fill the FIFO with 16 entries.
  for (i = 0; i < 16; i++) begin
    this.send(.wr_en(1'b1), .rd_en(1'b0), .data(8'h10 + i));
  end

  // Attempt a write while full.
  this.send(.wr_en(1'b1), .rd_en(1'b0), .data(8'hFF));

  // Read all 16 entries in FIFO order.
  for (i = 0; i < 16; i++) begin
    this.send(.wr_en(1'b0), .rd_en(1'b1));
  end

  // Attempt a read while empty.
  this.send(.wr_en(1'b0), .rd_en(1'b1));

  // Test simultaneous read and write.
  this.send(.wr_en(1'b1), .rd_en(1'b0), .data(8'hA1));
  this.send(.wr_en(1'b1), .rd_en(1'b0), .data(8'hA2));
  this.send(.wr_en(1'b1), .rd_en(1'b1), .data(8'hA3));

  // Read the remaining entries.
  this.send(.wr_en(1'b0), .rd_en(1'b1));
  this.send(.wr_en(1'b0), .rd_en(1'b1));

  `uvm_info(this.get_name(), "FIFO directed sequence completed", UVM_MEDIUM)
endtask : body

