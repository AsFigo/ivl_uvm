`timescale 1ns / 1ns

module sync_fifo_tb_dut_top;

  import ivl_uvm_pkg::*;
  import sync_fifo_pkg::*;

  logic                  g_sync_fifo_clk;
  logic                  g_sync_fifo_rst;
  logic                  g_sync_fifo_wr_en;
  logic                  g_sync_fifo_rd_en;
  logic [DATA_WIDTH-1:0] g_sync_fifo_din;
  logic [DATA_WIDTH-1:0] g_sync_fifo_dout;
  logic                  g_sync_fifo_full;
  logic                  g_sync_fifo_empty;

  initial g_sync_fifo_clk = 1'b0;
  always #4 g_sync_fifo_clk = ~g_sync_fifo_clk;

  task automatic sync_fifo_wait_posedge;
    @(posedge g_sync_fifo_clk);
  endtask

  task automatic sync_fifo_wait_negedge;
    @(negedge g_sync_fifo_clk);
  endtask

  sync_fifo_dut #(
    .DATA_WIDTH(DATA_WIDTH),
    .FIFO_DEPTH(FIFO_DEPTH),
    .ADDR_WIDTH(ADDR_WIDTH)
  ) DUT (
    .clk(g_sync_fifo_clk),
    .rst(g_sync_fifo_rst),
    .wr_en(g_sync_fifo_wr_en),
    .rd_en(g_sync_fifo_rd_en),
    .din(g_sync_fifo_din),
    .dout(g_sync_fifo_dout),
    .full(g_sync_fifo_full),
    .empty(g_sync_fifo_empty)
  );

  initial begin
    $dumpfile("sync_fifo.vcd");
    $dumpvars(0, sync_fifo_tb_dut_top);
  end

  initial begin
    $timeformat(-9, 0, " ns", 0);
    run_test("sync_fifo_directed_test");
    $finish;
  end

endmodule : sync_fifo_tb_dut_top
