class sync_fifo_driver extends uvm_driver #(sync_fifo_transaction);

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

  sync_fifo_tb_dut_top.g_sync_fifo_wr_en <= 1'b0;
  sync_fifo_tb_dut_top.g_sync_fifo_rd_en <= 1'b0;
  sync_fifo_tb_dut_top.g_sync_fifo_din   <= '0;
  sync_fifo_tb_dut_top.g_sync_fifo_rst   <= 1'b1;

  repeat (2) sync_fifo_tb_dut_top.sync_fifo_wait_posedge();

  sync_fifo_tb_dut_top.sync_fifo_wait_negedge();
  sync_fifo_tb_dut_top.g_sync_fifo_rst <= 1'b0;

  forever begin
    seq_item_port.get_next_item(req);

    sync_fifo_tb_dut_top.g_sync_fifo_wr_en <= req.wr_en;
    sync_fifo_tb_dut_top.g_sync_fifo_rd_en <= req.rd_en;
    sync_fifo_tb_dut_top.g_sync_fifo_din   <= req.wr_data;

    sync_fifo_tb_dut_top.sync_fifo_wait_posedge();

    sync_fifo_tb_dut_top.sync_fifo_wait_negedge();
    sync_fifo_tb_dut_top.g_sync_fifo_wr_en <= 1'b0;
    sync_fifo_tb_dut_top.g_sync_fifo_rd_en <= 1'b0;

    seq_item_port.item_done();
  end
endtask : run_phase
