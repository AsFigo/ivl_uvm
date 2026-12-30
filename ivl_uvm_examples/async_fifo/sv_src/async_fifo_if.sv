interface async_fifo_if (
  input logic wr_clk,
  input logic rd_clk
);

  logic wr_rst_n;
  logic rd_rst_n;

  logic wr_en;
  logic rd_en;

  logic [31:0] wr_data;
  logic [31:0] rd_data;

  logic wr_full;
  logic rd_empty;

endinterface
