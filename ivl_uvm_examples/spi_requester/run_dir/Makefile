# Runs the SPI requester example on Icarus Verilog.
# Usage: make [vwspi | directed | urandom | bug | all] [SEED=<n>]
#   directed  the directed test
#   urandom   the $urandom test; SEED repeats a run
#   bug       directed test against a DUT with one flipped read bit (SPI_BUG): it must FAIL,
#             which shows the scoreboard checks real data
#   all       directed, urandom and bug
# Each target compiles, runs, and judges the log: no UVM_ERROR or UVM_FATAL, the "Test PASSED"
# banner and a scoreboard line with more than zero checks.
# IVL_UVM_HOME defaults to the repository root (three levels up from here).

ifeq ($(IVL_UVM_HOME),)
  export IVL_UVM_HOME=../../..
endif

IVL_UVM_OPTS = -c cmds.f

IVL_UVM_CMD = iverilog $(IVL_UVM_OPTS) -DVW_IVLOG_GO2UVM -DIVL_UVM -g2012 $(DEFS) -I$(IVL_UVM_HOME)/ivl_uvm_src -o vw_ivl_ivl_uvm.vvp -s spi_req_tb_dut_top -f flist.spi

AF_RUN_ARGS = +UVM_VERBOSITY=UVM_LOW

SEED ?= 1

.PHONY: all vwspi directed urandom bug clean

all: directed urandom bug

vwspi: directed

clean:
	\rm -fr *.log *.vvp *.vcd

directed: clean
	$(IVL_UVM_CMD) 2>&1 | tee ivl_uvm_comp_spi.log
	vvp -l ivl_uvm_run_spi_directed.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS) +UVM_TESTNAME=spi_req_directed_test
	@$(MAKE) --no-print-directory judge LOG=ivl_uvm_run_spi_directed.log

urandom: clean
	$(IVL_UVM_CMD) 2>&1 | tee ivl_uvm_comp_spi.log
	vvp -l ivl_uvm_run_spi_urandom.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS) +UVM_TESTNAME=spi_req_urandom_test +SPI_SEED=$(SEED)
	@$(MAKE) --no-print-directory judge LOG=ivl_uvm_run_spi_urandom.log

bug: clean
	$(IVL_UVM_CMD) -DSPI_BUG 2>&1 | tee ivl_uvm_comp_spi.log
	vvp -l ivl_uvm_run_spi_bug.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS) +UVM_TESTNAME=spi_req_directed_test
	@grep -Eq "SPI: FAIL \([0-9]+ checks, [1-9][0-9]* failed\)" ivl_uvm_run_spi_bug.log \
	  && echo "ivl_uvm_run_spi_bug.log: bug injection caught: OK" \
	  || (echo "ivl_uvm_run_spi_bug.log: bug injection NOT caught"; exit 1)

# Internal: judge the log in LOG
judge:
	@grep -q "UVM_ERROR : 0" $(LOG) \
	  && grep -q "UVM_FATAL : 0" $(LOG) \
	  && grep -q "Test PASSED" $(LOG) \
	  && grep -Eq "SPI: PASS \([1-9][0-9]* checks, 0 failed\)" $(LOG) \
	  && echo "$(LOG): PASS" \
	  || (echo "$(LOG): FAIL"; exit 1)
