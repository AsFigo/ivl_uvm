class async_fifo_env extends uvm_env;

  `uvm_component_utils(async_fifo_env)

  async_fifo_write_agent write_agent;
  async_fifo_read_agent  read_agent;
  async_fifo_scoreboard  scoreboard;

  extern function new(string name = "async_fifo_env",
                      uvm_component parent = null);
  extern function void build_phase(uvm_phase phase);
  extern function void connect_phase(uvm_phase phase);

endclass : async_fifo_env

function async_fifo_env::new(
    string name,
    uvm_component parent);
  super.new(name, parent);
endfunction : new

function void async_fifo_env::build_phase(uvm_phase phase);
  super.build_phase(phase);

  write_agent = async_fifo_write_agent::type_id::create(
      "write_agent", this);

  read_agent = async_fifo_read_agent::type_id::create(
      "read_agent", this);

  scoreboard = async_fifo_scoreboard::type_id::create(
      "scoreboard", this);
endfunction : build_phase

function void async_fifo_env::connect_phase(uvm_phase phase);
  async_fifo_write_agent wr_agent;
  async_fifo_read_agent  rd_agent;
  async_fifo_scoreboard  sb;

  async_fifo_write_monitor wr_mon;
  async_fifo_read_monitor  rd_mon;

  uvm_analysis_port #(async_fifo_transaction) wr_ap;
  uvm_analysis_port #(async_fifo_transaction) rd_ap;

  uvm_analysis_imp_write #(async_fifo_transaction,
                           async_fifo_scoreboard) wr_export;
  uvm_analysis_imp_read #(async_fifo_transaction,
                          async_fifo_scoreboard) rd_export;

  super.connect_phase(phase);

  wr_agent = write_agent;
  rd_agent = read_agent;
  sb = scoreboard;

  wr_mon = wr_agent.write_mon;
  rd_mon = rd_agent.read_mon;

  wr_ap = wr_mon.ap;
  rd_ap = rd_mon.ap;

  wr_export = sb.write_export;
  rd_export = sb.read_export;

  wr_ap.connect(wr_export);
  rd_ap.connect(rd_export);
endfunction : connect_phase
