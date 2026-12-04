# Equity Intraday V1 — EI7E-D05 Sealed Synthetic Database Acceptance Plan

## Status

**Acceptance plan, 2026-11-30 (D05-G). PLANNED — NOT VERIFIED.**

- **What this document is.** The single authoritative EI7E-D05 acceptance matrix (D05-01 to D05-18) and the traceability of decisions EI7E-D05A to EI7E-D05F. The decisions are recorded in the [EI-7 Decision Register, section 20](Equity-Intraday-V1-EI7-Decision-Register.md#20-ei7e-d05-sealed-synthetic-database-decisions-d05a-to-d05f-2026-11-30); the architecture is in [design section 29](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#29-ei7e-d05-sealed-synthetic-database-architecture-2026-11-30).
- **Not satisfied.** **EI7E-D05 is not satisfied.** No scenario here is verified. This plan authorizes nothing: D05-V, D05-T, D05-R, D05-X, the D1 activation and V1 each need a separate owner authorization.
- **Existing evidence is local.** Every existing test cited below is local engineering evidence (Windows locally, plus Linux CI). None is deployment acceptance.
- **EI-7H is unchanged:** **CLOSED: PASS WITH DOCUMENTED LIMITATIONS**.

> **Note, 2026-12-01 (D05-R).** This plan is not rewritten and stays the only authoritative acceptance matrix.
>
> - The [EI7E-D05 Sealed Synthetic Database Operational Runbook](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md) (**DRAFTED — NOT AUTHORIZED FOR EXECUTION**) maps the twenty checks to its stages in its section 20, and D05-01 to D05-18 to their future evidence sources in its section 21.
> - The "D05-V" entries of section 3 are answered by the D05-V dispositions and the D05-T1 verifier ([register section 21](Equity-Intraday-V1-EI7-Decision-Register.md#21-ei7e-d05-progress-record-d05-v-z1-to-z5-d05-t1-and-d05-r-2026-12-01)). That is a mechanism, not evidence: **every check stays PENDING ACCEPTANCE and every row stays PLANNED**.

> **Note, 2026-12-01 (D05-T1-C).** The D05-T1 verifier is merged: northstar-api #50, `3399233`, with successful Linux CI; log-level provenance is outstanding ([register section 22](Equity-Intraday-V1-EI7-Decision-Register.md#22-ei7e-d05-t1-c-merge-and-ci-evidence-closeout-2026-12-01)). Its tests are local and CI engineering evidence for the verification mechanism only. **No check or row of this plan changes status.**

> **Note, 2026-12-02 (D05-T2-C).** This plan is not rewritten.
>
> - **Merged.** D05-T2, the Infrastructure filesystem reliability tests, is merged: northstar-infrastructure #74, `0998d42`, test-only, with successful Linux CI. The owner confirmed the log content ([register section 23](Equity-Intraday-V1-EI7-Decision-Register.md#23-ei7e-d05-t2-c-filesystem-reliability-evidence-closeout-2026-12-02)).
> - **What it covers.** In local and CI environments, the E1 part of D05-12's "new evidence required" (V-8): an unreadable file; a non-writable directory, also with a read-only file; and a hot journal in a non-writable directory. It is also supporting local evidence for D05-06 and D05-18.
> - **No status change.** No check or row changes status. **D05-12 stays PLANNED and is not VERIFIED.** T2 does not establish any of these, which stay deployment evidence (D05-X):
>   - the deployment host's permissions;
>   - the bind or named-volume mount;
>   - the read-only Docker filesystem;
>   - access as uid 10001;
>   - manifest protection on the deployment machine;
>   - operational startup and startup verification at each restart;
>   - real backup and restore.

## 1. Identity

| Item | Value |
| --- | --- |
| Milestone | EI7E-D05: the deployable Equity database prerequisite, sealed synthetic model |
| Document | D05-G acceptance plan and traceability |
| Date | 2026-11-30 |
| Governance | EI-7 register sections 15.6 (EI7E-D05) and 20 (EI7E-D05A to D05F); EI7-CF5 (section 14.3); EI7E-D04 (section 15.5); EI7-CF7-2 (section 17.3) and its inoperative amendment (section 20.4) |
| Baselines read | northstar-core `29bd34a`, northstar-application `1d17499`, northstar-infrastructure `e9b8f28`, northstar-api `a15a631`, northstar-web `1800537`, northstar-docs `dff0d36`; all on `develop`, clean |

## 2. Status vocabulary

| Label | Meaning |
| --- | --- |
| **SOURCE FACT** | Verified in merged code or approved documents |
| **TESTED** | An existing merged test; local engineering evidence only |
| **OWNER-APPROVED POLICY** | EI7E-D05A to D05F |
| **PROPOSED IMPLEMENTATION** | To be settled by D05-V, D05-T or D05-R |
| **PENDING ACCEPTANCE** | Evidence owed; nothing is VERIFIED here |

**Test locations:**
- `api:` means `northstar-api/tests/`;
- `infra:` means `northstar-infrastructure/tests/`.

## 3. EI7E-D05D required checks

**Stages:**
- **S1** pre-seal verification;
- **S2** seal approval;
- **S3** backup verification;
- **S4** pre-serve verification;
- **S5** deployment acceptance.

**Mechanism today:** what exists (SOURCE FACT), not an authorized operational tool. Every row is **PENDING ACCEPTANCE**. Each "D05-V" entry is a feasibility question.

| # | Check | Stages | Mechanism today | Gap for D05-V |
| --- | --- | --- | --- | --- |
| 1 | Expected database path | S1, S4 | Operator and E1 path rules (absolute; aliases refused) | The deployment path is a placeholder: `<EQUITY_HOST_DIR>/equity.sqlite3` |
| 2 | Expected file identity | S1, S3, S4 | None | SHA-256 and manifest tooling |
| 3 | Rollback-journal header 1/1 | S1, S4 | The operator and E1 header checks (internal) | An authorized pre-start check (design section 29.5, V-10) |
| 4 | Not WAL mode | S1, S4 | Same | Same |
| 5 | No unaccepted sidecar or hot journal | S1, S4 | Operator sidecar refusal; E1 per-request refusal | Pre-start check |
| 6 | SQLite integrity | S1, S3 | Operator `quick_check` only | `integrity_check` via an authorized read-only interface (V-2) |
| 7 | Foreign-key integrity | S1, S3 | None in source | `foreign_key_check` (V-2) |
| 8 | Accepted schema identity | S1, S3, S4 | `accepted_schema()` inside the operator inspection only | A read-only interface (V-2; EI7-CF7-6) |
| 9 | Table, index and trigger structure | S1 | Same as 8 | Same |
| 10 | Deterministic journey identities | S1, S4 | E1 responses; fixed identities in H1 | A procedure-level comparison |
| 11 | Generation disposition | S1 | E1 research (`PROPOSED`) | Same |
| 12 | MODELED issuance | S1 | E1 detail | Same |
| 13 | Recording and declaration authority | S1 | E1 session views | Same |
| 14 | N and W semantics | S1, S4 | E1 at fixed watermarks (as H1 `j02`) | Same |
| 15 | Lifecycle events and state | S1 | E1 detail | Same |
| 16 | No unexpected operational writer | S2, S5 | None | Container and process verification (D05-X, V1) |
| 17 | Stable read-only E1 responses | S4, S5 | Byte-identical fresh E1 (H1 `p04`) | A deployment repetition |
| 18 | Backup image and SHA-256 manifest | S3 | None | Tooling (D05-V, D05-T) |
| 19 | Verified restore procedure | S3, S5 | None | D05-R drill |
| 20 | Explicit recorded sealing result | S2 | None | D05-R record format |

**Fail closed:** any mandatory failure means **DO NOT SEAL. DO NOT SERVE.**

## 4. Decision traceability

### 4.1 EI7E-D05A: database model and content authority

- **Governance.** Register sections 20.2 and 15.6; EI7-CF7-4 (one fixed journey); EI7-EC1 (SYNTHETIC only).
- **Existing implementation (SOURCE FACT).** The operator builds the fixed journey through accepted use cases only. Its synthetic sources read no file, environment or clock.
- **Existing tests (TESTED):**
  - `api:test_ei7g_synthetic_journey_operator.py::test_sj12_a_second_build_records_nothing_new`;
  - `api:test_ei7g_operator_architecture.py::test_ar05_no_sql_writes_and_sqlite_only_for_the_read_only_target_inspection` and `::test_ar06_writes_are_composed_only_from_accepted_use_cases_and_adapters`;
  - `api:test_ei7h_local_integrated_acceptance.py::test_h1_p01_the_operator_process_builds_and_an_independent_process_adds_nothing`.
- **New verification.** No writer exists after sealing (D05-16 below).
- **Outstanding.** The live-writer model is deferred to separate governance.

### 4.2 EI7E-D05B: provisioning authority

- **Governance.** Register sections 20.3 and 20.4; EI7-CF7-2 and CF7-3.
- **Existing implementation (SOURCE FACT).** `northstar_api/equity_operator/target.py`, `lock.py`, `cli.py`.
- **Existing tests (TESTED):**
  - `api:test_ei7g_operator_target_safety.py::test_ts01_an_empty_or_relative_path_is_refused` to `::test_ts23_a_denied_write_at_each_actual_boundary_is_a_target_refusal`;
  - `api:test_ei7g_operator_cross_process.py::test_xp04_a_lock_held_by_another_process_refuses_every_spelling_and_changes_nothing`, `::test_xp05_the_lock_is_scoped_to_one_canonical_database_and_never_reenters`, `::test_xp08_refusals_and_failures_use_stderr_and_the_documented_exit_codes`;
  - `api:test_ei7g_operator_architecture.py::test_ar12_the_futures_lock_and_runtime_are_untouched_and_unimported`.
- **New verification.** D05-V feasibility of the controlled workflow, the image contents (V-4) and the no-network container. Then the D05-X execution record.
- **Outstanding.** The CF7-2 amendment stays **inoperative** until register section 20.4's conditions are met.

### 4.3 EI7E-D05C: identity and permissions

- **Governance.** Register section 20.5; EI7E-D04; EI7-CF5-A, B.
- **Existing implementation (SOURCE FACT).** `northstar_api/equity/settings.py`; the operator's 0600 creation; `deploy/Dockerfile.api` (uid 10001); `deploy/india/compose.equity.staged.yaml` (inactive).
- **Existing tests (TESTED):**
  - `api:test_ei7e_equity_api.py::test_g01_unset_or_blank_is_not_configured` to `::test_g07_a_distinct_futures_file_is_allowed_and_never_required`;
  - `api:test_ei7g_operator_target_safety.py::test_ts10_the_configured_futures_database_is_refused_even_before_it_exists`, `::test_ts11_every_alias_of_the_configured_futures_database_is_refused`, `::test_ts12_the_database_a_configured_equity_reader_serves_is_refused`, `::test_ts13_a_symbolic_link_target_is_refused`;
  - `api:test_ei7e_d1a_india_equity_gateway.py::test_b05_the_container_runs_with_least_privilege` (static configuration only).
- **New verification.** Ownership and mode reconciliation (V-3); unreadable file and read-only filesystem (V-8); mount layout and isolation (V-5, V-6); all on the deployment machine.
- **Outstanding.** Exact paths and the uid and host mapping.

### 4.4 EI7E-D05D: verification and sealing

- **Governance.** Register section 20.6.
- **Existing implementation (SOURCE FACT).** Internal checks only (section 3).
- **Existing tests (TESTED).** The operator inspection tests `test_ts07_a_file_that_is_not_sqlite_is_refused`, `test_ts08_a_foreign_sqlite_database_is_refused`, `test_ts09_a_futures_database_is_refused_by_content`, `test_ts14_an_accepted_but_foreign_equity_database_is_refused`, `test_ts15_one_foreign_row_in_an_operator_database_is_refused`, `test_ts16_a_wal_mode_database_is_refused`, `test_ts17_an_existing_sqlite_sidecar_is_refused_and_left_alone` (all in `api:test_ei7g_operator_target_safety.py`).
- **New verification.** An authorized verification mechanism (D05-V; D05-T if needed); a passing S1 to S4 record.
- **Outstanding.** D05-V is not authorized.

### 4.5 EI7E-D05E: backup, restore and rebuild

- **Governance.** Register section 20.7; ADR-024 section 7 (sequences unique and never reused); EI-6A design section 4.2.
- **Existing implementation.** None for Equity. The Futures precedent is the [Windows SQLite Backup and Isolated Restore Drill](../operations/Indian-Futures-Windows-SQLite-Backup-and-Restore-Drill.md): written, never fully run.
- **Existing tests.** None for an Equity backup or restore. Prefix stability is **TESTED** locally: `api:test_ei7h_local_integrated_acceptance.py::test_h1_n21_a_live_writer_appends_and_every_earlier_watermark_keeps_its_prefix`.
- **New verification.** The backup manifest; an identical-image restore drill; invalid-backup refusal; a rebuild accepted as a new image.
- **Outstanding.** D05-V, D05-T, D05-R, D05-X.

### 4.6 EI7E-D05F: journal and recovery authority

- **Governance.** Register section 20.8; EI7-CF5-C, F, G.
- **Existing implementation (SOURCE FACT).** E1 refuses WAL before opening and reports a hot journal as unavailable without recovering it. The operator refuses sidecars and never recovers them.
- **Existing tests (TESTED):**
  - `infra:test_sqlite_equity_read_only_connection.py::test_r7_a_hot_journal_is_unavailable_and_neither_file_is_touched`, `::test_r7_a_wal_database_is_unavailable_and_no_wal_or_shm_file_is_created`, `::test_r7_the_wal_refusal_happens_before_sqlite_opens_the_file`;
  - `infra:test_sqlite_equity_read_dependency_probe.py::test_h01_a_hot_journal_is_unavailable_and_never_recovered`;
  - `api:test_ei7g_operator_cross_process.py::test_xp07_a_process_that_died_inside_a_commit_is_refused_not_repaired`.
- **New verification.** A discard-and-rebuild procedure enforcing a new empty target (V-1); the post-seal hot-journal response; a pre-start verifier (V-10).
- **Outstanding.** The recovery operator identity and procedure (D05-R, V1).

## 5. Acceptance matrix D05-01 to D05-18

Every row is **PLANNED**; none is VERIFIED. "Blocking" means the row must pass before operational exposure.

**Environments:**
- **L:** local or CI;
- **D:** the deployment machine. The evidence is produced under D05-X, which does not require the D1 activation or V1 acceptance first. V1 later re-verifies it where V1 requires.

| ID | Requirement | Decision | Existing evidence (TESTED, local) | New evidence required | Slice | Env. | Success | Failure | Blocking |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| D05-01 | The correct database is served | D05C, D05D | — | Path and manifest identity; E1 health `READABLE`; journey responses match | D05-X | D | Identity and responses match the sealed manifest | Any mismatch | Yes |
| D05-02 | A wrong or Futures database is refused | D05C | `api:test_ei7e_equity_api.py::test_g06_the_futures_file_under_any_spelling_is_refused`; `api:test_ei7g_operator_target_safety.py::test_ts10_…`, `::test_ts11_…`, `::test_ts12_…` | The deployment mount and isolation check (V-5) | D05-X | L, D | Refused; nothing created or changed | Any acceptance or change | Yes |
| D05-03 | A missing database is handled safely | D05C, D05F | `api:test_ei7e_equity_sqlite_integration.py::test_p02_missing_or_locked_storage_is_retryable_on_every_route`; `infra:test_sqlite_equity_read_only_connection.py::test_r4_a_missing_database_is_unavailable_and_never_created` | Repeat under the deployment mount | D05-X | L, D | 503 retryable; nothing created | A file or directory created; a 200 | Yes |
| D05-04 | Safe initialization into a new empty target | D05B | `api:test_ei7g_operator_target_safety.py::test_ts05_a_valid_absolute_development_path_is_built`; `api:test_ei7g_synthetic_journey_operator.py::test_sj12_a_second_build_records_nothing_new` | The controlled provisioning run; the target absent beforehand (V-1) | D05-V, D05-X | L, D | A complete journey; the rerun adds nothing | Partial build; adopted existing file | Yes |
| D05-05 | An interrupted build is never promoted | D05F | `api:test_ei7g_operator_cross_process.py::test_xp07_…` | Discard-and-rebuild drill into a new target | D05-R, D05-X | L, D | Quarantined; rebuilt; re-verified | In-place repair; promotion | Yes |
| D05-06 | E1 reads without creating or modifying files | D05C, D05F | `api:test_ei7e_equity_sqlite_integration.py::test_p03_no_route_changes_the_database_or_creates_a_file_n17`; `api:test_ei7h_local_integrated_acceptance.py::test_h1_r01_reads_change_no_byte_and_create_no_file` | Repeat with the read-only mount | D05-X | L, D | Manifest unchanged | Any byte or file change | Yes |
| D05-07 | A schema mismatch is refused | D05D | `api:test_ei7g_operator_target_safety.py::test_ts09_…`, `::test_ts14_…`; `infra:test_sqlite_equity_read_only_connection.py::test_r5_a_database_without_the_equity_tables_is_unavailable_and_unchanged` | Accepted-schema identity at S1 and S4 (V-2) | D05-V | L, D | Mismatch: do not seal or serve | Served or sealed | Yes |
| D05-08 | No unauthorized writer exists | D05A, D05C | `api:test_ei7e_d1a_india_equity_gateway.py::test_b07_no_writer_initializer_or_recovery_is_configured` (static) | Process, container and mount inspection after sealing | D05-X | D | Only E1 (read-only) runs against the file | Any writable mount or writer | Yes |
| D05-09 | The backup equals the sealed image | D05E | — | Manifest generation and verification | D05-V, D05-R | D | SHA-256 and checks match | Mismatch | Yes |
| D05-10 | Verified identical-image restore | D05E | — | Restore drill (E1 stopped; verify; restart) | D05-R, D05-X | D | Identical responses after restore | Unverified restart | Yes |
| D05-11 | An invalid backup is refused | D05E | — | Tampered or mismatched image drill | D05-R | L, D | STOP; E1 stays stopped | Restore proceeds | Yes |
| D05-12 | Permission failure is handled safely | D05C | `api:test_ei7g_operator_target_safety.py::test_ts18_a_read_only_existing_database_is_refused`, `::test_ts19_an_unwritable_parent_directory_is_refused`, `::test_ts23_…` (operator side) | E1 unreadable file and read-only filesystem (V-8); the deployment ownership check | D05-T, D05-X | L, D | A typed refusal; nothing written | Silent write or crash | Yes |
| D05-13 | Lock contention is handled safely | D05F | `api:test_ei7e_equity_sqlite_integration.py::test_p02_…`; `infra:test_sqlite_equity_read_only_connection.py::test_r9_a_lock_held_beyond_the_busy_timeout_is_unavailable_and_reads_resume`; `api:test_ei7g_operator_cross_process.py::test_xp04_…` | A live-writer concurrency demonstration is **not mandatory** (sealed model: no writer at serving time). The existing fail-closed evidence must stay green | — | L | 503 retryable; the operator refuses a held lock; nothing served from a locked file | A hang, a write, or data served past a lock | **Fail-closed handling: Yes** (existing tests). Live-writer demonstration: No |
| D05-14 | Domain integrity after restore or rebuild | D05E | `api:test_ei7h_local_integrated_acceptance.py::test_h1_n21_…`, `::test_h1_p04_a_fresh_e1_process_answers_byte_identically` | The identities and N and W views compared with the sealed record; a rebuild accepted as a new image | D05-R, D05-X | D | Identical (restore) or explicitly accepted (rebuild) | Silent rewind or substitution | Yes |
| D05-15 | Deterministic restart | D05F | `api:test_ei7e_equity_sqlite_integration.py::test_x01_a_fresh_process_answers_identically_from_the_setting_alone_n20`; `api:test_ei7h_…::test_h1_p04_…` | Restart with pre-start verification (V-10) | D05-V, D05-X | L, D | Identical responses | Changed responses or unverified start | Yes |
| D05-16 | A code rollback leaves the database untouched | D05E | — | Rollback rehearsal | D05-R, D05-X | D | Database identity unchanged | Any database change | Yes |
| D05-17 | Futures isolation | D05C | `api:test_ei7g_operator_architecture.py::test_ar12_…`; `api:test_ei7e_equity_api.py::test_g02_the_futures_database_is_never_a_fallback` | No Futures volume, setting or lock in the Equity containers; Futures functional (register section 15.4, check 10) | D05-X | L, D | Isolated; Futures unchanged | Shared access | Yes |
| D05-18 | A hot journal is refused, never recovered by E1 | D05F | `infra:test_sqlite_equity_read_only_connection.py::test_r7_a_hot_journal_…`; `infra:test_sqlite_equity_read_dependency_probe.py::test_h01_…` | The post-seal response procedure (stop E1; restore; verify) | D05-R, D05-X | L, D | Fail closed; files untouched | E1 recovery; continued serving | Yes |

**Count:** 18 rows. All **PLANNED**; 0 VERIFIED.

**D05-13 clarification.** The non-blocking part of D05-13 is only the absence of a live-writer concurrency demonstration, which the sealed model does not need. E1's lock handling stays fail-closed:
- a busy or locked database is `DEPENDENCY_UNAVAILABLE`, and nothing is served from it;
- an unexpected lock on the sealed file, which implies a writer that EI7E-D05A forbids, is a verification failure: **DO NOT SERVE** until pre-serve verification (D05-15; EI7E-D05D) passes again.

Unexpected operational lock behaviour never permits serving unverified or inconsistent data.

**D05-10 staged acceptance (amendment, 2026-12-05; [register section 27](Equity-Intraday-V1-EI7-Decision-Register.md#27-staged-d05-10-restore-acceptance-and-d1-sequencing-2026-12-05)).** The D05-10 row above is not rewritten. Its requirements are unchanged and are now owed in two stages:

| Stage | Owed by | Evidence |
| --- | --- | --- |
| **A: restore integrity** | **D05-X** | A fresh, isolated restore named volume; the served volume never overwritten; T1 `verify --full` against the approved manifest; invalid-backup rejection (with D05-11); A5 and A6 evidence; any failure STOPs and nothing invalid is served. No E1 start or volume switch-over |
| **B: restore serving acceptance** | **D1** | The pre-serve gate implemented and validated; E1 configured for the verified restored volume; started only after the gate succeeds; identical API responses against the required reference; the remaining A6 evidence |

- **Acceptance.** D05-10 is accepted **only when both stages pass**; T1 verification alone is insufficient.
- **Deployment environment.** For D05-10, the environment note above ("produced under D05-X") applies to Stage A only.
- **D1 entry.** D05-10 Stage B is a D1 acceptance obligation, not an entry condition of D1. EI7E-D05 is satisfied only after Stage B passes.

## 6. Slices

As recorded in [register section 20.9](Equity-Intraday-V1-EI7-Decision-Register.md#209-slices-and-authorization-gates): D05-G (this package, authorized) → D05-V → D05-T (only if needed) → D05-R → D05-X.

Each after D05-G needs a separate owner authorization. Implementation slices need independent Linux CI with the sibling commits recorded. EI7H-D02 does not apply.

## 7. Non-goals

This plan does not authorize or anticipate:
- real-data ingestion;
- live generation;
- scheduled or ongoing writers;
- broker orders, fills or trading;
- performance claims;
- operational deployment, the D1 activation or V1 acceptance;
- Futures database changes;
- WAL or `immutable=1`;
- E1 recovery;
- automatic schema migration;
- uncontrolled database replacement;
- silent history rewind;
- any write endpoint;
- any change to the G2 operator or to EI7-CF5.

## 8. Related documents

- [EI-7 Decision Register](Equity-Intraday-V1-EI7-Decision-Register.md), sections 14.3, 15.5, 15.6, 17.3 and 20
- [EI-7 Private API and Web Design v1.0](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md), sections 24.9, 25.4, 25.10 and 29
- [EI-7H Local Integrated Engineering Acceptance Record](Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md)
- [ADR-024: Equity Intraday V1 Recommendation Issuance and Lifecycle Architecture](../adr/ADR-024-Equity-Intraday-V1-Recommendation-Issuance-and-Lifecycle-Architecture.md), sections 7 and 14
- [EI-6A Durable Issuance Authority SQLite Storage Design v1.0](../architecture/Equity-Intraday-V1-EI6A-Durable-Issuance-Authority-SQLite-Storage-Design-v1.0.md), sections 4 and 7
- [EI-6C Engineering Acceptance Record](Equity-Intraday-V1-EI6C-Lifecycle-Monitoring-and-Snapshot-Selection-Engineering-Acceptance-Record.md), section 11.2 (L7, L8, L9)
- [Indian Futures: Windows SQLite Backup and Isolated Restore Drill](../operations/Indian-Futures-Windows-SQLite-Backup-and-Restore-Drill.md) (Futures precedent only)
