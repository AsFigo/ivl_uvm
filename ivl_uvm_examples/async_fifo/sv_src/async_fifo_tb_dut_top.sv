`timescale 1ns / 1ps

module async_fifo_tb_dut_top;

  import ivl_uvm_pkg::*;
  import async_fifo_pkg::*;

  logic wr_clk;
  logic rd_clk;

  initial wr_clk = 1'b0;
  always #5 wr_clk = ~wr_clk;

  initial rd_clk = 1'b0;
  always #7 rd_clk = ~rd_clk;

  async_fifo_if async_fifo_if_0 (
    .wr_clk(wr_clk),
    .rd_clk(rd_clk)
  );

  async_fifo #(
    .DATA_W(DATA_WIDTH),
    .DEPTH(FIFO_DEPTH),
    .ADDR_W(ADDR_WIDTH)
  ) DUT (
    .wr_clk(wr_clk),
    .wr_rst_n(async_fifo_if_0.wr_rst_n),
    .wr_en(async_fifo_if_0.wr_en),
    .wr_data(async_fifo_if_0.wr_data),
    .wr_full(async_fifo_if_0.wr_full),

    .rd_clk(rd_clk),
    .rd_rst_n(async_fifo_if_0.rd_rst_n),
    .rd_en(async_fifo_if_0.rd_en),
    .rd_data(async_fifo_if_0.rd_data),
    .rd_empty(async_fifo_if_0.rd_empty)
  );

  initial begin
    $dumpfile("async_fifo.vcd");
    $dumpvars(0, async_fifo_tb_dut_top);
  end

  initial begin
    async_fifo_if_0.wr_rst_n = 1'b0;
    async_fifo_if_0.rd_rst_n = 1'b0;
    async_fifo_if_0.wr_en = 1'b0;
    async_fifo_if_0.rd_en = 1'b0;
    async_fifo_if_0.wr_data = '0;

    #30;
    async_fifo_if_0.wr_rst_n = 1'b1;
    async_fifo_if_0.rd_rst_n = 1'b1;
  end

  initial begin
    $timeformat(-9, 0, " ns", 0);

    uvm_config_db #(virtual async_fifo_if)::set(
      null, "uvm_test_top.*", "vif", async_fifo_if_0
    );

    run_test("async_fifo_directed_test");
    $finish;
  end

endmodule : async_fifo_tb_dut_top
