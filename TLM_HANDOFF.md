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
- Message texts of `Connection Error`, `Late Connection` follow the BCL in id and meaning; the exact
  words may differ (the reviewer could only read summaries of the 1.1d sources).
- No `uvm_tlm_fifo`, `analysis_fifo`, `rsp_port`, `put_response`, `get_response`,
  `uvm_seq_item_pull_export`, `get_current_item`, `last_req`, `stop_sequences`; `resolve_bindings` is
  replaced by a walk at `write`. Driver response path not done (`item_done(rsp)` is one error).
- The sequencer grants a sequence before the driver asks (the BCL waits for the driver's request).
  A change was tried and livelocked a zero-delay driver loop (t51), so it is not done.
- No FIFO arbitration by ticket; a sequence killed while waiting is not removed from the pending
  count (try_next_item now ends with `TRY_NEXT_BLOCKED` instead of hanging).
- `item_done` without `get_next_item` completes silently.
- A test with a FATAL can still print PASSED (pre-existing).

## Second review round (1.1d), open items from the Opus report
- A sequence killed (thread disabled) while it holds or waits for the sequencer leaves the pending count and the busy flag set; every later `try_next_item` reports `TRY_NEXT_BLOCKED`. The BCL removes such zombies (`SEQREQZMB`) with the process id; Icarus has no `process` class.
- Connection errors do not stop the run (the BCL ends with `BUILDERR` after resolve_bindings).
- Writes made before end_of_elaboration are delivered (the BCL drops them); a port created after build gets no Late Connection check; a subclass that overrides `end_of_elaboration_phase` without `super` loses the minimum-count and late checks.
- `TRY_NEXT_BLOCKED` is reported on every poll and the item is still delivered; the BCL reports once and then complains about a second call. Described only as "an error" now.
- The imp list is cached and rebuilt after any connect (100k writes were 3 to 7 times slower without it).

## Second review round (1.1d)
Fixed: export to port rejected; imp reached by two paths written once; loop of ports ends; write order
by full name; export minimum count; late connect; try_next_item bounded; stale subscriber comment.
`t50` now covers these (golden log re-baselined; all other TLM golds unchanged). 52 tests pass.
- Parameter type mismatches are caught at run time on `connect`, not at compile time.

## Follow-up if PR #1908 merges
Replace the shared event with one event per mailbox; this removes the unfair wake-up and shortens
`try_next_item`.
