class async_fifo_read_driver extends uvm_driver #(async_fifo_transaction);

  virtual async_fifo_if vif;

  `uvm_component_utils(async_fifo_read_driver)

  extern function new(string name = "async_fifo_read_driver",
                      uvm_component parent = null);
  extern task run_phase(uvm_phase phase);

endclass : async_fifo_read_driver

function async_fifo_read_driver::new(string name = "async_fifo_read_driver",
                                     uvm_component parent = null);
  super.new(name, parent);
endfunction : new

task async_fifo_read_driver::run_phase(uvm_phase phase);
  async_fifo_transaction req;

  vif.rd_en <= 1'b0;

  wait (vif.rd_rst_n === 1'b1);

  forever begin
    seq_item_port.get_next_item(req);

    @(negedge vif.rd_clk);
    vif.rd_en <= req.rd_en;

    @(posedge vif.rd_clk);

    @(negedge vif.rd_clk);
    vif.rd_en <= 1'b0;

    seq_item_port.item_done();
  end
endtask : run_phase
