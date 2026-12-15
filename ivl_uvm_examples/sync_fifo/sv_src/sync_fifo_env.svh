class sync_fifo_env extends uvm_env;

  sync_fifo_agent sync_fifo_agent_0;

  `uvm_component_utils(sync_fifo_env)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);

endclass : sync_fifo_env

function sync_fifo_env::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction : new

function void sync_fifo_env::build_phase(uvm_phase phase);
  super.build_phase(phase);

  sync_fifo_agent_0 =
      sync_fifo_agent::type_id::create("sync_fifo_agent", this);

  // Set active by assignment, following the APB example.
  sync_fifo_agent_0.is_active = UVM_ACTIVE;
endfunction : build_phase
