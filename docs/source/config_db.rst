Configuration Database
======================

``uvm_config_db`` and ``uvm_resource_db`` follow UVM 1.1d, on a resource pool made of two linked-list tables
(by name and by type), because Icarus has no associative arrays or queues of class handles. The first use is to
hand a virtual interface to a driver or a monitor and to make an agent active or passive.

Setting and getting
-------------------

.. code-block:: systemverilog

   // in the top module, before run_test
   uvm_config_db#(virtual bus_if)::set(null, "uvm_test_top.*", "vif", bi);

   // in the build_phase of a driver or a monitor
   if (!uvm_config_db#(virtual bus_if)::get(this, "", "vif", vif)) ...

   // in the build_phase of the test, before the agent is created
   uvm_config_db#(uvm_bitstream_t)::set(this, "agent", "is_active", UVM_PASSIVE);

The scope is a glob (``*`` and ``?``; an empty scope is global); the context ``null`` is ``uvm_top`` and the scope is then absolute. A
``/regex/`` scope is not supported. The field name may contain ``*`` or ``?``. ``get`` returns 0 and leaves the
value alone when nothing of that type matches; ``exists`` tells whether a setting of exactly that field name and type is visible (no glob matching of the field name, as in 1.1d). ``get`` takes its value
by ``ref`` (Icarus has no ``inout`` function arguments), so the variable must have exactly the type of the field.
The typedefs ``uvm_config_int`` (``uvm_bitstream_t``), ``uvm_config_string`` and ``uvm_config_object`` and
``uvm_config_wrapper`` are there, so ``uvm_config_int::set(...)`` works as in 1.1d code.

Precedence
----------

Among the settings that match, the one with the highest precedence wins, the earlier one when the precedences
are equal. During the build phase a set takes the precedence 1000 minus the depth of the setting component, so
a component higher in the hierarchy overrides one below it. At other times all sets have the precedence 1000
and the last set wins. A second set from the same context for the same scope and field changes the value and
moves the setting to the front.

``uvm_agent`` and ``is_active``
-------------------------------

``uvm_agent::build_phase`` reads the field ``is_active`` for the agent as a ``uvm_bitstream_t``, as UVM 1.1d does
(``get_config_int``). A setting of another type, such as ``uvm_active_passive_enum`` or ``int``, is not seen and
the agent stays ``UVM_ACTIVE``. The agent calls ``uvm_config_db#(uvm_bitstream_t)::get`` itself, not
``get_config_int`` (not ported yet). In 1.1d ``get_config_int`` is a virtual method of ``uvm_component``, so an
override of it in a user's agent is not seen here. Test ``t56`` runs a driver and a monitor that get a virtual interface, and agents
set passive, left unset, and set with a type that is ignored. A test's setting beats an env's (``t56``).

Resources
---------

``uvm_resource_db#(T)`` offers ``set``, ``set_default``, ``set_anonymous``, ``read_by_name``, ``read_by_type``,
``write_by_name``, ``write_by_type`` and ``dump``. The pool methods ``lookup_name``, ``lookup_type``, ``lookup_scope``,
``get_highest_precedence``, ``set_priority*`` and ``find_unused_resources`` are on ``uvm_resource_pool::get()``.

Not yet
-------

``uvm_config_db::wait_modified``, with the class ``m_uvm_waiter``, the waiter lists ``m_waiters`` and the step of
``set`` that wakes the waiters (so ``set`` only stores the value), the trace switches (``uvm_resource_db_options``, ``uvm_config_db_options``),
``uvm_resource_db::set_override*``, the ``set_config_*`` and ``get_config_*`` methods of ``uvm_component``,
``apply_config_settings``, ``+uvm_set_config_int`` and ``+uvm_set_config_string``, automatic field setting through ``uvm_field_*`` macros, ``/regex/``
scopes.

Differences from UVM 1.1d
-------------------------

Everything else follows the 1.1d source (declarations, defaults, message ids and texts, including its typos).
Each difference below is forced by Icarus, except where it says it is a gap of this port. The Icarus build used
is the master of 2026-12-07 (``ec8436c``).

Forced by Icarus:

* ``ref`` where 1.1d has ``inout`` on the value of ``get``, ``read_by_name`` and ``read_by_type``: Icarus
  rejects ``inout`` on a function argument. With ``ref`` the actual argument must have exactly the type of the
  field, so ``get`` on a ``uvm_config_db#(uvm_bitstream_t)`` takes a ``uvm_bitstream_t`` variable, not an
  ``int`` as 1.1d code such as ``get_config_int`` allows.
* The name table, the type table, the access records and the get records are linked lists of class objects
  (``ivl_uvm_string_list``, ``ivl_uvm_linked_list``). Icarus has no associative array or queue of class handles
  and no unpacked struct. So ``access_t`` is the class ``ivl_uvm_rsrc_access``, ``get_record[$]`` is a chain of
  ``get_t`` linked by ``next``, and ``rsrc_q_t`` is the class ``ivl_uvm_rsrc_chain``. It is not a
  ``uvm_object``; it has the methods of ``uvm_queue`` that the pool uses (``size``, ``get``, ``insert``,
  ``delete``, ``push_front``, ``push_back``, ``pop_front``, ``pop_back``) with the same warnings. ``get(i)`` is
  O(i), so a loop over a chain is quadratic. ``uvm_spell_chkr::check`` takes an ``ivl_uvm_string_list``.
  ``uvm_config_db::m_rsc`` is a list of lists keyed by the component handle, with the 1.1d keys.
  ``sort_by_precedence`` keeps equal precedences in order, as 1.1d does.
* ``uvm_resource_base`` is a ``virtual class`` whose ``get_type_handle`` and ``set_priority`` return nothing,
  not ``pure virtual`` (not supported).
* ``uvm_resource_base::wait_modified`` waits on the package event ``m_ivl_uvm_rsrc_written``: ``wait`` on a class
  property fails. (``uvm_config_db::wait_modified`` is not ported, see Not yet.)
* A class-scoped typedef (``uvm_resource_types::rsrc_q_t``) or ``this_type`` is not accepted as the return type
  of a method defined outside its class, so those are written as ``ivl_uvm_rsrc_chain`` and
  ``uvm_resource #(T)``, the same types.
* ``uvm_spell_chkr`` has ``const static``, not ``static const``, and ``levenshtein_distance`` and ``minimum`` are
  not ``local`` (``extern local static`` is rejected). ``uvm_has_wildcard`` loops with ``for``, not ``foreach``
  over a string.
* ``uvm_resource_pool::m_ivl_uvm_warning`` is added: a function call statement inside a static method of
  ``uvm_resource#(T)`` is rejected, a call through the pool is not.
* ``uvm_config_db::set`` does not save and restore the random state (no ``process`` class).
* A resource prints ``?`` as its value: Icarus has no ``%p`` and no ``$typename``.

Gaps of this port (not Icarus):

* ``uvm_config_db::set`` tells the build phase with the package flag ``m_ivl_uvm_in_build``, which
  ``run_test`` sets around the build walk (1.1d: ``m_current_phase.get_name() == "build"``): the phase objects
  of IVL_UVM have no current phase to ask.
* ``uvm_config_int``, ``uvm_config_string`` and ``uvm_config_object`` are defined in ``uvm_component.svh``, where
  1.1d has them, after a forward declaration of ``uvm_config_db``: this port includes ``uvm_config_db.svh`` after
  ``uvm_component.svh``, 1.1d before it. ``uvm_config_wrapper`` is in ``uvm_config_db.svh``, as in 1.1d.
* ``print_resources`` calls ``do_print(null)``, not ``print`` with a ``uvm_line_printer``: that printer is not
  ported yet. The format of ``dump`` is that of ``do_print``.
* The helper members ``m_ivl_uvm_name_chain``, ``m_ivl_uvm_type_chain`` and ``m_ivl_uvm_get_head`` and
  ``m_ivl_uvm_get_tail`` of the pool are added.

Scopes follow the Verilog-only version of ``uvm_regex.svh`` of 1.1d (``UVM_REGEX_NO_DPI``), with ``begin``/``end`` and end labels added:
glob matching with ``*`` and ``?``, an empty scope matches every scope, and a leading ``^`` is dropped. A
``+`` is a literal and ``/regex/`` is not a regular expression, because only the DPI version of 1.1d does those.
