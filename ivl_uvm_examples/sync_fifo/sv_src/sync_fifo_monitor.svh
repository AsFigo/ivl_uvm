class sync_fifo_monitor extends uvm_monitor;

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
    sync_fifo_tb_dut_top.sync_fifo_wait_posedge();

    if (!sync_fifo_tb_dut_top.g_sync_fifo_rst && (sync_fifo_tb_dut_top.g_sync_fifo_wr_en || sync_fifo_tb_dut_top.g_sync_fifo_rd_en)) begin
      tr = sync_fifo_transaction::type_id::create("tr");

      // Capture requests and FIFO status before the DUT updates.
      tr.wr_en = sync_fifo_tb_dut_top.g_sync_fifo_wr_en;
      tr.rd_en = sync_fifo_tb_dut_top.g_sync_fifo_rd_en;
      tr.full  = sync_fifo_tb_dut_top.g_sync_fifo_full;
      tr.empty = sync_fifo_tb_dut_top.g_sync_fifo_empty;
      tr.wr_data = sync_fifo_tb_dut_top.g_sync_fifo_din;

      tr.wr_accepted = sync_fifo_tb_dut_top.g_sync_fifo_wr_en && !sync_fifo_tb_dut_top.g_sync_fifo_full;
      tr.rd_accepted = sync_fifo_tb_dut_top.g_sync_fifo_rd_en && !sync_fifo_tb_dut_top.g_sync_fifo_empty;

      // Allow the registered DUT output to update after an accepted read.
      if (tr.rd_accepted) begin
        #1;
        tr.rd_data = sync_fifo_tb_dut_top.g_sync_fifo_dout;
      end

      ap.write(tr);
    end
  end
endtask : run_phase

