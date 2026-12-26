Examples
========

``ivl_uvm_examples`` holds complete testbenches written the way a UVM user writes them. They are
not unit tests: the unit tests in ``ivl_uvm_tests`` check one class at a time, an example is a whole
testbench that you can read and copy.

Each example directory has ``sv_src`` (the UVC, its DUT and the testbench top) and ``run_dir`` (a
Makefile and a file list to run it). The golden log of the APB example is kept in
``ivl_uvm_regress/goldLogs`` with those of the tests, and ``make check`` in ``ivl_uvm_regress/run_dir``
runs it too, so a framework change that breaks that example shows up there.

The synchronous FIFO and SPI examples are contributions from outside the project. Each file carries
the header of its author, and the author is named in the section of the example.

APB requester
-------------

``ivl_uvm_examples/apb_requester`` is an APB requester UVC and a small APB completer (a 256 by 8
memory). A directed test writes eight addresses and reads them back. The terms are the ones Arm
uses for APB in place of master and slave.

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - File
     - Content
   * - ``apb_req_xactn.svh``
     - The transaction: kind (read or write), address, data.
   * - ``apb_req_sequencer.svh``, ``apb_req_driver.svh``
     - The sequencer, and the driver that takes items with ``get_next_item`` and drives the
       interface: setup cycle, access cycle, then idle.
   * - ``apb_req_input_monitor.svh``
     - Watches the interface and sends each read and write to an ``uvm_analysis_port``.
   * - ``apb_req_scoreboard.svh``
     - An ``uvm_scoreboard`` with an ``uvm_analysis_imp``. It keeps the data of each write and checks
       each read against it.
   * - ``apb_req_agent.svh``, ``apb_req_env.svh``
     - The agent (monitor and scoreboard always, driver and sequencer when active) and the
       environment.
   * - ``apb_req_directed_seq.svh``, ``apb_req_directed_test.svh``
     - Eight writes, a pause, eight reads, a pause; the test raises and drops an objection around
       the sequence.
   * - ``apb_req_if.sv``, ``apb_completer_dut.sv``, ``apb_req_tb_dut_top.sv``
     - The interface (plain signals, no clocking blocks or modports), the DUT, and the top module
       that creates the clock, puts the interface in ``uvm_config_db`` and calls ``run_test``.

The DUT follows the APB timing: a write is committed at the end of the access cycle, and read data
is valid during the access cycle.

Run it
^^^^^^

.. code-block:: tcsh

   cd ivl_uvm_examples/apb_requester/run_dir
   make vwapb                  # run the example, logs and apb_requester.vcd are written here
   make check                  # compare with the golden log

   cd ivl_uvm_regress/run_dir
   make gold TESTS="apb"       # refresh the golden log after an intended change

A good run prints ``APB: PASS (8 checks, 0 failed)`` and ends with the UVM report summary and
``Test PASSED with NO UVM_ERRORs``. The waves are in ``apb_requester.vcd``: the interface signals
and the DUT ports.

Where it differs from a typical UVM testbench
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

* The top module sets the virtual interface with ``uvm_config_db#(virtual apb_req_if)::set(null,
  "uvm_test_top.*", "vif", ...)``. The agent gets it in its ``build_phase`` and hands it to the driver
  and the monitor by assignment, as in a typical UVM testbench (:doc:`config_db`). ``get`` takes its value
  by ``ref``, so the variable is exactly ``virtual apb_req_if``. The env sets ``is_active`` for the agent with
  ``uvm_config_db#(uvm_bitstream_t)``, before it creates the agent.
* The sequence uses ``start_item`` and ``finish_item`` with fixed values. There is no
  ``randomize`` and no ``uvm_do_with``.
* The agent connects the driver to the sequencer through local handles, because a call through a
  member of a member (``a.b.connect(...)``) is not accepted by Icarus.
* The scoreboard keeps its memory in the package: a fixed-size array inside a class collapses to one
  element on Icarus.
* The example uses ``this.get_name()`` in its messages. An unqualified ``get_name()`` in user
  code prints ``IVL_GO2UVM`` as the message ID.

The APB example is inspired by the APB2 Master UVC of Go2UVM (https://github.com/go2uvm/go2uvm).

Synchronous FIFO
----------------

``ivl_uvm_examples/sync_fifo`` is a UVC for a synchronous FIFO (16 entries of 8 bits, a registered
read output, and ``full`` and ``empty`` flags) with the same structure as the APB example. A directed
test fills the FIFO, writes while it is full, reads every entry back in order, reads while it is
empty, and ends with a simultaneous read and write.

Contributed by Divakar Anandevanahalli (VerifWorks, India).

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - File
     - Content
   * - ``sync_fifo_transaction.svh``
     - The transaction: write and read request, write data, read data, the ``full`` and ``empty``
       flags seen, and whether the write and the read were accepted.
   * - ``sync_fifo_sequencer.svh``, ``sync_fifo_driver.svh``
     - The sequencer, and the driver that resets the DUT, then takes items with ``get_next_item`` and
       drives one request per clock.
   * - ``sync_fifo_monitor.svh``
     - Samples the interface on each clock edge that has a request, before the DUT updates, and sends
       the transaction to an ``uvm_analysis_port``. For an accepted read it takes the data one
       nanosecond after the edge, when the registered output has updated.
   * - ``sync_fifo_scoreboard.svh``
     - An ``uvm_scoreboard`` with an ``uvm_analysis_imp``. It keeps a reference memory with read and
       write pointers, and checks the ``full`` and ``empty`` flags, the acceptance of each request and
       the data of each read.
   * - ``sync_fifo_agent.svh``, ``sync_fifo_env.svh``
     - The agent (monitor and scoreboard always, driver and sequencer when active) and the
       environment.
   * - ``sync_fifo_directed_seq.svh``, ``sync_fifo_directed_test.svh``
     - The directed sequence described above; the test raises and drops an objection around it.
   * - ``sync_fifo_if.sv``, ``sync_fifo_dut.sv``, ``sync_fifo_tb_dut_top.sv``
     - The interface, the FIFO, and the top module that creates the clock, puts the interface in
       ``uvm_config_db`` and calls ``run_test``.

Run it
^^^^^^

.. code-block:: tcsh

   cd ivl_uvm_examples/sync_fifo/run_dir
   make vwsyncfifo             # run the example, logs and sync_fifo.vcd are written here

A good run prints ``SYNC FIFO: PASS (175 checks, 0 failed)`` and ends with the UVM report summary and
``Test PASSED with NO UVM_ERRORs``. The waves are in ``sync_fifo.vcd``.

Where it differs from a typical UVM testbench
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

* The virtual interface and ``is_active`` are set through ``uvm_config_db`` as in the APB example
  (:doc:`config_db`).
* The sequence uses ``start_item`` and ``finish_item`` with fixed values. There is no
  ``randomize`` and no ``uvm_do_with``.
* The agent and the test use local handles for a call through a member of a member
  (``a.b.connect(...)``, ``env.agt.sqr``), which Icarus does not accept in one go.
* The scoreboard keeps its reference memory in the package: a fixed-size array inside a class
  collapses to one element on Icarus.

SPI requester
-------------

``ivl_uvm_examples/spi_requester`` is an SPI requester UVC and a small SPI target (a 128 by 8
register file). The frame is SPI mode 0 (CPOL 0, CPHA 0), most significant bit first, 16 SCLK
cycles with CS_N low: the first byte on MOSI is ``{wr, addr[6:0]}`` (``wr`` is 1 for a write), and
the second byte is the write data on MOSI, or the read data on MISO. A register that was never
written reads as 0. Two tests share the UVC: a directed test, and a test with a ``$urandom`` mix of
writes and reads.

Contributed by Ben Cohen (VHDLCohen Publishing, www.systemverilog.us).

.. list-table::
   :header-rows: 1
   :widths: 30 70

   * - File
     - Content
   * - ``spi_req_xactn.svh``
     - The transaction: kind (read or write), address, data.
   * - ``spi_req_sequencer.svh``, ``spi_req_driver.svh``
     - The sequencer, and the driver that takes items with ``get_next_item`` and drives one frame
       each: CS_N low, 16 SCLK pulses (each bit takes three clock cycles), CS_N high.
   * - ``spi_req_monitor.svh``
     - Rebuilds each frame from the pins alone (MOSI and MISO sampled on rising SCLK) and sends it to
       an ``uvm_analysis_port``. It uses no state of the driver.
   * - ``spi_req_scoreboard.svh``
     - An ``uvm_scoreboard`` with an ``uvm_analysis_imp``. It keeps the data of each write and checks
       each read against it; a read of a register never written must return 0.
   * - ``spi_req_agent.svh``, ``spi_req_env.svh``
     - The agent (monitor and scoreboard always, driver and sequencer when active) and the
       environment.
   * - ``spi_req_directed_seq.svh``, ``spi_req_urandom_seq.svh``
     - The directed sequence (five writes at corner addresses, the reads, an overwrite, and a read of
       a register never written), and a sequence of ``$urandom`` writes and reads, mostly of
       written addresses.
   * - ``spi_req_tests.svh``
     - A base test that runs the sequence its ``make_seq`` returns between an objection, and the
       directed and ``$urandom`` tests built on it. ``+UVM_TESTNAME`` selects the test.
   * - ``spi_req_if.sv``, ``spi_target_dut.sv``, ``spi_req_tb_dut_top.sv``
     - The interface (plain signals), the SPI target, and the top module that creates the clock, puts
       the interface in ``uvm_config_db`` and calls ``run_test``.

Run it
^^^^^^

.. code-block:: tcsh

   cd ivl_uvm_examples/spi_requester/run_dir
   make directed               # the directed test
   make urandom SEED=7         # the $urandom test; the seed repeats a run
   make bug                    # directed test against a target with one flipped read bit
   make all                    # all three

Each target judges its log: no ``UVM_ERROR`` or ``UVM_FATAL``, the ``Test PASSED`` banner, and a
scoreboard line with more than zero checks. A good directed run prints
``SPI: PASS (7 checks, 0 failed) after 6 writes``. ``make bug`` is the other way round: it builds the
target with ``SPI_BUG``, which flips bit 0 of every read, and it passes only when the scoreboard
reports the failures, which shows that the scoreboard checks real data. ``+SPI_SEED=<n>`` and
``+SPI_N=<n>`` set the seed and the number of frames of the ``$urandom`` test (40 by default).

Where it differs from a typical UVM testbench
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

* The virtual interface and ``is_active`` are set through ``uvm_config_db`` as in the APB example
  (:doc:`config_db`).
* The sequences use ``start_item`` and ``finish_item``. The random sequence uses ``$urandom`` and
  ``$urandom_range``, with no ``randomize`` and no constraints.
* The agent and the test use local handles for a call through a member of a member
  (``a.b.connect(...)``, ``env.agt.sqr``), which Icarus does not accept in one go.
* The scoreboard keeps its memory in the package: a fixed-size array inside a class collapses to one
  element on Icarus.
