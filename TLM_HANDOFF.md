# TLM port for IVL_UVM: handoff

Branch `tlm_mbx` (two commits on top of `main` f7547a6). Not pushed. Delivered as a git bundle.

## What it does
A mailbox-based subset of UVM TLM 1, under the standard UVM class names.

| Area | Classes | Files |
|---|---|---|
| Mailbox | `ivl_uvm_tlm_mbx #(T)` (typed FIFO, optional bound, `put/get/peek`, `try_*`, `num`) | `ivl_uvm_src/tlm1/ivl_uvm_tlm_mbx.svh` |
| Sequencer-driver | `uvm_seq_item_pull_port`, `uvm_seq_item_pull_imp` (`get_next_item`, `try_next_item`, `get`, `peek`, `item_done`, `has_do_available`) | `tlm1/uvm_sqr_connections.svh` |
| Analysis | `uvm_analysis_port`, `uvm_analysis_export`, `uvm_analysis_imp`, `` `uvm_analysis_imp_decl ``, `uvm_subscriber::analysis_export` | `tlm1/uvm_analysis_port.svh`, `macros/uvm_tlm_defines.svh`, `comps/uvm_subscriber.svh` |

Existing classes were changed in place: `uvm_driver`, `uvm_sequencer`, `uvm_sequencer_base`,
`uvm_sequencer_param_base`. `ivl_uvm_seq_item_port` stays as a thin subclass of the new pull port.
`ivl_uvm_seq_item_channel` is removed (replaced by the mailbox). The old `ivl_uvm_mbx` is untouched.
Ports are components, so they appear in `print_topology`. Files keep the project Apache-2.0 header.

## Tests
New: `t46_tlm_mbx`, `t47_seq_item_pull_port`, `t48_analysis_port`, `t49_pull_port_noconn`
(expected NOCONN fatal), `t50_tlm_misuse` (expected errors), `t51_try_next_item_b2b`.
Result: `make check` in `ivl_uvm_regress/run_dir` gives **52 passed, 0 failed**.

Golden logs of t42 to t45 were re-baselined. Only these changed: extra port/phase lines, new
topology rows and table width, shifted object ids, UVM_INFO counts. Gold logs for t46 to t51 are new.
`ivl_uvm_check.sh` now limits each test with `timeout` (300 s, `IVL_UVM_TEST_TIMEOUT`) when available.

Run:
```
export PATH=<icarus>/bin:$PATH IVL_UVM_HOME=<repo>
cd ivl_uvm_regress/run_dir && make check
```

## Environment
Needs Icarus master (extern methods); tested on commit 8b25229e (2026-12-01). Stable v13.0 fails
every test, also on `main`. Events as class properties (PR #1908) are not merged, so the mailbox
wakes waiters through one package-level event.

## Review
An independent Opus review found 21 items; fixed: try_next_item semantics (no idle poll between
back-to-back items), type-mismatch on connect, self/duplicate/null/second connects, `imp_decl`,
negative bound, type name of the compat port, README/docs, test timeout. Mutation checks produced the
new tests t50/t51.

## Known limits (not fixed)
- Waiter fairness on one mailbox is undefined (shared event).
- Analysis `write` is a direct call in connection order (BCL: name order); no thread, no cycle check.
- No `uvm_tlm_fifo`, `analysis_fifo`, `rsp_port`, `put_response`, `uvm_seq_item_pull_export`,
  `resolve_bindings`, connection limits. Driver response path not done.
- `item_done` without `get_next_item` completes silently; no sequence interleaving or arbitration.
- A test with a FATAL can still print PASSED (pre-existing).
- A null-parent port is not placed under `uvm_top`.
- Parameter type mismatches are caught at run time on `connect`, not at compile time.

## Follow-up if PR #1908 merges
Replace the shared event with one event per mailbox; this removes the unfair wake-up and shortens
`try_next_item`.
