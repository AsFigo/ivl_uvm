class async_fifo_read_monitor extends uvm_monitor;

  virtual async_fifo_if vif;

  `uvm_component_utils(async_fifo_read_monitor)

  uvm_analysis_port #(async_fifo_transaction) ap;

  extern function new(string name = "async_fifo_read_monitor",
                      uvm_component parent = null);
  extern task run_phase(uvm_phase phase);

endclass : async_fifo_read_monitor

function async_fifo_read_monitor::new(string name = "async_fifo_read_monitor",
                                      uvm_component parent = null);
  super.new(name, parent);
  ap = new("ap", this);
endfunction : new

task async_fifo_read_monitor::run_phase(uvm_phase phase);
  async_fifo_transaction tr;

  forever begin
    @(posedge vif.rd_clk);

    if (vif.rd_rst_n && vif.rd_en) begin
      tr = async_fifo_transaction::type_id::create("tr");

      tr.rd_en       = vif.rd_en;
      tr.rd_empty    = vif.rd_empty;
      tr.rd_accepted = !vif.rd_empty;

      // Wait for the registered read data only when accepted.
      if (tr.rd_accepted) begin
        #1;
        tr.rd_data = vif.rd_data;
      end

      ap.write(tr);
    end
  end
endtask : run_phase
