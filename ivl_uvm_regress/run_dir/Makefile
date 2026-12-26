
ifeq ($(IVL_UVM_HOME),)
  export IVL_UVM_HOME=../..
endif

IVL_UVM_OPTS = -c $(IVL_UVM_HOME)/scripts/ivl_uvm_cmds.f

IVL_UVM_CMD = iverilog $(IVL_UVM_OPTS)  -DVW_IVLOG_GO2UVM -DIVL_UVM -g2012 -I$(IVL_UVM_HOME)/ivl_uvm_src -o vw_ivl_ivl_uvm.vvp 

AF_RUN_ARGS = +UVM_VERBOSITY=UVM_DEBUG

# Optional: space-separated test numbers for check/gold, e.g. make check TESTS="1 4" (default: all)
TESTS ?=

all: vw0 vw1 vw2 vw3 vw4 vw5 vw6 vw7 vw8 vw9 vw10 vw11 vw12 vw13 vw14 vw15 vw16 vw17 vw18 vw19 vw20 vw21 vw22 vw23 vw24 vw25 vw26 vw27 vw28 vw29 vw30 vw31 vw32 vw33 vw34 vw35 vw36 vw37 vw38 vw39 vw40 vw41 vw42 vw43 vw44 vw45 vw46 vw47 vw48 vw49 vw50 vw51 vw52 vw53 vw54 vw55 vw56 vw57 vw58 vwapb vwsync_fifo vwspi_directed vwspi_urandom vwspi_bug
vw0: clean
	$(IVL_UVM_CMD) -f flist.t0 2>&1 | tee ivl_uvm_comp_0.log 	
	vvp -l ivl_uvm_run_0.log vw_ivl_ivl_uvm.vvp +UVM_MAX_QUIT_COUNT=10 $(AF_RUN_ARGS)
	vvp  -l ivl_uvm_run_0_HIGH.log vw_ivl_ivl_uvm.vvp +UVM_VERBOSITY=UVM_HIGH
	vvp  -l ivl_uvm_run_0_FULL.log vw_ivl_ivl_uvm.vvp +UVM_VERBOSITY=UVM_FULL

vw1: clean
	$(IVL_UVM_CMD) -f flist.t1 2>&1 | tee ivl_uvm_comp_1.log 	
	vvp -l ivl_uvm_run_1.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw2: clean
	$(IVL_UVM_CMD) -f flist.t2 2>&1 | tee ivl_uvm_comp_2.log 	
	vvp -l ivl_uvm_run_2.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw3: clean
	$(IVL_UVM_CMD) -f flist.t3 2>&1 | tee ivl_uvm_comp_3.log 	
	vvp -l ivl_uvm_run_3.log vw_ivl_ivl_uvm.vvp +UVM_TIMEOUT=1 $(AF_RUN_ARGS)

vw4: clean
	$(IVL_UVM_CMD) -f flist.t4 2>&1 | tee ivl_uvm_comp_4.log 	
	vvp -l ivl_uvm_run_4.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw5: clean
	$(IVL_UVM_CMD) -f flist.t5 2>&1 | tee ivl_uvm_comp_5.log 	
	vvp -l ivl_uvm_run_5.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw6: clean
	$(IVL_UVM_CMD) -f flist.t6 2>&1 | tee ivl_uvm_comp_6.log 	
	vvp -l ivl_uvm_run_6.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw7: clean
	$(IVL_UVM_CMD) -f flist.t7 2>&1 | tee ivl_uvm_comp_7.log 	
	vvp -l ivl_uvm_run_7.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw8: clean
	$(IVL_UVM_CMD) -s t_scope_stack -f flist.t8 2>&1 | tee ivl_uvm_comp_8.log 	
	vvp -l ivl_uvm_run_8.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw9: clean
	$(IVL_UVM_CMD) -s t_copy_map -f flist.t9 2>&1 | tee ivl_uvm_comp_9.log 	
	vvp -l ivl_uvm_run_9.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw10: clean
	$(IVL_UVM_CMD) -s t_status_container -f flist.t10 2>&1 | tee ivl_uvm_comp_10.log 	
	vvp -l ivl_uvm_run_10.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw11: clean
	$(IVL_UVM_CMD) -s t_comparer -f flist.t11 2>&1 | tee ivl_uvm_comp_11.log 	
	vvp -l ivl_uvm_run_11.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw12: clean
	$(IVL_UVM_CMD) -s t_packer -f flist.t12 2>&1 | tee ivl_uvm_comp_12.log 	
	vvp -l ivl_uvm_run_12.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw13: clean
	$(IVL_UVM_CMD) -s t_copy_clone -f flist.t13 2>&1 | tee ivl_uvm_comp_13.log 	
	vvp -l ivl_uvm_run_13.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw14: clean
	$(IVL_UVM_CMD) -s t_printer -f flist.t14 2>&1 | tee ivl_uvm_comp_14.log 	
	vvp -l ivl_uvm_run_14.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw15: clean
	$(IVL_UVM_CMD) -s t_field_macros -f flist.t15 2>&1 | tee ivl_uvm_comp_15.log 	
	vvp -l ivl_uvm_run_15.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw16: clean
	$(IVL_UVM_CMD) -s t_transaction -f flist.t16 2>&1 | tee ivl_uvm_comp_16.log 	
	vvp -l ivl_uvm_run_16.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw17: clean
	$(IVL_UVM_CMD) -s t_sequence_item -f flist.t17 2>&1 | tee ivl_uvm_comp_17.log 	
	vvp -l ivl_uvm_run_17.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw18: clean
	$(IVL_UVM_CMD) -s t_registry -f flist.t18 2>&1 | tee ivl_uvm_comp_18.log 	
	vvp -l ivl_uvm_run_18.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw19: clean
	$(IVL_UVM_CMD) -s t_item_flow -f flist.t19 2>&1 | tee ivl_uvm_comp_19.log 	
	vvp -l ivl_uvm_run_19.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)


vw20: clean
	$(IVL_UVM_CMD) -s t_component -f flist.t20 2>&1 | tee ivl_uvm_comp_20.log 	
	vvp -l ivl_uvm_run_20.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw21: clean
	$(IVL_UVM_CMD) -s t_run_test_phases -f flist.t21 2>&1 | tee ivl_uvm_comp_21.log 	
	vvp -l ivl_uvm_run_21.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw22: clean
	$(IVL_UVM_CMD) -s t_comp_registry -f flist.t22 2>&1 | tee ivl_uvm_comp_22.log 	
	vvp -l ivl_uvm_run_22.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw23: clean
	$(IVL_UVM_CMD) -s t_children_walk -f flist.t23 2>&1 | tee ivl_uvm_comp_23.log 	
	vvp -l ivl_uvm_run_23.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw24: clean
	$(IVL_UVM_CMD) -s t_deep_tree -f flist.t24 2>&1 | tee ivl_uvm_comp_24.log 	
	vvp -l ivl_uvm_run_24.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw25: clean
	$(IVL_UVM_CMD) -s t_objections -f flist.t25 2>&1 | tee ivl_uvm_comp_25.log 
	vvp -l ivl_uvm_run_25.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw26: clean
	$(IVL_UVM_CMD) -s t_fork_run -f flist.t26 2>&1 | tee ivl_uvm_comp_26.log 
	vvp -l ivl_uvm_run_26.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw27: clean
	$(IVL_UVM_CMD) -s t_nba_raise -f flist.t27 2>&1 | tee ivl_uvm_comp_27.log 
	vvp -l ivl_uvm_run_27.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw28: clean
	$(IVL_UVM_CMD) -s t_orphan -f flist.t28 2>&1 | tee ivl_uvm_comp_28.log 
	vvp -l ivl_uvm_run_28.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw29: clean
	$(IVL_UVM_CMD) -s t_sorted_list -f flist.t29 2>&1 | tee ivl_uvm_comp_29.log 
	vvp -l ivl_uvm_run_29.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw30: clean
	$(IVL_UVM_CMD) -s t_uvm_root -f flist.t30 2>&1 | tee ivl_uvm_comp_30.log 
	vvp -l ivl_uvm_run_30.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw31: clean
	$(IVL_UVM_CMD) -s t_run_test_nocomp -f flist.t31 2>&1 | tee ivl_uvm_comp_31.log 
	vvp -l ivl_uvm_run_31.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw32: clean
	$(IVL_UVM_CMD) -s t_run_test_twice -f flist.t32 2>&1 | tee ivl_uvm_comp_32.log 
	vvp -l ivl_uvm_run_32.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw33: clean
	$(IVL_UVM_CMD) -s t_find_topology -f flist.t33 2>&1 | tee ivl_uvm_comp_33.log 
	vvp -l ivl_uvm_run_33.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw34: clean
	$(IVL_UVM_CMD) -f flist.t34 2>&1 | tee ivl_uvm_comp_34.log 
	vvp -l ivl_uvm_run_34.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw35: clean
	$(IVL_UVM_CMD) -f flist.t35 2>&1 | tee ivl_uvm_comp_35.log 
	vvp -l ivl_uvm_run_35.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw36: clean
	$(IVL_UVM_CMD) -f flist.t36 2>&1 | tee ivl_uvm_comp_36.log 
	vvp -l ivl_uvm_run_36.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS) +UVM_TIMEOUT=2,NO

vw37: clean
	$(IVL_UVM_CMD) -s t_env -f flist.t37 2>&1 | tee ivl_uvm_comp_37.log
	vvp -l ivl_uvm_run_37.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw38: clean
	$(IVL_UVM_CMD) -s t_agent -f flist.t38 2>&1 | tee ivl_uvm_comp_38.log
	vvp -l ivl_uvm_run_38.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw39: clean
	$(IVL_UVM_CMD) -s t_topology -f flist.t39 2>&1 | tee ivl_uvm_comp_39.log
	vvp -l ivl_uvm_run_39.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw40: clean
	$(IVL_UVM_CMD) -s t_monitor -f flist.t40 2>&1 | tee ivl_uvm_comp_40.log
	vvp -l ivl_uvm_run_40.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw41: clean
	$(IVL_UVM_CMD) -s t_scoreboard -f flist.t41 2>&1 | tee ivl_uvm_comp_41.log
	vvp -l ivl_uvm_run_41.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw42: clean
	$(IVL_UVM_CMD) -s t_subscriber -f flist.t42 2>&1 | tee ivl_uvm_comp_42.log
	vvp -l ivl_uvm_run_42.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw43: clean
	$(IVL_UVM_CMD) -s t_sequencer -f flist.t43 2>&1 | tee ivl_uvm_comp_43.log
	vvp -l ivl_uvm_run_43.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw44: clean
	$(IVL_UVM_CMD) -s t_sequence -s ivl_uvm_top -f flist.t44 2>&1 | tee ivl_uvm_comp_44.log
	vvp -l ivl_uvm_run_44.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw45: clean
	$(IVL_UVM_CMD) -s t_sequence_methods -f flist.t45 2>&1 | tee ivl_uvm_comp_45.log
	vvp -l ivl_uvm_run_45.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw46: clean
	$(IVL_UVM_CMD) -s t_tlm_mbx -f flist.t46 2>&1 | tee ivl_uvm_comp_46.log
	vvp -l ivl_uvm_run_46.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw47: clean
	$(IVL_UVM_CMD) -s t_seq_item_pull_port -f flist.t47 2>&1 | tee ivl_uvm_comp_47.log
	vvp -l ivl_uvm_run_47.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw48: clean
	$(IVL_UVM_CMD) -s t_analysis_port -f flist.t48 2>&1 | tee ivl_uvm_comp_48.log
	vvp -l ivl_uvm_run_48.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw49: clean
	$(IVL_UVM_CMD) -s t_pull_port_noconn -f flist.t49 2>&1 | tee ivl_uvm_comp_49.log
	vvp -l ivl_uvm_run_49.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw50: clean
	$(IVL_UVM_CMD) -s t_tlm_misuse -f flist.t50 2>&1 | tee ivl_uvm_comp_50.log
	vvp -l ivl_uvm_run_50.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw51: clean
	$(IVL_UVM_CMD) -s t_try_b2b -f flist.t51 2>&1 | tee ivl_uvm_comp_51.log
	vvp -l ivl_uvm_run_51.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw52: clean
	$(IVL_UVM_CMD) -s t_tlm_mbx_two -f flist.t52 2>&1 | tee ivl_uvm_comp_52.log
	vvp -l ivl_uvm_run_52.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw53: clean
	$(IVL_UVM_CMD) -s t_resource_pool -f flist.t53 2>&1 | tee ivl_uvm_comp_53.log
	vvp -l ivl_uvm_run_53.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw54: clean
	$(IVL_UVM_CMD) -s t_resource_db -f flist.t54 2>&1 | tee ivl_uvm_comp_54.log
	vvp -l ivl_uvm_run_54.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw55: clean
	$(IVL_UVM_CMD) -s t_config_db_core -f flist.t55 2>&1 | tee ivl_uvm_comp_55.log
	vvp -l ivl_uvm_run_55.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw56: clean
	$(IVL_UVM_CMD) -s t_agent_vif -f flist.t56 2>&1 | tee ivl_uvm_comp_56.log
	vvp -l ivl_uvm_run_56.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw57: clean
	$(IVL_UVM_CMD) -s t_uvm_pkg_shim -f flist.t57 2>&1 | tee ivl_uvm_comp_57.log
	vvp -l ivl_uvm_run_57.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

vw58: clean
	$(IVL_UVM_CMD) -s t_finish_on_completion -f flist.t58 2>&1 | tee ivl_uvm_comp_58.log
	vvp -l ivl_uvm_run_58.log vw_ivl_ivl_uvm.vvp $(AF_RUN_ARGS)

# The APB requester example: it is run in its own run_dir (ivl_uvm_examples/apb_requester/run_dir);
# the logs and the VCD are copied here, so the logs and golds of the regression are in one place.
vwapb: clean
	$(MAKE) -C ../../ivl_uvm_examples/apb_requester/run_dir vwapb IVL_UVM_HOME=$(abspath ../..)
	cp ../../ivl_uvm_examples/apb_requester/run_dir/ivl_uvm_comp_apb.log ivl_uvm_comp_apb.log
	cp ../../ivl_uvm_examples/apb_requester/run_dir/ivl_uvm_run_apb.log ivl_uvm_run_apb.log
	cp ../../ivl_uvm_examples/apb_requester/run_dir/apb_requester.vcd apb_requester.vcd

# The synchronous FIFO example (ivl_uvm_examples/sync_fifo/run_dir); the logs are copied here.
vwsync_fifo: clean
	$(MAKE) -C ../../ivl_uvm_examples/sync_fifo/run_dir vwsyncfifo IVL_UVM_HOME=$(abspath ../..)
	cp ../../ivl_uvm_examples/sync_fifo/run_dir/ivl_uvm_comp_sync_fifo.log ivl_uvm_comp_sync_fifo.log
	cp ../../ivl_uvm_examples/sync_fifo/run_dir/ivl_uvm_run_sync_fifo.log ivl_uvm_run_sync_fifo.log

# The SPI requester example (ivl_uvm_examples/spi_requester/run_dir), one target per run: the
# directed test, the $urandom test (SEED 1) and the run against a DUT with one flipped read bit,
# which must end with a failed SPI check (see expected_fail.list). The logs are copied here.
vwspi_directed: clean
	$(MAKE) -C ../../ivl_uvm_examples/spi_requester/run_dir directed IVL_UVM_HOME=$(abspath ../..)
	cp ../../ivl_uvm_examples/spi_requester/run_dir/ivl_uvm_comp_spi.log ivl_uvm_comp_spi_directed.log
	cp ../../ivl_uvm_examples/spi_requester/run_dir/ivl_uvm_run_spi_directed.log ivl_uvm_run_spi_directed.log

vwspi_urandom: clean
	$(MAKE) -C ../../ivl_uvm_examples/spi_requester/run_dir urandom IVL_UVM_HOME=$(abspath ../..)
	cp ../../ivl_uvm_examples/spi_requester/run_dir/ivl_uvm_comp_spi.log ivl_uvm_comp_spi_urandom.log
	cp ../../ivl_uvm_examples/spi_requester/run_dir/ivl_uvm_run_spi_urandom.log ivl_uvm_run_spi_urandom.log

vwspi_bug: clean
	$(MAKE) -C ../../ivl_uvm_examples/spi_requester/run_dir bug IVL_UVM_HOME=$(abspath ../..)
	cp ../../ivl_uvm_examples/spi_requester/run_dir/ivl_uvm_comp_spi.log ivl_uvm_comp_spi_bug.log
	cp ../../ivl_uvm_examples/spi_requester/run_dir/ivl_uvm_run_spi_bug.log ivl_uvm_run_spi_bug.log

# Regression against golden logs (../goldLogs): make check [TESTS="1 4"], make gold to refresh
check:
	./ivl_uvm_check.sh check $(TESTS)

gold:
	./ivl_uvm_check.sh gold $(TESTS)

clean:
	\rm -fr  *.log  *.vvp
