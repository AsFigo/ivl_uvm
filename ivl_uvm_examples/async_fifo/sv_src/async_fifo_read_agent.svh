class async_fifo_read_agent extends uvm_agent;

  `uvm_component_utils(async_fifo_read_agent)

  async_fifo_read_sequencer read_seqr;
  async_fifo_read_driver    read_drv;
  async_fifo_read_monitor   read_mon;

  virtual async_fifo_if vif;

  extern function new(string name = "async_fifo_read_agent",
                      uvm_component parent = null);
  extern function void build_phase(uvm_phase phase);
  extern function void connect_phase(uvm_phase phase);

endclass : async_fifo_read_agent

function async_fifo_read_agent::new(
    string name,
    uvm_component parent);
  super.new(name, parent);
endfunction : new

function void async_fifo_read_agent::build_phase(uvm_phase phase);
  bit ok;

  super.build_phase(phase);

  ok = uvm_config_db #(virtual async_fifo_if)::get(
      this, "", "vif", vif);

  if (!ok) begin
    `uvm_fatal("NOVIF", "No virtual interface set for read agent")
  end

  read_seqr = async_fifo_read_sequencer::type_id::create(
      "read_seqr", this);

  read_drv = async_fifo_read_driver::type_id::create(
      "read_drv", this);

  read_mon = async_fifo_read_monitor::type_id::create(
      "read_mon", this);
endfunction : build_phase

function void async_fifo_read_agent::connect_phase(uvm_phase phase);
  async_fifo_read_driver    drv;
  async_fifo_read_sequencer sqr;
  async_fifo_read_monitor   mon;

  super.connect_phase(phase);

  drv = read_drv;
  sqr = read_seqr;
  mon = read_mon;

  drv.vif = vif;
  mon.vif = vif;

  drv.seq_item_port.connect(sqr.seq_item_export);
endfunction : connect_phase
