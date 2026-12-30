class async_fifo_write_monitor extends uvm_monitor;

  virtual async_fifo_if vif;

  `uvm_component_utils(async_fifo_write_monitor)

  uvm_analysis_port #(async_fifo_transaction) ap;

  extern function new(string name = "async_fifo_write_monitor",
                      uvm_component parent = null);
  extern task run_phase(uvm_phase phase);

endclass : async_fifo_write_monitor

function async_fifo_write_monitor::new(string name = "async_fifo_write_monitor",
                                       uvm_component parent = null);
  super.new(name, parent);
  ap = new("ap", this);
endfunction : new

task async_fifo_write_monitor::run_phase(uvm_phase phase);
  async_fifo_transaction tr;

  forever begin
    @(posedge vif.wr_clk);

    if (vif.wr_rst_n && vif.wr_en) begin
      tr = async_fifo_transaction::type_id::create("tr");

      tr.wr_en       = vif.wr_en;
      tr.wr_data     = vif.wr_data;
      tr.wr_full     = vif.wr_full;
      tr.wr_accepted = !vif.wr_full;

      ap.write(tr);
    end
  end
endtask : run_phase
