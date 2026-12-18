`timescale 1ns / 1ns

module sync_fifo_tb_dut_top;

  import ivl_uvm_pkg::*;
  import sync_fifo_pkg::*;

  logic g_sync_fifo_clk;

  initial g_sync_fifo_clk = 1'b0;
  always #4 g_sync_fifo_clk = ~g_sync_fifo_clk;

  sync_fifo_if sync_fifo_if_0 (.clk(g_sync_fifo_clk));

  sync_fifo_dut #(
    .DATA_WIDTH(DATA_WIDTH),
    .FIFO_DEPTH(FIFO_DEPTH),
    .ADDR_WIDTH(ADDR_WIDTH)
  ) DUT (
    .clk(g_sync_fifo_clk),
    .rst(sync_fifo_if_0.rst),
    .wr_en(sync_fifo_if_0.wr_en),
    .rd_en(sync_fifo_if_0.rd_en),
    .din(sync_fifo_if_0.din),
    .dout(sync_fifo_if_0.dout),
    .full(sync_fifo_if_0.full),
    .empty(sync_fifo_if_0.empty)
  );

  initial begin
    $dumpfile("sync_fifo.vcd");
    $dumpvars(0, sync_fifo_tb_dut_top);
  end

  initial begin
    $timeformat(-9, 0, " ns", 0);
    uvm_config_db #(virtual sync_fifo_if)::set(null, "uvm_test_top.*", "vif", sync_fifo_if_0);
    run_test("sync_fifo_directed_test");
    $finish;
  end

endmodule : sync_fifo_tb_dut_top
