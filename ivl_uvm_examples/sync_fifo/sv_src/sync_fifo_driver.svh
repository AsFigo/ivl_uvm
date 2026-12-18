class sync_fifo_driver extends uvm_driver #(sync_fifo_transaction);

  virtual sync_fifo_if vif;

  `uvm_component_utils(sync_fifo_driver)

  extern function new(string name = "sync_fifo_driver",
                      uvm_component parent = null);
  extern task run_phase(uvm_phase phase);

endclass : sync_fifo_driver

function sync_fifo_driver::new(string name = "sync_fifo_driver",
                               uvm_component parent = null);
  super.new(name, parent);
endfunction : new

task sync_fifo_driver::run_phase(uvm_phase phase);
  sync_fifo_transaction req;

  vif.wr_en <= 1'b0;
  vif.rd_en <= 1'b0;
  vif.din   <= '0;
  vif.rst   <= 1'b1;

  repeat (2) @(posedge vif.clk);

  @(negedge vif.clk);
  vif.rst <= 1'b0;

  forever begin
    seq_item_port.get_next_item(req);

    vif.wr_en <= req.wr_en;
    vif.rd_en <= req.rd_en;
    vif.din   <= req.wr_data;

    @(posedge vif.clk);

    @(negedge vif.clk);
    vif.wr_en <= 1'b0;
    vif.rd_en <= 1'b0;

    seq_item_port.item_done();
  end
endtask : run_phase
