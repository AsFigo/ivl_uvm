# Runs the synchronous FIFO example on Icarus Verilog.

ifeq ($(IVL_UVM_HOME),)
  export IVL_UVM_HOME=../../..
endif

IVL_UVM_OPTS = -c cmds.f

IVL_UVM_CMD = iverilog $(IVL_UVM_OPTS) -DVW_IVLOG_GO2UVM -DIVL_UVM -g2012 -I$(IVL_UVM_HOME)/ivl_uvm_src -o vw_ivl_ivl_uvm.vvp

AF_RUN_ARGS = +UVM_VERBOSITY=UVM_DEBUG

all: vwsyncfifo

clean:
	\rm -fr *.log *.vvp *.vcd

vwsyncfifo: clean
	$(IVL_UVM_CMD) -s sync_fifo_tb_dut_top -f flist.sync_fifo 2>&1 | tee ivl_uvm_comp_sync_fifo.log
	vvp -l ivl_uvm_run_sync_fifo.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)
