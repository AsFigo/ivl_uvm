# ivl_uvm examples

Complete testbenches written the way a UVM user writes them, run on Icarus Verilog
with ivl_uvm. They are not unit tests: the unit tests are in `ivl_uvm_tests`.

| Directory | What it is | Run |
|---|---|---|
| `apb_requester` | An APB requester UVC (agent, driver, monitor, scoreboard, sequence, test) driving a small APB completer. A directed test writes eight addresses and reads them back. | `make vwapb` in `apb_requester/run_dir` |

Each example directory has `sv_src` (the UVC, its DUT and the testbench top) and `run_dir` (a Makefile
and a file list). `make vw<id>` in the example's `run_dir` runs it and writes its logs and waves there;
`make check` there compares with the golden log. The golden logs of the examples are kept in
`ivl_uvm_regress/goldLogs` with those of the unit tests (`ivl_uvm_run_<id>.log.gold`, the id of the apb
example is `apb`), and the default `make check` of `ivl_uvm_regress/run_dir` runs the examples too
(target `vwapb`, which runs the example in its `run_dir` and copies the logs). `make gold TESTS="apb"` in
`ivl_uvm_regress/run_dir` refreshes the golden log.

Where Icarus or ivl_uvm lacks something a UVM user would normally use, the example works
around it and says so in a comment. For example, a fixed-size array inside a class collapses to one
element on current Icarus, so the APB scoreboard keeps its memory in the package. The virtual
interface and `is_active` go through `uvm_config_db`, as in a typical UVM testbench.

The APB example is inspired by the APB2 Master UVC of Go2UVM
(https://github.com/go2uvm/go2uvm). "Requester" and "completer" are the terms Arm uses for
APB in place of master and slave.
