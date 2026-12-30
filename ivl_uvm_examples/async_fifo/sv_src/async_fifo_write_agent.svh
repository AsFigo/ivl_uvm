class async_fifo_write_agent extends uvm_agent;

  `uvm_component_utils(async_fifo_write_agent)

  async_fifo_write_sequencer write_seqr;
  async_fifo_write_driver    write_drv;
  async_fifo_write_monitor   write_mon;

  virtual async_fifo_if vif;

  extern function new(string name = "async_fifo_write_agent",
                      uvm_component parent = null);
  extern function void build_phase(uvm_phase phase);
  extern function void connect_phase(uvm_phase phase);

endclass : async_fifo_write_agent

function async_fifo_write_agent::new(
    string name,
    uvm_component parent);
  super.new(name, parent);
endfunction : new

function void async_fifo_write_agent::build_phase(uvm_phase phase);
  bit ok;

  super.build_phase(phase);

  ok = uvm_config_db #(virtual async_fifo_if)::get(
      this, "", "vif", vif);

  if (!ok) begin
    `uvm_fatal("NOVIF", "No virtual interface set for write agent")
  end

  write_seqr = async_fifo_write_sequencer::type_id::create(
      "write_seqr", this);

  write_drv = async_fifo_write_driver::type_id::create(
      "write_drv", this);

  write_mon = async_fifo_write_monitor::type_id::create(
      "write_mon", this);
endfunction : build_phase

function void async_fifo_write_agent::connect_phase(uvm_phase phase);
  async_fifo_write_driver    drv;
  async_fifo_write_sequencer sqr;
  async_fifo_write_monitor   mon;

  super.connect_phase(phase);

  drv = write_drv;
  sqr = write_seqr;
  mon = write_mon;

  drv.vif = vif;
  mon.vif = vif;

  drv.seq_item_port.connect(sqr.seq_item_export);
endfunction : connect_phase
