# ivl_uvm examples

Complete testbenches written the way a UVM user writes them, run on Icarus Verilog
with ivl_uvm. They are not unit tests: the unit tests are in `ivl_uvm_tests`.

| Directory | What it is | Run |
|---|---|---|
| `apb_requester` | An APB requester UVC (agent, driver, monitor, scoreboard, sequence, test) driving a small APB completer. A directed test writes eight addresses and reads them back. | `make vwapb` in `ivl_uvm_regress/run_dir` |

Each example directory holds only source (`sv_src`: the UVC, its DUT and the testbench top). Running,
logs, waves and golden logs all live in `ivl_uvm_regress`, with those of the unit tests: the target is
`vw<id>` in `ivl_uvm_regress/run_dir` (the id of the apb example is `apb`), its file list is `flist.<id>`,
and the logs, the VCD and the golds (`ivl_uvm_run_<id>.log.gold`) are written there. The examples are part
of the default `make check` of `ivl_uvm_regress/run_dir`; `make check TESTS="apb"` runs only this one.

Where Icarus or ivl_uvm lacks something a UVM user would normally use, the example works
around it and says so in a comment. For example, `uvm_config_db` is not available yet, so the
top module hands the virtual interface to the agent through a package variable.

The APB example is inspired by the APB2 Master UVC of Go2UVM
(https://github.com/go2uvm/go2uvm). "Requester" and "completer" are the terms Arm uses for
APB in place of master and slave.
