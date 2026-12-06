# Runs the APB requester example. Usage: make vwapb
# The logs and apb_requester.vcd are written here. The regression (make check, make gold) is in
# ivl_uvm_regress, which keeps the golden logs of all tests and examples in one place.
# IVL_UVM_HOME defaults to the repository root (three levels up from here).

ifeq ($(IVL_UVM_HOME),)
  export IVL_UVM_HOME=../../..
endif

# cmds.f sets 1ns/1ns instead of the 1ns/10ps of scripts/ivl_uvm_cmds.f, so the $finish line
# of Icarus shows the same time as the UVM messages
IVL_UVM_OPTS = -c cmds.f

IVL_UVM_CMD = iverilog $(IVL_UVM_OPTS) -DVW_IVLOG_GO2UVM -DIVL_UVM -g2012 -I$(IVL_UVM_HOME)/ivl_uvm_src -o vw_ivl_ivl_uvm.vvp

AF_RUN_ARGS = +UVM_VERBOSITY=UVM_DEBUG

all: vwapb

clean:
	\rm -fr  *.log  *.vvp  *.vcd

vwapb: clean
	$(IVL_UVM_CMD) -s apb_req_tb_dut_top -f flist.apb 2>&1 | tee ivl_uvm_comp_apb.log
	vvp -l ivl_uvm_run_apb.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

# Compare with the golden log of the regression
check:
	$(MAKE) -C $(IVL_UVM_HOME)/ivl_uvm_regress/run_dir check TESTS="apb"
