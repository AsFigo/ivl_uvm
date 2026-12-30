class async_fifo_write_driver extends uvm_driver #(async_fifo_transaction);

  virtual async_fifo_if vif;

  `uvm_component_utils(async_fifo_write_driver)

  extern function new(string name = "async_fifo_write_driver",
                      uvm_component parent = null);
  extern task run_phase(uvm_phase phase);

endclass : async_fifo_write_driver

function async_fifo_write_driver::new(string name = "async_fifo_write_driver",
                                      uvm_component parent = null);
  super.new(name, parent);
endfunction : new

task async_fifo_write_driver::run_phase(uvm_phase phase);
  async_fifo_transaction req;

  vif.wr_en   <= 1'b0;
  vif.wr_data <= '0;

  wait (vif.wr_rst_n === 1'b1);

  forever begin
    seq_item_port.get_next_item(req);

    @(negedge vif.wr_clk);
    vif.wr_en   <= req.wr_en;
    vif.wr_data <= req.wr_data;

    @(posedge vif.wr_clk);

    @(negedge vif.wr_clk);
    vif.wr_en <= 1'b0;

    seq_item_port.item_done();
  end
endtask : run_phase
