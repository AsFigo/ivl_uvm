class async_fifo_directed_test extends uvm_test;

  async_fifo_env async_fifo_env_0;

  `uvm_component_utils(async_fifo_directed_test)

  extern function new(string name = "async_fifo_directed_test",
                      uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);

endclass : async_fifo_directed_test

function async_fifo_directed_test::new(
    string name,
    uvm_component parent);
  super.new(name, parent);
endfunction : new

function void async_fifo_directed_test::build_phase(uvm_phase phase);
  super.build_phase(phase);

  async_fifo_env_0 = async_fifo_env::type_id::create(
      "async_fifo_env", this);
endfunction : build_phase

task async_fifo_directed_test::run_phase(uvm_phase phase);
  async_fifo_write_seq wr_seq;
  async_fifo_read_seq  rd_seq;

  async_fifo_env env;
  async_fifo_scoreboard sb;
  async_fifo_write_agent wr_agt;
  async_fifo_read_agent  rd_agt;
  async_fifo_write_sequencer wr_sqr;
  async_fifo_read_sequencer  rd_sqr;

  virtual async_fifo_if vif;
  int cycle;

  phase.raise_objection(this);

  wr_seq = async_fifo_write_seq::type_id::create("async_fifo_write_seq");
  rd_seq = async_fifo_read_seq::type_id::create("async_fifo_read_seq");

  // Local handles for Icarus compatibility.
  env = async_fifo_env_0;
  sb = env.scoreboard;
  wr_agt = env.write_agent;
  rd_agt = env.read_agent;
  wr_sqr = wr_agt.write_seqr;
  rd_sqr = rd_agt.read_seqr;
  vif = rd_agt.vif;

  // Repeat fill and drain to exercise FIFO pointer wraparound.
  for (cycle = 0; cycle < 3; cycle++) begin
    `uvm_info(get_name(), $sformatf(
      "Starting fill/drain cycle %0d", cycle + 1), UVM_LOW)

    wr_seq.cycle_id = cycle;

    // Fill the FIFO and attempt one write while full.
    wr_seq.start(wr_sqr);

    // Allow the write pointer to synchronize into the read domain.
    repeat (3) @(posedge vif.rd_clk);

    // Drain the FIFO and attempt one read while empty.
    rd_seq.start(rd_sqr);

    // Allow the read pointer to synchronize into the write domain.
    repeat (3) @(posedge vif.wr_clk);
  end

  // Concurrent read/write phase.
  `uvm_info(get_name(), "Starting concurrent read/write phase", UVM_LOW)

  wr_seq.cycle_id = 3;
  wr_seq.transfer_count = 8;
  wr_seq.boundary_test = 0;
  wr_seq.wait_for_space = 1;
  wr_seq.vif = vif;

  rd_seq.transfer_count = 8;
  rd_seq.boundary_test = 0;
  rd_seq.wait_for_data = 1;
  rd_seq.vif = vif;

  // Start both sequences together.
  fork
    begin
      wr_seq.start(wr_sqr);
    end
    begin
      rd_seq.start(rd_sqr);
    end
  join

  // Allow the read pointer to synchronize into the write domain.
  repeat (3) @(posedge vif.wr_clk);

  `uvm_info(get_name(), "Concurrent read/write phase completed", UVM_LOW)

  // Reset verification with pending FIFO entries.
  `uvm_info(get_name(),
    "Starting reset verification phase", UVM_LOW)

  // First write four entries into the FIFO.
  wr_seq.cycle_id = 4;
  wr_seq.transfer_count = 4;
  wr_seq.boundary_test = 0;
  wr_seq.wait_for_space = 0;
  wr_seq.start(wr_sqr);

  // Confirm that the reference model tracks pending entries.
  if (sb.fifo_count != 4)
    `uvm_error(get_name(), "Expected four pending entries before reset")

  // Assert both asynchronous resets.
  @(negedge vif.wr_clk);
  vif.wr_rst_n = 1'b0;

  @(negedge vif.rd_clk);
  vif.rd_rst_n = 1'b0;

  // Allow both clock domains to observe reset.
  repeat (2) @(posedge vif.wr_clk);
  repeat (2) @(posedge vif.rd_clk);

  // Discard pre-reset entries from the reference model.
  sb.reset_model();

  // Release both resets.
  @(negedge vif.wr_clk);
  vif.wr_rst_n = 1'b1;

  @(negedge vif.rd_clk);
  vif.rd_rst_n = 1'b1;

  // Allow reset release and pointer synchronization.
  repeat (3) @(posedge vif.wr_clk);
  repeat (3) @(posedge vif.rd_clk);

  if (vif.wr_full !== 1'b0)
    `uvm_error(get_name(), "Write full flag did not clear after reset")

  if (vif.rd_empty !== 1'b1)
    `uvm_error(get_name(), "Read empty flag did not assert after reset")

  // Verify that the FIFO works normally after reset.
  wr_seq.cycle_id = 5;
  wr_seq.transfer_count = 4;
  wr_seq.boundary_test = 0;
  wr_seq.wait_for_space = 0;
  wr_seq.start(wr_sqr);

  repeat (3) @(posedge vif.rd_clk);

  rd_seq.transfer_count = 4;
  rd_seq.boundary_test = 0;
  rd_seq.wait_for_data = 0;
  rd_seq.start(rd_sqr);

  repeat (3) @(posedge vif.wr_clk);

  if (vif.rd_empty !== 1'b1)
    `uvm_error(get_name(), "FIFO did not return to empty after post-reset drain")

  `uvm_info(get_name(),
    "Reset verification phase completed", UVM_LOW)

  phase.drop_objection(this);
endtask : run_phase
