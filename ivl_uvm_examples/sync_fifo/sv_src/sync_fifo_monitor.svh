class sync_fifo_monitor extends uvm_monitor;

  virtual sync_fifo_if vif;

  `uvm_component_utils(sync_fifo_monitor)

  uvm_analysis_port #(sync_fifo_transaction) ap;

  extern function new(string name = "sync_fifo_monitor",
                      uvm_component parent = null);
  extern task run_phase(uvm_phase phase);

endclass : sync_fifo_monitor

function sync_fifo_monitor::new(string name = "sync_fifo_monitor",
                                uvm_component parent = null);
  super.new(name, parent);
  ap = new("ap", this);
endfunction : new

task sync_fifo_monitor::run_phase(uvm_phase phase);
  sync_fifo_transaction tr;

  forever begin
    @(posedge vif.clk);

    if (!vif.rst && (vif.wr_en || vif.rd_en)) begin
      tr = sync_fifo_transaction::type_id::create("tr");

      // Capture requests and FIFO status before the DUT updates.
      tr.wr_en = vif.wr_en;
      tr.rd_en = vif.rd_en;
      tr.full  = vif.full;
      tr.empty = vif.empty;
      tr.wr_data = vif.din;

      tr.wr_accepted = vif.wr_en && !vif.full;
      tr.rd_accepted = vif.rd_en && !vif.empty;

      // Allow the registered DUT output to update after an accepted read.
      if (tr.rd_accepted) begin
        #1;
        tr.rd_data = vif.dout;
      end

      ap.write(tr);
    end
  end
endtask : run_phase
