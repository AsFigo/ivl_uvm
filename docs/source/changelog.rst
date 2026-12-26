Changelog
=========

2026-12
-------

Package name and end of the simulation
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

* New ``ivl_uvm_src/uvm_pkg.sv``: code written for the BCL (``import uvm_pkg::*;`` and
  ``include "uvm_macros.svh"``) compiles unchanged when the file list names it in place of
  ``ivl_uvm_pkg.sv`` (:doc:`getting_started`, test ``t57``). The package name now comes from the macro
  ``IVL_UVM_PKG_NAME``, which defaults to ``ivl_uvm_pkg``, so existing code is not affected.
* ``run_test`` now ends the simulation with ``$finish`` after the report summary, as the BCL does
  (``uvm_top.finish_on_completion``, default 1; :doc:`phasing`, test ``t58``). **This changes behaviour:**
  code that follows ``run_test`` no longer runs, and other ``initial`` blocks stop with the simulation.
  Set ``uvm_top.finish_on_completion = 0;`` before ``run_test`` to keep the old behaviour. The unit tests
  that need it do this. A ``$finish`` after ``run_test`` is no longer needed.
* The SPI and sync FIFO examples now run in the regression (``vwspi_directed``, ``vwspi_urandom``,
  ``vwspi_bug``, ``vwsync_fifo``), with ``t57`` and ``t58``.

Contributed examples
^^^^^^^^^^^^^^^^^^^^

* New ``ivl_uvm_examples/sync_fifo``, contributed by Divakar Anandevanahalli (VerifWorks): a UVC for a
  synchronous FIFO with a directed test and a scoreboard that checks the flags, the acceptance of each
  request and the read data (:doc:`examples`). ``make vwsyncfifo`` runs it.
* New ``ivl_uvm_examples/spi_requester``, contributed by Ben Cohen (VHDLCohen Publishing): an SPI
  requester UVC and target with a directed test, a ``$urandom`` test, and a ``make bug`` run that
  shows the scoreboard catches a wrong read (:doc:`examples`).

Configuration database
^^^^^^^^^^^^^^^^^^^^^^

* ``uvm_resource_pool`` and ``uvm_resource#(T)`` (``t53``), ``uvm_resource_db`` (``t54``) and
  ``uvm_config_db`` with ``set``, ``get`` and ``exists`` (``t55``), as in UVM 1.1d, on linked lists.
* ``uvm_agent::build_phase`` reads ``is_active`` from ``uvm_config_db#(uvm_bitstream_t)``, as UVM 1.1d does. A virtual interface is handed to a
  driver and a monitor the same way (``t56``). This replaces the earlier note that ``is_active`` must be assigned.

APB example and report summary
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

* New ``ivl_uvm_examples``: an APB requester UVC with a directed test and a small APB completer
  (:doc:`examples`). ``make vwapb`` runs it, and it is part of ``make check``.
* The UVM report summary is now printed at the end of ``run_test``, as the BCL does. Before, it was
  printed only when the module ``ivl_uvm_cmdline_processor`` was elaborated, so a test that did not
  name it with ``-s`` ended without it. A testbench that prints after ``run_test`` returns shows
  those lines below the summary, and the summary does not count them.
* The phase messages of a component and the message of ``uvm_test`` use the name of the component as
  the message ID. They were counted twice in the ``UVM_INFO`` total and now count once.
* The closing line of the summary (``Thanks for using IVL_UVM Package``) has the ID ``IVL_UVM``.

TLM ports
^^^^^^^^^

* ``ivl_uvm_tlm_mbx #(T)``, a typed first-in first-out mailbox that waits on an event, with an
  optional bound (``t46``). It replaces the ``ivl_uvm_seq_item_channel`` class, which is removed.
* ``uvm_seq_item_pull_port`` and ``uvm_seq_item_pull_imp`` take the place of the stand-in port: a
  driver now also has ``try_next_item``, ``get``, ``peek`` and ``has_do_available``
  (``t43`` to ``t45``, ``t47``, ``t49``). ``ivl_uvm_seq_item_port`` stays as a subclass of the
  new port.
* ``uvm_analysis_port``, ``uvm_analysis_export`` and ``uvm_analysis_imp``, and the
  ``analysis_export`` of ``uvm_subscriber`` (``t42``, ``t48``).
* ``uvm_analysis_imp_decl`` has an IVL_UVM version (``t51``). Misuse of a connection (null, itself,
  twice, a second ``connect`` of a pull port, other item types) is an error (``t50``).
* ``item_done`` with a response reports one error (the response path is not ported).
* Second review round, analysis side: an analysis port, export or imp now has a kind. An export cannot
  connect to a port, and an imp takes no connection (``Connection Error``). A connection made twice is
  accepted once without a message. A connection made after ``end_of_elaboration`` is a
  ``Late Connection`` warning and is ignored. An ``uvm_analysis_export`` that reaches no imp is an
  error at ``end_of_elaboration``. ``write`` walks the connections (a loop of ports ends), reaches each
  imp once, even through two paths, and goes in the order of the imp full names, as the BCL does.
  ``size()`` is the number of imps reached. ``uvm_analysis_export::new`` takes a null parent by
  default (``t50``).
* ``try_next_item`` waits for a granted sequence for a bounded number of delta cycles and then
  reports ``TRY_NEXT_BLOCKED`` and returns null, instead of waiting for ever (``t51``).
* The ports are components, so they show in ``print_topology``; the golden logs of ``t42`` to
  ``t45`` changed only by their lines and object IDs.

2026-11
-------

Sequences
^^^^^^^^^

* ``uvm_sequence`` and ``uvm_sequence_base``: ``start`` and its hooks, ``body``, ``start_item``,
  ``finish_item``, ``create_item``, child sequences, state and priority (``t44``, ``t45``).
* ``uvm_sequencer``: ``get``, ``peek``, ``execute_item``, ``is_child`` and
  ``uvm_virtual_sequencer`` (``t45``). See :doc:`limitations`.

Sequencer and driver
^^^^^^^^^^^^^^^^^^^^

* ``uvm_driver`` and ``uvm_sequencer``: a driver takes items with ``seq_item_port.get_next_item``
  and ``item_done`` (``t43``).
* A one-item mailbox stands in for the TLM ports. There is no arbitration or response yet. See
  :doc:`limitations`.

Monitor, scoreboard and subscriber base classes
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

* ``uvm_monitor`` (``t40``) and ``uvm_scoreboard`` (``t41``).
* ``uvm_subscriber`` with ``write`` (``t42``). It has no ``analysis_export`` yet, and ``write`` is
  not ``pure virtual``. See :doc:`limitations`.

Environment and agent base classes
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

* ``uvm_env``, the base class for environments (``t37``).
* ``uvm_agent`` with ``is_active`` and ``get_is_active`` (``t38``). Unlike standard UVM, its
  ``build_phase`` does not read ``is_active`` from the configuration settings; set it by
  assignment. See :doc:`limitations`.
* A topology example: a test, an env and two agents with dummy drivers and monitors, printed with
  ``uvm_top.print_topology`` (``t39``).

Root component
^^^^^^^^^^^^^^

* ``uvm_root`` and ``uvm_top``. A component created with ``parent = null`` is a child of
  ``uvm_top`` and is phased (``t28``, ``t30``).
* Children are visited and listed in name order, as in standard UVM; before, it was the order of
  creation.
* ``uvm_top.find``, ``find_all``, ``print_topology`` and ``uvm_is_match`` (``t33``).
* ``uvm_top.set_timeout`` and ``+UVM_TIMEOUT=<n>,NO`` (``t34`` to ``t36``).
* ``run_test`` follows standard UVM: ``+UVM_TESTNAME`` overrides the argument, with no test name
  the existing components are run, and ``NOCOMP`` and ``TTINST`` are fatal errors (``t31``,
  ``t32``).

Parallel run phase and objections
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

* The ``run_phase`` tasks of all components now start together and run in parallel. ``run_test``
  waits until the objections of the run phase are dropped and then stops the tasks that are still
  running (``t26``, ``t27``). See :doc:`phasing`.
* ``uvm_objection`` counts the objections of a phase: ``raise_objection``, ``drop_objection`` and
  ``get_objection_total``, with one total per phase (``t25``). ``uvm_phase`` has ``get_objection()``
  and its ``raise_objection`` and ``drop_objection`` use it. An objection raised after a nonblocking
  assignment in the first time step is honoured, as in standard UVM (``t27``).

Component hierarchy and phasing
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

* ``uvm_component`` with parent, children, ``get_full_name``, ``get_depth``, ``get_child`` and the other
  child functions (tests ``t20``).
* ``uvm_component_utils`` and ``my_comp::type_id::create(name, parent)`` for components (``t22``).
* ``run_test`` runs the phases ``build`` to ``final`` over the whole component tree, not only the test:
  ``build``, ``run`` and ``final`` top-down, the others bottom-up, oldest child first (``t21``,
  ``t23``, ``t24``). See :doc:`phasing`.
* The old ``ivl_uvm_run_all_phases`` call is gone; ``run_test`` starts the phases.

Objects, transactions and the registry
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

* ``uvm_object``: ``print`` and ``sprint`` (table format), ``copy``, ``clone``, ``compare``, ``pack`` and
  ``unpack``, with ``uvm_printer``, ``uvm_comparer`` and ``uvm_packer`` (``t11`` to ``t14``).
* Field macros ``uvm_field_int``, ``uvm_field_string``, ``uvm_field_enum``, ``uvm_field_real`` and
  ``uvm_field_object``, with ``uvm_object_utils`` and the ``*_begin`` / ``*_end`` form (``t15``).
* ``uvm_transaction`` and ``uvm_sequence_item`` (``t16``, ``t17``, ``t19``).
* ``type_id``, ``get_type`` and ``get_object_type`` for objects (``t18``).
* ``uvm_scope_stack``, ``uvm_copy_map`` and ``uvm_status_container`` (``t8`` to ``t10``).

Factory and test selection
^^^^^^^^^^^^^^^^^^^^^^^^^^

* Factory with ``create_component_by_name``, ``create_object_by_name``, ``create_component_by_type``,
  ``create_object_by_type``, ``is_type_name_registered`` and ``print``.
* Run-time test selection with ``run_test("name")`` and ``+UVM_TESTNAME``.
* ``uvm_test`` is abstract, as in standard UVM.

Regression
^^^^^^^^^^

* Tests ``t0`` to ``t27``; ``make check`` and ``make gold`` compare runs with golden logs.
* ``make check`` now fails on an unknown test number, a failing ``make``, or a missing log, and an
  expected failure (the APB example) is listed in ``expected_fail.list``. A self-test of the runner,
  ``ivl_uvm_check_selftest.sh``, was added. See :doc:`regression`.
