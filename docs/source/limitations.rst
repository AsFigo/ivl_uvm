Differences from Standard UVM
=============================

IVL_UVM follows standard UVM wherever Icarus allows it. These are the differences today.

.. list-table::
   :header-rows: 1
   :widths: 35 65

   * - Standard UVM
     - In IVL_UVM
   * - The objection of a phase counts per object and per level of the hierarchy, and has a drain
       time.
     - The run phase keeps one total. There is no hierarchy, drain time or callbacks, and the object
       you pass is not recorded. See :doc:`phasing`.
   * - The global timeout is 9200 s by default, and ``+UVM_TIMEOUT=<n>`` is in time units.
     - The default is 1 ms, and ``<n>`` is in milliseconds.
   * - ``uvm_top.find_all`` returns the matches in a queue.
     - It adds them, sorted by full name, to an ``ivl_uvm_string_list #(uvm_component)`` that you
       create, because Icarus has no queue of class handles. ``find`` returns the first match in
       that order.
   * - ``uvm_top.top_levels`` lists the top-level components.
     - Not available. They are the children of ``uvm_top`` (``get_first_child``,
       ``get_next_child``).
   * - The phases are objects in a phase graph.
     - The nine phases run in a fixed order, with one shared phase object.
   * - ``factory.set_type_override*`` and instance overrides
     - Not yet.
   * - ``uvm_config_db``
     - Not yet.
   * - ``set_config_int("<agent path>", "is_active", ...)`` makes an agent active or passive
     - There is no ``set_config_int`` or ``get_config_int``, so code that calls them does not
       compile. Assign ``is_active`` before the agent's ``build_phase`` runs, for example in the
       parent's ``build_phase`` right after creating the agent.
   * - A ``uvm_subscriber`` receives transactions through its ``analysis_export``.
     - There is no ``analysis_export`` yet, so code that connects it does not compile. Call
       ``write`` directly.
   * - ``uvm_subscriber::write`` is ``pure virtual``: a subclass without it does not compile.
     - Such a subclass compiles. A call to ``write`` then reports ``UVM_ERROR [SUBWRITE]``, because
       Icarus does not support ``pure virtual`` methods yet.
   * - Field macros for arrays, queues and associative arrays
     - Not ported yet. ``uvm_field_int``, ``uvm_field_string``, ``uvm_field_enum``,
       ``uvm_field_real`` and ``uvm_field_object`` work.
   * - Messages show the hierarchical name of the reporting component
     - Messages do not show it. Reporting uses the message ID and text only.
   * - ``reseed`` gives each object its own random seed
     - It has no effect: Icarus does not support random seeding of a class.
   * - Virtual interfaces, drivers and monitors
     - Icarus does not support virtual interfaces today, so code that reaches DUT signals through a
       ``virtual`` interface handle does not work. A module-based example is in test ``t7``.
   * - A component created after the build phase is an error
     - It is not an error. The component gets no ``build_phase``; it takes part in the phases that
       follow.
   * - The factory creates objects only on request
     - The factory also builds one prototype instance of every registered class at time 0 (with
       ``parent = null``).

Simulator requirements
----------------------

IVL_UVM runs on a development build of Icarus Verilog. Several SystemVerilog features that the
standard UVM source depends on are not supported by Icarus yet, for example associative arrays,
queues and dynamic arrays of class handles, and virtual interfaces. IVL_UVM works around them where it
can; where it cannot, the feature is listed above.

Icarus behaviours to watch for in your own code:

* Calling an overridden virtual method through a base-class handle does nothing when the base method
  has an empty body. Put a ``return;`` in an empty base method that must be overridable.
* Write ``this.`` in front of a call to an inherited method inside a method of a derived class
  (``this.get_name()``, not ``get_name()``). Without it Icarus may report that it cannot find the
  function, or, in a method defined outside the class body, call a different function with the same
  name.
* Do not declare an ``event`` as a member of a class (Icarus reports a syntax error). Declare it in a
  package or a module and use it from the class methods.
* Do not use ``wait (expr)`` where ``expr`` reads a class property (the Icarus compiler stops with
  an internal error). Loop on an event instead: ``while (cond) @(ev);``.
* Do not put ``fork ... join_none`` inside a class task or an ``automatic`` task: ``vvp`` aborts when
  it runs. ``fork ... join`` works there.
* ``disable fork`` stops only the threads that were forked in the same block. Threads that were
  forked inside a task you called are not stopped. Fork them in the block that calls
  ``disable fork`` and put that block in an outer ``fork begin ... end join``, so threads your own
  code forked earlier are left alone.
