# Equity Intraday V1 — EI7E-D05 Sealed Synthetic Database Operational Runbook

## Status

| Item | Status |
| --- | --- |
| **Status** | **DRAFT — NOT AUTHORIZED FOR EXECUTION** |
| Purpose | Future operations on the sealed synthetic Equity demonstration database (EI7E-D05A) |
| Slice | D05-R, documentation preparation, authorized by the owner on 2026-12-01 |
| Current owner authorization | **Documentation preparation only** |
| Operational provisioning authorization | **NOT GRANTED** |
| D05-X | **NOT AUTHORIZED** |
| D1 activation | **NOT AUTHORIZED** |
| V1 deployment acceptance | **NOT AUTHORIZED** |
| EI7E-D05 | **NOT SATISFIED** |
| D05-R readiness | **DRAFTED** (section 24). Not approved as executable; not executed |
| OD-7 host-specific templates | *2026-12-05:* **PREPARED — TEMPLATE — NOT EXECUTED** ([section 27](#27-od-7-host-specific-procedures-on-paradox-templates-2026-12-05)). Not reviewed; not validated on PARADOX. OD-7 stays **OPEN**. *2026-12-05, later:* PV-6 operator-reported for `verify --full`; PV-1 to PV-10 reconciled in section 27.10 (none fully demonstrated). OD-7 stays **OPEN**. *2026-12-05, later still:* PV-1 to PV-5 and PV-7 to PV-10 operator-reported PASS at focused or host-only scope; PV-6 **PARTIAL** (section 27.10). OD-7 stays **OPEN**. *2026-12-05, owner readiness:* decision matrix, OD-4 and OD-9 recommendations, template review findings and closure matrix prepared, none decided ([register section 31](../product/Equity-Intraday-V1-EI7-Decision-Register.md#31-od-7-owner-decision-and-closure-readiness-reconciliation-2026-12-05)). OD-7 stays **OPEN**. *2026-12-05, template completion:* P1, S1, manifest placement, Futures snapshot, quarantine and drill 0 templates written; review findings 1 to 4 corrected; **not reviewed, not executed** ([register section 32](../product/Equity-Intraday-V1-EI7-Decision-Register.md#32-od-7-host-template-completion-2026-12-05)). *2026-12-06:* an independent safety review's BLOCKERS 1 to 3 and MAJOR 4 resolved; mock-tested (68 of 68), **not host-verified**. OD-7 stays **OPEN**. *2026-12-06, owner acceptance:* templates **accepted as documentation-ready only**; **OD-7 CLOSED WITH DOCUMENTED LIMITATIONS** ([register section 33](../product/Equity-Intraday-V1-EI7-Decision-Register.md#33-od-7-owner-acceptance-documentation-level-closure-with-limitations-2026-12-06)). Not an operational authorization; templates stay **NOT EXECUTED** |

**Read this first.**
- Nothing in this document has been run. It is not a validated procedure.
- Every command in it is a **TEMPLATE — NOT EXECUTED**. Placeholders in `<ANGLE_BRACKETS>` are not configured values.
- No command, path or step here grants authority. Authority comes only from the owner records listed in section 3, created at the time.
- The EI7-CF7-2 amendment that would let the G2 operator provision this database stays **INOPERATIVE** ([register section 20.4](../product/Equity-Intraday-V1-EI7-Decision-Register.md#204-amendment-of-ei7-cf7-2-inoperative)). This runbook alone does not activate it.

**Governing documents.** Where this runbook and these documents disagree, they win:
- [EI-7 Decision Register, section 20](../product/Equity-Intraday-V1-EI7-Decision-Register.md#20-ei7e-d05-sealed-synthetic-database-decisions-d05a-to-d05f-2026-11-30) (EI7E-D05A to D05F) [section 21](../product/Equity-Intraday-V1-EI7-Decision-Register.md#21-ei7e-d05-progress-record-d05-v-z1-to-z5-d05-t1-and-d05-r-2026-12-01) (D05-V, Z1 to Z5, D05-T1, D05-R), [section 22](../product/Equity-Intraday-V1-EI7-Decision-Register.md#22-ei7e-d05-t1-c-merge-and-ci-evidence-closeout-2026-12-01) (D05-T1 merge and CI evidence), [section 23](../product/Equity-Intraday-V1-EI7-Decision-Register.md#23-ei7e-d05-t2-c-filesystem-reliability-evidence-closeout-2026-12-02) (D05-T2 merge and CI evidence), [section 24](../product/Equity-Intraday-V1-EI7-Decision-Register.md#24-ei7e-d05-h2-x-option-b-storage-evidence-and-z5-host-access-risk-acceptance-2026-12-04) (H2-X Option B storage evidence and the Z5 host-access risk acceptance), [section 25](../product/Equity-Intraday-V1-EI7-Decision-Register.md#25-z5-final-storage-decision-h2-x-evidence-scope-and-option-b-selection-2026-12-04) (Z5 final storage decision: Option B), [section 26](../product/Equity-Intraday-V1-EI7-Decision-Register.md#26-d05-x-named-volume-backup-and-restore-policies-od-2-od-3-od-5-and-backup-destination-2026-12-05) (named-volume backup and restore policies: OD-2, OD-3, OD-5 and the backup destination), [section 27](../product/Equity-Intraday-V1-EI7-Decision-Register.md#27-staged-d05-10-restore-acceptance-and-d1-sequencing-2026-12-05) (staged D05-10 restore acceptance) and [section 28](../product/Equity-Intraday-V1-EI7-Decision-Register.md#28-od-7-host-specific-procedure-preparation-backup-location-and-uid-access-evidence-2026-12-05) (OD-7 preparation: the selected backup location and the UID access evidence) and [section 29](../product/Equity-Intraday-V1-EI7-Decision-Register.md#29-od-7-pv-1-to-pv-10-evidence-reconciliation-and-pv-6-read-only-bind-result-2026-12-05) (OD-7 PV evidence reconciliation and the PV-6 result) and [section 30](../product/Equity-Intraday-V1-EI7-Decision-Register.md#30-od-7-focused-and-host-only-pv-validation-results-2026-12-05) (OD-7 focused and host-only PV results) and [section 31](../product/Equity-Intraday-V1-EI7-Decision-Register.md#31-od-7-owner-decision-and-closure-readiness-reconciliation-2026-12-05) (OD-7 owner decision and closure readiness, proposals only) and [section 32](../product/Equity-Intraday-V1-EI7-Decision-Register.md#32-od-7-host-template-completion-2026-12-05) (OD-7 host template completion) and [section 33](../product/Equity-Intraday-V1-EI7-Decision-Register.md#33-od-7-owner-acceptance-documentation-level-closure-with-limitations-2026-12-06) (OD-7 owner acceptance: documentation-level closure with limitations) and [section 34](../product/Equity-Intraday-V1-EI7-Decision-Register.md#34-od-4-and-od-9-policy-approval-2026-12-06) (OD-4 and OD-9 policy approval, host details pending) and [section 35](../product/Equity-Intraday-V1-EI7-Decision-Register.md#35-od-9-off-host-destination-conditional-onedrive-selection-2026-12-06) (OD-9 off-host destination: conditional OneDrive selection) and [section 36](../product/Equity-Intraday-V1-EI7-Decision-Register.md#36-od-4-and-od-9-conditional-host-path-selection-2026-12-06) (OD-4 and OD-9 conditional host-path selection, not operationally verified) and [section 37](../product/Equity-Intraday-V1-EI7-Decision-Register.md#37-d05-r-executable-review-preparation-d05-r-p1-2026-12-07) (D05-R executable-review preparation: criteria assessment and proposed owner decisions);
- [EI7E-D05 Acceptance Plan](../product/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md): the twenty checks and D05-01 to D05-18, the only authoritative acceptance matrix;
- [EI-7 design section 29](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#29-ei7e-d05-sealed-synthetic-database-architecture-2026-11-30): mechanics and trust boundaries.

## Contents

1. [Scope and non-goals](#1-scope-and-non-goals)
2. [Source facts this runbook relies on](#2-source-facts-this-runbook-relies-on)
3. [Roles and authority](#3-roles-and-authority)
4. [Placeholders and settings](#4-placeholders-and-settings)
5. [Global STOP rules](#5-global-stop-rules)
6. [Stage P0: authorization and environment preflight](#6-stage-p0-authorization-and-environment-preflight)
7. [Stage P1: new-target provisioning (one build)](#7-stage-p1-new-target-provisioning-one-build)
8. [Stage S1: post-build candidate verification](#8-stage-s1-post-build-candidate-verification)
9. [Manifest trust model](#9-manifest-trust-model)
10. [Stage S2: sealing](#10-stage-s2-sealing)
11. [Stage S3: backup](#11-stage-s3-backup)
12. [Stage S3: identical-image restore](#12-stage-s3-identical-image-restore)
13. [Rebuild as a new provisioning event](#13-rebuild-as-a-new-provisioning-event)
14. [Hot journal and interrupted-build handling](#14-hot-journal-and-interrupted-build-handling)
15. [Stage S4: pre-serve verification gate](#15-stage-s4-pre-serve-verification-gate)
16. [Stage S5: serving and monitoring](#16-stage-s5-serving-and-monitoring)
17. [File identity and TOCTOU trust boundary](#17-file-identity-and-toctou-trust-boundary)
18. [Equity and Futures isolation](#18-equity-and-futures-isolation)
19. [Failure and STOP matrix](#19-failure-and-stop-matrix)
20. [Twenty sealing checks: operational traceability](#20-twenty-sealing-checks-operational-traceability)
21. [D05-01 to D05-18: evidence sources](#21-d05-01-to-d05-18-evidence-sources)
22. [D05-T1 Linux CI evidence reconciliation](#22-d05-t1-linux-ci-evidence-reconciliation)
23. [D05-T2 disposition analysis](#23-d05-t2-disposition-analysis)
24. [D05-R readiness and acceptance](#24-d05-r-readiness-and-acceptance)
25. [Dependencies: D05-X, D1 and V1](#25-dependencies-d05-x-d1-and-v1)
26. [Open decisions](#26-open-decisions)
27. [OD-7 host-specific procedures on PARADOX (templates, 2026-12-05)](#27-od-7-host-specific-procedures-on-paradox-templates-2026-12-05)
- [Appendix A: record templates](#appendix-a-record-templates)
- [Appendix B: verifier and operator result reference](#appendix-b-verifier-and-operator-result-reference)
- [Related documents](#related-documents)

## 1. Scope and non-goals

**In scope (as future procedure only):**
- one controlled provisioning of the fixed EI-7G synthetic journey into a new dedicated target;
- offline verification, manifest capture, owner acceptance and sealing;
- backup, identical-image restore, rebuild as new provisioning;
- hot-journal and interrupted-build handling;
- the pre-serve verification contract that D1 will implement;
- the serving checklist.

**Not in scope; not authorized by this document:**
- executing any step;
- the live-writer model (DEFERRED, register section 20.2);
- real-data ingestion, live generation, scheduled or ongoing writers;
- broker orders, fills or trading;
- WAL, `immutable=1`, schema migration, E1 recovery or repair;
- changes to the G2 operator, the T1 verifier, E1, Docker, Compose, Caddy, restart policies or Futures;
- selecting the storage form (Z5, DEFERRED) or any host path; *2026-12-04: the owner selected Z5 Option B, the Docker named volume (register section 25). This runbook still selects no host path or volume name*;
- a signing or key-management system;
- a general inspection CLI. EI7-CF7-6 stays binding under the narrow interpretation the owner approved:
  - T1 is a distinct D05 verification capability, not an EI-7G inspection or diagnostics CLI;
  - it has two fixed commands, no SQL, no row browsing and no repair, migration, write or HTTP surface;
  - it emits a fixed, versioned manifest only for the one profiled synthetic journey;
  - its refusals never carry stored values.

## 2. Source facts this runbook relies on

Read on 2026-12-01. Paths are relative to each repository.

**Revision: D05-T1 is merged** (D05-T1-C reconciliation, 2026-12-01; section 22). This was verified against the GitHub server with `git ls-remote` and the public GitHub REST API:
- **PR #50** was merged on 2026-11-30 at 21:34:07 UTC (2026-12-01, 03:04 IST) by a normal merge commit, **`3399233`**, with parents `a15a631` and `3b4b202`. northstar-api `develop` is `3399233`.
- The trees of `3399233`, the PR head `3b4b202` and the PR test merge `cb3c244` are **identical** (`dfe5613…`). The merge added exactly 13 files and changed no operator, E1, Futures, `deploy/` or CI path.
- The T1 facts below were read at `3b4b202`; by tree identity, they hold for `develop` at `3399233`.
- An earlier D05-R observation that PR #50 was open (`develop` at `a15a631`) was made before the merge and was accurate when made.

| # | Fact | Source |
| --- | --- | --- |
| F1 | Operator command: `northstar-equity-operator journey build --database PATH`; `--database` is required, absolute, never defaulted; no `status`, `--force`, delete, repair or recovery option | api `src/northstar_api/equity_operator/cli.py` (`_parser`); register section 17.4 |
| F2 | A full first build prints `result: BUILT (stages recording new facts: 1,2,3,4,5,6,7,8,9)` and exits 0 | api `equity_operator/cli.py` (`_render`); tests `test_ei7g_synthetic_journey_operator.py::test_sj01_a_fresh_build_runs_all_nine_stages_in_order`, `test_ei7g_operator_cross_process.py::test_xp01_…` |
| F3 | The nine first-build stage outcomes, in order: `APPENDED`, `ISSUED`, `COMMITTED`, `PUBLISHED`, `DECLARED`, `COMMITTED`, `ISSUED`, `DECLARED`, `APPENDED` | api `tests/equity_operator_fixtures.py` (`FIRST_WRITES`); asserted by `test_sj01_…` |
| F4 | A rerun prints `result: ALREADY_BUILT (no stage recorded anything new)` and **also exits 0** | api `equity_operator/cli.py`; `test_sj12_a_second_build_records_nothing_new` |
| F5 | **The operator does not enforce a new target.** It adopts an existing empty file, and a later build **continues an interrupted one** (printing `BUILT` with only the remaining stages) | `test_ei7g_operator_target_safety.py::test_ts06_an_existing_empty_file_is_adopted_as_a_new_database`; `test_sj13_a_build_continues_an_interrupted_one_to_the_same_rows`; `test_xp06_a_process_ended_between_stages_is_continued_by_another`; design section 29.5, V-1 |
| F6 | Operator exit codes: 0 SUCCESS, 1 INTERNAL, 2 INPUT, 3 TARGET (refused before writing), 4 JOURNEY (a stage stopped; earlier stages stay recorded), 5 STATE (lock held, or state the journey did not write) | api `equity_operator/cli.py` (`ExitCode`, `_classify`); `test_xp08_…` |
| F7 | A process that died inside a commit leaves a state the operator refuses, not repairs | `test_xp07_a_process_that_died_inside_a_commit_is_refused_not_repaired` |
| F8 | The operator creates a missing target with `O_EXCL`, mode `0o600`, and keeps the lock file `<db>.equity-operator.lock` (mode `0o600`, never deleted) beside the database | api `equity_operator/target.py`, `lock.py`; design section 29.4 |
| F9 | Verifier command (T1): `northstar-equity-db-verify candidate --database PATH` and `northstar-equity-db-verify verify --database PATH --manifest PATH [--full]`. No other subcommand or option | api `src/northstar_api/equity_db_verify/cli.py`; `test_ei7e_d05_t1_sealed_db_verifier.py::test_a06_…` |
| F10 | `candidate` writes the canonical manifest to **stdout only on success**; it never writes a file. Every run except `--help` ends with one JSON result line on **stderr**: `{"detail":…,"mode":"candidate\|verify\|verify-full\|usage","result":…}` | `equity_db_verify/cli.py`; `test_c01_…`, `test_m07_…`, `test_x01_…` |
| F11 | Exit codes: 0 VERIFIED; 1 INTERNAL_ERROR; 2 USAGE_ERROR; 3 PATH_REFUSED; 4 DATABASE_UNAVAILABLE; 5 NOT_SQLITE_DATABASE; 6 JOURNAL_INVALID; 7 INTEGRITY_INVALID; 8 FOREIGN_KEY_INVALID; 9 SCHEMA_INVALID; 10 DOMAIN_EVIDENCE_INVALID; 11 MANIFEST_INVALID; 12 MANIFEST_MISMATCH; 13 DATABASE_CHANGED. Only 0 is success | `equity_db_verify/outcomes.py`; `test_a04_…` |
| F12 | `candidate` and `verify --full` check: absolute regular non-symlink path; no `-journal`, `-wal`, `-shm`; header magic and bytes 18/19 = 1/1; `journal_mode` = `delete` (read only); full `integrity_check`; `foreign_key_check`; exact accepted schema (tables, indexes, triggers, SQL text); the 14 table row counts; the domain profile `northstar.equity-sealed-journey-profile/1` at recording position N = 3 and every watermark W = 0..3; re-confirmed file identity and SHA-256 at the end | `equity_db_verify/verifier.py`, `storage.py`, `domain.py`, `profile.py` |
| F13 | `verify` (default, pre-serve): manifest decoded strictly and canonical; its schema hash and checked facts must equal the built-in profile; file name, size, SHA-256 and SQLite header must equal the manifest; sidecars, journal mode and accepted schema checked; identity re-confirmed. It does **not** rerun integrity, foreign-key or domain checks | `equity_db_verify/verifier.py` (`verify_approved`) |
| F14 | `verify --full` reruns every candidate check and requires the recomputed manifest to equal the supplied one **byte for byte** | `verify_approved(full=True)`; `test_m06_…`, `test_m09_…` |
| F15 | The manifest records the database **file name only** (`equity.sqlite3`), never a directory. `verify` refuses a different file name (MANIFEST_MISMATCH) | `equity_db_verify/manifest.py`; `test_m04_…` |
| F16 | The manifest carries no approval, timestamp, host or path field; `verify` accepts **any** canonical manifest that matches. It cannot tell an approved manifest from an unapproved one | `manifest.py`; `test_c02_…` |
| F17 | A logically identical rebuild with different bytes verifies as its own candidate but is MANIFEST_MISMATCH against an earlier approved manifest | `test_m09_a_logically_identical_rebuild_with_other_bytes_is_not_the_sealed_image` |
| F18 | T1 opens the database only through the accepted `mode=ro`, `query_only` connection; it never writes, repairs, recovers or changes journal mode | `storage.py`; `test_a02_…`, `test_f06_…`, `test_f08_…` |
| F19 | T1 and E1 read identical domain facts (test-only parity) | `test_ei7e_d05_t1_e1_parity.py` |
| F20 | E1 health (`GET /equity/health`) checks the required table names only; no integrity check, no SHA-256 | design section 29.4; infra `sqlite_equity_read_dependency_probe.py`; EI7-CF5-E |
| F21 | Inactive D1-A overlay: E1 command `northstar-equity-api --host 127.0.0.1 --port 8001`; `NORTHSTAR_EQUITY_SQLITE_PATH=/equity/equity.sqlite3`; the host directory `${NORTHSTAR_EQUITY_SQLITE_HOST_DIR}` bind-mounted **read-only** at `/equity`; read-only root filesystem; `cap_drop: ALL`; healthcheck on `/equity/health`; `restart: unless-stopped` | api `deploy/india/compose.equity.staged.yaml` |
| F22 | Image: user `northstar` uid 10001; `VOLUME ["/data"]`; every console script installed (inference, not verified by an image build) | api `deploy/Dockerfile.api`; design section 29.5, V-4 and V-6 |
| F23 | Rebuilds were byte-identical on one Windows machine (SQLite 3.53.1) only; not established across SQLite versions or environments | D05-T1 report; design section 29.5, V-9 |

## 3. Roles and authority

No role may be merged with another, and no exit code is an approval.

| Role | May | May not |
| --- | --- | --- |
| **Northstar owner** | Approve: the provisioning event; the exact target and environment; the candidate manifest's promotion to approved; the sealing record; restoration of the accepted image; any rebuild or changed content identity; any exceptional recovery; any deployment authorization | Delegate approval to a CLI result |
| **Provisioning authority** (future, one-shot, restricted process or container) | Run exactly one `journey build` into the approved new target, writing only inside it, during that operation | Read or mount Futures data, volumes, settings or credentials; retry; run after sealing |
| **T1 verifier** (`northstar-equity-db-verify`) | Read the database; emit a candidate manifest to stdout; compare against a supplied manifest | Approve a manifest; write a file; provision, migrate, repair or recover |
| **E1 serving process** (`northstar-equity-api`) | Read the sealed database through a read-only mount | Write, repair, recover, replace or initialize it |
| **Recovery authority** (future, separately authorized offline procedure and its operator) | Stop E1; preserve evidence; restore the approved image offline | Recover a journal in place; restore different content without a governance decision |
| **D1/V1 operator** (future, separately authorized) | Implement and run the pre-serve gate and deployment acceptance | Provision or populate a database (register section 15.6) |

**Authority records** (blank templates in [Appendix A](#appendix-a-record-templates)): provisioning authorization (A1), sealing approval (A4), recovery authorization (A6) and any rebuild authorization (A1, again). An owner record is identified by its reference and date; it is never inferred from a log line.

## 4. Placeholders and settings

These are **placeholders, not configured values**. Each is fixed only in the authorization record that uses it.

| Placeholder | Meaning | Constraint |
| --- | --- | --- |
| `<EQUITY_HOST_DIR>` | The dedicated host directory that holds the database | New for each provisioning event; Equity only; no Futures content; maps to `NORTHSTAR_EQUITY_SQLITE_HOST_DIR` in the D1-A overlay (F21) |
| `<EQUITY_DATABASE_PATH>` | `<EQUITY_HOST_DIR>/equity.sqlite3` on the host, or its absolute in-container path | File name **must** be `equity.sqlite3` (F15) |
| `<APPROVED_MANIFEST_PATH>` | The protected location of the approved manifest bytes | Outside `<EQUITY_HOST_DIR>` and outside every backup directory; never writable by E1 |
| `<SEALED_BACKUP_LOCATION>` | Root of the sealed-image backups | Outside `<EQUITY_HOST_DIR>` (register section 20.7; V-7); not mounted into E1. *2026-12-05: selected by the owner: `C:\Local Disk(E)\Codes\Northstar-Equity-Backups`, a local drill destination ([register section 28](../product/Equity-Intraday-V1-EI7-Decision-Register.md#28-od-7-host-specific-procedure-preparation-backup-location-and-uid-access-evidence-2026-12-05); section 27.2)* |
| `<PROVISIONING_CONTAINER_IDENTITY>` | The image reference and digest, container user and mounts of the one-shot provisioning run | Recorded before the run; no Futures mount or setting |
| `<EVIDENCE_DIR>` | Where run records, captured stdout and stderr are kept | Outside `<EQUITY_HOST_DIR>`; never served |
| `<QUARANTINE_LOCATION>` | Where a failed or uncertain target is kept for diagnosis | Never mounted into E1; never promoted |
| `<SERVED_EQUITY_VOLUME>` | *Added 2026-12-05 (Z5 Option B).* The Docker named volume holding the sealed database at its root. Wherever this runbook says `<EQUITY_HOST_DIR>`, read the root of this volume | Equity only; the name is not approved; mounted read-only into E1 (OD-2); never a Futures volume |
| `<RESTORE_EQUITY_VOLUME>` | *Added 2026-12-05 (OD-5).* A fresh named volume for exactly one restore | Created explicitly for that restore, never implicitly by a mount; never the served volume; never mounted into E1 before the switch-over (section 12.1) |

**Named-volume notes (2026-12-05; [register section 26](../product/Equity-Intraday-V1-EI7-Decision-Register.md#26-d05-x-named-volume-backup-and-restore-policies-od-2-od-3-od-5-and-backup-destination-2026-12-05)):**
- **Backup location.** `<SEALED_BACKUP_LOCATION>` is a separate, access-controlled **host** location, with these properties:
  - outside Docker-managed volumes, the Northstar source workspace and Futures resources;
  - preferably on a different physical storage device or destination;
  - never mounted into E1.

  **No path is approved.** The path, access permissions, retention and recovery arrangements are deployment-planning requirements, fixed in the authorization record.

  *Update, 2026-12-05 ([register section 28](../product/Equity-Intraday-V1-EI7-Decision-Register.md#28-od-7-host-specific-procedure-preparation-backup-location-and-uid-access-evidence-2026-12-05)). The text above is not rewritten.*
  - **Selected path.** The owner selected `C:\Local Disk(E)\Codes\Northstar-Equity-Backups`, on drive C:, with a restricted NTFS access control (operator-reported).
  - **Local only.** It is a **local** backup and restore-drill destination, **not** an independent disaster-recovery copy.
  - **Still open.** Retention and recovery arrangements.
- **The staged overlay still bind-mounts a host directory** (F21). Declaring the named volume in the D1 configuration (for example `external: true`) is D1 work and is **NOT AUTHORIZED**.

**Settings.**
- E1 keeps `NORTHSTAR_EQUITY_SQLITE_PATH` (EI7E-D04). `NORTHSTAR_DATABASE` is not changed and is never given to an Equity container.
- The operator takes its target from `--database` only; it refuses a target equal to a configured `NORTHSTAR_DATABASE` or `NORTHSTAR_EQUITY_SQLITE_PATH` (register section 17.3). The provisioning environment must not set either to make that guard active (section 18).

## 5. Global STOP rules

On any of these, **STOP**: do not continue, do not retry, do not seal, do not serve. Record the evidence (Appendix A) and escalate to the owner.

1. Any required authorization record is missing, ambiguous or out of scope.
2. Any prerequisite in section 6 is unresolved.
3. Any command exits non-zero, or its result line is missing or not the expected value.
4. Any output differs from this runbook's expected result.
5. Any unexpected file, sidecar, writer, lock holder or mount.
6. The identity of a target, image, manifest or backup is uncertain.
7. A step would need a capability this runbook does not describe.

**DO NOT SEAL. DO NOT SERVE.** applies to every mandatory failure (register section 20.6). There is no partial success.

## 6. Stage P0: authorization and environment preflight

**Preconditions:** a dated owner provisioning authorization (A1) naming the purpose, target, environment, image and executor; D05-R approved as executable (section 24); D05-X authorized; the EI7-CF7-2 amendment conditions of register section 20.4 all met.

**Actor:** the provisioning authority, observed and recorded; the owner approves the result.

Every item below must be **established and recorded** on the actual deployment host. An item answered by assumption counts as unresolved, and **any unresolved item is a STOP**.

| # | Prerequisite to establish | Why | Source of the question |
| --- | --- | --- | --- |
| E1 | Deployment host OS and filesystem type of the volume holding `<EQUITY_HOST_DIR>` | Rename, permission and lock semantics differ | V-3, V-8; Z5 |
| E2 | Container runtime and its bind, volume and user-namespace behaviour | Ownership and read-only enforcement | V-3, V-6 |
| E3 | Storage form: host bind or named volume | **Z5 is DEFERRED**: needs an owner decision. *2026-12-04: Option B (named volume) preferred; its host-access residual risk accepted; formal selection pending (register section 24). 2026-12-04, later: **decided**: Z5 Option B, the Docker named volume, on PARADOX (register section 25)* | Z5 |
| E4 | The exact host directory, newly created and empty | V-1 | Section 7 |
| E5 | Separation of database, approved manifest, backups, evidence and quarantine locations. *2026-12-05: backup-destination policy approved (section 4 notes); the physical location is still to be selected and recorded. 2026-12-05, later: physical location **selected** (register section 28.2; section 27.2); still recorded in A1* | V-7; register section 20.7 | Section 4 |
| E6 | UID and GID mappings: provisioning identity, file owner, E1 identity (candidate uid 10001). *2026-12-05: OD-3 policy approved: owner and E1 reading identity UID 10001; transitions in section 10.1* | The operator creates mode `0o600` (F8) | Z3; V-3 |
| E7 | Directory traversal permissions on every parent of `<EQUITY_HOST_DIR>` | E1 must reach the file | V-3 |
| E8 | File creation and read permissions for the provisioning identity; read for E1 | Required outcome of register section 20.5 | EI7E-D05C |
| E9 | Read-only serving: E1's mount refuses writes and replacement | Z3: E1 writes are prevented by the mount, not by the UID | Z3; D05-06 |
| E10 | Lock semantics: the operator's `flock`/`msvcrt` lock works across processes on this filesystem | The lock is the only guard against a concurrent build | F8; D05-13 |
| E11 | Mount identity of every mount in the provisioning and E1 containers | No accidental extra mount | V-5 |
| E12 | No Futures mount, volume or setting in either container | EI7-CF5-A; EI7E-D04 | V-5; D05-17 |
| E13 | Container image identity (reference and digest), built from recorded source revisions | Reproducible authority | V-4 |
| E14 | The operator executable is present in that image | Inference only today | V-4 |
| E15 | The verifier executable `northstar-equity-db-verify` is present in that image | T1 must run in the recorded environment | F9 |
| E16 | The expected E1 process identity (command, user) | F21 | D1 |
| E17 | Actual restart behaviour of the chosen runtime and policy | `unless-stopped` today (F21); section 15 | Z4 |
| E18 | The image's anonymous `/data` volume: present or not, and never used for Equity. *2026-12-05: section 27.3 covers `/data` with a tmpfs in every helper that mounts the volume at `/equity` (PV-4)* | INFERENCE V-6 | V-6 |
| E19 | Explicit owner authorization for this exact run (A1) | Register section 20.4, condition 3 | EI7E-D05B |

**Expected result:** a completed preflight record (A1 attachment) with every item established. **Next:** Stage P1. **Owner approval:** the owner accepts the preflight record before P1.

*Clarification, 2026-12-09: stage applicability of E9, E16 and E17* ([register section 38.3](../product/Equity-Intraday-V1-EI7-Decision-Register.md#383-criterion-8-stage-applicability-of-p0-items-e9-e16-and-e17)). The table and the STOP rule above are unchanged.
- **Why these three.** They concern the **serving** E1 process (section 3), which D05-X never starts (section 25).
- **What the clarification does.** The owner's criterion 8 determination fixes what "established and recorded" requires of them at a **D05-X** P0, as below.

| Item | Required at a D05-X P0 | Still required, and where | STOP |
| --- | --- | --- | --- |
| E9 | A recorded statement that E1's serving write refusal is **not established**, and is carried to two places: SL6 to SL8 under D05-X (section 27.6), and runtime write-refusal evidence under D1 and V1 (section 10.1, prerequisite 3; register section 33.4). **This record does not satisfy E9** | SL6 to SL8, mandatory; D1 and V1 | A missing record STOPs P0. A failed SL6 to SL8 is a STOP. E1 may not serve until the D1 and V1 evidence exists |
| E16 | The **expected** serving-process identity (command and user) from the approved configuration (F21), recorded in A1 | Validated against the actual process before serving (section 16; D1) | A missing record STOPs P0. A mismatch before serving is a STOP |
| E17 | A recorded statement that E1's **actual** restart behaviour is **not established**, and is verified under D1 through OD-6 (section 15). D05-X's own helpers run with `--restart no`, which H-2 checks before every start (section 27.3) | D1 (OD-6) | A missing record STOPs P0. E1 may not serve until D1 has verified it |

**What this does not change:**
- **Every other P0 item** (E1 to E8, E10 to E15, E18, E19) must still be established on the host, and any unresolved item is a STOP.
- **E9 and E17 are not satisfied.** They stay **unresolved for serving**, and nothing here authorizes serving.
- **No general bypass.** This applies to these three items only, and only to D05-X's P0.
- **Unchanged:** section 10.1 prerequisite 3, SL6 to SL8, and OD-6.

## 7. Stage P1: new-target provisioning (one build)

This is the procedure that enforces V-1 Option A (owner decision Z2). **The operator is not changed.** Because the operator itself adopts an empty file and continues an interrupted build (F5), the "new empty target" rule is enforced by this procedure, not by the tool.

| Field | Content |
| --- | --- |
| **Preconditions** | P0 complete and accepted; A1 in force; no other process can write `<EQUITY_HOST_DIR>` for the whole stage (exclusive write access) |
| **Actor** | Provisioning authority |
| **Inputs** | `<EQUITY_HOST_DIR>` (new, empty); `<EQUITY_DATABASE_PATH>`; `<PROVISIONING_CONTAINER_IDENTITY>` |
| **Action** | Exactly one `journey build` |
| **Expected result** | Exit 0; the nine `FIRST_WRITES` outcomes in order (F3); the line `result: BUILT (stages recording new facts: 1,2,3,4,5,6,7,8,9)` (F2); directory inventory exactly `equity.sqlite3` and `equity.sqlite3.equity-operator.lock`; no `-journal`, `-wal` or `-shm` |
| **Evidence** | Provisioning execution record (A2): exact arguments, exit code, full stdout and stderr, inventory before and after, image identity |
| **Failure** | Any deviation listed below |
| **STOP** | Any deviation: mark the attempt **FAILED**, quarantine the directory (section 14.1), never retry in it |
| **Next** | Stage S1 |
| **Owner approval** | A1 before; none to proceed to S1 |

**Steps** (requirements; the host-specific commands are an open decision, section 26):
1. **Create a new dedicated directory** for this event only. Record its identity (path, device and inode or the host equivalent, owner, mode).
2. **Restrict it**: only the provisioning identity can write; record ownership and mode.
3. **Prove the target is absent**: the directory is empty, with no database, no partial journey and no unapproved sibling. A shell existence check alone is **not** sufficient: it is only a point-in-time observation (time-of-check/time-of-use). The guarantee comes from steps 1, 2 and the exclusive write access held from step 1 to step 6.
4. **Confirm the runtime identity**: image digest, container user, mounts (only `<EQUITY_HOST_DIR>` writable; no Futures; no network if feasible, register section 20.3).
5. **Run once.** TEMPLATE — NOT EXECUTED:

   ```text
   northstar-equity-operator journey build --database <EQUITY_DATABASE_PATH>
   ```

   - Capture stdout, stderr and the exit status separately into new files under `<EVIDENCE_DIR>`.
   - **No automatic retry.** No wrapper, restart policy or loop may run it again.
6. **Accept only the full first build.** All of the following must hold:
   - exit status 0;
   - the nine stage outcomes equal F3 exactly, in order;
   - the result line is exactly `result: BUILT (stages recording new facts: 1,2,3,4,5,6,7,8,9)`;
   - the directory inventory is exactly the database and its lock file, with no sidecar.

**Rejected outcomes**, each a STOP and a FAILED attempt:

| Observation | Why it is rejected |
| --- | --- |
| `result: ALREADY_BUILT` (exit 0) | The target was not new: a database already existed (F4) |
| `result: BUILT` with fewer than nine stages, for example `…: 6,7,8,9` | An interrupted build was continued (F5) |
| Any non-zero exit (1, 2, 3, 4, 5) | F6; exit 4 leaves earlier stages recorded |
| An adopted empty or partially initialized target | V-1; F5 |
| Unexpected files, sidecars, or an incorrect schema | F12 |
| Uncertain target identity, or an interrupted run | Section 14.1 |

A new attempt needs a **new directory** and the owner's authority for it. **Never retry inside the same directory.**

## 8. Stage S1: post-build candidate verification

| Field | Content |
| --- | --- |
| **Preconditions** | P1 accepted; the provisioning process has exited; no writer can reach the file; target identity unchanged since P1; no sidecar |
| **Actor** | Provisioning authority, running T1 in the recorded image |
| **Inputs** | `<EQUITY_DATABASE_PATH>` |
| **Action** | `candidate`, capture, then self-check with `verify --full` |
| **Expected result** | Exit 0; stderr result line `"result":"VERIFIED"` with `"mode":"candidate"`; the captured bytes then pass `verify --full` against the same database |
| **Evidence** | Verification record (A3): T1 source revision, profile, database SHA-256 and size, candidate manifest SHA-256, both result lines and exit codes |
| **Failure** | Any non-zero exit, or any mismatch |
| **STOP** | DO NOT SEAL. Quarantine per section 14.1 when the database is at fault |
| **Next** | Section 9 (owner acceptance), then S2 |
| **Owner approval** | Not to run; required to promote (section 9) |

**What `candidate` checks** is listed in F12. It covers SQLite file identity, the rollback-journal header, WAL refusal, sidecar and hot-journal refusal, `integrity_check`, `foreign_key_check`, the exact accepted schema, research evidence, generation identity, MODELED issuance, recording position N, watermarks W, declarations, lifecycle replay, row counts and file-change detection.

**Capture** (TEMPLATE — NOT EXECUTED):

```text
northstar-equity-db-verify candidate --database <EQUITY_DATABASE_PATH>
    stdout -> a NEW file <EVIDENCE_DIR>/<run-id>/candidate-manifest.json   (must not already exist)
    stderr -> a NEW file <EVIDENCE_DIR>/<run-id>/candidate-result.txt
    record the exit status
```

**The verifier never saves the manifest** (F10). The capture is the procedure's own write, outside `<EQUITY_HOST_DIR>`.

**A failed command must not leave an approvable artifact.** The verifier writes nothing to stdout on refusal. However, a capture interrupted mid-write, for example by a full disk or a killed process, could leave a truncated file. Therefore:
1. accept the capture only if the exit status is 0 **and** the last stderr line is `{"detail":…,"mode":"candidate","result":"VERIFIED"}`;
2. then prove the captured bytes are complete and canonical (TEMPLATE — NOT EXECUTED):

   ```text
   northstar-equity-db-verify verify --full --database <EQUITY_DATABASE_PATH> --manifest <EVIDENCE_DIR>/<run-id>/candidate-manifest.json
   ```

   It must exit 0 with `"mode":"verify-full","result":"VERIFIED"`. This decodes the file strictly and requires byte equality with a fresh recomputation (F14);
3. record the SHA-256 of the captured manifest bytes. That hash, not the file name, identifies the candidate from here on;
4. any capture that fails 1 or 2 is labelled **FAILED — NOT A MANIFEST** in the record and is never presented for approval.

**Candidate verification success does not authorize serving, sealing or approval** (F16).

## 9. Manifest trust model

Three different things; never conflate them.

| Concept | What it is | What it is not |
| --- | --- | --- |
| **A. Candidate manifest** | The verified observation of one database by T1 (F10, F12) | Proof of approval; T1 cannot approve (F16) |
| **B. Approved sealed-image manifest** | A candidate manifest whose exact bytes the owner accepted in a sealing approval record | A different file format: T1's manifest format is unchanged; **no approval field is added to it** |
| **C. Sealing and authorization record** (A4) | The separate owner record that makes B trusted | Anything the verifier reads |

**The sealing record (A4) is the trust anchor.** It records:
- the approved image: file name, size and SHA-256;
- the manifest identity: the SHA-256 of the exact approved manifest bytes;
- the approving authority, decision reference and decision time;
- the approved content scope (profile `northstar.equity-sealed-journey-profile/1`, SYNTHETIC only);
- the source and build identity (operator and verifier source revisions, image digest);
- the provisioning authorization (A1) and execution record (A2);
- the verification results (A3);
- the storage destination of the approved manifest and of the backup;
- the recovery restrictions (identical image only; section 12).

**Rules:**
- A new candidate manifest **never** replaces an approved manifest silently. Replacing one is a rebuild or a new acceptance (section 13).
- The approved manifest is stored at `<APPROVED_MANIFEST_PATH>`, outside the served directory, where E1 cannot write it.
- **Before any E1 start**, the startup procedure must establish that the manifest it passes to T1 is the approved one: its SHA-256 equals the manifest identity in A4. **T1 does not do this** (F16). How the expected hash reaches the startup gate, and how the manifest's storage is protected, is a D1 design obligation and an **open decision** (section 26, OD-4). No signing or key-management system is assumed. If the environment needs stronger authenticity controls, that is an explicit owner decision, not an assumption of this runbook.

## 10. Stage S2: sealing

| Field | Content |
| --- | --- |
| **Preconditions** | S1 passed; the owner accepted the candidate manifest (A4 drafted with its SHA-256); no active writer; no unresolved journal; stable file identity; approved directory identity; backup and recovery plan completed (sections 11 and 12); correct ownership; a defined read-only transition; the expected inventory |
| **Actor** | Provisioning authority, under the owner's sealing approval |
| **Inputs** | A3, A4, `<EQUITY_HOST_DIR>`, the approved manifest bytes |
| **Action** | Make the directory non-writable; store the approved manifest; finalize A4 |
| **Expected result** | The file and directory can no longer be written by any process; `verify` (pre-serve) exits 0 against the approved manifest |
| **Evidence** | A4 completed; before and after ownership and mode; the `verify` result line |
| **Failure** | Any write path remains; any identity change; `verify` non-zero |
| **STOP** | DO NOT SEAL; DO NOT SERVE |
| **Next** | Stage S3 (backup) |
| **Owner approval** | **Required**: A4 signed off by the owner |

**Sealed state:** no further operational writes; no scheduled writer; no background ingestion; no implicit schema initialization; no automatic migration; no in-place repair; no unapproved file replacement.

**Inventory.** The approved directory inventory is `equity.sqlite3` and `equity.sqlite3.equity-operator.lock`. The lock file may remain (V-7) because it is in the approved inventory. **The database SHA-256 covers `equity.sqlite3` only**, never the lock file; the manifest records the database file alone (F15).

**Read-only transition.** How the directory becomes non-writable (host ownership and mode, a read-only bind, or another control) depends on the host filesystem and runtime (E1, E2, E3). It stays an **open decision** until deployment verification (OD-1, OD-2). Under Z3 the provisioning identity and E1 may share uid 10001, so file permissions alone do not stop E1 from writing; the **read-only mount** does, and the host-side permissions must stop every other writer.

The sealing record is **not** created or approved by this documentation task.

### 10.1 Named-volume ownership and sealing transition (OD-2, OD-3; 2026-12-05)

*Added under the owner's OD-2 and OD-3 policies of 2026-12-05 ([register section 26](../product/Equity-Intraday-V1-EI7-Decision-Register.md#26-d05-x-named-volume-backup-and-restore-policies-od-2-od-3-od-5-and-backup-destination-2026-12-05)).* This section defines the **target** ownership and modes, for the owner's executable review of D05-R. **None of it is verified on PARADOX.**

| Phase | Volume root directory | `equity.sqlite3` | Operator lock file | Who may write |
| --- | --- | --- | --- | --- |
| Pre-seal (P1) | Owner UID 10001; mode `0700` | Created by the operator: owner UID 10001, mode `0600` (F8) | Owner UID 10001, mode `0600` (F8) | The one provisioning run only |
| Sealing transition (S2) | `0700` to `0500` | `0600` to `0400` | Unchanged; stays in the approved inventory (V-7) | The sealing step only, as UID 10001 |
| Post-seal (S3 onward) | Owner UID 10001; `0500` | Owner UID 10001; `0400` | Unchanged | Nobody. E1 mounts the volume **read-only** |

**Rules:**
- **No privilege.** The transition is made by UID 10001 changing the modes of the files it owns. It needs no privileged container and no added capability (OD-3).
- **What the controls cover.** E1's identity and the owner are the same (UID 10001), so permission bits alone do not stop a UID 10001 process holding a writable mount from restoring write bits. The controls are:
  - E1's read-only mount (OD-2);
  - after sealing, no writable mount of the served volume, except by a separately authorized recovery step and never while E1 serves.

  Docker administrators remain the residual risk accepted under Z5 ([register section 24.3](../product/Equity-Intraday-V1-EI7-Decision-Register.md#243-owner-decision-host-access-residual-risk-2026-12-04)).
- **No new files.** A `0500` directory refuses new files, such as a journal. E1's behaviour against a non-writable directory is covered locally by D05-T2 (section 23).
- **Evidence.** Ownership and modes before and after the transition are recorded in A4 ("Read-only transition evidence").

**Pending prerequisites (OD-7; each unresolved item is a STOP, section 5):**
1. The mechanism that makes a fresh volume's root owned by UID 10001 **without** a privileged container or a permission bypass. H2-B v2 reported named-volume ownership PASS ([register section 24.2](../product/Equity-Intraday-V1-EI7-Decision-Register.md#242-what-was-run-operator-reported-host-evidence)), but the mechanism is not recorded in governance.
2. The reviewed command sequence for the transition.
3. Verification on PARADOX that the resulting modes and the read-only mount refuse every write by E1.

*Update, 2026-12-05.* Templates for prerequisites 1 and 2 are prepared in [section 27.4](#274-named-volume-initialization-nv1-to-nv8) (initialization) and [section 27.6](#276-sealing-transition-od-2-od-3-sl1-to-sl9) (sealing). They are **TEMPLATE — NOT EXECUTED** and depend on PV-1 to PV-5. Prerequisite 3 is unchanged.

*Update, 2026-12-06 (owner acceptance; [register section 33](../product/Equity-Intraday-V1-EI7-Decision-Register.md#33-od-7-owner-acceptance-documentation-level-closure-with-limitations-2026-12-06)).*
- **Prerequisites 1 and 2:** met at documentation level. The templates are accepted as documentation-ready, and PV-3 is accepted within its focused scope.
- **Prerequisite 3 is not met at runtime.** It is carried as a mandatory, STOP-gated obligation: SL6 to SL8 under D05-X, and E1 against the sealed volume under D1 and V1. Until then it stays a STOP condition (section 5).

## 11. Stage S3: backup

Valid only for an **already sealed and quiescent** database (register section 20.7). This is a byte copy of a file that no process writes. It is **not** an online SQLite backup of a live-writer database; that model is DEFERRED and not authorized here.

| Field | Content |
| --- | --- |
| **Preconditions** | A4 approved; no writer; no sidecar; the source's identity matches the approved manifest (`verify` exits 0); an authorized destination under `<SEALED_BACKUP_LOCATION>`; correct permissions; no Futures crossover |
| **Actor** | Provisioning or recovery authority, as authorized |
| **Inputs** | `<EQUITY_DATABASE_PATH>`, `<APPROVED_MANIFEST_PATH>`, `<SEALED_BACKUP_LOCATION>` |
| **Action** | Verify the source; copy into a new backup directory; verify the copy |
| **Expected result** | `verify --full` exits 0 on the copy against the **approved** manifest; equal size and SHA-256 |
| **Evidence** | Backup record (A5) |
| **Failure** | Any mismatch, interruption or non-zero exit |
| **STOP** | The backup is **FAILED**, never marked complete |
| **Next** | Restore drill (section 12) |
| **Owner approval** | Per A4 scope; a new destination needs owner approval |

**Requirements:**
1. **Source verification.** `verify --database <EQUITY_DATABASE_PATH> --manifest <APPROVED_MANIFEST_PATH>` exits 0 immediately before the copy.
2. **Destination.** A **new** directory `<SEALED_BACKUP_LOCATION>/<backup-id>/`, outside `<EQUITY_HOST_DIR>`, never mounted into E1, empty before the copy.
3. **The copy keeps the file name `equity.sqlite3`** (F15). Copy the database file only, never the lock file, never into the served directory.
4. **Consistency.** The copy is consistent because nothing writes the source. The source must still pass `verify` after the copy, with the same SHA-256.
5. **Verification of the copy.** TEMPLATE — NOT EXECUTED:

   ```text
   northstar-equity-db-verify verify --full --database <SEALED_BACKUP_LOCATION>/<backup-id>/equity.sqlite3 --manifest <APPROVED_MANIFEST_PATH>
   ```

   Exit 0 required. This also compares size, SHA-256 and header with the approved manifest.
6. **Manifest association.** The backup record names the approved manifest by its SHA-256. **The approved manifest is never replaced by one generated from the backup copy.** A `candidate` run on a backup is diagnostic only.
7. **Provenance.** Record the source and destination identities, the copy method and the actor.
8. **Failure.** An interrupted or mismatched copy is labelled FAILED and left for diagnosis; it is never used for a restore.

### 11.1 Named-volume backup (Z5 Option B; D05-09; 2026-12-05)

*Added under the owner's backup-destination, OD-2 and OD-3 policies of 2026-12-05 (register section 26). TEMPLATE — NOT EXECUTED.* Requirements 1 to 8 above still apply. The source checks here use `verify --full`, which includes everything requirement 1's `verify` checks.

**Locations:**
- **Source:** `<SERVED_EQUITY_VOLUME>`, sealed (section 10.1).
- **Destination:** a new, empty `<SEALED_BACKUP_LOCATION>/<backup-id>/` at the approved host backup location (section 4 notes).

**The copy helper: required properties.** The copy is made by a one-shot, disposable helper container. **No Docker command template is given**, because a complete and safe command cannot be defined until the prerequisites below are met (OD-7). The helper must:
- **Image:** run the recorded image by its full image ID (E13), never pulling it.
- **Confinement:** run as **UID 10001** (OD-3), with:
  - no privileged mode and no added capability;
  - all capabilities dropped and `no-new-privileges`;
  - a read-only root filesystem and no network.
- **Mounts, exactly:**
  - the source volume, **read-only**;
  - the approved manifest, read-only;
  - the new backup directory, the only writable mount;
  - nothing else: no Futures volume, setting or credential (E12), and no anonymous volume for the image's `VOLUME ["/data"]` (F22, E18).
- **Content:** copy `equity.sqlite3` only, byte for byte.
  - Never the operator lock file (`equity.sqlite3.equity-operator.lock`).
  - Never a `-journal`, `-wal` or `-shm` sidecar. The source verification refuses sidecars (T1 exit 6).
- **Checked before start:** its actual mounts must equal the required map; otherwise the unstarted helper is removed and the procedure STOPs.
- **Docker resources:** never create or delete a Docker volume. Remove only the helper this run created, identified by name and labels.

**Prerequisites before any command sequence is written (OD-7; each unresolved item is a STOP, section 5):**
1. **No implicit volume creation.** Mounting a named volume by name creates it if it is missing. The source volume's existence and identity (name, creation time, labels) must be established before the helper is created, and re-checked after creation and before start. Any difference is a STOP.
2. **Copy capability.** The byte-copy tool inside the recorded image is confirmed present and its behaviour verified, as E14 and E15 require for the operator and T1.
3. **Host-location semantics.** It is verified how Docker Desktop writes to the approved host location as UID 10001, and what host-side access control results.
4. **Anonymous volume.** The helper covers `/data` explicitly, so Docker creates no anonymous volume.
5. **Mount verification and owned cleanup.** The mount inspection before start and the removal of only the run's own helper are defined and reviewed.

*Update, 2026-12-05.* Command templates now exist in [section 27.7](#277-d05-09-named-volume-backup-b1-to-b7), so "No Docker command template is given" above no longer describes the document. They stay **TEMPLATE — NOT EXECUTED**. The prerequisites stand as follows:
- **1:** addressed by NV3 to NV5 and the anchor re-checks.
- **2:** INFERRED (PV-2).
- **3:** the UID access test is operator-reported; T1 through the bind mount is PV-6.
- **4:** tmpfs at `/data` (PV-4).
- **5:** H-2 and H-4 are defined, not reviewed.

**Sequence.** Each step is a STOP on failure; the evidence goes into A5.

| # | Step | Requirement | A5 field |
| --- | --- | --- | --- |
| B1 | Authorization and preconditions | A4 approved; no writer; the destination path approved in the authorization record; a new, empty `<backup-id>` | Approved image reference; backup identity and location |
| B2 | Full source verification before the copy | `verify --full` on the source against the approved manifest exits 0 | Source `verify` result before the copy |
| B3 | Copy | The helper as specified; `equity.sqlite3` only | Backup identity and location; source named-volume identity; copy helper identity |
| B4 | Verification of the copy | `verify --full` on the copy, mounted read-only, against the approved manifest exits 0 | `verify --full` on the copy |
| B5 | Full source verification after the copy | `verify --full` on the source exits 0 again, with the same SHA-256 | Source `verify` result after the copy |
| B6 | Inventory and identity | The destination holds exactly `equity.sqlite3`; its size and SHA-256 equal A4 | Size and SHA-256: source; copy |
| B7 | Record | A5 completed: COMPLETE only if B1 to B6 passed; otherwise FAILED (requirement 8) | Outcome |

T1 commands, run in a helper with the properties above (existing CLI, F9). TEMPLATE — NOT EXECUTED:

```text
# B2 and B5: the source volume, mounted read-only at <SOURCE_MOUNT>
northstar-equity-db-verify verify --full --database <SOURCE_MOUNT>/equity.sqlite3 --manifest <MANIFEST_MOUNT>/<APPROVED_MANIFEST_FILE>
# B4: the copy, mounted read-only at <BACKUP_MOUNT> after the copy helper has exited
northstar-equity-db-verify verify --full --database <BACKUP_MOUNT>/equity.sqlite3 --manifest <MANIFEST_MOUNT>/<APPROVED_MANIFEST_FILE>
#   exit 0 -> continue; any other exit -> STOP (the backup is FAILED)
```

Both paths are absolute in-container paths; the database file name must be `equity.sqlite3` (F15).

## 12. Stage S3: identical-image restore

Restores **only the approved sealed image**. Restoring different or older content needs a separate governance decision (register section 20.7). A file copy is not, by itself, a successful restoration.

**Mandatory sequence** (each step a STOP on failure):

| # | Step | Requirement |
| --- | --- | --- |
| R1 | Recovery authorization | A6, naming the reason, the approved image (A4) and the backup (A5) |
| R2 | Stop E1 | Confirm the E1 process has exited |
| R3 | Prevent writes and automatic starts | Disable every restart path (restart policy, supervisors) for the duration |
| R4 | Preserve evidence | Keep the current directory as found (including any journal) for diagnosis; never delete a journal as a repair |
| R5 | Identify the approved image | From A4: file name, size, SHA-256 |
| R6 | Locate the approved manifest | `<APPROVED_MANIFEST_PATH>`; its SHA-256 equals A4's manifest identity |
| R7 | Verify the backup | `verify --full` on the backup copy against the approved manifest exits 0 |
| R8 | Verify the destination | A **new** restore directory, absent before, on the intended storage |
| R9 | Verify ownership, mounts and permissions | As in P0 (E6 to E12) |
| R10 | Restore offline | Copy into the new restore directory as `equity.sqlite3`, through the approved mechanism only |
| R11 | Verify the restored bytes and schema | Size and SHA-256 equal A4 |
| R12 | Full T1 verification | `verify --full --database <restored path> --manifest <APPROVED_MANIFEST_PATH>` exits 0 |
| R13 | Recording authority and domain identity | Covered by R12 (profile, N = 3, W = 0..3, lifecycle replay); also compare with the sealing record |
| R14 | The correct manifest stays authoritative | No new manifest is introduced |
| R15 | Recovery record | A6 completed |
| R16 | Permit E1 start only through the pre-serve gate | Section 15 |

**If any step fails: DO NOT SERVE. E1 stays stopped** (register section 20.7).

**Interrupted restore.** E1 must never see a partially restored image. This runbook therefore restores into a **new directory** and verifies it completely before anything points E1 at it. It does **not** overwrite the served file in place, and it claims no atomic replacement across filesystems. Switching E1 to the verified directory, for example by changing the host directory given to the read-only mount, is a configuration change under D1 authority and needs the host's rename and mount semantics to be verified first (**open decision OD-5**). An interrupted restore leaves its incomplete directory unused and recorded as FAILED.

**Inventory after restore.** The restored directory holds `equity.sqlite3` only; the operator lock file is not part of the image and is not restored. The sealing record states both approved inventories.

### 12.1 Named-volume restore (Z5 Option B; OD-5; D05-10; 2026-12-05)

*Added under the owner's OD-5, OD-2 and OD-3 policies of 2026-12-05 (register section 26). TEMPLATE — NOT EXECUTED.* R1 to R16 apply unchanged; this table maps them to named volumes. **OD-5 policy:** restore into a fresh, isolated named volume; never overwrite the served volume; switch E1 only through the approved D1 configuration and the pre-serve gate. **No switch-over is authorized.**

| Step | Named-volume requirement |
| --- | --- |
| R2, R3 | E1 stopped and every restart path disabled (unchanged) |
| R4 | `<SERVED_EQUITY_VOLUME>` stays exactly as found. The restore never mounts it writable, overwrites it or deletes it |
| R7 | `verify --full` on the backup copy, with the host backup location mounted read-only, against the approved manifest exits 0 (section 11.1 template, B4) |
| R8 | A fresh, isolated `<RESTORE_EQUITY_VOLUME>`, with these properties: created **explicitly** for this restore under the A6 authorization, never implicitly by a mount; absent beforehand; labelled with the A6 reference; holding nothing else |
| R9 | OD-3: the restore helper runs as UID 10001, with the properties of section 11.1, except that the backup location is mounted read-only and the restore volume is the only writable mount. The volume root and file are owned by UID 10001 (section 10.1, pre-seal) |
| R10 | Copy `equity.sqlite3` only, byte for byte, into the restore volume. Then apply the post-seal modes of section 10.1 and record them |
| R11, R12 | Size and SHA-256 equal A4. `verify --full` on the restore volume, mounted read-only, against the approved manifest exits 0 |
| R14 | No new manifest is created; the approved manifest stays authoritative |
| R16 | **Switch-over (OD-5).** E1 may be pointed at the verified restore volume only through the approved D1 configuration and the pre-serve gate. **Not authorized**; see section 12.2. *2026-12-05: R16 belongs to D05-10 Stage B (D1); R1 to R15 are Stage A (D05-X)* |

**Failure.** If any step fails, **E1 stays stopped**. The restore volume is labelled FAILED, kept for diagnosis and never mounted into E1. Removing it needs its own authorization, and applies only to a volume this procedure created and recorded.

**Pending prerequisites (OD-7).**
- Prerequisites 1 to 5 of section 11.1 apply.
- The reviewed method for creating `<RESTORE_EQUITY_VOLUME>` explicitly, with labels.
- Prerequisite 1 of section 10.1: UID 10001 ownership of a fresh volume root without privilege.

*Update, 2026-12-05.* Stage A templates: [section 27.8](#278-d05-10-stage-a-isolated-restore-r1-to-r15). **TEMPLATE — NOT EXECUTED.** Docker volume labels cannot be changed after creation, so a FAILED restore volume is recorded as FAILED in A6, not by a label.

### 12.2 D05-10 completion and the D1 pre-serve gate (unresolved)

- **Requirement.** D05-10 ([acceptance plan, section 5](../product/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md#5-acceptance-matrix-d05-01-to-d05-18)) requires a restored, verified image (R1 to R15). Then an E1 restart **through the pre-serve gate** (R16), and **identical API responses**, compared with the sealing record (D05-10, D05-14).
- **The gate.** It is D1's to integrate (Z4; OD-4; OD-6). It is **NOT IMPLEMENTED** (section 15), and D1 is **NOT AUTHORIZED**.
- **Verification alone is not completion.** A restore volume that passes R12 completes only the file verification. **D05-10 is not complete** until identical responses after a gated restart are demonstrated.
- **The conflict.** D05-X does not require D1 (section 25), yet D05-10 cannot be completed without the D1 gate. This needs a **separate governance resolution** ([register section 26.3](../product/Equity-Intraday-V1-EI7-Decision-Register.md#263-unresolved-d05-10-and-d1-sequencing-dependency)). No interim bypass is chosen: E1 is never started on a restored volume outside the gate.

> **Update, 2026-12-05: the conflict is resolved by staged acceptance** ([register section 27](../product/Equity-Intraday-V1-EI7-Decision-Register.md#27-staged-d05-10-restore-acceptance-and-d1-sequencing-2026-12-05)). The text above is not rewritten.
>
> | Stage | Owed by | Covers |
> | --- | --- | --- |
> | **A: restore integrity** | **D05-X** | Section 12.1, steps R1 to R15. A fresh restore volume; the served volume untouched; `verify --full` exits 0; invalid-backup rejection (section 12.3); A5 and A6 evidence; failures STOP. **No E1 start and no switch-over** |
> | **B: restore serving acceptance** | **D1** | R16 and the remainder. The pre-serve gate implemented and validated (section 15); E1 configured for the verified restore volume and started only after the gate succeeds; identical API responses against the required reference; the remaining A6 evidence |
>
> - **Acceptance.** D05-10 is accepted only when **both** stages pass.
> - **D1 entry.** D1's entry needs Stage A, not Stage B.
> - **Unchanged.** E1 is never started on a restored volume outside the gate, and no stage bypasses a security or integrity requirement.

### 12.3 Invalid-backup rejection drills (D05-11; 2026-12-05)

**Local implementation evidence.** TESTED, local and CI only; **not** deployment evidence. The tests are in `northstar-api/tests/test_ei7e_d05_t1_sealed_db_verifier.py`:

| Test | Shows |
| --- | --- |
| `test_m05_one_changed_byte_is_a_different_image` | One changed byte: the pre-serve `verify` exits 12, MANIFEST_MISMATCH (SHA-256) |
| `test_m04_a_database_differing_from_the_manifest_is_a_mismatch` | A size, SHA-256, header or file-name difference from the manifest: exit 12 in both modes |
| `test_m09_a_logically_identical_rebuild_with_other_bytes_is_not_the_sealed_image` | A rebuild with the same rows but other bytes: exit 12 in both modes |
| `test_m02_…`, `test_m03_…` | A missing, malformed, unsupported or foreign manifest: exit 11, MANIFEST_INVALID |
| `test_s01_a_damaged_page_fails_integrity` | A damaged page: exit 7, INTEGRITY_INVALID |

**Exit codes under `--full`.** `verify --full` reruns every candidate check **before** comparing manifests (`verify_approved`). A tampered byte can therefore be refused as 7 to 10 before it reaches 12. **Only exit 0 is success** (F11). Every other exit is a refusal and a STOP.

**Deployment drills.** These are part of D05-X, which is **NOT AUTHORIZED**; there are no results yet.
- **Drill copies.** A drill uses a separately authorized **drill copy**, with these properties:
  - made from a COMPLETE backup (A5) into a new drill directory at the backup location;
  - labelled DRILL;
  - never the A5 backup itself, never the served volume, never mounted into E1.
- **Sequence.** Each drill follows R1 to R7 and must stop at R7.
- **Tools.** The tool used to alter a drill copy is pending (OD-7). It may operate on the drill copy only.

| Drill | Action on the drill copy | Expected T1 result | Pass condition |
| --- | --- | --- | --- |
| 1. One-byte tamper | Change exactly one byte | `verify`: exit 12 (as `m05`). `verify --full`: non-zero (12, or 7 to 10 depending on the byte) | The restore stops at R7. No restore volume is populated or switched. E1 stays stopped. No manifest is created |
| 2. Mismatched size | Truncate or extend the copy | `verify`: exit 12 (size differs, as `m04`). `verify --full`: non-zero | As drill 1 |
| 3. Mismatched file name | The copy is named other than `equity.sqlite3` | Exit 12 in both modes (F15, as `m04`) | As drill 1 |

**Mismatched image.** A different but valid image, such as a rebuild, cannot be produced on PARADOX without a new provisioning event (section 13). Its refusal therefore rests on the local evidence of `m09` and `m04`.

**Rule.** An invalid backup is never restored to service: a refused R7 or R12 leaves E1 stopped (register section 20.7).

**Evidence.** Each drill's result line, exit status and pass condition go into A6, under "Failure conditions met".

*Update, 2026-12-05.* Templates and T1 behaviour confirmed from source are in [section 27.9](#279-d05-11-invalid-backup-rejection-drills). Plain `verify`'s exit 12 in drills 1 and 2 holds only if the change leaves the 100-byte SQLite header intact. A header change can give 5 or 6, and a file shorter than 100 bytes gives 5.

## 13. Rebuild as a new provisioning event

**A rebuilt database is a new image, even when the domain evidence appears identical** (register section 20.7). It is never a restore.

Required sequence:
1. new owner authorization (A1);
2. a new dedicated target directory;
3. a new controlled G2 build (section 7);
4. full T1 verification (section 8);
5. a new candidate manifest, with a new manifest identity;
6. new owner acceptance;
7. a new sealing record (A4);
8. a new backup (section 11);
9. a separate owner authorization to replace the previously accepted image.

**Never accept a rebuild merely because** the same issuance ID appears, N and W look identical, the HTTP responses match, the schema matches, or the build reports success. A rebuild may differ byte for byte across SQLite versions or environments (F23), and T1 refuses it against the earlier manifest (F17). **The previously accepted image is never silently replaced.**

## 14. Hot journal and interrupted-build handling

Policy: register section 20.8 (EI7E-D05F).

### 14.1 Interrupted or uncertain build (before sealing)

1. Stop the provisioning process; confirm it has exited.
2. Do **not** promote the partial image.
3. Preserve the diagnostic evidence: stdout, stderr, exit status, directory inventory, any sidecar as found.
4. Quarantine the directory: move it out of any served or backup path, or record it as quarantined in place, by an approved, non-destructive procedure. Never mount it into E1.
5. Do **not** resume the build. The operator would continue it (F5); that is exactly what is forbidden.
6. Do **not** delete journal files as a repair.
7. Start a separately authorized fresh build in a **new** directory (section 7).

### 14.2 Hot journal after sealing

An unexpected journal beside a sealed database is an **operational integrity incident**.
1. Stop or prevent E1 serving. E1 already refuses a hot journal per request and never recovers it (EI7-CF5-G); the pre-serve gate refuses it as JOURNAL_INVALID (exit 6).
2. Never let E1, or anything else, recover the journal.
3. Preserve the diagnostic evidence.
4. Do not change the journal mode. Do not delete the journal in place.
5. Determine the affected database identity, and investigate why a supposedly sealed image has a journal: it implies a writer that EI7E-D05A forbids.
6. Restore the already approved image only through section 12.
7. Verify fully before restarting (section 15).

**A journal's disappearance alone does not establish database integrity.**

## 15. Stage S4: pre-serve verification gate

Owner decision **Z4**: every E1 start, including every restart, must first verify the exact sealed database against its independently approved manifest. A failure must prevent E1 from starting. **T1 provides the verifier and its pre-serve mode; D1 owns the integration** into the container start command. **This requirement is NOT IMPLEMENTED.**

**Intended sequence:** verify the exact approved image, then execute E1 only on success.

Command concept, confirmed against F9 and F13 (TEMPLATE — NOT EXECUTED):

```text
northstar-equity-db-verify verify --database /equity/equity.sqlite3 --manifest <in-container path of the approved manifest>
    exit 0 -> start northstar-equity-api
    any other exit -> do not start E1; keep the result line
```

**The deployed gate must require:**
- an independently approved manifest, whose bytes match A4's manifest identity (section 9; OD-4);
- a valid database path, and a file identity matching the approved image;
- a SHA-256 match, the accepted SQLite header, no forbidden sidecars and the expected schema identity (F13);
- a non-zero verifier exit to stop E1;
- no automatic fallback and no manifest regeneration;
- no E1 execution on refusal;
- to run on **every** start and restart.

**E1's health check is not a gate.** It checks table names only (F20).

**Restart-policy risk.** The inactive overlay uses `restart: unless-stopped` and a health check on `/equity/health` (F21). Two consequences D1 must address:
- **today**, nothing verifies the database before E1 starts or restarts;
- once a verify-then-exec wrapper exists, a persistent verification failure under `unless-stopped` would restart in a loop. Z4 requires avoiding uncontrolled restart loops.

The restart policy, the failure exit behaviour and operator alerting are **D1 decisions** (OD-6). This document changes neither Compose, the restart policy nor E1 startup.

## 16. Stage S5: serving and monitoring

**Read-only serving checklist** (future; D05-X and V1 evidence):
- [ ] the exact approved database (A4 identity) is the one mounted;
- [ ] the approved manifest is available at its protected location;
- [ ] the pre-start verifier exited 0 on this start (A7);
- [ ] the Equity directory mount is read-only;
- [ ] E1's process identity is as recorded (E16);
- [ ] no Futures mount and no Futures configuration in the Equity container;
- [ ] no unexpected writer;
- [ ] E1's binding and private-access controls are as D1 approved;
- [ ] reads change no byte and create no file (D05-06);
- [ ] the synthetic journey responses are as expected;
- [ ] historical N and W views are stable;
- [ ] failure classifications are correct;
- [ ] a restart is verified again before serving;
- [ ] no database or sidecar mutation.

**What `GET /equity/health` establishes:** the configured file is readable and has the required tables. **What it does not:** integrity, schema identity, SHA-256, domain evidence or the absence of a writer (F20; EI7-CF5-E). A healthy endpoint never proves database integrity.

**STOP conditions while serving** (stop E1; follow section 12 or 14):

| Condition | First signal |
| --- | --- |
| Schema mismatch | Gate exit 9; E1 refusal |
| SHA-256 mismatch | Gate exit 12 |
| Missing approved manifest | Gate exit 11 |
| Permission failure | Gate exit 3 or 4; E1 `DEPENDENCY_UNAVAILABLE` |
| Unexpected journal | Gate exit 6; E1 `DEPENDENCY_UNAVAILABLE` |
| Unexpected writer | Process or mount inspection; changed SHA-256 |
| Lock contention | E1 `DEPENDENCY_UNAVAILABLE`; implies a forbidden writer (D05-13) |
| Wrong database | Gate exit 9, 10 or 12 |
| Corruption | Gate `--full` exit 7; E1 `PERSISTED_AUTHORITY_INVALID` |
| Unverified restoration | No A6 or A7 record |
| Divergent domain evidence | `--full` exit 10 |
| Invalid lifecycle history | `--full` exit 10; E1 `LIFECYCLE_HISTORY_INVALID` |

Gateway and deployment testing stay in D1 and V1.

## 17. File identity and TOCTOU trust boundary

T1 pins a read-only descriptor, compares device, inode, size and modification time, rechecks sidecars and recomputes the SHA-256 at the end of each run. A change detected during a run is DATABASE_CHANGED (exit 13). However:
- the SQLite readers still reopen the database **by path**; a swap-and-restore inside the read window is narrowed, not eliminated;
- verification is **not** an atomic transaction over filesystem identity and every domain query;
- nothing in T1 protects the file **after** a run ends;
- a hard-linked alias shares the inode and verifies as the same file.

**T1 is not immune to every path-replacement attack.** The operating assumptions it cannot guarantee are enforced by this runbook:
1. a restricted provisioning process during creation (section 7);
2. no unauthorized concurrent writer (sections 10 and 16);
3. stable filesystem identity during verification;
4. protected sealed-image storage (section 10);
5. a read-only mount during serving (E9);
6. the approved manifest stored separately and protected (section 9);
7. explicit offline authority for any replacement (section 12).

Any unexpected replacement or modification is a **STOP**.

## 18. Equity and Futures isolation

Equity and Futures share **none** of: the database file; the operational database directory; database settings; the backup destination; the lock authority; the provisioning target; any write-access volume.

**The same container uid is not isolation.** The controls are:
- distinct mounts (E11, E12);
- a controlled environment with no Futures setting;
- schema-family verification: T1 refuses a Futures database as SCHEMA_INVALID (`test_s05_…`);
- the sealed-image identity (A4);
- no Futures path exposed unnecessarily;
- tests for accidental crossover (D05-02, D05-17).

`NORTHSTAR_EQUITY_SQLITE_PATH` is retained; `NORTHSTAR_DATABASE` is not changed. **Do not expose Futures storage** merely to make an environment-variable guard active (V-5). No Futures behaviour is modified by anything in this runbook.

## 19. Failure and STOP matrix

Legend: **New auth** = whether a new owner authorization is required to proceed; **E1** = whether E1 may serve. Operator exit codes are F6; T1 exit codes are F11.

| # | Scenario | Detection point | Expected outcome | STOP action | Evidence | New auth | Recovery route | E1 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Invalid path | P1, S1, S4 | Operator 3 (TARGET); T1 3 PATH_REFUSED | Stop; correct the authorized path | Result lines | If the path changes: yes | Re-run the stage with the authorized path | No |
| 2 | Missing target (database absent where expected) | S1, S4 | T1 3 PATH_REFUSED; E1 `DEPENDENCY_UNAVAILABLE` | Stop | Inventory | Yes for any restore | Section 12 | No |
| 3 | Existing target at provisioning | P1 step 3 | Must be caught before the build; otherwise `ALREADY_BUILT` or a continued build | FAILED attempt | Inventory | Yes | New directory (section 7) | No |
| 4 | Unexpected directory contents | P1, S2, S4 | Inventory mismatch; T1 6 for a sidecar | Stop; quarantine | Inventory | Yes | New directory or section 12 | No |
| 5 | Incomplete G2 build | P1 step 6 | `BUILT` with fewer than nine stages, or exit 4 | FAILED; quarantine | A2 | Yes | Section 14.1 | No |
| 6 | Unexpected G2 output | P1 step 6 | Outcomes differ from F3 | FAILED; quarantine | A2 | Yes | Section 14.1 | No |
| 7 | Non-zero operator exit | P1 | 1, 2, 3, 4 or 5 | FAILED; quarantine if anything was written | A2 | Yes | Section 14.1 | No |
| 8 | Non-SQLite database | S1, S4 | T1 5 NOT_SQLITE_DATABASE | Stop | Result line | Yes | Section 12 or 13 | No |
| 9 | WAL mode | S1, S4 | T1 6 JOURNAL_INVALID; E1 refuses | Stop; do not change mode | Result line | Yes | Section 12 or 13 | No |
| 10 | Journal sidecar | S1, S4 | T1 6 (before a run) or 13 (during a run) | Stop; leave it in place | Inventory | Yes | Section 14 | No |
| 11 | Hot journal | S1, S4, serving | T1 6; E1 `DEPENDENCY_UNAVAILABLE` | Stop E1; never recover | Inventory, journal as found | Yes | Section 14.2 | No |
| 12 | SQLite integrity failure | S1, S3, restore | T1 7 INTEGRITY_INVALID | DO NOT SEAL / SERVE | Result line | Yes | Section 12 or 13 | No |
| 13 | Foreign-key violation | S1, S3, restore | T1 8 FOREIGN_KEY_INVALID | DO NOT SEAL / SERVE | Result line | Yes | Section 12 or 13 | No |
| 14 | Wrong schema | S1, S4 | T1 9 SCHEMA_INVALID | Stop | Result line | Yes | Section 12 or 13 | No |
| 15 | Unexpected domain evidence | S1, S3 | T1 10 DOMAIN_EVIDENCE_INVALID | Stop | Result line | Yes | Section 13 | No |
| 16 | Recording or declaration inconsistency | S1, S3 | T1 10 (watermarks, position N) | Stop | Result line | Yes | Section 12 or 13 | No |
| 17 | Lifecycle replay failure | S1, S3 | T1 10 (`LIFECYCLE_HISTORY_INVALID`) | Stop | Result line | Yes | Section 12 or 13 | No |
| 18 | Missing manifest | S3, S4 | T1 11 MANIFEST_INVALID | Stop; never regenerate | Result line | Yes | Recover the approved manifest from its protected record | No |
| 19 | Invalid manifest | S3, S4 | T1 11 MANIFEST_INVALID | Stop | Manifest SHA-256 | Yes | As 18 | No |
| 20 | Manifest mismatch | S3, S4, restore | T1 12 MANIFEST_MISMATCH | Stop | Result line | Yes | Section 12 | No |
| 21 | File replaced or modified during verification | Any T1 run | T1 13 DATABASE_CHANGED (on Windows a replacement may be blocked instead) | Stop; investigate the writer | Result line, inventory | Yes | Section 12 | No |
| 22 | Permission failure | P0, P1, S1, S4 | Operator 3; T1 3 or 4; E1 `DEPENDENCY_UNAVAILABLE` | Stop; never widen access ad hoc | Ownership and mode | Yes | Re-run P0 | No |
| 23 | SQLite lock contention | S1, S4, serving | T1 4 DATABASE_UNAVAILABLE; E1 `DEPENDENCY_UNAVAILABLE`; operator 5 | Stop; a lock implies a writer | Process list | Yes | Section 12 after investigation | No |
| 24 | Disk full | P1, capture, backup | Operator 4 (`OperationalError`); a truncated capture or copy | FAILED; never approve a partial file | Free space, record | Yes | New attempt (sections 7, 8, 11) | No |
| 25 | Backup checksum mismatch | S3 | T1 12 on the copy | Backup FAILED | A5 | Yes | New backup | Unaffected if the served image still verifies |
| 26 | Interrupted backup | S3 | Missing or short copy; T1 12 or 3 | Backup FAILED | A5 | Yes | New backup | Unaffected if the served image still verifies |
| 27 | Interrupted restore | Restore | Incomplete restore directory | E1 stays stopped | A6 | Yes | Restart section 12 in a new directory | No |
| 28 | Read-only mount failure | P0 (E9), S5 | A write succeeds, or the mount is writable | Stop | Mount record | Yes | Re-run P0; D1 fix | No |
| 29 | Unexpected writer | S2, S5 | Process or mount inspection; T1 13 or 12 | Stop E1 | Process list | Yes | Section 12 | No |
| 30 | Startup verification failure | S4 | Any non-zero gate exit | E1 does not start | A7 | Yes | Per the exit code | No |
| 31 | Restore of older or different content | Restore | T1 12 against A4 | Stop; separate governance decision required | A6 | Yes (governance) | None without a decision | No |
| 32 | Futures database selected accidentally | P1, S1, S4 | Operator 3 (a configured or foreign database); T1 9 SCHEMA_INVALID. E1's own collision guard acts only when `NORTHSTAR_DATABASE` is set, which the Equity container must not have (V-5), so the mount layout and the gate are the controls | Stop | Result line, mounts | Yes | Re-run P0 | No |
| 33 | A4 production authority unavailable (*A4-V2B-2*) | H-0 of every A4 procedure; every manifest use | `STOP: A4 preflight PRODUCTION_AUTHORITY_UNAVAILABLE`: always, until A4-P11 is approved and host protection is verified | Stop before any A4-gated effect; nothing is placed, sealed, backed up, restored or drilled | At run start (*T32 correction*): the console only; no run folder, no Docker call. At a later use: `failure-<n>.txt`. Never `a4-verified.txt` | Yes: A4-P11 and host evidence | None until a production authority exists | No |
| 34 | A4 verification refused (*A4-V2B-2*): signature, trust anchor, key state, epoch, chain, reference, rollback, candidate, hash or substitution | As 33 | `STOP: A4 preflight <verifier code> at P4/<V-step>` | Stop; never re-sign, regenerate or substitute | As 33 | Yes | Owner investigation; a new A4 approval, or a new trust epoch (register sections 43 to 45) | No |
| 35 | A4 gate result not a production VERIFIED, or not for this candidate, or disagreeing with the settings cross-check (*A4-V2B-2*) | As 33 | `STOP: A4 gate: …` | Stop | As 33 | Yes | Owner investigation | No |
| 36 | A4 module or runtime copy unset, missing, altered or a reparse point (*A4-V2B-2*) | As 33 | STOP: placeholder, module SHA-256 or reparse gate | Stop | As 33 | Yes | Restore the reviewed module or runtime copy from its recorded source | No |

*2026-12-07, rows 18 and 19 ([register section 37.3](../product/Equity-Intraday-V1-EI7-Decision-Register.md#373-runbook-section-24-criteria-assessment)):* the recovery route is written in [section 27.5.4](#2754-approved-manifest-recovery-failure-routes-18-and-19-mr1-to-mr8) (MR1 to MR8).
- **Values and bytes.** The protected record is the independent, owner-controlled A4 record for the values, and the accepted S1 capture for the bytes.
- **Route 18 (missing manifest).** A separately authorized MR run re-places the identical bytes, verified against A4.
- **Route 19 (invalid manifest).** The present file is recorded and the run STOPs. Its disposition is the owner's, by manual escalation; no script touches it.
- **Status.** Documented mechanism only: **TEMPLATE — NOT EXECUTED**, not owner-accepted, not runtime-verified.

## 20. Twenty sealing checks: operational traceability

The checks themselves are defined in the [acceptance plan, section 3](../product/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md#3-ei7e-d05d-required-checks), which stays authoritative. **No check is VERIFIED.** "T1" means the verifier mechanism (F12, F13), implemented and tested locally; operational evidence is pending for every row.

| # | Check | Mechanism now | Runbook stage | Evidence produced | Still pending | STOP condition |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Expected path | T1 path rules; procedure records the path | P1, S1, S4 | A2, A3, A7 | Deployment path (E4) | T1 3 |
| 2 | File identity | T1 size and SHA-256 in the manifest; `verify` compares | S1, S3, S4 | A3, A5, A7 | Execution | T1 12, 13 |
| 3 | Header 1/1 | T1 header check | S1, S4 | A3, A7 | Execution | T1 6 |
| 4 | Not WAL | T1 header and `journal_mode` | S1, S4 | A3, A7 | Execution | T1 6 |
| 5 | No sidecar or hot journal | T1 sidecar refusal before and during a run | S1, S4 | A3, A7 | Execution | T1 6, 13 |
| 6 | SQLite integrity | T1 `integrity_check` (`candidate`, `--full`) | S1, S3 | A3, A5 | Execution | T1 7 |
| 7 | Foreign-key integrity | T1 `foreign_key_check` | S1, S3 | A3, A5 | Execution | T1 8 |
| 8 | Accepted schema identity | T1 exact schema; schema hash in the manifest | S1, S3, S4 | A3, A5, A7 | Execution | T1 9 |
| 9 | Table, index, trigger structure | T1 exact comparison of every object's SQL | S1 | A3 | Execution | T1 9 |
| 10 | Journey identities | T1 profile (G2 and H1 golden values) | S1, S4 (via SHA-256) | A3 | Execution | T1 10 |
| 11 | Generation disposition | T1 research facts (`PROPOSED`) | S1 | A3 | Execution | T1 10 |
| 12 | MODELED issuance | T1 issuance facts | S1 | A3 | Execution | T1 10 |
| 13 | Recording and declaration authority | T1 watermark facts | S1 | A3 | Execution | T1 10 |
| 14 | N and W semantics | T1 views at W = 0..3, N = 3 | S1, S4 (via SHA-256) | A3 | Execution | T1 10 |
| 15 | Lifecycle events and state | T1 lifecycle facts and replay | S1 | A3 | Execution | T1 10 |
| 16 | No unexpected writer | **None in T1**: process, container and mount inspection | S2, S5 | A4, A7 | D05-X, V1 | Any writer |
| 17 | Stable read-only E1 responses | H1 `p04` locally; T1/E1 parity (F19) | S4, S5 | A7 | Deployment repetition (D05-X, V1) | Any change |
| 18 | Backup image and manifest | T1 `verify --full` on the copy | S3 | A5 | Backup drill | T1 12 |
| 19 | Verified restore | Section 12 with T1 `verify --full` | S3 | A6 | Restore drill | Any R-step |
| 20 | Recorded sealing result | Sealing record template A4 | S2 | A4 | Owner record | No A4 |

## 21. D05-01 to D05-18: evidence sources

The rows are defined in the [acceptance plan, section 5](../product/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md#5-acceptance-matrix-d05-01-to-d05-18). **All 18 stay PLANNED.** Completing this document verifies none of them.

| ID | Future evidence source | Runbook section |
| --- | --- | --- |
| D05-01 Correct database served | A4 identity; A7 gate result; journey responses (D05-X) | 15, 16 |
| D05-02 Wrong or Futures database refused | Existing operator and E1 tests; T1 `test_s05_…`; mount and isolation check (D05-X) | 18, 19 |
| D05-03 Missing database handled | Existing E1 and Infrastructure tests; repeat under the deployment mount | 19 (row 2) |
| D05-04 Safe initialization into a new empty target | Provisioning execution record A2 | 7 |
| D05-05 Interrupted build never promoted | Discard-and-rebuild drill in a new target | 14.1 |
| D05-06 E1 reads without changing files | Existing tests; D05-T2 `test_b01_…` to `test_b03_…` (non-writable directory; local and CI only, section 23); repeat with the read-only mount | 16 |
| D05-07 Schema mismatch refused | T1 `test_s03_…` to `test_s05_…`; A3 and A7 | 8, 15 |
| D05-08 No unauthorized writer | Process, container and mount inspection after sealing | 10, 16 |
| D05-09 Backup equals the sealed image | Backup drill A5 (named-volume sequence B1 to B7) | 11, 11.1 |
| D05-10 Verified identical-image restore | Restore drill A6 (named-volume mapping); identical responses after a gated restart, blocked by the D1 dependency (12.2). *2026-12-05: staged. Stage A, R1 to R15 under D05-X; Stage B, the gated restart and identical responses under D1. Accepted only when both pass* | 12, 12.1, 12.2 |
| D05-11 Invalid backup refused | Local: T1 tests `m02` to `m05`, `m09`, `s01`. Deployment: drills 1 to 3 (A6) | 11, 12, 12.3 |
| D05-12 Permission failure handled | Operator tests; T1 `test_f05_…` (POSIX); D05-T2 E1 unreadable-file, non-writable-directory and hot-journal tests (merged, `0998d42`; local and CI only, section 23); the real read-only mount and the uid 10001 ownership check (D05-X) | 6, 23 |
| D05-13 Lock contention handled | Existing fail-closed tests stay green. **Fail-closed handling is mandatory; a live-writer concurrency demonstration is not required for the sealed model; an unexpected lock blocks serving** until pre-serve verification passes again | 16, 19 (row 23) |
| D05-14 Domain integrity after restore or rebuild | A6 (restore: identical); A4 for a rebuild (explicitly accepted) | 12, 13 |
| D05-15 Deterministic restart | D1 gate tests; V1 restart tests; A7 on every start | 15 |
| D05-16 Code rollback leaves the database untouched | V1 rollback rehearsal | 25 |
| D05-17 Futures isolation | Mount inspection; Futures regression (D05-X) | 18 |
| D05-18 Hot journal refused, never recovered | Existing Infrastructure tests; D05-T2 `test_b04_…` (hot journal in a non-writable directory; section 23); T1 6; post-seal response drill | 14.2 |

## 22. D05-T1 Linux CI evidence reconciliation

**Status: T1 MERGED; CI runs identified and successful; log-level provenance OUTSTANDING** (D05-T1-C, 2026-12-01). The four kinds of evidence are kept apart.

**1. Verified source facts.** Read from Git against the GitHub server, and from the public GitHub REST API with unauthenticated, read-only requests, on 2026-12-01:

| Fact | Value |
| --- | --- |
| T1 pull request | **#50, merged** on 2026-11-30 at 21:34:07 UTC; head `3b4b202` (`feature/ei7e-d05-t1-sealed-db-verifier`); base `develop` at `a15a631` |
| Merge commit | **`3399233`**, a normal merge: parents `a15a631` and `3b4b202`. northstar-api `develop` is `3399233` |
| Tree identity | `3399233`, `3b4b202` and the PR test merge `cb3c244` share tree `dfe5613…`: the merged source is byte-identical to the reviewed T1 |
| Merge scope | 13 files added (8 verifier modules, `pyproject.toml` script entry, 2 T1 test files, 2 one-entry inventory-test edits); no operator, E1, Futures, `deploy/` or CI path changed |
| PR workflow run | **46502587945** ("Python CI", run 108, attempt 1, event `pull_request`, head `3b4b202`), 2026-11-30 20:07:00 to 20:09:37 UTC: **conclusion success** |
| Post-merge workflow run | **46518108250** (run 109, attempt 1, event `push`, `develop` at `3399233`), 2026-11-30 21:34:11 to 21:36:51 UTC: **conclusion success** |
| Jobs and steps (both runs) | One job, `test`, on `ubuntu-latest`. Every step concluded **success**: the checkouts of the repository, core, application and infrastructure; Sync dependencies; **Run Ruff**; **Run Ruff Formatter Check**; **Run Tests** |
| Annotations (both runs) | One warning only: the Actions runtime's Node.js 20 deprecation notice for `actions/checkout@v4` and `astral-sh/setup-uv@v5`; unrelated to the tests |
| Dependency `develop` heads | northstar-core `29bd34a` (committed 2026-11-14), northstar-application `1d17499` (2026-11-28), northstar-infrastructure `e9b8f28` (2026-11-29); all committed before both runs and unchanged since |
| Workflow | `python-ci.yml` checks out the three dependencies at `ref: develop`; their SHAs are recorded only in each checkout step's log |

**2. Owner-supplied CI results (not independently reconciled):**
- Linux: **1,506 passed, 140 skipped, 131.57 s**;
- Windows, run locally: 1,622 passed, 24 skipped.

Both total 1,646 items, and a local collection-only pass also collects 1,646. Which of the two runs produced the Linux numbers is not stated; both concluded success.

**3. Missing CI provenance** (job logs need repository admin rights through the API; no authentication was added):
- the pytest summary line of either run;
- the API commit actually checked out. By `actions/checkout`'s default this is `cb3c244` for the `pull_request` run and `3399233` for the `push` run, both with the merged tree, but this is **not log-verified**;
- the dependency checkout SHAs. They are **inferred** to be `29bd34a`, `1d17499` and `e9b8f28`, because those `develop` heads predate both runs and have not moved; this is not log-verified;
- the skip list.

**Linux skip analysis** (static and collection-only; **not CI evidence**). Skip conditions that are true on a Linux runner account for exactly 140 items:
- 120 `test_india_windows_operations_scheduler.py` and 3 `test_fg93_reviewed_candle_acceptance.py` tests marked for Windows PowerShell only;
- 14 opt-in Windows Docker acceptance tests;
- 1 msvcrt lock test;
- 1 runtime skip because `northstar-docs` is not checked out in CI (`test_the_runbook_commands_are_never_destructive`);
- 1 runtime skip for the case-alias parameter of `test_ts11_…`, because Linux paths are case-sensitive.

The match with the reported 140 is consistent with no other test skipping, but **only the logs can confirm it**.

**4. Outstanding individual POSIX-test evidence.** Each of the following is **consistent with** the skip analysis above but **not log-verified**:
- `test_f03_a_symbolic_link_is_refused`: ran;
- `test_f05_an_unreadable_database_is_unavailable`: ran as a non-root user;
- `test_r06_…`: ran;
- `test_r03_…`: has no skip, so it ran; **which branch it took (replacement detected, or prevented) cannot be shown without the log**.

**Why outstanding.** The GitHub CLI is not installed; the job-log endpoint answers HTTP 403 ("Must have admin rights to Repository"); no authentication was added, no CI setting was changed and no workflow was triggered. The EI7H-D02 provenance exception does not apply. The log-level items block D05-R executable approval (section 24, criterion 2), not this draft.

## 23. D05-T2 disposition analysis

**Status: D05-T2 AUTHORIZED, MERGED AND CLOSED AS AN ENGINEERING SLICE; deployment evidence OUTSTANDING** (D05-T2-C, 2026-12-02). The owner authorized D05-T2 on 2026-12-01 as a test-only northstar-infrastructure slice. The analysis below was written before that decision and is kept as the record of the options. Its "Missing evidence" paragraph and its "not approved, waived or complete" statement are superseded by the outcome at the end of this section. The full record is [register section 23](../product/Equity-Intraday-V1-EI7-Decision-Register.md#23-ei7e-d05-t2-c-filesystem-reliability-evidence-closeout-2026-12-02).

D05-T2 was proposed as optional Infrastructure read-only filesystem testing (V-8; D05-12).

**Existing evidence (local and CI only):**
- Infrastructure `test_sqlite_equity_read_only_connection.py::test_r3_a_read_only_file_is_served_by_every_reader_and_refuses_ordinary_writes`: a read-only **file** is served and unchanged;
- Infrastructure `test_r4_…` (missing database), `test_r7_…` (hot journal, WAL), `test_r9_…` (lock);
- T1 `test_f05_an_unreadable_database_is_unavailable`: the **verifier** refuses an unreadable file (POSIX only; skipped on Windows; on Linux consistent with having run, but not log-verified, section 22);
- operator `test_ts18_…`, `test_ts19_…`, `test_ts23_…`: operator-side permission refusals.

**Missing evidence:** E1's read-only readers against (a) an unreadable file and (b) a file in a read-only directory or read-only filesystem, including a hot journal beside a file in a read-only directory. No test in `northstar-api` or `northstar-infrastructure` covers these for E1 (V-8 stands).

| Option | Existing evidence | Missing evidence | Risk | Required tests | Owner repo | CI | Deployment dependency |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **A. Not required** | As above | E1 unreadable file and read-only directory, until D05-X | A misclassification (for example a crash or a 500 instead of `DEPENDENCY_UNAVAILABLE`) would first appear on the deployment machine | None now; D05-X must exercise both cases | — | None | D05-X and V1 carry the whole burden |
| **B. Recommended** | As above | Closed locally before D05-X | Low; test-only | E1 readers: unreadable file → typed unavailable, nothing created; read-only directory → reads succeed, no sidecar created; hot journal in a read-only directory → unavailable, untouched (POSIX cases with documented skips) | northstar-infrastructure | Independent Linux CI with sibling SHAs recorded | D05-X still repeats them on the real mount |
| **C. Mandatory** | As above | As B | Only if a safety-critical behaviour could not otherwise be shown before exposure | As B | northstar-infrastructure | As B | As B |

**Recommendation: Option B.** It closes V-8 with cheap, deterministic evidence before D05-X, without making D05-X depend on a code slice that is not safety-critical (fail-closed behaviour is already shown for missing, locked, WAL and hot-journal cases, and D05-X must exercise the real mount anyway). **This is a recommendation only. D05-T2 is not approved, waived or complete;** the owner decides.

**Outcome (D05-T2-C, 2026-12-02).** The evidence classes are those of register section 23.1. Owner-confirmed CI evidence is job-log content the owner read while signed in; it was not read independently for the record.

| Item | Value | Evidence class |
| --- | --- | --- |
| Authorization | Owner, 2026-12-01: test-only, northstar-infrastructure. Whether as option B or C is not recorded; their test scope is the same | Owner authorization |
| PR and merge | #74, head `a1f9f24`. Merged on 2026-12-02 at 15:58:58 UTC as the normal merge commit **`0998d42`** (parents `e9b8f28` and `a1f9f24`); tree identical to `a1f9f24` | Verified source fact |
| Scope | One added file, `tests/test_ei7e_d05_t2_readonly_filesystem.py` (579 lines). No production, schema, adapter, dependency, lockfile, CI or deployment change | Verified source fact |
| Tests | 12 test functions, **13 collected items** (`b01` runs as `file-rw` and `file-ro`) | Verified source fact |
| Windows | 13 focused tests passed under deny access-control entries; full suite 3,979 passed, 27 skipped, 0 failed; Ruff, format and diff checks passed | Implementation report |
| Linux CI runs | 46526085769 (`pull_request`, `a1f9f24`) and 46921235715 (`push`, `0998d42`): **success**; Ruff, format and test steps success | Verified CI metadata |
| Linux result | 3,982 passed, 24 skipped, 339.29 s; the D05-T2 tests executed; core and application checkout revisions satisfactory | Owner-confirmed CI evidence |
| Dependency SHAs | northstar-core `29bd34a`, northstar-application `1d17499`; not transcribed from the log | Static inference, consistent with the owner's confirmation |
| Linux skips | 23 live Databento (opt-in), 1 register test (no `northstar-docs` in CI), 0 `tzset`, 0 D05-T2 | Static inference |

**What D05-T2 establishes** (local and CI only):
- **Unreadable file.** Every E1 reader family, the dependency probe and the use cases refuse with a typed, retryable unavailability (`DEPENDENCY_UNAVAILABLE` at the use cases). There is never an empty answer or an integrity error, and nothing is created or changed.
- **Non-writable directory**, also with a read-only file. Reads answer exactly as from a writable directory, every connection closes, and no journal, `-wal`, `-shm` or temporary file is created.
- **Hot journal in a non-writable directory.** Refused (`SQLITE_READONLY_ROLLBACK`), never recovered, deleted or repaired.
- **Cleanup.** Every restriction is removed even when a test fails. A cleanup failure is never hidden, and an unenforced restriction skips the test rather than passing it.

**What it does not establish** (deployment-only evidence, D05-X):
- the real read-only bind mount or named volume (Z5; OD-1, OD-2);
- the container's read-only root filesystem;
- E1 as uid 10001 against the host's actual ownership and modes (Z3; OD-3);
- the deployment host's filesystem.

A directory without write permission is not a read-only mount ([design section 29.8](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#298-d05-t2-filesystem-reliability-tests-2026-12-02)). **D05-12 stays PLANNED.**

## 24. D05-R readiness and acceptance

| Status | Meaning | Current |
| --- | --- | --- |
| **DRAFTED** | The runbook contains the required procedures; not accepted as executable | **This is the only status this document has** |
| **APPROVED AS EXECUTABLE** | Owner review confirms every criterion below | **Not assigned** |
| **EXECUTED AND VERIFIED** | Separately authorized operational evidence (D05-X) exists and is reviewed | **Not assigned**; D05-X is not authorized |

**Criteria for APPROVED AS EXECUTABLE** (all required):
1. PR #50 is merged into `northstar-api` `develop`, and sections 2 and 8 are re-confirmed against the merged revision. If it is squash-merged, the merged tree must equal `3b4b202`'s T1 files. *Status 2026-12-01: **met** (merge commit `3399233`, tree identical to `3b4b202`; section 22).*
2. The T1 Linux CI evidence of section 22 is reconciled for the run that tested the merged content. That covers the run ID, the tested API commit, all three dependency checkout SHAs, the Ruff and format results, the outcomes of `f03`, `f05`, `r03` and `r06`, and the skip list. *Status 2026-12-01: **partly met**. The run IDs, the success conclusions and the Ruff, format and test step results are established. The checkout SHAs, the pytest summary, the skip list and the individual POSIX outcomes need the job logs.*
3. D05-T2 is dispositioned by the owner (section 23), and any approved D05-T2 slice is merged with independent CI. *Status 2026-12-02: **met**. The owner authorized D05-T2 on 2026-12-01; it is merged as northstar-infrastructure #74 (`0998d42`), with successful Linux CI (section 23).*
4. The verifier's actual capabilities match every procedure step.
5. The new-target controls of section 7 are shown to be enforceable on the chosen host (E1 to E4).
6. Manifest approval is independently controlled (section 9; OD-4 decided). *Status 2026-12-06: OD-4 **policy approved**, host details pending (register section 34.2). **Not met**: the manifest path, the anchor location and an A4 record do not exist yet. 2026-12-06, later: the manifest folder is **conditionally selected** and the anchor model approved (register section 36). Still **not met**: the folder, the A4 record and its hashes do not exist, and nothing is operationally verified. 2026-12-12: the A4 custody model is revised for PARADOX operations ([register section 39](../product/Equity-Intraday-V1-EI7-Decision-Register.md#39-c1-5-a4-custody-model-revision-for-paradox-operations-2026-12-12)). The authoritative A4 record is no longer required to reside on the development machine. It must be owner-controlled and independently protected off-host. Its location, access model and verification procedure are **PENDING**. Still **not met**. 2026-12-12, later: the Personal Vault is **conditionally selected** as the off-host custody destination, and A4 approvals must be signed ([register section 40](../product/Equity-Intraday-V1-EI7-Decision-Register.md#40-c1-5-a4-custody-destination-conditional-personal-vault-selection-and-signed-approval-requirement-2026-12-12)). The mechanisms are **PROPOSED** in the [C1-5 package](../product/Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md#12-d05-r-criterion-6-mapping). Still **not met**.*
7. Every failure and recovery route in section 19 has an owner and an approved mechanism.
8. Storage, ownership and deployment prerequisites (section 6; OD-1 to OD-3, OD-5) are resolved, or explicitly defined as mandatory pre-execution gates. *Status 2026-12-04: **not met**. OD-1 is resolved (Z5 Option B, register section 25); OD-2, OD-3 and OD-5 stay open. Status 2026-12-05: OD-2, OD-3 and OD-5 are decided **as policy** (register section 26). Their mechanisms are documented as mandatory pre-execution gates (sections 10.1, 11.1, 12.1), pending OD-7. Whether this meets the criterion is for the owner's executable review; it is not assessed as met here.*
9. No unapproved operational capability is assumed.
10. The host-specific command sequences (OD-7) are written and reviewed. *Status 2026-12-05: **written as templates** (section 27); **not reviewed** and not validated on PARADOX. **Not met**. 2026-12-05, later: still **not met**. S1, P1 and Futures snapshot commands are not written, and the review found defects to correct ([register section 31.6](../product/Equity-Intraday-V1-EI7-Decision-Register.md#316-runbook-template-review-no-template-executed)). 2026-12-05, template completion: the missing templates are written and the defects corrected (register section 32). Still **not met**: the owner has not reviewed them. 2026-12-06: revised after an independent safety review (register section 32.4). Still **not met**. 2026-12-06, owner acceptance: **met at documentation level**. The templates are written and owner-reviewed, accepted as documentation-ready only (register section 33.2). This does not make D05-R executable: criteria 2 and 4 to 9 stay as recorded.*

*2026-12-07 ([register section 37.3](../product/Equity-Intraday-V1-EI7-Decision-Register.md#373-runbook-section-24-criteria-assessment)):* the ten criteria are assessed against the merged sources, for the owner's executable review.
- **Assessment.** Criteria 1 and 3 are MET, and criterion 4 is MET at source level. Criteria 2, 5, 7, 8, 9 and 10 are PARTIAL. For criterion 10, the set accepted on 2026-12-06 is met, but the template delta of 2026-12-07 is not owner-reviewed. Criterion 6 is NOT MET, with a staged resolution PROPOSED for the owner.
- **Not decided.** No criterion is owner-determined by that assessment, and D05-R stays **DRAFTED**.

**EXECUTED AND VERIFIED** additionally needs the D05-X records A1 to A7, reviewed against the acceptance plan.

## 25. Dependencies: D05-X, D1 and V1

Non-circular order (register section 20.9; design section 29.6):

| Slice | Status |
| --- | --- |
| D05-G | Merged |
| D05-V | Completed (read-only feasibility review) |
| D05-T1 | **Merged**: northstar-api #50, merge commit `3399233`; CI runs successful; log-level provenance outstanding (section 22) |
| D05-T2 | **Merged**: northstar-infrastructure #74, merge commit `0998d42`; test-only; CI runs successful; engineering closed; deployment evidence outstanding (section 23) |
| D05-R | DRAFTED and merged as a draft (northstar-docs #80, `ec9d091`); executable approval later (section 24) |
| D05-X | Separately authorized provisioning and recovery acceptance; **NOT AUTHORIZED** |
| D1 | Separately authorized private gateway and pre-start integration; **NOT AUTHORIZED** |
| V1 | Separately authorized deployment acceptance; **NOT AUTHORIZED** |

**D05-X does not require the D1 activation or V1 acceptance.** It needs its own authorized safety, runbook, tooling, image and deployment-environment prerequisites (register section 20.4). D1 and V1 follow it and stay blocked until the EI7E-D05 evidence is complete. A runbook being available approves neither D1 nor V1.

*Amendment, 2026-12-05 ([register section 27.3](../product/Equity-Intraday-V1-EI7-Decision-Register.md#273-the-circular-dependency-and-its-resolution)).*
- **D1's entry** needs every EI7E-D05 obligation except D05-10 Stage B, including Stage A.
- **Stage B** (the gated restart and identical responses) is a D1 acceptance obligation.
- **V1 and operational exposure** still need EI7E-D05 fully satisfied, including Stage B.

## 26. Open decisions

None is decided here.

| ID | Decision | Owner | Blocks |
| --- | --- | --- | --- |
| OD-1 | Storage form: host bind or named volume (Z5). *2026-12-04: still open. Option B (named volume) preferred, with operator-reported H2-B evidence on PARADOX and the host-access residual risk accepted by the owner; scope acceptance and the formal Z5 selection pending (register section 24.6). 2026-12-04, later: **resolved**. The owner approved the H2-X evidence scope (Decision 1) and selected Z5 Option B, the Docker named volume, on PARADOX (register section 25)* | Owner | P0 (E3), S2, S3 |
| OD-2 | The read-only transition mechanism on the chosen host. *2026-12-05: **policy approved**: Linux ownership and permission controls, a read-only E1 mount, and the transition of section 10.1. Command sequences pending (OD-7) (register section 26)* | Owner, after deployment verification | S2 |
| OD-3 | UID and GID mapping and host ownership (Z3 verification). *2026-12-05: **policy approved**: owner and E1 reading identity UID 10001; `0600` respected; transitions in section 10.1; an explicitly authorized identity for backup and restore; no privileged workaround (register section 26)* | Owner, after deployment verification | P0 (E6) |
| OD-4 | How the startup gate establishes the approved manifest's authenticity (A4 manifest SHA-256), and how its storage is protected. *2026-12-05: still **OPEN**. A storage and authenticity recommendation is **PROPOSED**, not decided; the path and the independent anchor location are owner choices ([register section 31.4](../product/Equity-Intraday-V1-EI7-Decision-Register.md#314-od-4-approved-manifest-storage-and-authenticity-proposed)). 2026-12-06: **POLICY APPROVED, HOST DETAILS PENDING**; not operationally closed ([register section 34.2](../product/Equity-Intraday-V1-EI7-Decision-Register.md#342-od-4-approved-manifest-storage-and-authenticity)). The manifest path, the anchor location and the actual A4 hashes are still pending; the D1 gate mechanism stays D1 design. 2026-12-06, later: **POLICY APPROVED; CONDITIONAL PATH SELECTED; OPERATIONAL VERIFICATION PENDING** ([register section 36](../product/Equity-Intraday-V1-EI7-Decision-Register.md#36-od-4-and-od-9-conditional-host-path-selection-2026-12-06)). Manifest folder `C:\ProgramData\Northstar-Equity\approved-manifest`, not created or verified. The authoritative A4 values come from a separately owner-controlled approval record; a local `a4-anchor` copy is never the source of truth. The A4 hashes stay pending* | Owner, in D1 design | S4 |
| OD-5 | Restore switch-over: new directory and mount switch, or in-place replacement, after the host's rename and mount semantics are verified. *2026-12-05: **policy approved**: restore into a fresh, isolated named volume; never overwrite the served volume; switch only through the approved D1 configuration and the pre-serve gate; no switch-over authorized (section 12.1; register section 26)* | Owner | Section 12 |
| OD-6 | Restart policy and failure behaviour of the pre-start gate, avoiding uncontrolled loops (Z4) | Owner, in D1 | S4 |
| OD-7 | Host-specific command sequences (OS, shell) for P1 to S3. *2026-12-05: still **OPEN**. The named-volume prerequisites of sections 10.1, 11.1 and 12.1 must be resolved, and the commands written, reviewed and validated. 2026-12-05, later: templates written (section 27); review, PARADOX validation (PV-1 to PV-10) and the items of section 27.11 remain. Still **OPEN**. 2026-12-05, PV reconciliation: PV-6 operator-reported for `verify --full`; PV-2, PV-3 and PV-6 partial; seven items not tested (section 27.10; register section 29). Still **OPEN**. 2026-12-05, focused and host-only runs: PV-1 to PV-5 and PV-7 to PV-10 operator-reported PASS at their stated scope; PV-6 **PARTIAL** (section 27.10; register section 30). Template review and the remaining items of section 27.11 remain. Still **OPEN**. 2026-12-05, owner readiness: closure blockers identified: the S1, P1 and Futures snapshot commands; review findings 1 to 4; the owner's template review and PV acceptance ([register section 31.8](../product/Equity-Intraday-V1-EI7-Decision-Register.md#318-od-7-closure-matrix)). Still **OPEN**. 2026-12-05, template completion: the template blockers are cleared (register section 32.7). The owner's template review and PV acceptance remain. Still **OPEN**. 2026-12-06: the independent review's BLOCKERS and MAJOR resolved in the templates (register section 32.4); still **OPEN**. 2026-12-06, owner acceptance: **CLOSED WITH DOCUMENTED LIMITATIONS**, at documentation level only ([register section 33](../product/Equity-Intraday-V1-EI7-Decision-Register.md#33-od-7-owner-acceptance-documentation-level-closure-with-limitations-2026-12-06)). The commands are written, owner-reviewed, and validated within the accepted PV scopes; PV-6 stays PARTIAL with a mandatory first-drill checkpoint; section 10.1 prerequisite 3 is carried to D05-X and D1. No runtime acceptance and no authorization.* | Owner, after OD-1 | Section 24, criterion 10 |
| OD-8 | D05-T2: Option A, B or C. *2026-12-02: disposed. The owner authorized D05-T2 on 2026-12-01, and it is merged (section 23)* | Owner | Section 24, criterion 3 (met) |
| OD-9 | Retention period and location of evidence records. *2026-12-05: still **OPEN**. A recommendation is **PROPOSED**, not decided; the path, the off-host destination and the retention period are owner choices ([register section 31.5](../product/Equity-Intraday-V1-EI7-Decision-Register.md#315-od-9-evidence-location-and-retention-proposed)). 2026-12-06: **POLICY APPROVED, HOST DETAILS PENDING**; not operationally closed ([register section 34.3](../product/Equity-Intraday-V1-EI7-Decision-Register.md#343-od-9-evidence-location-and-retention)). Approved: per-run A1 to A7 folders with SHA-256 inventories, and one verified, encrypted off-host copy. Acceptance-critical evidence is kept for the life of the image, its backups and its successors, plus 12 months. No automatic deletion. The evidence root, the off-host destination, the transfer method and the access controls are still pending. 2026-12-06, later: off-host destination **CONDITIONALLY SELECTED**: personal Microsoft OneDrive, for **encrypted A1 to A7 evidence archives only** ([register section 35](../product/Equity-Intraday-V1-EI7-Decision-Register.md#35-od-9-off-host-destination-conditional-onedrive-selection-2026-12-06)). Operational acceptance needs the seven conditions of [register section 35.4](../product/Equity-Intraday-V1-EI7-Decision-Register.md#354-conditions-for-operational-acceptance), none met. Synchronization or recycle-bin recovery alone does not prove retention. Database backups are out of scope. Still **POLICY APPROVED, HOST DETAILS PENDING**; not operationally closed. 2026-12-06, later still: **POLICY APPROVED; CONDITIONAL LOCAL AND OFF-HOST PATHS SELECTED; OPERATIONAL VERIFICATION PENDING** ([register section 36](../product/Equity-Intraday-V1-EI7-Decision-Register.md#36-od-4-and-od-9-conditional-host-path-selection-2026-12-06)). Evidence root `C:\Northstar-Equity-Evidence`; archive folder `Northstar-Equity-OD9-Archives` under the personal OneDrive root. Neither is created or verified; not operationally closed* | Owner | Appendix A |

## 27. OD-7 host-specific procedures on PARADOX (templates, 2026-12-05)

**Every command in this section is a TEMPLATE — NOT EXECUTED.** None of it has been run, on PARADOX or anywhere else. This section prepares the host-specific command sequences that OD-7 requires, for the owner's review. It does not close OD-7, and it authorizes no step: D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**, and D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**. The governing record is [register section 28](../product/Equity-Intraday-V1-EI7-Decision-Register.md#28-od-7-host-specific-procedure-preparation-backup-location-and-uid-access-evidence-2026-12-05).

> **Owner acceptance, 2026-12-06** ([register section 33](../product/Equity-Intraday-V1-EI7-Decision-Register.md#33-od-7-owner-acceptance-documentation-level-closure-with-limitations-2026-12-06)). The paragraph above is not rewritten.
> - **Accepted.** The templates of this section are accepted as **documentation-ready only**, and OD-7 is **CLOSED WITH DOCUMENTED LIMITATIONS**.
> - **Still not executed.** Every command stays **TEMPLATE — NOT EXECUTED**, with no Docker or PARADOX runtime acceptance, and every first-use prerequisite stays a STOP.
> - **Still not authorized.** No step is authorized: D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**, and D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**.

Sections 10.1, 11.1, 12.1 and 12.3 stay in force. Where this section and those sections differ, the **stricter** requirement applies. Step labels such as NV1, SL1, H-1 and PV-1 are procedure-local labels, like B1 and R1. They are not governance identifiers.

### 27.1 Evidence classes and command status

| Class | Meaning |
| --- | --- |
| **SOURCE-CONFIRMED** | Read in merged source at northstar-api `3399233` or northstar-infrastructure `0998d42` |
| **DOCKER-DOCUMENTED** | Standard Docker CLI or Engine behaviour, as documented by Docker. **Not validated on PARADOX's Docker Desktop** |
| **INFERRED** | Follows from a source fact but is not established for the pinned image or host |
| **OPERATOR-REPORTED** | A PARADOX result stated by the owner (H2-B, register section 24.2; the UID access test, register section 28.3; the PV runs, register sections 29 and 30). Not re-run; no archived evidence independently reviewed |
| **PV-n** | Needs PARADOX validation before the step may be executed (section 27.10). Each unresolved PV item is a STOP (section 5, rule 7) |

| Capability the templates rely on | Status | Basis |
| --- | --- | --- |
| T1 commands, options, result line and exit codes | **SOURCE-CONFIRMED** | `equity_db_verify/cli.py`, `verifier.py`, `storage.py` (F9 to F15) |
| T1 and the G2 operator run in the pinned image `sha256:9328a76a…7246a25` | **OPERATOR-REPORTED** | H2-B v2 to v8 (register section 24.2) |
| The image user is UID 10001 | **SOURCE-CONFIRMED** for `deploy/Dockerfile.api`; **OPERATOR-REPORTED** for the pinned image | H2-B; the UID access test |
| The image user's **GID** | **NOT ESTABLISHED**. *2026-12-05, later:* **OPERATOR-REPORTED** as 999 (focus run, register section 30.2) | `Dockerfile.api` runs `useradd --system --uid 10001` with no `--gid`, so the `northstar` group gets a system-assigned GID. **GID 10001 is not assumed anywhere below.** The observed GID is recorded as `<IMAGE_GID>` |
| The image declares `VOLUME ["/data"]`, with `/data` owned by the image user | **SOURCE-CONFIRMED** for `Dockerfile.api`; owner-stated for the pinned image | Checked from the image configuration in NV2 (PV-2) |
| `sh`, `stat`, `chmod`, `cp`, `ls`, `wc` inside the pinned image | **INFERRED**. *2026-12-05, later:* **OPERATOR-REPORTED** present (PV-2) | `Dockerfile.api` builds on `python:3.13-slim` (Debian, whose essential packages include these tools). The build file of the dedicated H2-I2 image is in no repository. PV-2 |
| `docker container create --pull never`, `--mount` (volume, bind, tmpfs), `--read-only`, `--cap-drop`, `--security-opt`, `docker volume create --label`, `docker container ls --filter volume=` | **DOCKER-DOCUMENTED**. *2026-12-05, later:* **OPERATOR-REPORTED** at focused scope (PV-1) | PV-1 |
| A volume mounted empty over an image directory receives that directory's ownership and mode ("copy-up") | **DOCKER-DOCUMENTED**. *2026-12-05, later:* **OPERATOR-REPORTED**: disposable volume root `0700` (PV-3) | H2-B v2 reported named-volume ownership **PASS**, but its commands are not recorded, so equivalence with NV6 is **not established**. PV-3 |
| A tmpfs mount at `/data` stops Docker creating an anonymous volume for `VOLUME ["/data"]` | **DOCKER-DOCUMENTED**. *2026-12-05, later:* **OPERATOR-REPORTED** (PV-4) | PV-4 |
| UID 10001 writes and reads a file through the bind mount of the backup directory; the NTFS ACL stays unchanged | **OPERATOR-REPORTED** | UID access test, run `northstar-od7-uid-20261205t060729z-861ea564` (register section 28.3) |
| T1 reads a SQLite file through a **read-only** Windows bind mount (SQLite locking on Docker Desktop host-path mounts) | **NOT TESTED**. *2026-12-05, later:* **OPERATOR-REPORTED** for `verify --full`; plain `verify` not run | The UID access test wrote and read a plain file only. PV-6; run `northstar-od7-pv6-20261205t074324z-dfa631db` (register section 29.2) |
| Linux owner and mode enforcement on the named volume; `EROFS` on read-only mounts | **OPERATOR-REPORTED** | H2-B v7, v3, v4 and v8 |
| `chmod` leaves T1's pinned identity unchanged | **SOURCE-CONFIRMED** | T1 pins device, inode, size and modification time (`storage.FileState`). `chmod` changes only the inode change time |
| `Get-FileHash`, `Get-Acl`, `New-Item`, `Copy-Item`, `System.IO.File` | PowerShell and .NET built-ins. *2026-12-05, later:* alteration mechanics **OPERATOR-REPORTED** at host-only fixture scope (PV-9) | Drill templates: PV-9 |

### 27.2 Host facts, resource identities and settings

| Item | Value | Status |
| --- | --- | --- |
| Host | PARADOX; private, single operator (Z5) | Register section 25 |
| Container runtime | Docker Desktop; Linux containers; named volumes inside Docker Desktop's Linux VM | Version to be recorded (PV-1). *2026-12-05:* Docker CLI and Engine 29.8.0, context `desktop-linux` (OPERATOR-REPORTED, register section 30.2); Desktop application version not reported |
| Shell for the templates | Windows PowerShell | Edition to be recorded (PV-8). *2026-12-05:* 5.1.26100.9818 (OPERATOR-REPORTED, register section 30.2) |
| Image | `sha256:9328a76ac6396ed024e4897ee28ae5a3049cf39924d28343d80529cee7246a25` (H2-I2), always referenced by full ID with `--pull never` | Named in A1; its H2-P2 S2 image check is not reported (register section 24.2) |
| Backup root, `<SEALED_BACKUP_LOCATION>` | `C:\Local Disk(E)\Codes\Northstar-Equity-Backups` | **Selected by the owner, 2026-12-05.** On drive C: despite its parent folder's name. A **local** backup and restore-drill destination, **not** an independent disaster-recovery copy (register section 28.2) |
| Backup root access control | `PARADOX\dhrub` Modify; `NT AUTHORITY\SYSTEM` and `BUILTIN\Administrators` Full Control; inheritance disabled; no Users or Authenticated Users entries; empty after preparation | **OPERATOR-REPORTED** (approved ACL preparation script) |
| Backup root housekeeping | A sibling of the Northstar source workspace. Keep it out of repository cleanup and unrelated workspace operations | Owner instruction |
| `<SERVED_EQUITY_VOLUME>` | One Docker named volume per provisioning event | **Name not approved.** Fixed in A1 |
| `<RESTORE_EQUITY_VOLUME>` | One fresh Docker named volume per restore | **Name not approved.** Fixed in A6 |
| `<APPROVED_MANIFEST_PATH>` | A host file outside every volume and every `<backup-id>` folder | **Location not selected** (section 27.11). *2026-12-06:* folder **conditionally selected**, `C:\ProgramData\Northstar-Equity\approved-manifest`; not created or verified; file name fixed in A4; placeholder **unfilled** (register section 36) |
| `<EVIDENCE_DIR>` | Host folder for records and captured output | **Not selected** (OD-9). *2026-12-06:* **conditionally selected**, `C:\Northstar-Equity-Evidence`; not created or verified; placeholder **unfilled** (register section 36) |
| `<IMAGE_GID>` | The GID observed in NV6 | Recorded, never assumed. *2026-12-05:* observed as 999 in a disposable run (OPERATOR-REPORTED, register section 30.2); still read in NV6 and NV7 of each run |
| `<RUN_ID>` | One per procedure run, in the form of the UID access test: `northstar-od7-<procedure>-<yyyymmddThhmmssZ, lower case>-<8 hex>` | Recorded in the record that run fills |

**Settings block** (TEMPLATE — NOT EXECUTED). *Revised 2026-12-06 ([register section 32](../product/Equity-Intraday-V1-EI7-Decision-Register.md#32-od-7-host-template-completion-2026-12-05)).* Every procedure script pastes this block first, after its two header lines:

```powershell
# [od7-settings] Settings block (section 27.2). TEMPLATE — NOT EXECUTED.
# Values in <ANGLE_BRACKETS> are fixed only in the authorization or owner record named beside them.
# An unset value STOPs the first function that needs it (Resolve-NsFullPath, Assert-NsA4Inputs, Get-NsFuturesSnapshot,
# Assert-NsApprovedAclSpec).
$Image      = 'sha256:9328a76ac6396ed024e4897ee28ae5a3049cf39924d28343d80529cee7246a25'
$BackupRoot = 'C:\Local Disk(E)\Codes\Northstar-Equity-Backups'
$Served     = '<SERVED_EQUITY_VOLUME>'           # A1; naming policy below
$Manifest   = '<APPROVED_MANIFEST_PATH>'         # OD-4; host file; its SHA-256 equals A4's manifest identity
$RunId      = '<RUN_ID>'                         # one per procedure run, or the run being recovered
$EvidenceRoot    = '<EVIDENCE_DIR>'              # OD-9; $Ev is created by Start-NsRun (H-0), never here
$SourceWorkspace = '<NORTHSTAR_SOURCE_WORKSPACE>'  # A1; no Equity root may overlap it
$FuturesDeploy       = '<FUTURES_DEPLOY_DIR>'      # A1; section 27.3.1
$FuturesEvidenceRoot = '<FUTURES_EVIDENCE_ROOT>'   # A1; never used by Equity
$ImageGid   = '999'                              # observed in the focus run (register section 30.2); NV6 and NV7 re-read it
$VolumeNamePolicy = '<OWNER: run-id | ledger-only>'        # section 27.11, item 3
$ServedAnchorPath = '<nv8-anchor.txt of the A2 provisioning run>'
$T1SourceRevision = '<FROM THE H2-P2 S2 IMAGE CHECK>'      # section 27.11, item 10
# A4 inputs: copied by the executor from the owner-signed A4 record, never computed by a script.
$A4Reference      = '<A4_REFERENCE>'
$A4Source         = '<WHERE THE OWNER-SIGNED A4 RECORD IS HELD>'   # the independent, owner-controlled record: authoritative
$A4ApprovalIdentity = '<A4_APPROVAL_IDENTITY>'  # added 2026-12-07: who approved, as recorded in A4
$A4ManifestFileName = '<A4_MANIFEST_FILE_NAME>' # added 2026-12-07: the file name A4 approves for this S1 candidate
$A4ManifestSha256 = '<A4_MANIFEST_SHA256>'      # upper-case hex
$A4DatabaseSha256 = '<A4_DATABASE_SHA256>'      # upper-case hex
# A4-V2B-2 (register section 45): the values above are display and cross-check values only (class UNAUTHENTICATED);
# they never establish A4 authority. Authority comes only from the production A4 preflight, whose resolver is
# UNAVAILABLE until A4-P11 is approved and host protection is verified: every A4 gate therefore STOPs.
$A4ModuleRoot            = '<A1: ABSOLUTE DIRECTORY OF THE REVIEWED A4 VERIFIER MODULES>'
$A4VerifierModuleSha256  = '<A1: UPPER-CASE SHA-256 OF THE REVIEWED NorthstarA4Verifier.psm1>'
$A4PreflightModuleSha256 = '<A1: UPPER-CASE SHA-256 OF THE REVIEWED NorthstarA4Preflight.psm1>'
$A4RuntimeDir            = '<A1: A4 RUNTIME COPY DIRECTORY (C1-5 PACKAGE SECTION 7.6)>'
$A4PreRunWorkRoot        = '<A1: EMPTY DIRECTORY FOR THE RUN-START A4 VERIFICATION, OUTSIDE EVERY EQUITY ROOT>'   # T32 correction
$A4ApprovalRecordFile    = '<A4 APPROVAL RECORD FILE NAME IN THE RUNTIME DIRECTORY>'
$A4ChainRecordFiles      = @('<EVERY A4 CHAIN RECORD FILE NAME, IN SEQUENCE ORDER>')
$A4ReferenceFile         = '<CURRENT-APPROVAL REFERENCE FILE NAME IN THE RUNTIME DIRECTORY>'
$A4SshKeygenPath         = '<A1: ABSOLUTE PATH OF ssh-keygen.exe (HE-1)>'
$A4CandidateRunId        = '<A3: RUN_ID OF THE S1 RUN THAT PRODUCED THE CANDIDATE>'
$A4A1Reference           = '<A1 REFERENCE THAT THE A4 APPROVAL NAMES>'
# A local anchor copy, if the owner allows one, is never a source of these values (register section 36.2, decision 4).
# OD-4 and OD-9 host paths and access control (added 2026-12-07; register section 37). Filled only after the
# host-preparation evidence (section 27.13) is accepted and recorded in A1. Each entry set is the owner-approved
# list of Get-NsAclLines lines; no script derives it.
$ApprovedManifestDir     = '<OD-4 APPROVED MANIFEST DIRECTORY (A1, A4)>'   # a directory; $Manifest is a file directly in it
$ApprovedAclEvidenceRoot   = @('<OWNER-APPROVED ACL ENTRY SET OF THE EVIDENCE ROOT (A1)>')
$ApprovedAclManifestDir    = @('<OWNER-APPROVED ACL ENTRY SET OF THE APPROVED MANIFEST DIRECTORY (A1)>')
$ApprovedAclManifestParent = @('<OWNER-APPROVED ACL ENTRY SET OF ITS PARENT, THE INTERMEDIATE DIRECTORY (A1)>')
$ManifestMount = "type=bind,source=$Manifest,target=/manifest/approved-manifest.json,readonly"
$DataCover     = 'type=tmpfs,target=/data,tmpfs-size=1048576,tmpfs-mode=0700'
```

**Run rules** (every block in this section):
- **Saved scripts, terminating errors.** Each procedure is one saved script, run with `powershell.exe -NoProfile -File …` in a console window (not the ISE or a remote session).
  - It starts with `$ErrorActionPreference = 'Stop'` and `Set-StrictMode -Version 2.0`; `Assert-NsSession` refuses to run otherwise.
  - A failed statement, file read, JSON parse or native call therefore ends the procedure. No later step runs, and no stale value is used.
- **No expected-failure probes.** Under `Stop`, Windows PowerShell 5.1 turns redirected native stderr (`2>$null`) into a terminating error. Absence is checked only with exact inventories: `Get-NsVolumeSet`, and `container ls --filter id=`.
- **Paths:** no comma, `[`, `]`, `*`, `?`, `<`, `>`, `|` or `"`. `Resolve-NsFullPath` STOPs on them, and on an unset placeholder.
- **Placeholders block execution.** Every `<ANGLE_BRACKET>` value is refused by the first function that needs it. A procedure run with the blocks as written STOPs before any Docker call (register section 32.3, test P01).


### 27.3 Standard helper profile, pre-start inspection and owned cleanup

Every container in this section is a **one-shot helper** created from the pinned image. It is created, inspected, started once, read and removed by its exact ID. `docker run`, `--rm`, `-v` and `--volume` are not used: `--rm` would remove the evidence before inspection, and `-v` silently creates a missing volume or host folder.

**Mount rules (all helpers):**
- An Equity named volume is mounted at **`/equity`**, the path of the D1-A overlay (F21). The only exception is the ownership initialization NV6 (section 27.4).
- Because `/equity` is not the image's `VOLUME` path, **every** helper that mounts the volume at `/equity` also mounts `$DataCover`, a tmpfs at `/data`. Without it, Docker creates an anonymous volume for `VOLUME ["/data"]` (F22, E18; PV-4). The tmpfs is root-owned with mode `0700`, so UID 10001 cannot write to it.
- Read-only mounts carry `readonly`. A writable mount is used only in NV6, P1, SL5, B3 (the new backup folder only) and R10 (the new restore volume only). *2026-12-05: and CV4 (the new S1 capture folder only, section 27.5.2).*
- No Futures volume, path, setting or credential, and no `NORTHSTAR_*` environment variable, is ever given to a helper (section 18; E12).

**H-0: execution model and run library** (*revised 2026-12-06*). **Blocked while OD-9 is open:** `<EVIDENCE_DIR>` is not selected. *2026-12-06: conditionally selected but not created or verified (register section 36); H-0 stays **BLOCKED**. `Test-NsPathOverlap` compares path strings only and does not detect reparse points (register section 36.5). 2026-12-07 ([register section 37](../product/Equity-Intraday-V1-EI7-Decision-Register.md#37-d05-r-executable-review-preparation-d05-r-p1-2026-12-07)): every gate that compares or uses a protected local path now first runs `Assert-NsNoReparsePath`. The paths are the evidence, backup, Futures and source-workspace paths, every bind source, every new folder and its root, the run folders, and the manifest and its directory. The string comparison is therefore made only between paths whose literal form is their physical location. The evidence root must also match its owner-approved entry set exactly (`Assert-NsApprovedAcl`). None of this is host-verified.*

Every procedure is one saved script with the same shape (sections 27.5.1 to 27.5.3 and 27.9 give the complete scripts):
1. the header: `$ErrorActionPreference = 'Stop'` and `Set-StrictMode -Version 2.0`;
2. pasted verbatim: the settings block (27.2), the Futures block (27.3.1), the run library below and, where needed, `Invoke-NsVolumeInit` (27.4);
3. `Start-NsRun`, **inside** `try`;
4. the steps;
5. `catch`: `Write-NsFailure` records the original error, which is then rethrown;
6. `finally`: `Invoke-NsPostRun` runs whenever the run folder exists.

**`Start-NsRun` (H-0).** It STOPs before creating anything if any of these holds:
- the session is unsafe;
- `<RUN_ID>` is malformed;
- the Docker CLI is missing;
- the evidence root is unresolved, missing or not a restricted root, or it overlaps the backup root, the source workspace or a Futures path;
- *(2026-12-07)* the evidence root, the backup root, a Futures path or the source workspace is missing, unreadable or has a reparse component; or the evidence root's access control differs from its approved entry set; or a folder in the evidence root is a reparse point;
- *(A4-V2B-2, T32 correction)* for a procedure that needs A4: the A4 inputs are malformed, or the **A4 gate** refuses (it STOPs today: the production A4 authority is unavailable). This check runs before the two below, so a refusal leaves no run folder, makes no Docker call and records nothing; the STOP is on the console only. Exception: for a procedure that uses the approved manifest, a missing or different manifest is a **manifest failure** (routes 18 and 19), not an authorization result. It is STOPped and recorded inside the new run, at step `h0-a4` and before FS1, so that MR2 has its closed failure run;
- **any earlier run folder is not closed**;
- **any run-labelled container exists**.

It then writes, in this order:
1. the new run folder `$Ev`, which inherits exactly the root's entries and is never reused;
2. `run-state.txt`, naming the volumes to quarantine on failure;
3. the volume baseline;
4. the A4 inputs, when the procedure needs them; *A4-V2B-2 ([register section 45](../product/Equity-Intraday-V1-EI7-Decision-Register.md#45-ic-16-and-ic-17-approved-a4-v2b-2-fail-closed-runbook-integration-2026-12-13)):* then `a4-verified.txt`, the result of the A4 gate that already passed before the run folder was created;
5. FS1.

*A4 gate (A4-V2B-2; register section 45).* `Assert-NsA4Gate` asks only the production A4 preflight (`Assert-NsA4Preflight`) to verify the signed approval for one exact candidate.
- **Where it runs:** at run start, before the run folder and any Docker call (above; its transient work directory is the A1 `$A4PreRunWorkRoot`, which must be empty); at the end of `Assert-NsApprovedManifest`, so before every listed manifest use; and inside `Assert-NsMountPolicy` for every helper that mounts the approved manifest.
- **Today it always STOPs:** the production resolver is UNAVAILABLE until A4-P11 is approved and host protection is verified. Nothing A4-gated runs.
- **On a future production VERIFIED only,** it records `a4-verified.txt` (the first use in a run, with the verifier inventory) or `a4-use-<n>.txt` (each later use), and passes that inventory back so a changed input is refused (V14). These are evidence, never a trust anchor, and never replace re-verification.
- **Settings.** The settings block's A4 values are cross-check values only. The gate never uses a test-only entrypoint, never signs, and never derives authority from the candidate or the settings.
- **Not gated:** procedures without `-RequiresA4` (P1, S1, NV, quarantine, host preparation, the archive, recovery).

**`Invoke-NsPostRun`** runs in the `finally` block and in the recovery script. It never creates a resource.
- **Helpers.** It lists containers by this run's label **and** by name. A container is removed only if all of these hold:
  - a 64-hex ID;
  - the name `<RUN_ID>-<step>`;
  - both run labels matching;
  - state `created` or `exited`.

  Its state, mounts and logs are recorded before removal, which is by exact ID.
  - A running container is left in place; recovery is rerun after it exits.
  - An ambiguous container is never removed. It is reported, and the run stays open.
- **Volumes.** It reports, and never removes, any volume that appeared or disappeared unexpectedly.
- **Quarantine.** On failure it records each subject volume named in `run-state.txt` as **QUARANTINED**, in a new `quarantine-<n>.txt` that is never rewritten. The subject volume is the served volume for P1 and S1, and the restore volume for a restore. It is recorded only if it exists, or if this run spent its name at NV1.
- **Futures.** It takes FS2 and compares it exactly with FS1. A missing FS1 is accepted only if the run failed before FS1 and owns no Docker resource.
- **Record.** It writes `post-run-<n>.txt` with one outcome:

  | Outcome | Meaning | The run is then |
  | --- | --- | --- |
  | `COMPLETE` | The procedure succeeded and reconciled; `run-complete.txt` is also written | Closed |
  | `RECOVERED` | The procedure FAILED, and was reconciled cleanly | Closed |
  | `INCOMPLETE` | Something could not be reconciled. This is a STOP | Open: every new run is refused until a later recovery ends `RECOVERED` |

**Interruption.** If the process dies, `finally` does not run:
- the run stays open, and `Start-NsRun` refuses every new run;
- the recovery script below reopens the existing folder (access control checked; nothing created) and runs `Invoke-NsPostRun -Completed $false`;
- a recovered run is always FAILED, and its subject volume is quarantined;
- recovery may be repeated. It never overwrites, and records each attempt as a new `post-run-<n>.txt`.

TEMPLATE — NOT EXECUTED (the run library, pasted verbatim into every procedure script):

```powershell
# [od7-lib] Run library (section 27.3, H-0). TEMPLATE — NOT EXECUTED.
# Pasted verbatim into every procedure script, after the settings block (27.2) and the Futures block (27.3.1).
# Requires: $ErrorActionPreference = 'Stop' and Set-StrictMode -Version 2.0 (Assert-NsSession checks both).

function Assert-NsSession {
    # Every procedure script runs with terminating errors and strict mode, in Windows PowerShell 5.1.
    if ($ErrorActionPreference -ne 'Stop') { throw 'STOP: $ErrorActionPreference must be Stop in every procedure script' }
    $strict = $true
    try { $null = $__nsStrictModeProbe; $strict = $false } catch { $strict = $true }
    if (-not $strict) { throw 'STOP: Set-StrictMode -Version 2.0 must be in force' }
    $v = $PSVersionTable.PSVersion
    if ($v.Major -ne 5 -or $v.Minor -ne 1) { throw "STOP: Windows PowerShell 5.1 is required; found $v" }
}

function Invoke-NsDocker {
    # One Docker CLI call. STOP on a missing CLI or a non-zero exit; returns a flat string[] (never $null).
    param([string[]]$Arguments)
    $global:LASTEXITCODE = -1
    $out = & docker @Arguments
    if ($LASTEXITCODE -ne 0) { throw "STOP: docker $($Arguments -join ' ') failed (exit $LASTEXITCODE)" }
    $lines = New-Object 'System.Collections.Generic.List[string]'
    foreach ($item in @($out)) {
        if ($null -eq $item) { continue }
        if ($item -isnot [string]) { throw "STOP: docker $($Arguments -join ' ') returned non-text output" }
        $lines.Add($item)
    }
    return ,$lines.ToArray()
}

function ConvertFrom-NsJson {
    # Strict JSON parse. STOP on empty or malformed text. Arrays are returned whole (assign, never wrap in @( )).
    param([AllowNull()][string]$Text, [string]$What)
    if ([string]::IsNullOrWhiteSpace($Text)) { throw "STOP: empty JSON for $What" }
    try { $value = $Text | ConvertFrom-Json } catch { throw "STOP: malformed JSON for ${What}: $($_.Exception.Message)" }
    return ,$value
}

function Get-NsProp {
    # A property value, or $null if the object or the property is absent (Docker omits false and empty fields).
    param([AllowNull()]$Object, [string]$Name)
    if ($null -eq $Object) { return $null }
    $p = $Object.PSObject.Properties[$Name]
    if ($null -eq $p) { return $null }
    return ,$p.Value
}

function Read-NsLines {
    # All lines of an existing file. STOP if it is missing or unreadable; never returns a stale value.
    param([string]$Path, [string]$What)
    if (-not [System.IO.File]::Exists($Path)) { throw "STOP: $What not found: $Path" }
    try { $lines = [System.IO.File]::ReadAllLines($Path) } catch { throw "STOP: $What unreadable: $($_.Exception.Message)" }
    return ,([string[]]$lines)
}

function Read-NsBytes {
    param([string]$Path, [string]$What)
    if (-not [System.IO.File]::Exists($Path)) { throw "STOP: $What not found: $Path" }
    try { $bytes = [System.IO.File]::ReadAllBytes($Path) } catch { throw "STOP: $What unreadable: $($_.Exception.Message)" }
    return ,$bytes
}

function Get-NsSha256 {
    param([string]$Path, [string]$What)
    if (-not [System.IO.File]::Exists($Path)) { throw "STOP: $What not found: $Path" }
    try { $h = (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash } catch { throw "STOP: $What could not be hashed: $($_.Exception.Message)" }
    if ($h -cnotmatch '^[0-9A-F]{64}$') { throw "STOP: $What hash is malformed" }
    return $h
}

function Resolve-NsFullPath {
    # A resolved absolute Windows path. STOP on an unset placeholder, a relative path or an unsafe character.
    param([AllowNull()][string]$Path, [string]$What)
    if ([string]::IsNullOrWhiteSpace($Path) -or $Path -match '[<>"|?*,\[\]]' -or $Path -notmatch '^[A-Za-z]:\\') {
        throw "STOP: $What '$Path' is not a resolved absolute Windows path (unset placeholder or unsafe character)"
    }
    return [System.IO.Path]::GetFullPath($Path).TrimEnd('\')
}

function Test-NsPathOverlap {
    # True if either path equals or contains the other (case-insensitive). Both are validated first.
    param([string]$A, [string]$B, [string]$WhatA = 'path', [string]$WhatB = 'path')
    $x = (Resolve-NsFullPath $A $WhatA) + '\'
    $y = (Resolve-NsFullPath $B $WhatB) + '\'
    return ($x.StartsWith($y, [System.StringComparison]::OrdinalIgnoreCase) -or
            $y.StartsWith($x, [System.StringComparison]::OrdinalIgnoreCase))
}

function Get-NsPathAttributes {
    # Added 2026-12-07 (register section 37). The attributes of ONE path component. GetAttributes reports a
    # junction or symbolic link itself and never follows it. $null if the component does not exist.
    # STOP if the metadata cannot be read: such a path cannot be verified (fail closed).
    param([string]$Path)
    try { return [System.IO.File]::GetAttributes($Path) }
    catch {
        $e = $_.Exception
        while ($e -is [System.Management.Automation.MethodInvocationException] -and $null -ne $e.InnerException) { $e = $e.InnerException }
        if ($e -is [System.IO.FileNotFoundException] -or $e -is [System.IO.DirectoryNotFoundException]) { return $null }
        throw "STOP: the metadata of '$Path' is unreadable ($($e.GetType().Name)); the path cannot be verified"
    }
}

function Assert-NsLocalDrive {
    # Added 2026-12-07. A protected path is on a local fixed drive that is not a SUBST alias of a folder.
    param([string]$FullPath, [string]$What)
    $drive = $FullPath.Substring(0, 2).ToUpperInvariant()
    try { $type = (New-Object System.IO.DriveInfo($drive)).DriveType } catch { throw "STOP: drive $drive of $What is unreadable: $($_.Exception.Message)" }
    if ($type -ne [System.IO.DriveType]::Fixed) { throw "STOP: $What is on drive $drive of type $type; only a local fixed drive is allowed" }
    if ($null -eq (Get-Variable -Name NsSubstDrives -Scope Script -ErrorAction SilentlyContinue)) {
        $global:LASTEXITCODE = -1
        $out = & subst.exe
        if ($LASTEXITCODE -ne 0) { throw 'STOP: subst.exe failed; a substituted drive cannot be ruled out' }
        $script:NsSubstDrives = @(@($out) | Where-Object { $null -ne $_ -and $_ -match '^[A-Za-z]:\\: => ' } | ForEach-Object { $_.Substring(0, 2).ToUpperInvariant() })
    }
    if ($script:NsSubstDrives -contains $drive) { throw "STOP: drive $drive of $What is a SUBST alias of a folder" }
}

function Assert-NsNoReparsePath {
    # Added 2026-12-07 (register section 37). The reparse-safe path gate. Every component of the resolved local
    # path, from the drive root down, must exist and be a plain directory (the last one as -Leaf says).
    # - A junction, symbolic link, mount point or other reparse point STOPs; its target is never followed.
    # - Unreadable metadata STOPs. A component containing '~' STOPs (it may be an 8.3 short-name alias).
    # - The drive must be local, fixed and not a SUBST alias (Assert-NsLocalDrive).
    # After it passes, the literal path is the physical path, so Test-NsPathOverlap's string comparison holds.
    # -AllowMissing is for preparation templates only (section 27.13): the existing ancestors are verified and
    # the first missing component is returned; nothing is returned when the whole path exists.
    # Never applied to the OneDrive Cloud Files root (section 27.14): that destination has its own boundary.
    param([string]$Path, [string]$What, [ValidateSet('Directory', 'File', 'Any')][string]$Leaf = 'Directory', [switch]$AllowMissing)
    $full = Resolve-NsFullPath $Path $What
    if ($full.Length -le 3) { throw "STOP: $What '$full' is a drive root; a protected path is a folder or file below it" }
    Assert-NsLocalDrive $full $What
    $reparse = [int][System.IO.FileAttributes]::ReparsePoint
    $dirBit = [int][System.IO.FileAttributes]::Directory
    $current = $full.Substring(0, 3)
    $a = Get-NsPathAttributes $current
    if ($null -eq $a -or ([int]$a -band $reparse) -ne 0) { throw "STOP: the drive root of $What is missing or a reparse point" }
    $names = $full.Substring(3).Split([char]'\')
    for ($i = 0; $i -lt $names.Count; $i++) {
        if ($names[$i] -eq '' -or $names[$i].Contains('~')) { throw "STOP: $What component '$($names[$i])' is empty or contains '~' (a possible short-name alias)" }
        $current = [System.IO.Path]::Combine($current, $names[$i])
        $a = Get-NsPathAttributes $current
        if ($null -eq $a) {
            if ($AllowMissing) { return $current }
            throw "STOP: $What does not exist: '$current' is missing"
        }
        if (([int]$a -band $reparse) -ne 0) { throw "STOP: $What component '$current' is a junction, symbolic link or other reparse point; its target is not followed" }
        $isDir = ([int]$a -band $dirBit) -ne 0
        if ($i -lt $names.Count - 1) { if (-not $isDir) { throw "STOP: $What component '$current' is not a directory" } }
        elseif (($Leaf -ceq 'Directory' -and -not $isDir) -or ($Leaf -ceq 'File' -and $isDir)) { throw "STOP: $What '$current' is not a $($Leaf.ToLowerInvariant())" }
    }
}

function Get-NsAclLines {
    # Added 2026-12-07. The canonical, ordinally sorted lines of a path's security descriptor. An approved ACL
    # entry set (A1) is written in exactly this form:
    #   owner|<SID>
    #   protected|<True|False>
    #   ace|<Allow|Deny>|<SID>|<rights as int>|<inheritance flags>|<propagation flags>|<explicit|inherited>
    param([string]$Path)
    try {
        $acl = Get-Acl -LiteralPath $Path
        $owner = $acl.GetOwner([System.Security.Principal.SecurityIdentifier]).Value
        $rules = @($acl.GetAccessRules($true, $true, [System.Security.Principal.SecurityIdentifier]))
    } catch { throw "STOP: the access control of $Path is unreadable: $($_.Exception.Message)" }
    $lines = New-Object 'System.Collections.Generic.List[string]'
    $lines.Add("owner|$owner")
    $lines.Add("protected|$($acl.AreAccessRulesProtected)")
    foreach ($r in $rules) {
        $how = 'explicit'; if ($r.IsInherited) { $how = 'inherited' }
        $lines.Add("ace|$($r.AccessControlType)|$($r.IdentityReference.Value)|$([int]$r.FileSystemRights)|$($r.InheritanceFlags)|$($r.PropagationFlags)|$how")
    }
    $arr = $lines.ToArray(); [System.Array]::Sort($arr, [System.StringComparer]::Ordinal)
    return ,$arr
}

function Assert-NsApprovedAclSpec {
    # Added 2026-12-07. An owner-approved ACL entry set (A1), in Get-NsAclLines form. It must be present, not a
    # placeholder and well formed, with exactly one owner line, one protected line and at least one entry.
    # No script derives it.
    # - No broad principal (Everyone, Authenticated Users, Users) may hold a write-capable right.
    # - -Root adds the rules of Assert-NsRestrictedRoot: protected; explicit Allow entries only; no broad
    #   principal; no generic rights; every entry inherited by child folders and files.
    param([AllowNull()][object[]]$Approved, [string]$What, [switch]$Root)
    $broad = @('S-1-1-0', 'S-1-5-11', 'S-1-5-32-545')
    $writeMask = [int64]1343029590      # 0x500D0156: write data, append data, write EA, delete child, write attributes, delete, write DAC, write owner, generic all, generic write
    $genericMask = [int64]4026531840    # 0xF0000000
    if ($null -eq $Approved -or @($Approved).Count -eq 0) { throw "STOP: no approved ACL entry set for $What (A1)" }
    $owners = 0; $protectedLines = 0; $entries = 0
    foreach ($l in @($Approved)) {
        if ($l -isnot [string] -or $l -match '[<>]') { throw "STOP: the approved ACL entry set for $What is unset or a placeholder (A1)" }
        if ($l -cmatch '^owner\|S-1-[0-9]+(-[0-9]+)+$') { $owners++; continue }
        if ($l -cmatch '^protected\|(True|False)$') {
            $protectedLines++
            if ($Root -and $l -cne 'protected|True') { throw "STOP: the approved entry set for $What must disable inheritance (protected|True)" }
            continue
        }
        $m = [regex]::Match($l, '^ace\|(Allow|Deny)\|(S-1-[0-9]+(?:-[0-9]+)+)\|(-?[0-9]+)\|(None|ContainerInherit|ObjectInherit|ContainerInherit, ObjectInherit)\|(None|NoPropagateInherit|InheritOnly|NoPropagateInherit, InheritOnly)\|(explicit|inherited)$')
        if (-not $m.Success) { throw "STOP: malformed approved ACL line for ${What}: '$l'" }
        $entries++
        $sid = $m.Groups[2].Value
        $rights = [int64]$m.Groups[3].Value; if ($rights -lt 0) { $rights += 4294967296 }
        if ($m.Groups[1].Value -ceq 'Allow' -and $broad -ccontains $sid -and ($rights -band $writeMask) -ne 0) { throw "STOP: the approved entry set for $What gives the broad principal $sid a write-capable right" }
        if ($Root) {
            if ($m.Groups[1].Value -cne 'Allow' -or $m.Groups[6].Value -cne 'explicit') { throw "STOP: the approved entries of the root $What must be explicit Allow entries" }
            if ($broad -ccontains $sid) { throw "STOP: the approved entry set for the root $What names the broad principal $sid" }
            if (($rights -band $genericMask) -ne 0) { throw "STOP: the approved entry set for $What uses generic rights" }
            if ($m.Groups[4].Value -cne 'ContainerInherit, ObjectInherit' -or $m.Groups[5].Value -cne 'None') { throw "STOP: an approved entry for $What is not inherited by child folders and files" }
        }
    }
    if ($owners -ne 1 -or $protectedLines -ne 1 -or $entries -lt 1) { throw "STOP: the approved ACL entry set for $What needs exactly one owner line, one protected line and at least one ace line" }
}

function Assert-NsApprovedAcl {
    # Added 2026-12-07 (register section 37). The path's security descriptor equals its owner-approved entry set
    # exactly. An extra or missing principal, or a different right, flag, owner or protection, STOPs.
    # The refusals of Assert-NsRestrictedRoot are kept: -Root also runs it.
    param([string]$Path, [AllowNull()][object[]]$Approved, [string]$What, [switch]$Root)
    Assert-NsApprovedAclSpec -Approved $Approved -What $What -Root:$Root
    $want = [string[]]@($Approved); [System.Array]::Sort($want, [System.StringComparer]::Ordinal)
    $have = Get-NsAclLines $Path
    if (($have -join "`n") -cne ($want -join "`n")) { throw "STOP: the access control of $What differs from its approved entry set (A1); found: $($have -join '; ')" }
    if ($Root) { Assert-NsRestrictedRoot -Path $Path }
}

function New-NsApprovedDirectory {
    # Added 2026-12-07; used only by host preparation (section 27.13). Creates ONE new directory, in a single
    # call, with its owner-approved explicit entries and protection, then requires its descriptor to equal the
    # approved set exactly. It never adopts an existing directory and never changes an existing descriptor.
    # The owner line is not applied: the creator becomes the owner, and the check STOPs if that differs.
    param([string]$Path, [AllowNull()][object[]]$Approved, [string]$What, [switch]$Root)
    Assert-NsApprovedAclSpec -Approved $Approved -What $What -Root:$Root
    $full = Resolve-NsFullPath $Path $What
    $first = Assert-NsNoReparsePath $full $What -AllowMissing
    if ($null -eq $first -or $first -ine $full) { throw "STOP: $What already exists, or its parent is missing; an existing directory is never adopted" }
    $sec = New-Object System.Security.AccessControl.DirectorySecurity
    $sec.SetAccessRuleProtection((@($Approved) -ccontains 'protected|True'), $false)
    foreach ($l in @($Approved)) {
        $p = ([string]$l).Split([char]'|')
        if ($p[0] -cne 'ace' -or $p[6] -cne 'explicit') { continue }
        $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            (New-Object System.Security.Principal.SecurityIdentifier($p[2])),
            [System.Security.AccessControl.FileSystemRights][int]$p[3],
            [System.Security.AccessControl.InheritanceFlags]$p[4],
            [System.Security.AccessControl.PropagationFlags]$p[5],
            [System.Security.AccessControl.AccessControlType]$p[1])
        $sec.AddAccessRule($rule)
    }
    try { [void][System.IO.Directory]::CreateDirectory($full, $sec) } catch { throw "STOP: $What could not be created: $($_.Exception.Message)" }
    Assert-NsNoReparsePath $full $What
    if (@(Get-ChildItem -LiteralPath $full -Force).Count -ne 0) { throw "STOP: the new $What is not empty" }
    Assert-NsApprovedAcl -Path $full -Approved $Approved -What $What -Root:$Root
    return $full
}

function ConvertTo-NsNameSet {
    # Exact, ordinal, sorted set of Docker object names. STOP on a blank, malformed or duplicate line.
    param([AllowNull()][string[]]$Lines, [string]$What)
    $set = New-Object 'System.Collections.Generic.SortedSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($line in @($Lines)) {
        if ($null -eq $line) { continue }
        if ($line -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_.-]+$') { throw "STOP: malformed $What line '$line'" }
        if (-not $set.Add($line)) { throw "STOP: duplicate $What '$line'" }
    }
    return ,([string[]]@($set))
}

function Get-NsVolumeSet {
    $lines = Invoke-NsDocker @('volume', 'ls', '--format', '{{.Name}}')
    return ,(ConvertTo-NsNameSet -Lines $lines -What 'volume')
}

function Assert-NsSetDelta {
    # STOP unless After = Before + Added - Removed exactly (ordinal, case-sensitive).
    param([AllowNull()][string[]]$Before, [AllowNull()][string[]]$After,
          [string[]]$Added = @(), [string[]]$Removed = @(), [string]$What = 'volume')
    $b = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    $a = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($n in @($Before)) { if ($null -ne $n) { [void]$b.Add($n) } }
    foreach ($n in @($After))  { if ($null -ne $n) { [void]$a.Add($n) } }
    $gotAdded   = New-Object 'System.Collections.Generic.SortedSet[string]' ([System.StringComparer]::Ordinal)
    $gotRemoved = New-Object 'System.Collections.Generic.SortedSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($n in $a) { if (-not $b.Contains($n)) { [void]$gotAdded.Add($n) } }
    foreach ($n in $b) { if (-not $a.Contains($n)) { [void]$gotRemoved.Add($n) } }
    $wantAdded   = New-Object 'System.Collections.Generic.SortedSet[string]' ([System.StringComparer]::Ordinal)
    $wantRemoved = New-Object 'System.Collections.Generic.SortedSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($n in @($Added))   { if ($null -ne $n) { [void]$wantAdded.Add($n) } }
    foreach ($n in @($Removed)) { if ($null -ne $n) { [void]$wantRemoved.Add($n) } }
    if (-not $gotAdded.SetEquals($wantAdded) -or -not $gotRemoved.SetEquals($wantRemoved)) {
        throw ("STOP: unexpected $What change: added [" + (@($gotAdded) -join ',') + '] expected [' + (@($wantAdded) -join ',') +
               '], removed [' + (@($gotRemoved) -join ',') + '] expected [' + (@($wantRemoved) -join ',') + ']')
    }
}

function Get-NsAceKeys {
    # 'SID|Allow|rights' for each access rule, sorted ordinally.
    param([string]$Path)
    try { $acl = Get-Acl -LiteralPath $Path } catch { throw "STOP: access control of $Path unreadable: $($_.Exception.Message)" }
    $keys = New-Object 'System.Collections.Generic.List[string]'
    foreach ($r in $acl.Access) {
        $sid = $r.IdentityReference.Translate([System.Security.Principal.SecurityIdentifier]).Value
        $keys.Add("$sid|$($r.AccessControlType)|$([int]$r.FileSystemRights)")
    }
    $arr = $keys.ToArray(); [System.Array]::Sort($arr, [System.StringComparer]::Ordinal)
    return ,$arr
}

function Assert-NsRestrictedRoot {
    # A root of owned folders: inheritance disabled; Allow-only; no generic rights; no broad principal;
    # every entry applies to child folders and files.
    param([string]$Path)
    try { $acl = Get-Acl -LiteralPath $Path } catch { throw "STOP: access control of $Path unreadable: $($_.Exception.Message)" }
    if (-not $acl.AreAccessRulesProtected) { throw "STOP: inheritance is enabled on $Path" }
    if (@($acl.Access).Count -eq 0) { throw "STOP: $Path has no access entries" }
    foreach ($r in $acl.Access) {
        $sid = $r.IdentityReference.Translate([System.Security.Principal.SecurityIdentifier]).Value
        if (@('S-1-1-0', 'S-1-5-11', 'S-1-5-32-545') -contains $sid) { throw "STOP: broad access entry $sid on $Path" }
        if ($r.AccessControlType -ne [System.Security.AccessControl.AccessControlType]::Allow) { throw "STOP: non-Allow entry on $Path" }
        if (([int]$r.FileSystemRights -band 0xF0000000) -ne 0) { throw "STOP: generic rights on $Path; comparison undefined" }
        if ($r.InheritanceFlags -ne 'ContainerInherit, ObjectInherit' -or $r.PropagationFlags -ne 'None') { throw "STOP: entry for $sid on $Path is not inherited by children" }
    }
}

function Assert-NsInheritedChildAcl {
    # A child folder or file: inheritance enabled; every entry inherited; the same entries as its root.
    param([string]$Path, [string]$Root)
    try { $acl = Get-Acl -LiteralPath $Path } catch { throw "STOP: access control of $Path unreadable: $($_.Exception.Message)" }
    if ($acl.AreAccessRulesProtected) { throw "STOP: inheritance is disabled on $Path" }
    foreach ($r in $acl.Access) { if (-not $r.IsInherited) { throw "STOP: explicit access entry on $Path" } }
    $childKeys = Get-NsAceKeys $Path; $rootKeys = Get-NsAceKeys $Root
    if (($childKeys -join ';') -cne ($rootKeys -join ';')) { throw "STOP: the access entries of $Path differ from $Root" }
}

function New-NsOwnedFolder {
    # A NEW, empty folder directly under a root, inheriting exactly its entries. Never reused.
    param([string]$Root, [string]$Name)
    if ($Name -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') { throw "STOP: folder name '$Name' is not allowed" }
    Assert-NsNoReparsePath $Root 'folder root'                       # 2026-12-07: the root and its ancestors are plain directories
    $path = [System.IO.Path]::Combine($Root, $Name)
    try { [void](New-Item -ItemType Directory -Path $path -ErrorAction Stop) }
    catch { throw "STOP: folder '$path' could not be created new: $($_.Exception.Message)" }
    Assert-NsNoReparsePath $path 'new folder'                        # 2026-12-07
    Assert-NsInheritedChildAcl -Path $path -Root $Root
    if (@(Get-ChildItem -LiteralPath $path -Force).Count -ne 0) { throw "STOP: new folder '$path' is not empty" }
    return $path
}

function Get-NsEvidencePath {
    # A new file name directly inside $Ev; STOP if the name is unsafe or the file exists.
    param([string]$Name)
    if ($Name -cnotmatch '^[a-z0-9][a-z0-9._-]*$') { throw "STOP: evidence name '$Name' is not allowed" }
    $path = [System.IO.Path]::Combine($Ev, $Name)
    if ([System.IO.Path]::GetDirectoryName($path) -cne $Ev) { throw "STOP: evidence path '$path' is outside $Ev" }
    if ([System.IO.File]::Exists($path) -or [System.IO.Directory]::Exists($path)) { throw "STOP: evidence '$path' already exists" }
    return $path
}

function Get-NsNextEvidenceName {
    # The first unused '<prefix>-<n><suffix>' in $Ev (for repeated recovery; never overwrites).
    param([string]$Prefix, [string]$Suffix)
    for ($n = 1; $n -le 999; $n++) {
        $name = "$Prefix-$n$Suffix"
        $path = [System.IO.Path]::Combine($Ev, $name)
        if (-not [System.IO.File]::Exists($path) -and -not [System.IO.Directory]::Exists($path)) { return $name }
    }
    throw "STOP: no free evidence name for $Prefix"
}

function Write-NsEvidence {
    # Write lines to a NEW evidence file (UTF-8, no BOM, LF). Never overwrites.
    param([string]$Name, [AllowNull()][object[]]$Lines)
    $path = Get-NsEvidencePath $Name
    $text = (@(@($Lines) | Where-Object { $null -ne $_ } | ForEach-Object { [string]$_ }) -join "`n") + "`n"
    $bytes = (New-Object System.Text.UTF8Encoding($false)).GetBytes($text)
    try {
        $fs = [System.IO.File]::Open($path, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
        try { $fs.Write($bytes, 0, $bytes.Length) } finally { $fs.Dispose() }
    } catch { throw "STOP: evidence '$path' could not be created: $($_.Exception.Message)" }
}

function Assert-NsT1Result {
    # The last non-empty stderr line of a T1 helper is the expected mode and result.
    param([string]$StderrPath, [string]$Mode, [string]$Result = 'VERIFIED')
    $lines = Read-NsLines $StderrPath 'T1 stderr'
    $nonEmpty = @($lines | Where-Object { $_ -ne '' })
    if ($nonEmpty.Count -eq 0) { throw "STOP: no T1 result line in $StderrPath" }
    $r = ConvertFrom-NsJson $nonEmpty[$nonEmpty.Count - 1] 'T1 result line'
    if ([string](Get-NsProp $r 'mode') -cne $Mode -or [string](Get-NsProp $r 'result') -cne $Result) {
        throw "STOP: T1 result is $(Get-NsProp $r 'mode')/$(Get-NsProp $r 'result'), expected $Mode/$Result"
    }
}

function Assert-NsManifestBytes {
    # Bytes as T1 writes them (manifest.encode): one printable-ASCII JSON object and exactly one trailing LF.
    param([string]$Path)
    $b = Read-NsBytes $Path 'manifest'
    if ($b.Length -lt 3 -or $b[0] -ne 0x7B -or $b[$b.Length - 2] -ne 0x7D -or $b[$b.Length - 1] -ne 0x0A) { throw "STOP: $Path is not one JSON object ending in a single LF" }
    for ($i = 0; $i -lt $b.Length - 1; $i++) { if ($b[$i] -lt 0x20 -or $b[$i] -gt 0x7E) { throw "STOP: byte $i of $Path is not printable ASCII" } }
}

function Get-NsManifestDatabaseSha256 {
    # The database SHA-256 a manifest records, upper-case.
    param([string]$Path)
    Assert-NsManifestBytes $Path
    $m = ConvertFrom-NsJson ([System.Text.Encoding]::ASCII.GetString((Read-NsBytes $Path 'manifest'))) 'manifest'
    $sha = [string](Get-NsProp (Get-NsProp $m 'database') 'sha256')
    if ($sha -cnotmatch '^[0-9a-fA-F]{64}$') { throw "STOP: $Path records no database SHA-256" }
    return $sha.ToUpperInvariant()
}

function Assert-NsA4Inputs {
    # The owner-approved A4 inputs of the settings block: present, well formed, distinct,
    # and unchanged since this run started (never derived during a run).
    # 2026-12-07: also the approval identity and the approved manifest file name (register section 37).
    # A4-V2B-2 T32 correction: -ValidateOnly checks the values without recording them, before the run folder exists.
    param([switch]$ValidateOnly)
    foreach ($n in @('A4Reference', 'A4Source', 'A4ApprovalIdentity', 'A4ManifestFileName', 'A4ManifestSha256', 'A4DatabaseSha256')) {
        try { $v = Get-Variable -Name $n -ValueOnly } catch { throw "STOP: A4 input `$$n is not defined in the settings block" }
        if ($v -isnot [string] -or [string]::IsNullOrWhiteSpace($v) -or $v -match '[<>|]') { throw "STOP: A4 input `$$n is unset or unsafe" }
    }
    if ($A4ManifestFileName -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') { throw 'STOP: $A4ManifestFileName is not a plain file name' }
    if ($A4ManifestSha256 -cnotmatch '^[0-9A-F]{64}$') { throw 'STOP: $A4ManifestSha256 is not an upper-case SHA-256' }
    if ($A4DatabaseSha256 -cnotmatch '^[0-9A-F]{64}$') { throw 'STOP: $A4DatabaseSha256 is not an upper-case SHA-256' }
    if ($A4ManifestSha256 -ceq $A4DatabaseSha256) { throw 'STOP: the A4 manifest and database hashes are identical' }
    if ($ValidateOnly) { return }
    $recorded = [System.IO.Path]::Combine($Ev, 'a4-inputs.txt')
    $now = @("reference $A4Reference", "source $A4Source", "approval-identity $A4ApprovalIdentity", "manifest-file-name $A4ManifestFileName",
             "manifest-sha256 $A4ManifestSha256", "database-sha256 $A4DatabaseSha256")
    if ([System.IO.File]::Exists($recorded)) {
        if (((Read-NsLines $recorded 'A4 inputs record') -join "`n") -cne ($now -join "`n")) { throw 'STOP: the A4 inputs changed during this run' }
    } else {
        Write-NsEvidence -Name 'a4-inputs.txt' -Lines $now
    }
}

function Assert-NsApprovedManifestFile {
    # Before every use of the approved manifest: present, read-only, T1 bytes, SHA-256 equal to A4,
    # and the database SHA-256 it records equal to A4's. (A4-V2B-2 T32 correction: separated, unchanged, so that
    # Start-NsRun can tell a manifest failure from an A4 authorization refusal before the run folder exists.)
    param([string]$Path)
    Assert-NsA4Inputs -ValidateOnly:($null -eq $Ev)                  # before the run folder: validated, not recorded
    if (-not [System.IO.File]::Exists($Path)) { throw "STOP: approved manifest $Path is missing" }
    # 2026-12-07: the A4 file, directly in the OD-4 approved directory, with no reparse component (register section 37)
    $full = Resolve-NsFullPath $Path 'approved manifest'
    if ([System.IO.Path]::GetDirectoryName($full) -ine (Resolve-NsFullPath $ApprovedManifestDir 'approved manifest directory (OD-4)') -or
        [System.IO.Path]::GetFileName($full) -cne $A4ManifestFileName) { throw "STOP: approved manifest $Path is not the A4 file in the OD-4 approved manifest directory" }
    Assert-NsNoReparsePath $full 'approved manifest' -Leaf File
    if (-not (Get-Item -LiteralPath $Path).IsReadOnly) { throw "STOP: approved manifest $Path is not read-only" }
    if ((Get-NsSha256 $Path 'approved manifest') -cne $A4ManifestSha256) { throw "STOP: approved manifest $Path does not match A4" }
    if ((Get-NsManifestDatabaseSha256 $Path) -cne $A4DatabaseSha256) { throw 'STOP: the approved manifest and A4 disagree on the database SHA-256' }
}

function Assert-NsApprovedManifest {
    # Before every use of the approved manifest: the file checks above, then the A4 gate.
    param([string]$Path)
    Assert-NsApprovedManifestFile -Path $Path
    # A4-V2B-2 (register section 45): the checks above compare the settings cross-check values only. Before this use
    # the production A4 preflight must verify the signed approval for this exact manifest again.
    $use = if ([string]$script:NsCurrentStep -cmatch '^[a-z0-9][a-z0-9-]*$') { [string]$script:NsCurrentStep } else { 'manifest-use' }
    Assert-NsA4Gate -CandidateManifestPath $Path -Use $use
}

function Import-NsA4Preflight {
    # A4-V2B-2 (register section 45): load the reviewed A4 verifier and preflight once per procedure script, from
    # the A1 directory, after checking each module file's SHA-256 against its A1 value. Nothing else is loaded.
    if ($null -ne (Get-Variable -Name NsA4Loaded -Scope Script -ErrorAction SilentlyContinue)) { return }
    $root = Resolve-NsFullPath $A4ModuleRoot 'A4 module directory (A1)'
    Assert-NsNoReparsePath $root 'A4 module directory'
    foreach ($pair in @(@('NorthstarA4Verifier.psm1', $A4VerifierModuleSha256), @('NorthstarA4Preflight.psm1', $A4PreflightModuleSha256))) {
        $file = [System.IO.Path]::Combine($root, $pair[0])
        Assert-NsNoReparsePath $file "A4 module $($pair[0])" -Leaf File
        if ([string]$pair[1] -cnotmatch '^[0-9A-F]{64}$') { throw "STOP: the A1 SHA-256 of $($pair[0]) is unset or not upper-case" }
        if ((Get-NsSha256 $file "A4 module $($pair[0])") -cne $pair[1]) { throw "STOP: $($pair[0]) differs from the reviewed module recorded in A1" }
    }
    Import-Module ([System.IO.Path]::Combine($root, 'NorthstarA4Preflight.psm1')) -Force
    if ($null -eq (Get-Command Assert-NsA4Preflight -ErrorAction SilentlyContinue)) { throw 'STOP: the A4 production preflight is not available' }
    $script:NsA4Loaded = $true
}

function Get-NsA4RuntimeFile {
    # A plain file name inside the A1 runtime copy directory.
    param([string]$Name, [string]$What)
    if ([string]$Name -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') { throw "STOP: the $What file name is unset or not a plain file name" }
    return [System.IO.Path]::Combine((Resolve-NsFullPath $A4RuntimeDir 'A4 runtime directory (A1)'), $Name)
}

function Get-NsA4PreRunWorkRoot {
    # A4-V2B-2 T32 correction: the verifier's transient work directory for the run-start verification, which runs
    # before the run folder exists. An existing, empty, reparse-free A1 directory outside every Equity root and every
    # A4 input directory. It is never a trust input: the verifier makes one private subfolder there and removes it.
    $root = Resolve-NsFullPath $A4PreRunWorkRoot 'A4 pre-run work root (A1)'
    Assert-NsNoReparsePath $root 'A4 pre-run work root'
    foreach ($o in @(@($EvidenceRoot, 'evidence root'), @($BackupRoot, 'backup root'), @($FuturesDeploy, 'Futures deployment folder'), @($FuturesEvidenceRoot, 'Futures evidence root'),
                     @($SourceWorkspace, 'source workspace'), @($ApprovedManifestDir, 'approved manifest directory (OD-4)'), @($A4RuntimeDir, 'A4 runtime directory (A1)'), @($A4ModuleRoot, 'A4 module directory (A1)'))) {
        if (Test-NsPathOverlap $root $o[0] 'A4 pre-run work root' $o[1]) { throw "STOP: the A4 pre-run work root overlaps the $($o[1])" }
    }
    if (@([System.IO.Directory]::GetFileSystemEntries($root)).Count -ne 0) { throw 'STOP: the A4 pre-run work root is not empty (an interrupted verification?); owner review' }
    return $root
}

function Get-NsA4Request {
    # A4-V2B-2: the executor's proposal for one A4 use. Every value is untrusted: the candidate's own identities read
    # from the candidate file, the local runtime copies and the settings. The authority comes only from the production
    # preflight's own resolver, never from here. A run's first verification inventory (a4-verified.txt) is passed back
    # so that the verifier refuses any input changed between uses (V14); it is never an authority.
    # -PreRun (T32 correction): the run-start verification, before the run folder exists: the A1 pre-run work root,
    # and no earlier inventory.
    param([string]$CandidateManifestPath, [switch]$PreRun)
    $candidate = Resolve-NsFullPath $CandidateManifestPath 'A4 candidate manifest'
    Assert-NsNoReparsePath $candidate 'A4 candidate manifest' -Leaf File
    Assert-NsNoReparsePath (Resolve-NsFullPath $A4RuntimeDir 'A4 runtime directory (A1)') 'A4 runtime directory'
    $chain = [string[]]@($A4ChainRecordFiles | ForEach-Object { Get-NsA4RuntimeFile $_ 'A4 chain record' })
    if ($chain.Count -eq 0) { throw 'STOP: no A4 chain record file is named' }
    $approval = Get-NsA4RuntimeFile $A4ApprovalRecordFile 'A4 approval record'
    $reference = Get-NsA4RuntimeFile $A4ReferenceFile 'A4 current-approval reference'
    $a = @{
        RunId = $A4CandidateRunId; ServedVolume = $Served; A1Reference = $A4A1Reference
        ServedVolumeAnchorPath = (Resolve-NsFullPath $ServedAnchorPath 'served-volume anchor'); ManifestPath = $candidate
        ManifestDirectory = $ApprovedManifestDir; ManifestFileName = $A4ManifestFileName
        CandidateDatabaseSha256 = (Get-NsManifestDatabaseSha256 $candidate).ToLowerInvariant()
        ApprovalRecordPath = $approval; ApprovalSignaturePath = "$approval.sig"
        ChainRecordPaths = $chain; ChainSignaturePaths = [string[]]@($chain | ForEach-Object { "$_.sig" })
        CurrentReferencePath = $reference; CurrentReferenceSignaturePath = "$reference.sig"
        AllowedSignersPath = (Get-NsA4RuntimeFile 'allowed_signers' 'A4 trust anchor'); KeyStatesPath = (Get-NsA4RuntimeFile 'key-states.txt' 'A4 key states')
        SshKeygenPath = (Resolve-NsFullPath $A4SshKeygenPath 'ssh-keygen (A1)'); WorkRoot = $(if ($PreRun) { Get-NsA4PreRunWorkRoot } else { $Ev })
    }
    if ($PreRun) { return New-NsA4PreflightRequest @a }
    $verified = [System.IO.Path]::Combine($Ev, 'a4-verified.txt')
    if ([System.IO.File]::Exists($verified)) {
        $a.PriorInventory = [string[]]@((Read-NsLines $verified 'A4 verification evidence') | Where-Object { $_.StartsWith('inventory ', [System.StringComparison]::Ordinal) } | ForEach-Object { $_.Substring(10) })
    }
    return New-NsA4PreflightRequest @a
}

function Assert-NsA4Gate {
    # A4-V2B-2 (register section 45): the A4 entry boundary, before any A4-gated effect and before every use of the
    # approved manifest. It asks only the PRODUCTION preflight (Assert-NsA4Preflight), which STOPs unless the
    # independently authenticated authority verifies this exact candidate. That authority is UNAVAILABLE until A4-P11
    # is approved and host protection is verified, so this gate STOPs today. It never uses a test-only entrypoint,
    # never signs, never derives authority from the candidate or the settings, and records success evidence only
    # after a production VERIFIED result. a4-verified.txt is evidence, never a trust anchor.
    # -PreRun (T32 correction): the run-start use, before the run folder and any Docker call. It writes nothing and
    # returns the evidence lines, which Start-NsRun records once the run folder exists.
    param([string]$CandidateManifestPath, [string]$Use, [switch]$PreRun)
    if ($Use -cnotmatch '^[a-z0-9][a-z0-9-]*$') { throw 'STOP: the A4 use label is not allowed' }
    Import-NsA4Preflight
    $request = Get-NsA4Request -CandidateManifestPath $CandidateManifestPath -PreRun:$PreRun
    $r = Assert-NsA4Preflight -Request $request
    # Defence in depth: only a production VERIFIED result, for this exact candidate, may pass.
    $v = Get-NsProp $r 'Verification'
    if ([string](Get-NsProp $r 'Outcome') -cne 'VERIFIED' -or (Get-NsProp $r 'MayProceed') -ne $true -or (Get-NsProp $r 'TestOnly') -ne $false -or
        [string](Get-NsProp $r 'AuthorityClass') -cne 'INDEPENDENTLY-AUTHENTICATED' -or [string](Get-NsProp $v 'Outcome') -cne 'VERIFIED' -or (Get-NsProp $v 'Authorized') -ne $true) {
        throw 'STOP: A4 gate: the preflight did not return a production VERIFIED result'
    }
    $manifestSha = (Get-NsSha256 $CandidateManifestPath 'A4 candidate manifest').ToLowerInvariant()
    if ([string]$v.ManifestSha256 -cne $manifestSha -or [string]$v.DatabaseSha256 -cne $request.CandidateDatabaseSha256) { throw 'STOP: A4 gate: the verified approval is not for this candidate' }
    if ([string]$v.ManifestSha256.ToUpperInvariant() -cne $A4ManifestSha256 -or [string]$v.DatabaseSha256.ToUpperInvariant() -cne $A4DatabaseSha256 -or [string]$v.ApprovalId -cne $A4Reference) {
        throw 'STOP: A4 gate: the verified approval disagrees with the settings cross-check values'
    }
    $lines = @("run $RunId", "use $Use", "candidate-run-id $A4CandidateRunId", "approval-id $($v.ApprovalId)", "trust-epoch $($v.TrustEpoch)",
        "authority-revision $($v.AuthorityRevision)", "reference-sequence $($v.ReferenceSequence)", "reference-sha256 $($v.ReferenceSha256)",
        "manifest-sha256 $($v.ManifestSha256)", "database-sha256 $($v.DatabaseSha256)", "verifier-module-sha256 $A4VerifierModuleSha256",
        "preflight-module-sha256 $A4PreflightModuleSha256", "outcome $($r.Outcome) $($r.Code)", "verified-utc $([DateTime]::UtcNow.ToString('o'))",
        "provenance production preflight Assert-NsA4Preflight; authority class $($r.AuthorityClass)")
    if ($PreRun) {
        if (@([System.IO.Directory]::GetFileSystemEntries($request.WorkRoot)).Count -ne 0) { throw 'STOP: A4 gate: the pre-run work root was not left empty' }
        return ,[string[]]@($lines + @('phase pre-run: verified before the run folder existed and before any Docker call') + @(@($v.Inventory) | ForEach-Object { "inventory $_" }))
    }
    if (-not [System.IO.File]::Exists([System.IO.Path]::Combine($Ev, 'a4-verified.txt'))) {
        Write-NsEvidence -Name 'a4-verified.txt' -Lines ($lines + @(@($v.Inventory) | ForEach-Object { "inventory $_" }))
    } else {
        Write-NsEvidence -Name (Get-NsNextEvidenceName 'a4-use' '.txt') -Lines $lines
    }
}

function Assert-NsManifestDirectory {
    # Added 2026-12-07: the MP3 gates of section 27.5.3, unchanged, shared by MP3 and manifest recovery MR3
    # (section 27.5.4). The A4 file name directly in the OD-4 directory; no reparse component in the directory
    # or any ancestor; no overlap with the evidence, backup, Futures or source-workspace paths; the directory
    # and its intermediate parent exactly as approved. It does not test whether the manifest file exists.
    param([string]$ManifestFull)
    $manifestDir = [System.IO.Path]::GetDirectoryName($ManifestFull)
    if ($manifestDir -ine (Resolve-NsFullPath $ApprovedManifestDir 'approved manifest directory (OD-4)')) { throw 'STOP: the manifest path is not directly in the OD-4 approved manifest directory' }
    if ([System.IO.Path]::GetFileName($ManifestFull) -cne $A4ManifestFileName) { throw 'STOP: the manifest file name differs from the name A4 approves' }
    Assert-NsNoReparsePath $manifestDir 'approved manifest directory'
    foreach ($o in @(@($EvidenceRoot, 'evidence root'), @($BackupRoot, 'backup root'), @($FuturesDeploy, 'Futures deployment folder'), @($FuturesEvidenceRoot, 'Futures evidence root'), @($SourceWorkspace, 'source workspace'))) {
        if (Test-NsPathOverlap $manifestDir $o[0] 'manifest folder' $o[1]) { throw "STOP: the manifest folder overlaps the $($o[1])" }
    }
    Assert-NsRestrictedRoot -Path $manifestDir
    Assert-NsApprovedAcl -Path $manifestDir -Approved $ApprovedAclManifestDir -What 'approved manifest directory' -Root
    Assert-NsApprovedAcl -Path ([System.IO.Path]::GetDirectoryName($manifestDir)) -Approved $ApprovedAclManifestParent -What 'intermediate directory'
}

function Assert-NsImageIdentity {
    # NV2: the pinned image, user northstar, VOLUME /data, no entrypoint. Returns the inspect line.
    $line = Invoke-NsDocker @('image', 'inspect', $Image, '--format', '{{.Id}} {{.Config.User}} {{json .Config.Volumes}} {{json .Config.Entrypoint}} {{json .RepoDigests}}')
    if ($line.Count -ne 1 -or $line[0] -cnotmatch ('^' + [regex]::Escape($Image) + ' northstar \{"/data":\{\}\} null \[.*\]$')) { throw 'STOP: the image identity differs (NV2)' }
    return $line[0]
}

function Get-NsVolumeIdentity {
    param([string]$Vol)
    $line = Invoke-NsDocker @('volume', 'inspect', $Vol, '--format', '{{.Name}}|{{.Driver}}|{{.Scope}}|{{.CreatedAt}}|{{json .Labels}}|{{json .Options}}')
    if ($line.Count -ne 1) { throw "STOP: volume $Vol inspection is not one line" }
    $p = $line[0].Split('|')
    if ($p.Count -ne 6) { throw "STOP: volume $Vol inspection is malformed" }
    return [pscustomobject]@{ Name = $p[0]; Driver = $p[1]; Scope = $p[2]; CreatedAt = $p[3]; Labels = $p[4]; Options = $p[5]; Line = $line[0] }
}

function Assert-NsNewVolumeIdentity {
    # NV5: exactly the volume NV4 created: name, local driver and scope, no options, exactly the three labels.
    param([string]$Vol, [string]$Role, [string]$Authorization)
    $id = Get-NsVolumeIdentity $Vol
    if ($id.Name -cne $Vol -or $id.Driver -cne 'local' -or $id.Scope -cne 'local' -or @('null', '{}') -cnotcontains $id.Options) { throw "STOP: volume $Vol identity differs: $($id.Line)" }
    $labels = ConvertFrom-NsJson $id.Labels 'volume labels'
    $want = [ordered]@{ 'northstar.equity.authorization' = $Authorization; 'northstar.equity.role' = $Role; 'northstar.od7.run' = $RunId }
    $names = @($labels.PSObject.Properties | ForEach-Object { $_.Name })
    if ($names.Count -ne 3) { throw "STOP: volume $Vol has $($names.Count) labels, expected 3" }
    foreach ($k in $want.Keys) { if ([string](Get-NsProp $labels $k) -cne $want[$k]) { throw "STOP: volume $Vol label $k differs" } }
    return $id
}

function Get-NsVolumeAnchor {
    # The anchor line recorded at NV8 and re-checked at PB5, B1 and R4.
    param([string]$Vol)
    $line = Invoke-NsDocker @('volume', 'inspect', $Vol, '--format', '{{.Name}} {{.CreatedAt}} {{json .Labels}}')
    if ($line.Count -ne 1 -or -not $line[0].StartsWith("$Vol ", [System.StringComparison]::Ordinal)) { throw "STOP: volume $Vol anchor is not one line" }
    return $line[0]
}

function Assert-NsVolumeAnchor {
    param([string]$Vol, [string]$AnchorPath)
    if (-not (Test-NsPathOverlap $AnchorPath $EvidenceRoot 'anchor file' 'evidence root')) { throw 'STOP: the anchor file is not under the evidence root' }
    $a = Read-NsLines $AnchorPath 'NV8 anchor'
    if ($a.Count -ne 1) { throw 'STOP: the NV8 anchor file is not one line' }
    if ((Get-NsVolumeAnchor $Vol) -cne $a[0]) { throw "STOP: volume $Vol differs from its NV8 anchor" }
}

function Assert-NsVolumeNameUnused {
    # NV1: the naming policy holds; the name is no Futures volume, absent now, and in no earlier run's records.
    param([string]$Vol)
    if ($Vol -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_.-]+$') { throw "STOP: volume name '$Vol' is not allowed" }
    if ($VolumeNamePolicy -ceq 'run-id') { if (-not $Vol.EndsWith("-$RunId", [System.StringComparison]::Ordinal)) { throw "STOP: volume name '$Vol' does not end with -$RunId" } }
    elseif ($VolumeNamePolicy -cne 'ledger-only') { throw 'STOP: the volume naming policy is not approved (section 27.11, item 3)' }
    if ($FuturesVolumes -ccontains $Vol) { throw "STOP: '$Vol' is a Futures volume" }
    $present = Get-NsVolumeSet
    if ($present -ccontains $Vol) { throw "STOP: volume '$Vol' already exists" }
    foreach ($run in @(Get-ChildItem -LiteralPath $EvidenceRoot -Directory -Force)) {
        $f = [System.IO.Path]::Combine($run.FullName, 'volume-name.txt')
        if ([System.IO.File]::Exists($f)) {
            if ((Read-NsLines $f 'volume-name record') -ccontains $Vol) { throw "STOP: volume name '$Vol' was used by run $($run.Name); names are never reused" }
        }
    }
}

function ConvertFrom-NsMountArgs {
    # The step's --mount arguments as objects: Type, Source, Target, ReadOnly, SizeBytes, Mode.
    param([string[]]$Mounts)
    if ($Mounts.Count -eq 0 -or ($Mounts.Count % 2) -ne 0) { throw 'STOP: the mount arguments are not --mount pairs' }
    $map = New-Object 'System.Collections.Generic.List[object]'
    $targets = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    for ($i = 0; $i -lt $Mounts.Count; $i += 2) {
        if ($Mounts[$i] -cne '--mount') { throw "STOP: unexpected mount argument '$($Mounts[$i])'" }
        $kv = @{}; $ro = $false
        foreach ($part in $Mounts[$i + 1].Split(',')) {
            if ($part -ceq 'readonly') { $ro = $true; continue }
            $eq = $part.IndexOf('=')
            if ($eq -lt 1) { throw "STOP: malformed mount option '$part'" }
            $k = $part.Substring(0, $eq); $v = $part.Substring($eq + 1)
            if (@('type', 'source', 'target', 'tmpfs-size', 'tmpfs-mode') -cnotcontains $k -or $kv.ContainsKey($k)) { throw "STOP: mount option '$k' is not allowed or repeated" }
            $kv[$k] = $v
        }
        foreach ($k in @('type', 'target')) { if (-not $kv.ContainsKey($k)) { throw "STOP: mount without $k" } }
        $m = [pscustomobject]@{ Type = $kv['type']; Source = $null; Target = $kv['target']; ReadOnly = $ro; SizeBytes = $null; Mode = $null }
        if ($m.Type -ceq 'tmpfs') {
            if ($kv.ContainsKey('source') -or $ro) { throw 'STOP: a tmpfs mount has a source or readonly' }
            $m.SizeBytes = [int64]$kv['tmpfs-size']; $m.Mode = [Convert]::ToInt32($kv['tmpfs-mode'], 8)
        } else {
            if (-not $kv.ContainsKey('source') -or $kv.ContainsKey('tmpfs-size') -or $kv.ContainsKey('tmpfs-mode')) { throw 'STOP: a volume or bind mount needs a source and no tmpfs options' }
            $m.Source = $kv['source']
        }
        if (-not $targets.Add($m.Target)) { throw "STOP: two mounts target $($m.Target)" }
        $map.Add($m)
    }
    return ,$map.ToArray()
}

function Assert-NsMountPolicy {
    # Before create: only approved sources, no Futures resource, writable only where the step allows,
    # and /data always covered (a tmpfs, or NV6's own volume).
    param([string]$Step, [object[]]$Map)
    $writable = @{ 'nv6-init' = '/data'; 'p1-build' = '/equity'; 'sl5-seal' = '/equity'; 'b3-copy' = '/backup'; 'r10-restore' = '/equity'; 'cv4-candidate' = '/capture' }
    $dataCovered = $false
    foreach ($m in $Map) {
        if ($m.Type -ceq 'volume') {
            if ($m.Source -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_.-]+$') { throw "STOP: volume source '$($m.Source)' is not a volume name" }
            if ($FuturesVolumes -ccontains $m.Source) { throw "STOP: $Step would mount Futures volume $($m.Source)" }
            if ($m.Target -ceq '/data') { if ($Step -cne 'nv6-init') { throw "STOP: only NV6 mounts a volume at /data" }; $dataCovered = $true }
        } elseif ($m.Type -ceq 'bind') {
            Assert-NsNoReparsePath $m.Source "bind source of $Step" -Leaf Any   # 2026-12-07: exists; no reparse component
            foreach ($f in @($FuturesDeploy, $FuturesEvidenceRoot)) { if (Test-NsPathOverlap $m.Source $f 'bind source' 'Futures path') { throw "STOP: $Step would bind Futures path $($m.Source)" } }
            $ok = (Test-NsPathOverlap $m.Source $BackupRoot 'bind source' 'backup root') -and ((Resolve-NsFullPath $m.Source 'bind source').Length -gt (Resolve-NsFullPath $BackupRoot 'backup root').Length)
            if (-not $ok) { $ok = (Test-NsPathOverlap $m.Source $EvidenceRoot 'bind source' 'evidence root') -and ((Resolve-NsFullPath $m.Source 'bind source').Length -gt (Resolve-NsFullPath $EvidenceRoot 'evidence root').Length) }
            $isManifest = $false
            if (-not $ok) { $isManifest = (Resolve-NsFullPath $m.Source 'bind source') -ieq (Resolve-NsFullPath $Manifest 'approved manifest path'); $ok = $isManifest }
            if (-not $ok) { throw "STOP: bind source $($m.Source) is not a backup or drill folder, a run evidence path or the approved manifest" }
            # A4-V2B-2 (register section 45): a helper that mounts the approved manifest re-verifies A4 first (MP8)
            if ($isManifest) { Assert-NsApprovedManifest -Path $Manifest }
        } elseif ($m.Type -ceq 'tmpfs') {
            if ($m.Target -cne '/data' -or $m.SizeBytes -ne 1048576 -or $m.Mode -ne 448) { throw "STOP: unexpected tmpfs at $($m.Target)" }
            $dataCovered = $true
        } else { throw "STOP: mount type '$($m.Type)' is not allowed" }
        if (-not $m.ReadOnly -and $m.Type -cne 'tmpfs') {
            if (-not $writable.ContainsKey($Step) -or $writable[$Step] -cne $m.Target) { throw "STOP: $Step may not mount $($m.Target) writable" }
        }
    }
    if ($Step -ceq 'nv6-init' -and $Map.Count -ne 1) { throw 'STOP: NV6 must have exactly one mount' }
    if (-not $dataCovered) { throw "STOP: $Step leaves /data uncovered (anonymous volume)" }
}

function Get-NsMountKey {
    param([string]$Type, [AllowNull()][string]$Source, [string]$Target, [bool]$ReadOnly, $SizeBytes, $Mode)
    $src = $Source
    if ($Type -ceq 'bind') { $src = (Resolve-NsFullPath $Source 'bind source').ToLowerInvariant() }
    return "$Type|$src|$Target|$ReadOnly|$SizeBytes|$Mode"
}

function Assert-NsHelperConfig {
    # H-2: STOP before start unless Docker recorded exactly the helper this run asked for.
    param([string]$Id, [string]$Step, [object[]]$Map, [string[]]$Command)
    $name = Invoke-NsDocker @('container', 'inspect', $Id, '--format', '{{.Name}}')
    $img  = Invoke-NsDocker @('container', 'inspect', $Id, '--format', '{{.Image}}')
    $cfgT = Invoke-NsDocker @('container', 'inspect', $Id, '--format', '{{json .Config}}')
    $hcT  = Invoke-NsDocker @('container', 'inspect', $Id, '--format', '{{json .HostConfig}}')
    $mntT = Invoke-NsDocker @('container', 'inspect', $Id, '--format', '{{json .Mounts}}')
    Write-NsEvidence -Name "$Step.config.json" -Lines $cfgT
    Write-NsEvidence -Name "$Step.hostconfig.json" -Lines $hcT
    Write-NsEvidence -Name "$Step.mounts.json" -Lines $mntT
    if ($name.Count -ne 1 -or $name[0] -cne "/$RunId-$Step") { throw "STOP: $Step container name differs" }
    if ($img.Count -ne 1 -or $img[0] -cne $Image) { throw "STOP: $Step image differs" }
    if ($cfgT.Count -ne 1 -or $hcT.Count -ne 1 -or $mntT.Count -ne 1) { throw "STOP: $Step inspection is not one line per field" }
    $cfg = ConvertFrom-NsJson $cfgT[0] "$Step Config"
    $hc  = ConvertFrom-NsJson $hcT[0] "$Step HostConfig"
    $eff = ConvertFrom-NsJson $mntT[0] "$Step Mounts"
    # Identity and ownership
    $labels = Get-NsProp $cfg 'Labels'
    if ([string](Get-NsProp $labels 'northstar.od7.run') -cne $RunId -or [string](Get-NsProp $labels 'northstar.od7.step') -cne $Step) { throw "STOP: $Step run labels differ" }
    foreach ($p in @($labels.PSObject.Properties)) {
        if ($p.Name -like 'com.docker.compose.*') { throw "STOP: $Step carries Compose label $($p.Name)" }
        if ($p.Name -like 'northstar.*' -and @('northstar.od7.run', 'northstar.od7.step') -cnotcontains $p.Name) { throw "STOP: $Step carries unexpected label $($p.Name)" }
    }
    # User, command, environment
    if ([string](Get-NsProp $cfg 'User') -cne '10001') { throw "STOP: $Step user is not 10001" }
    if ($null -ne (Get-NsProp $cfg 'Entrypoint')) { throw "STOP: $Step has an entrypoint" }
    $cmdV = Get-NsProp $cfg 'Cmd'; $cmd = @($cmdV)      # assigned first: @( ) around the call would nest the array
    if (($cmd -join "`0") -cne ($Command -join "`0")) { throw "STOP: $Step command differs" }
    if ($null -eq $script:NsImageEnv) {
        $envT = Invoke-NsDocker @('image', 'inspect', $Image, '--format', '{{json .Config.Env}}')
        if ($envT.Count -ne 1) { throw 'STOP: image environment inspection is not one line' }
        $ie = ConvertFrom-NsJson $envT[0] 'image Env'; $script:NsImageEnv = @($ie)
    }
    $envV = Get-NsProp $cfg 'Env'; $env = @($envV)
    foreach ($e in $env) { if ([string]$e -like 'NORTHSTAR_*') { throw "STOP: $Step has a NORTHSTAR_ variable" } }
    $ea = [string[]]@($env); $ia = [string[]]@($script:NsImageEnv)
    [System.Array]::Sort($ea, [System.StringComparer]::Ordinal); [System.Array]::Sort($ia, [System.StringComparer]::Ordinal)
    if (($ea -join "`0") -cne ($ia -join "`0")) { throw "STOP: $Step environment is not exactly the image's" }
    # Isolation and privilege
    if ([string](Get-NsProp $hc 'NetworkMode') -cne 'none') { throw "STOP: $Step network is not none" }
    if ((Get-NsProp $hc 'ReadonlyRootfs') -ne $true) { throw "STOP: $Step root filesystem is not read-only" }
    if ((Get-NsProp $hc 'Privileged') -eq $true) { throw "STOP: $Step is privileged" }
    $capDrop = Get-NsProp $hc 'CapDrop'; if ((@($capDrop) -join ',') -cne 'ALL') { throw "STOP: $Step does not drop exactly ALL capabilities" }
    $capAdd = Get-NsProp $hc 'CapAdd'; if ($null -ne $capAdd -and @($capAdd).Count -ne 0) { throw "STOP: $Step adds capabilities" }
    $secOpt = Get-NsProp $hc 'SecurityOpt'; if ((@($secOpt) -join ',') -cne 'no-new-privileges:true') { throw "STOP: $Step security options differ" }
    if ([string](Get-NsProp (Get-NsProp $hc 'RestartPolicy') 'Name') -cne 'no') { throw "STOP: $Step restart policy is not no" }
    if ((Get-NsProp $hc 'AutoRemove') -eq $true) { throw "STOP: $Step is auto-removed" }
    foreach ($f in @('Binds', 'VolumesFrom', 'Devices', 'Links', 'ExtraHosts')) { $fv = Get-NsProp $hc $f; if ($null -ne $fv -and @($fv).Count -ne 0) { throw "STOP: $Step has $f" } }
    $tmpfsFlag = Get-NsProp $hc 'Tmpfs'
    if ($null -ne $tmpfsFlag -and @($tmpfsFlag.PSObject.Properties).Count -ne 0) { throw "STOP: $Step has --tmpfs mounts" }
    $ports = Get-NsProp $hc 'PortBindings'
    if ($null -ne $ports -and @($ports.PSObject.Properties).Count -ne 0) { throw "STOP: $Step has port bindings" }
    foreach ($f in @('PidMode', 'UsernsMode', 'UTSMode')) { if (-not [string]::IsNullOrEmpty([string](Get-NsProp $hc $f))) { throw "STOP: $Step $f is set" } }
    if (@('', 'private', 'none') -cnotcontains [string](Get-NsProp $hc 'IpcMode')) { throw "STOP: $Step IPC mode is shared" }
    # Requested mounts: exactly the step's map
    $want = New-Object 'System.Collections.Generic.List[string]'
    foreach ($m in $Map) { $want.Add((Get-NsMountKey $m.Type $m.Source $m.Target $m.ReadOnly $m.SizeBytes $m.Mode)) }
    $got = New-Object 'System.Collections.Generic.List[string]'
    $hcMounts = Get-NsProp $hc 'Mounts'
    foreach ($m in @($hcMounts)) {
        if ($null -eq $m) { continue }
        $t = [string](Get-NsProp $m 'Type'); $ro = ((Get-NsProp $m 'ReadOnly') -eq $true)
        $tmp = Get-NsProp $m 'TmpfsOptions'
        $size = $null; $mode = $null; $src = [string](Get-NsProp $m 'Source')
        if ($t -ceq 'tmpfs') { $size = [int64](Get-NsProp $tmp 'SizeBytes'); $mode = [int](Get-NsProp $tmp 'Mode'); $src = $null }
        $got.Add((Get-NsMountKey $t $src ([string](Get-NsProp $m 'Target')) $ro $size $mode))
    }
    $wa = $want.ToArray(); $ga = $got.ToArray()
    [System.Array]::Sort($wa, [System.StringComparer]::Ordinal); [System.Array]::Sort($ga, [System.StringComparer]::Ordinal)
    if (($wa -join "`n") -cne ($ga -join "`n")) { throw "STOP: $Step requested mounts differ from the step's mount map" }
    # Effective mounts before start: type, destination, read-write and volume name match; nothing extra.
    $byTarget = @{}; foreach ($m in $Map) { $byTarget[$m.Target] = $m }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($e in @($eff)) {
        if ($null -eq $e) { continue }
        $dest = [string](Get-NsProp $e 'Destination'); $type = [string](Get-NsProp $e 'Type')
        if (-not $byTarget.ContainsKey($dest)) { throw "STOP: $Step has an unexpected effective mount at $dest" }
        $m = $byTarget[$dest]
        if ($type -cne $m.Type) { throw "STOP: $Step effective mount at $dest is $type, expected $($m.Type)" }
        if ($type -cne 'tmpfs' -and ((Get-NsProp $e 'RW') -eq $true) -ne (-not $m.ReadOnly)) { throw "STOP: $Step effective mount at $dest has the wrong read-write mode" }
        if ($type -ceq 'volume' -and [string](Get-NsProp $e 'Name') -cne $m.Source) { throw "STOP: $Step effective volume at $dest differs" }
        [void]$seen.Add($dest)
    }
    foreach ($m in $Map) { if ($m.Type -cne 'tmpfs' -and -not $seen.Contains($m.Target)) { throw "STOP: $Step effective mounts lack $($m.Target)" } }
}

function Invoke-NsHelper {
    # H-1 to H-4 for one one-shot helper. Any STOP leaves the helper for Invoke-NsPostRun.
    param([string]$Step, [string[]]$Mounts, [string[]]$Command, [int[]]$ExpectedExitCodes = @(0))
    if ($Step -cnotmatch '^[a-z0-9][a-z0-9-]*$') { throw "STOP: step name '$Step' is not allowed" }
    $script:NsCurrentStep = $Step
    $map = ConvertFrom-NsMountArgs $Mounts
    Assert-NsMountPolicy -Step $Step -Map $map
    $before = Get-NsVolumeSet
    # H-1
    $create = @('container', 'create', '--pull', 'never', '--name', "$RunId-$Step",
                '--label', "northstar.od7.run=$RunId", '--label', "northstar.od7.step=$Step",
                '--user', '10001', '--network', 'none', '--read-only',
                '--cap-drop', 'ALL', '--security-opt', 'no-new-privileges:true', '--restart', 'no') + $Mounts + @($Image) + $Command
    $out = Invoke-NsDocker $create
    if ($out.Count -ne 1 -or $out[0] -cnotmatch '^[0-9a-f]{64}$') { throw "STOP: $Step create did not return one container ID" }
    $id = $out[0]
    Write-NsEvidence -Name "$Step.id.txt" -Lines @($id)
    # H-2: nothing starts unless every check passes
    Assert-NsHelperConfig -Id $id -Step $Step -Map $map -Command $Command
    $now = Get-NsVolumeSet
    Assert-NsSetDelta -Before $before -After $now
    # H-3: started once; signals are not forwarded (an interrupted procedure is FAILED; section 27.3)
    $global:LASTEXITCODE = -1
    & docker container start --attach --sig-proxy=false $id | Out-Null
    $state = Invoke-NsDocker @('container', 'inspect', $id, '--format', '{{.State.Status}} {{.State.ExitCode}} {{.State.OOMKilled}}')
    Write-NsEvidence -Name "$Step.state.txt" -Lines $state
    $stdout = Get-NsEvidencePath "$Step.stdout.txt"
    $stderr = Get-NsEvidencePath "$Step.stderr.txt"
    $global:LASTEXITCODE = -1
    cmd /d /c "docker container logs $id 1> `"$stdout`" 2> `"$stderr`""
    if ($LASTEXITCODE -ne 0 -or -not [System.IO.File]::Exists($stdout) -or -not [System.IO.File]::Exists($stderr)) { throw "STOP: the output of $Step was not collected" }
    $sm = $null
    if ($state.Count -eq 1) { $sm = [regex]::Match($state[0], '^exited ([0-9]+) false$') }
    if ($null -eq $sm -or -not $sm.Success) { throw "STOP: $Step ended '$($state -join ' ')', not a clean exit" }
    $exit = [int]$sm.Groups[1].Value
    if ($ExpectedExitCodes -notcontains $exit) { throw "STOP: $Step exited $exit, expected $($ExpectedExitCodes -join '|')" }
    # H-4
    $rm = Invoke-NsDocker @('container', 'rm', $id)
    if ($rm.Count -ne 1 -or $rm[0] -cne $id) { throw "STOP: $Step was not removed" }
    $left = Invoke-NsDocker @('container', 'ls', '--all', '--no-trunc', '--filter', "id=$id", '--format', '{{.ID}}')
    if ($left.Count -ne 0) { throw "STOP: $Step still exists" }
    $after = Get-NsVolumeSet
    Assert-NsSetDelta -Before $before -After $after
    return [pscustomobject]@{ Id = $id; StdoutPath = $stdout; StderrPath = $stderr; ExitCode = $exit }
}

function Test-NsRunClosed {
    param([string]$RunPath)
    if ([System.IO.File]::Exists([System.IO.Path]::Combine($RunPath, 'run-complete.txt'))) { return $true }
    foreach ($f in @(Get-ChildItem -LiteralPath $RunPath -Filter 'post-run-*.txt' -File -Force)) {
        if ((Read-NsLines $f.FullName 'post-run record') -ccontains 'outcome RECOVERED') { return $true }
    }
    return $false
}

function Initialize-NsRunRoot {
    Assert-NsSession
    $script:NsImageEnv = $null; $script:NsCurrentStep = 'h0'
    if ($RunId -cnotmatch '^northstar-od7-[a-z0-9]+-[0-9]{8}t[0-9]{6}z-[0-9a-f]{8}$') { throw 'STOP: <RUN_ID> is malformed' }
    if ($null -eq (Get-Command docker -CommandType Application -ErrorAction SilentlyContinue)) { throw 'STOP: the Docker CLI is not on PATH' }
    $script:EvidenceRoot = Resolve-NsFullPath $EvidenceRoot 'evidence root'
    if (-not [System.IO.Directory]::Exists($script:EvidenceRoot)) { throw 'STOP: the evidence root does not exist' }
    $others = @(@($BackupRoot, 'backup root'), @($FuturesDeploy, 'Futures deployment folder'), @($FuturesEvidenceRoot, 'Futures evidence root'), @($SourceWorkspace, 'source workspace'))
    # 2026-12-07: every compared path exists and has no reparse component, so the string comparison below is physical
    Assert-NsNoReparsePath $script:EvidenceRoot 'evidence root'
    foreach ($o in $others) { Assert-NsNoReparsePath $o[0] $o[1] }
    foreach ($o in $others) { if (Test-NsPathOverlap $script:EvidenceRoot $o[0] 'evidence root' $o[1]) { throw "STOP: the evidence root overlaps the $($o[1])" } }
    Assert-NsRestrictedRoot -Path $script:EvidenceRoot
    Assert-NsApprovedAcl -Path $script:EvidenceRoot -Approved $ApprovedAclEvidenceRoot -What 'evidence root' -Root   # 2026-12-07
}

function Start-NsRun {
    # H-0: a new run. STOP if any earlier run is still open or any run-labelled container exists.
    param([string]$Procedure, [string[]]$QuarantineOnFailure = @(), [switch]$RequiresA4)
    Initialize-NsRunRoot
    if ($Procedure -cnotmatch '^[a-z0-9][a-z0-9-]*$') { throw 'STOP: procedure name not allowed' }
    foreach ($q in $QuarantineOnFailure) { if ($q -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_.-]+$') { throw "STOP: quarantine volume name '$q' is not allowed" } }
    $a4Start = $null; $a4Defer = $false
    if ($RequiresA4) {
        # A4-V2B-2 T32 correction (register section 45): authorization before any run folder or Docker call. MP and
        # MR verify their accepted S1 capture ($AcceptedCandidatePath); every other A4 procedure the approved
        # manifest. A refusal STOPs here, like the H-0 checks above: no run folder, no Docker call, no evidence.
        Assert-NsA4Inputs -ValidateOnly
        $script:NsCurrentStep = 'h0-a4'
        $accepted = Get-Variable -Name AcceptedCandidatePath -ValueOnly -ErrorAction SilentlyContinue
        if ($null -ne $accepted) { $a4Candidate = $accepted }
        else {
            $a4Candidate = $Manifest
            # A missing or different approved manifest is a manifest failure (routes 18 and 19, section 27.5.4), not
            # an authorization result: it is recorded in a run folder, which MR2 needs, by the deferred check below.
            try { Assert-NsApprovedManifestFile -Path $Manifest; $a4Defer = $false } catch { $a4Defer = $true }
        }
        if (-not $a4Defer) { $a4Start = Assert-NsA4Gate -CandidateManifestPath $a4Candidate -Use 'run-start' -PreRun }
        $script:NsCurrentStep = 'h0'
    }
    foreach ($d in @(Get-ChildItem -LiteralPath $script:EvidenceRoot -Directory -Force)) {
        if (([int]$d.Attributes -band [int][System.IO.FileAttributes]::ReparsePoint) -ne 0) { throw "STOP: $($d.Name) in the evidence root is a reparse point; it is never followed" }   # 2026-12-07
        if (-not (Test-NsRunClosed $d.FullName)) { throw "STOP: run $($d.Name) is not closed; run the recovery procedure (section 27.3) first" }
    }
    $left = Invoke-NsDocker @('container', 'ls', '--all', '--no-trunc', '--filter', 'label=northstar.od7.run', '--format', '{{.ID}} {{.Names}}')
    if ($left.Count -ne 0) { throw "STOP: run-labelled containers still exist: $($left -join '; ')" }
    $script:Ev = New-NsOwnedFolder -Root $script:EvidenceRoot -Name $RunId
    Write-NsEvidence -Name 'run-state.txt' -Lines @("run $RunId", "procedure $Procedure", "quarantine-on-failure $($QuarantineOnFailure -join ',')",
        "started-utc $([DateTime]::UtcNow.ToString('o'))", "powershell $($PSVersionTable.PSVersion)")
    $script:NsCurrentStep = 'h0'
    Write-NsEvidence -Name 'run-volumes-before.txt' -Lines (Get-NsVolumeSet)
    if ($RequiresA4) {
        Assert-NsA4Inputs
        # The run-start verification's own result, recorded now that the run folder exists. Every later manifest
        # use verifies again against its inventory (V14).
        $script:NsCurrentStep = 'h0-a4'
        if ($a4Defer) { Assert-NsApprovedManifest -Path $Manifest }       # STOPs with the route 18 or 19 message, recorded
        else { Write-NsEvidence -Name 'a4-verified.txt' -Lines $a4Start }
    }
    $script:NsCurrentStep = 'fs1'
    Write-NsEvidence -Name 'fs1-futures-before.txt' -Lines (Get-NsFuturesSnapshot)
}

function Open-NsRun {
    # Recovery: reopen an existing run folder without creating anything.
    Initialize-NsRunRoot
    $path = [System.IO.Path]::Combine($script:EvidenceRoot, $RunId)
    if (-not [System.IO.Directory]::Exists($path)) { throw "STOP: run folder $path does not exist" }
    Assert-NsNoReparsePath $path 'run folder'                        # 2026-12-07
    Assert-NsInheritedChildAcl -Path $path -Root $script:EvidenceRoot
    $script:Ev = $path
    $script:NsCurrentStep = 'recovery'
}

function Write-NsFailure {
    # The procedure's catch block: keep the original error. Never throws.
    param($ErrorRecord)
    $lines = @("step $script:NsCurrentStep", "utc $([DateTime]::UtcNow.ToString('o'))")
    try { $lines += "error $($ErrorRecord.Exception.Message)" } catch { $lines += 'error (message unavailable)' }
    try { $lines += "at $($ErrorRecord.InvocationInfo.PositionMessage)"; $lines += "stack $($ErrorRecord.ScriptStackTrace)" } catch { $lines += 'position unavailable' }
    try { Write-NsEvidence -Name (Get-NsNextEvidenceName 'failure' '.txt') -Lines $lines }
    catch { Write-Host ("FAILURE NOT RECORDED IN EVIDENCE: " + ($lines -join ' | ') + " | " + $_.Exception.Message) }
}

function Invoke-NsPostRun {
    # Always after a procedure (finally), and alone for recovery. Never creates a resource.
    # Removes only this run's created or exited helpers, by exact ID; quarantines on failure; reconciles Futures.
    param([bool]$Completed)
    $issues = New-Object 'System.Collections.Generic.List[string]'
    $log = New-Object 'System.Collections.Generic.List[string]'
    $rec = Get-NsNextEvidenceName 'post-run' '.txt'
    $tag = 'pr' + $rec.Substring(9, $rec.Length - 13)          # post-run-<n>.txt -> pr<n>: artifacts never match post-run-*.txt
    $statePath = [System.IO.Path]::Combine($Ev, 'run-state.txt')
    $quarantine = @()
    if ([System.IO.File]::Exists($statePath)) {
        $q = @((Read-NsLines $statePath 'run state') | Where-Object { $_.StartsWith('quarantine-on-failure ', [System.StringComparison]::Ordinal) })
        if ($q.Count -eq 1) { $quarantine = @($q[0].Substring(22).Split(',') | Where-Object { $_ -ne '' }) } else { $issues.Add('run-state has no quarantine line') }
    } else { $issues.Add('run-state.txt missing: owner review') }
    if (-not $Completed -and @(Get-ChildItem -LiteralPath $Ev -Filter 'failure-*.txt' -File).Count -eq 0) { $log.Add('no failure record: the procedure was interrupted') }
    # Helpers of this run
    $runResources = 0
    try {
        $found = @{}
        foreach ($f in @(@('--filter', "label=northstar.od7.run=$RunId"), @('--filter', "name=$RunId"))) {
            foreach ($c in (Invoke-NsDocker (@('container', 'ls', '--all', '--no-trunc') + $f + @('--format', '{{json .}}')))) {
                $o = ConvertFrom-NsJson $c 'run container'
                $found[[string](Get-NsProp $o 'ID')] = $o
            }
        }
        $runResources += $found.Count
        foreach ($cid in @($found.Keys)) {
            $o = $found[$cid]; $nm = [string](Get-NsProp $o 'Names'); $st = [string](Get-NsProp $o 'State'); $lab = [string](Get-NsProp $o 'Labels')
            $stepName = $null
            if ($nm.StartsWith("$RunId-", [System.StringComparison]::Ordinal)) { $stepName = $nm.Substring($RunId.Length + 1) }
            $identified = ($cid -cmatch '^[0-9a-f]{64}$') -and ($null -ne $stepName) -and ($stepName -cmatch '^[a-z0-9][a-z0-9-]*$') -and
                          ($lab -cmatch ('(^|,)northstar\.od7\.run=' + [regex]::Escape($RunId) + '(,|$)')) -and ($lab -cmatch ('(^|,)northstar\.od7\.step=' + [regex]::Escape([string]$stepName) + '(,|$)'))
            if (-not $identified) { $issues.Add("AMBIGUOUS container $cid '$nm': not removed"); continue }
            if (@('created', 'exited') -cnotcontains $st) { $issues.Add("container $cid ($stepName) is ${st}: not removed; rerun recovery when it has exited"); continue }
            $short = $cid.Substring(0, 12)
            Write-NsEvidence -Name "$tag-$short.state.json" -Lines (Invoke-NsDocker @('container', 'inspect', $cid, '--format', '{{json .State}}'))
            Write-NsEvidence -Name "$tag-$short.mounts.json" -Lines (Invoke-NsDocker @('container', 'inspect', $cid, '--format', '{{json .Mounts}}'))
            $o1 = Get-NsEvidencePath "$tag-$short.stdout.txt"; $o2 = Get-NsEvidencePath "$tag-$short.stderr.txt"
            $global:LASTEXITCODE = -1
            cmd /d /c "docker container logs $cid 1> `"$o1`" 2> `"$o2`""
            if ($LASTEXITCODE -ne 0) { $issues.Add("logs of $cid not collected: not removed"); continue }
            $rm = Invoke-NsDocker @('container', 'rm', $cid)
            if ($rm.Count -ne 1 -or $rm[0] -cne $cid) { $issues.Add("container $cid not removed"); continue }
            $log.Add("removed $st helper $cid ($stepName) after recording it")
        }
    } catch { $issues.Add("helper reconciliation failed: $($_.Exception.Message)") }
    # Volumes: report, never remove
    try {
        $now = Get-NsVolumeSet
        $beforePath = [System.IO.Path]::Combine($Ev, 'run-volumes-before.txt')
        $ours = Invoke-NsDocker @('volume', 'ls', '--filter', "label=northstar.od7.run=$RunId", '--format', '{{.Name}}')
        $runResources += $ours.Count
        if ([System.IO.File]::Exists($beforePath)) {
            $beforeAll = Read-NsLines $beforePath 'volume baseline'; $before = @($beforeAll | Where-Object { $_ -ne '' })
            foreach ($v in $now) { if ($before -cnotcontains $v -and $ours -cnotcontains $v -and $quarantine -cnotcontains $v) { $issues.Add("unexpected volume ${v}: not removed") } }
            foreach ($v in $before) { if ($now -cnotcontains $v) { $issues.Add("volume $v disappeared during the run") } }
        } elseif ($runResources -eq 0) { $log.Add('no volume baseline: the run failed before it and owns no Docker resource') }
        else { $issues.Add('no volume baseline although the run owns Docker resources: volume reconciliation impossible') }
        if (-not $Completed) {
            foreach ($v in $quarantine) {
                $done = $false
                foreach ($qf in @(Get-ChildItem -LiteralPath $Ev -Filter 'quarantine-*.txt' -File)) { if ((Read-NsLines $qf.FullName 'quarantine record')[0] -ceq "QUARANTINED $v") { $done = $true } }
                if ($done) { $log.Add("quarantine of $v already recorded"); continue }
                $spentPath = [System.IO.Path]::Combine($Ev, 'volume-name.txt')
                $spent = [System.IO.File]::Exists($spentPath) -and ((Read-NsLines $spentPath 'volume-name record') -ccontains $v)
                if ($now -ccontains $v) { $ident = Get-NsVolumeAnchor $v }
                elseif ($spent) { $ident = 'NOT CREATED; the name was spent at NV1 and is never reused' }
                else { $log.Add("subject volume $v neither exists nor was named by this run: nothing to quarantine"); continue }
                Write-NsEvidence -Name (Get-NsNextEvidenceName 'quarantine' '.txt') -Lines @("QUARANTINED $v", "identity $ident", "run $RunId", "step $script:NsCurrentStep", 'never mounted writable, sealed, served or reused; disposition by the owner only (Q6)')
                $log.Add("quarantined $v")
            }
        }
    } catch { $issues.Add("volume reconciliation failed: $($_.Exception.Message)") }
    # Futures
    try {
        $fs1 = [System.IO.Path]::Combine($Ev, 'fs1-futures-before.txt')
        if ([System.IO.File]::Exists($fs1)) {
            $after = Get-NsFuturesSnapshot
            Write-NsEvidence -Name "$tag-fs2-futures-after.txt" -Lines $after
            $fs1All = Read-NsLines $fs1 'FS1'; $fs1Lines = @($fs1All | Where-Object { $_ -ne '' })
            try { Assert-NsSetDelta -Before $fs1Lines -After $after -What 'Futures resource' }
            catch { $issues.Add("FUTURES CHANGED: $($_.Exception.Message)") }
        } elseif ($runResources -eq 0) { $log.Add('FS1 not taken: the run failed before FS1 and owns no Docker resource') }
        else { $issues.Add('FS1 missing although the run owns Docker resources: Futures comparison impossible') }
    } catch { $issues.Add("Futures snapshot failed: $($_.Exception.Message)") }
    # Outcome
    if ($issues.Count -eq 0 -and $Completed) { $outcome = 'outcome COMPLETE' }
    elseif ($issues.Count -eq 0) { $outcome = 'outcome RECOVERED' }
    else { $outcome = 'outcome INCOMPLETE' }
    Write-NsEvidence -Name $rec -Lines (@($outcome, "completed $Completed") + @($log) + @($issues | ForEach-Object { "issue $_" }))
    if ($outcome -ceq 'outcome COMPLETE') { Write-NsEvidence -Name 'run-complete.txt' -Lines @("run $RunId complete") }
    if ($outcome -ceq 'outcome INCOMPLETE') { throw "STOP: post-run INCOMPLETE ($($issues.Count) issue(s)); see $rec" }
}
```

TEMPLATE — NOT EXECUTED (the recovery script):

```powershell
# [od7-recovery] Recovery script: after an interruption, or a post-run that ended INCOMPLETE. TEMPLATE — NOT EXECUTED.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
# Paste here, verbatim: the settings block (27.2) with $RunId = the run to recover, the Futures block (27.3.1) and the run library (27.3).
$Ev = $null
Open-NsRun                                    # existing folder only; nothing is created
Invoke-NsPostRun -Completed $false            # a recovered run is FAILED; its subject volume is quarantined
```

**H-1 to H-4: one helper** (`Invoke-NsHelper`). Every container in this section is created, inspected, started once, read and removed by `Invoke-NsHelper`. A template comment "H-1, H-2, H-3, H-4" means one call to it with the step's `$Step`, `$Mounts` and `$Command`. `docker run`, `--rm`, `-v` and `--volume` are never used.
- **Before create: mount policy.** `ConvertFrom-NsMountArgs` parses the step's `--mount` arguments. `Assert-NsMountPolicy` then STOPs, before any container exists, on any of these:
  - a Futures volume;
  - a bind source outside the backup root, the evidence root and the approved manifest file, or touching a Futures path;
  - a writable mount the step is not allowed. Only these are allowed: `nv6-init` `/data`, `p1-build` `/equity`, `sl5-seal` `/equity`, `b3-copy` `/backup`, `r10-restore` `/equity`, `cv4-candidate` `/capture`;
  - `/data` left uncovered.
- **H-1.** `docker container create --pull never` with a fixed profile:
  - name `<RUN_ID>-<step>`, with both run labels;
  - `--user 10001`, `--network none`, `--read-only`;
  - `--cap-drop ALL`, `--security-opt no-new-privileges:true`, `--restart no`.

  The output must be exactly one 64-hex ID.
- **H-2 (`Assert-NsHelperConfig`): executable, before start.** It STOPs unless Docker recorded all of the following, and the volume set is unchanged:
  - **Identity:** the name and both run labels; no Compose label and no other `northstar.*` label; the pinned image.
  - **User and command:** user `10001`; no entrypoint; exactly the step's command.
  - **Environment:** exactly the image's environment, with no `NORTHSTAR_*` variable.
  - **Isolation:** network `none`; read-only root; not privileged; capabilities dropped exactly `ALL`, none added; security options exactly `no-new-privileges:true`; restart `no`.
  - **Nothing extra:** no auto-remove, binds, volumes-from, devices, links, extra hosts, `--tmpfs` or port bindings; no shared PID, user or UTS namespace; no shared IPC.
  - **Requested mounts** (`HostConfig.Mounts`): exactly the step's map — type, source, target, read-only, and tmpfs size and mode.
  - **Effective mounts** (`.Mounts`): nothing at an unexpected destination (an anonymous `/data` volume is caught here); matching type, read-write mode and volume name.
- **H-3.** Started once with `--sig-proxy=false`, so Ctrl+C does not signal the helper; an interrupted procedure is FAILED (above). The state, stdout and stderr are recorded, and the exit code must be one of the step's expected codes.
- **H-4.** Removal by exact ID; absence confirmed with `container ls --filter id=`; volume set unchanged.

**What the gate cannot verify before start.** These are blocking first-use prerequisites. Each fails closed: a difference on PARADOX is a STOP, not a pass.
- How Docker 29.8.0 on Docker Desktop records a bind source in `HostConfig.Mounts`. The gate expects the Windows path as given.
- Whether `.Mounts` lists a tmpfs mount before start. The gate accepts either; PV-5 reports the inspections passed, but not their format.
- The exact field forms `CapDrop: ["ALL"]`, `SecurityOpt: ["no-new-privileges:true"]` and `IpcMode`.
- The effective GID and capability set at run time. NV6 and NV7 read the GID.

**Cleanup boundaries:**
- **Exact IDs only.** Only a helper this run created, identified by its exact ID and its `northstar.od7.run` label, is removed.
- **Never deleted:**
  - a named volume (not even a FAILED restore volume, section 27.8);
  - a backup or drill folder;
  - any other container.
- **Anonymous volume.** If an anonymous volume appeared despite the tmpfs cover, `rm` without `--volumes` leaves it in place. That is a **STOP**: record its name; it may be removed only by that exact name, with the owner's approval.
- **Futures.** The protected Futures resources are snapshotted before and after every procedure, and must be unchanged. The snapshot method is the one H2-B v8 and the UID access test used. Its exact commands are not recorded in governance (section 27.11). *2026-12-05: that method is still not recorded. Section 27.3.1 defines the snapshot used from now on.*

#### 27.3.1 Futures protected-resource snapshot (FS1, FS2)

*Added 2026-12-05; revised 2026-12-06.* **TEMPLATE — NOT EXECUTED.**
- **Unchanged policy.** Section 18 and EI7-CF5-A stand: Equity and Futures share no database, directory, setting, backup destination, lock, provisioning target or write-access volume.
- **What it does.** The snapshot **proves** that an Equity procedure changed no protected Futures identity.
- **What it never does.** Inspect Futures data; mount, start, stop or change a Futures resource.
- **Blocked until the owner decides** its scope and the `.env` handling: `$FuturesScopeApproval` and `$FuturesEnvMode` are unset, so FS1, and therefore every run, STOPs.

**Inventory.** Derived from the Futures source and the Futures runbook. Presence on PARADOX is **recorded, not assumed**: an absent item is recorded as `ABSENT`, and must stay absent.

| Resource | Identities recorded | Source |
| --- | --- | --- |
| Docker engine | Engine ID | — |
| India stack volumes `northstar-india-data`, `northstar-india-caddy-data`, `northstar-india-caddy-config` (pinned names) | Name, driver, scope, `CreatedAt`, labels, options. Every container that mounts one must belong to Compose project `northstar-india` | api `deploy/india/compose.yaml`; [Futures drill](Indian-Futures-Windows-SQLite-Backup-and-Restore-Drill.md) |
| CME stack volumes `northstar_northstar-data`, `northstar_caddy-data`, `northstar_caddy-config` | As above, with project `northstar`. Presence on PARADOX is not established | api `deploy/compose.yaml` (project `northstar`) |
| Images `northstar-api:india`, `northstar-web:india`, `northstar-api:local`, `northstar-web:local` | Full image ID per reference, or `ABSENT` | Both compose files |
| Containers of Compose projects `northstar-india` and `northstar` | ID, name, image, creation time. **Only** a one-off run of service `india-operations` in project `northstar-india` is excluded: the scheduled task creates and removes it hourly. Every other container, one-off or not, is compared | Both compose files; Futures drill |
| `compose.yaml` in `<FUTURES_DEPLOY_DIR>` | SHA-256 | Futures drill: `C:\Local Disk(E)\Codes\Northstar\northstar-api\deploy\india` for "the Windows deployment machine". Confirmed for PARADOX in A1 |
| `.env` in `<FUTURES_DEPLOY_DIR>` | Per the owner's decision: SHA-256, length and last-write time, or excluded. **Its contents are never read into evidence** | As above |
| Scheduled task `Northstar India Operations` | SHA-256 of its exported definition (not its run state) | Futures drill |
| `<FUTURES_EVIDENCE_ROOT>` | Not read. No Equity root may overlap it (H-0, MP3) | Futures drill: `C:\Local Disk(E)\Codes\NorthstarEvidence`. Confirmed in A1 |

**Not snapshotted, by design:**
- the Futures database contents and lock file. The scheduled operation writes them hourly, and reading them would need a mount of a Futures volume, which section 18 forbids;
- Futures networks, and the India `Caddyfile` bound from the deployment folder. Adding them is an owner choice (below); the snapshot's access is not widened without one.

| # | Step | Requirement | STOP if |
| --- | --- | --- | --- |
| FS1 | Before | `Start-NsRun`, before any step: `fs1-futures-before.txt` | The scope or `.env` handling not approved; any query fails or returns malformed JSON; an image reference resolving to other than one ID; a container outside a volume's own project mounting that Futures volume; a Futures file or the task missing |
| FS2 | After | `Invoke-NsPostRun`, also after any STOP: `pr<n>-fs2-futures-after.txt`, compared exactly with FS1 | Any line added or removed: the run is **INCOMPLETE**, the owner is informed, and nothing on the Futures side is "repaired" |

**Owner decisions for the snapshot** (none made here). Until both are made, FS1 STOPs.

| Decision | Alternatives | Default if undecided |
| --- | --- | --- |
| Scope (`$FuturesScopeApproval`) | (a) The inventory above, as written. (b) Plus Futures networks and the `Caddyfile` hash. (c) Docker metadata only, with no read of Futures host files or the task | **Blocked** |
| `.env` handling (`$FuturesEnvMode`) | `hash`: detects any change, but keeps a hash of a secrets file in Equity evidence. `metadata`: length and last-write time; misses a same-length rewrite in place. `exclude`: no access; changes go undetected | **Blocked** |

Proposed approval wording (PROPOSED — NOT APPROVED): "The OD-7 Futures snapshot may read, without changing, the Docker metadata, `compose.yaml` hash and scheduled-task definition listed in runbook section 27.3.1, with `.env` handled as `<hash | metadata | exclude>`. No other Futures resource is read."

TEMPLATE — NOT EXECUTED (pasted after the settings block):

```powershell
# [od7-futures] Futures snapshot (section 27.3.1). TEMPLATE — NOT EXECUTED.
# Scope and .env handling are owner decisions: unset values STOP the snapshot, and therefore every run (FS1).
$FuturesScopeApproval = '<OWNER APPROVAL REFERENCE FOR THE SNAPSHOT SCOPE>'
$FuturesEnvMode       = '<OWNER: hash | metadata | exclude>'
$FuturesVolumes  = @('northstar-india-data', 'northstar-india-caddy-data', 'northstar-india-caddy-config',
                     'northstar_northstar-data', 'northstar_caddy-data', 'northstar_caddy-config')
$FuturesVolumeProject = @{ 'northstar-india-data' = 'northstar-india'; 'northstar-india-caddy-data' = 'northstar-india'; 'northstar-india-caddy-config' = 'northstar-india';
                           'northstar_northstar-data' = 'northstar'; 'northstar_caddy-data' = 'northstar'; 'northstar_caddy-config' = 'northstar' }
$FuturesImages   = @('northstar-api:india', 'northstar-web:india', 'northstar-api:local', 'northstar-web:local')
$FuturesProjects = @('northstar-india', 'northstar')
$FuturesComposeFile = "$FuturesDeploy\compose.yaml"
$FuturesEnvFile     = "$FuturesDeploy\.env"
$FuturesTask     = 'Northstar India Operations'
function Get-NsFuturesSnapshot {
    # Identity lines of the protected Futures resources (section 27.3.1). Read-only queries.
    # Blocked until the owner approves its scope and the .env handling.
    if ([string]::IsNullOrWhiteSpace($FuturesScopeApproval) -or $FuturesScopeApproval -match '[<>]') { throw 'STOP: the Futures snapshot scope is not approved' }
    if (@('hash', 'metadata', 'exclude') -cnotcontains $FuturesEnvMode) { throw 'STOP: the Futures .env handling is not approved' }
    $lines = New-Object 'System.Collections.Generic.List[string]'
    $engine = Invoke-NsDocker @('info', '--format', '{{.ID}}')
    if ($engine.Count -ne 1 -or $engine[0] -eq '') { throw 'STOP: no Docker engine ID' }
    $lines.Add("engine $($engine[0])")
    $present = Get-NsVolumeSet
    foreach ($v in $FuturesVolumes) {
        if ($present -cnotcontains $v) { $lines.Add("volume $v ABSENT"); continue }
        $id = Get-NsVolumeIdentity $v
        $lines.Add("volume $($id.Line)")
        $users = Invoke-NsDocker @('container', 'ls', '--all', '--no-trunc', '--filter', "volume=$v", '--format', '{{json .}}')
        foreach ($c in $users) {
            $o = ConvertFrom-NsJson $c "container using $v"
            if ([string](Get-NsProp $o 'Labels') -cnotmatch ('(^|,)com\.docker\.compose\.project=' + [regex]::Escape($FuturesVolumeProject[$v]) + '(,|$)')) {
                throw "STOP: container $(Get-NsProp $o 'ID') outside project $($FuturesVolumeProject[$v]) mounts Futures volume $v"
            }
        }
    }
    foreach ($ref in $FuturesImages) {
        $ids = Invoke-NsDocker @('image', 'ls', '--no-trunc', '--filter', "reference=$ref", '--format', '{{.ID}}')
        if ($ids.Count -eq 0) { $lines.Add("image $ref ABSENT") }
        elseif ($ids.Count -eq 1 -and $ids[0] -cmatch '^sha256:[0-9a-f]{64}$') { $lines.Add("image $ref $($ids[0])") }
        else { throw "STOP: image reference $ref does not resolve to exactly one image ID" }
    }
    foreach ($p in $FuturesProjects) {
        $members = Invoke-NsDocker @('container', 'ls', '--all', '--no-trunc', '--filter', "label=com.docker.compose.project=$p", '--format', '{{json .}}')
        foreach ($c in $members) {
            $o = ConvertFrom-NsJson $c "container of project $p"
            $lab = [string](Get-NsProp $o 'Labels')
            # Only the scheduled india-operations one-off run is transient; every other container is compared.
            if ($p -ceq 'northstar-india' -and $lab -cmatch '(^|,)com\.docker\.compose\.oneoff=True(,|$)' -and $lab -cmatch '(^|,)com\.docker\.compose\.service=india-operations(,|$)') { continue }
            $lines.Add("container $p $(Get-NsProp $o 'ID') $(Get-NsProp $o 'Names') $(Get-NsProp $o 'Image') $(Get-NsProp $o 'CreatedAt')")
        }
    }
    $lines.Add("file compose.yaml " + (Get-NsSha256 $FuturesComposeFile 'Futures compose.yaml'))
    if ($FuturesEnvMode -ceq 'hash') { $lines.Add("file .env " + (Get-NsSha256 $FuturesEnvFile 'Futures .env')) }
    elseif ($FuturesEnvMode -ceq 'metadata') {
        if (-not [System.IO.File]::Exists($FuturesEnvFile)) { throw 'STOP: Futures .env not found' }
        $fi = New-Object System.IO.FileInfo($FuturesEnvFile)
        $lines.Add("file .env length $($fi.Length) written $($fi.LastWriteTimeUtc.ToString('o'))")
    } else { $lines.Add('file .env EXCLUDED') }
    try { $xml = [string](Export-ScheduledTask -TaskName $FuturesTask -ErrorAction Stop) } catch { throw "STOP: scheduled task '$FuturesTask' not readable" }
    if ([string]::IsNullOrWhiteSpace($xml)) { throw "STOP: scheduled task '$FuturesTask' exported nothing" }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { $hash = [System.BitConverter]::ToString($sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($xml))).Replace('-', '') } finally { $sha.Dispose() }
    $lines.Add("task $FuturesTask $hash")
    $arr = $lines.ToArray(); [System.Array]::Sort($arr, [System.StringComparer]::Ordinal)
    return ,$arr
}
```

**First-use prerequisites** (the template STOPs if any is not met):
- `docker info` reports an engine ID on Docker 29.8.0;
- `{{json .}}` from `container ls` carries `Labels` as one comma-separated string;
- the operator account may run `Export-ScheduledTask` and hash the deployment files.

`<FUTURES_DEPLOY_DIR>`, `<FUTURES_EVIDENCE_ROOT>` and the presence of the CME stack are confirmed in A1.

### 27.4 Named-volume initialization (NV1 to NV8)

**What is verified and what is not:**
- **Verified (operator-reported).** H2-B v2 reported named-volume ownership **PASS**: G2 built and T1 verified on a named volume as UID 10001 (register section 24.2). The commands that achieved the ownership are not recorded.
- **Not verified.** The mechanism below has not been run as written. It is chosen because it needs no privilege and no root step.

**The mechanism.** When an **empty** named volume is mounted over a directory that exists in the image, Docker copies that directory's contents, ownership and mode into the volume. This is DOCKER-DOCUMENTED; on PARADOX it is PV-3. The image's `/data` is owned by the image user, UID 10001 (`Dockerfile.api`: `mkdir /data && chown northstar:northstar /data`). Mounting the new volume at `/data` once therefore gives its root to UID 10001. The same mount also covers `VOLUME ["/data"]`, so no anonymous volume is created.

**Why the image's ownership alone is not relied on:**
- **The mode is not `0700`.** The copied mode is that of the image's `/data`, which is not `0700` (by inference `0755`). NV6 changes it to `0700` as UID 10001, and NV7 checks the result.
- **The copy may repeat.** Docker may copy again whenever a still-empty volume is mounted over `/data`. That could undo `0700`. So every later mount uses `/equity`, which is absent from the image and is never copied into. P1 re-checks owner and mode immediately before the build.
- **Failure is safe.** If the copy does not happen, the volume root stays root-owned. The `chmod` in NV6 then fails, and the procedure **STOPs**. There is **no** root, `--privileged`, `--user 0` or `chown` fallback (OD-3).

| # | Step | Requirement | STOP if |
| --- | --- | --- | --- |
| NV1 | Authorization, name and snapshot | A1 (served volume) or A6 (restore volume) names the volume name, labels, image ID and `<RUN_ID>`. Futures snapshot taken. *2026-12-06:* `Assert-NsVolumeNameUnused` applies the naming policy (section 27.11, item 3) and refuses a Futures name, a present name, and any name recorded in any run's `volume-name.txt`. The name is then recorded, and is spent even if creation fails | Any field missing; any refusal |
| NV2 | Image identity | Image configuration as below | ID, user or volumes differ |
| NV3 | Name absent | The name is absent from the exact volume inventory (`Get-NsVolumeSet`). `docker volume create` returns an existing volume of the same name **without an error**, so creation alone proves nothing. *2026-12-06: replaces the expected failure of `docker volume inspect`* | The name exists |
| NV4 | Explicit creation | `docker volume create` with the labels; its output must be exactly the name | Non-zero exit; other output |
| NV5 | Identity | By script: the volume list gained exactly this name; name, driver `local`, scope `local`, no options, and exactly the three labels with this run's values. A volume created by someone else between NV3 and NV4 fails the label check | Any difference |
| NV6 | Ownership initialization | Helper mounting the volume at `/data` (writable), with no other mount | Exit non-zero, or output differs |
| NV7 | Independent check | Fresh helper; volume **read-only** at `/equity`; `$DataCover` | Not `10001`, `<IMAGE_GID>`, `700`, empty |
| NV8 | Record | Helpers removed (H-4); `nv8-anchor.txt` written by script, in the exact form that PB5, CV1, B1 and R4 re-check (`Assert-NsVolumeAnchor`); Futures snapshot unchanged (post-run) | Any difference |

TEMPLATE — NOT EXECUTED (pasted into the P1 and restore procedure scripts):

```powershell
# [od7-nv] Named-volume initialization, NV1 to NV8 (section 27.4). TEMPLATE — NOT EXECUTED.
function Invoke-NsVolumeInit {
    param([string]$Vol, [string]$Role, [string]$Authorization)
    if (@('served', 'restore') -cnotcontains $Role) { throw 'STOP: the role must be served or restore' }
    if ([string]::IsNullOrWhiteSpace($Authorization) -or $Authorization -match '[<>|,=]') { throw 'STOP: the A1 or A6 reference is unset or unsafe' }
    # NV1: policy, no reuse; the name is spent from here on, even if creation fails
    $script:NsCurrentStep = 'nv1'
    Assert-NsVolumeNameUnused -Vol $Vol
    Write-NsEvidence -Name 'volume-name.txt' -Lines @($Vol)
    # NV2
    $script:NsCurrentStep = 'nv2'
    Write-NsEvidence -Name 'nv2-image.txt' -Lines @(Assert-NsImageIdentity)
    # NV3, NV4: absent, then created explicitly
    $script:NsCurrentStep = 'nv3'
    $beforeNv4 = Get-NsVolumeSet
    if ($beforeNv4 -ccontains $Vol) { throw 'STOP: the volume name already exists' }
    $script:NsCurrentStep = 'nv4'
    $created = Invoke-NsDocker @('volume', 'create', '--driver', 'local', '--label', "northstar.equity.role=$Role",
        '--label', "northstar.equity.authorization=$Authorization", '--label', "northstar.od7.run=$RunId", $Vol)
    if ($created.Count -ne 1 -or $created[0] -cne $Vol) { throw 'STOP: NV4 did not return the volume name' }
    # NV5: exactly this name was added, with exactly this identity (labels prove it is this run's volume)
    $script:NsCurrentStep = 'nv5'
    $afterNv4 = Get-NsVolumeSet
    Assert-NsSetDelta -Before $beforeNv4 -After $afterNv4 -Added @($Vol)
    $identity = Assert-NsNewVolumeIdentity -Vol $Vol -Role $Role -Authorization $Authorization
    Write-NsEvidence -Name 'nv5-identity.txt' -Lines @($identity.Line)
    # NV6: the only mount of a volume at /data
    $r = Invoke-NsHelper -Step 'nv6-init' -Mounts @('--mount', "type=volume,source=$Vol,target=/data") `
        -Command @('sh', '-c', 'set -eu; stat -c %u:%g:%a /data; test $(stat -c %u /data) = 10001; test $(ls -A /data | wc -l) -eq 0; chmod 0700 /data; stat -c %n:%u:%g:%a:%F /data')
    $out = Read-NsLines $r.StdoutPath 'NV6 output'
    if ($out.Count -ne 2 -or $out[1] -cne "/data:10001:${ImageGid}:700:directory") { throw 'STOP: NV6 output differs; the GID is not the recorded <IMAGE_GID>, or the mode is not 700' }
    # NV7: independent read-only check
    $r = Invoke-NsHelper -Step 'nv7-check' -Mounts @('--mount', "type=volume,source=$Vol,target=/equity,readonly", '--mount', $DataCover) `
        -Command @('sh', '-c', 'set -eu; stat -c %n:%u:%g:%a:%F /equity; ls -A /equity | wc -l')
    $out = Read-NsLines $r.StdoutPath 'NV7 output'
    if ($out.Count -ne 2 -or $out[0] -cne "/equity:10001:${ImageGid}:700:directory" -or $out[1] -cne '0') { throw 'STOP: NV7 output differs' }
    # NV8: the anchor every later step re-checks
    $script:NsCurrentStep = 'nv8'
    Write-NsEvidence -Name 'nv8-anchor.txt' -Lines @(Get-NsVolumeAnchor $Vol)
}
```

**Notes:**
- **No double quotes.** The sh scripts contain no double quotes, and their `stat` formats contain no spaces. Windows PowerShell 5.1 does not escape embedded double quotes when it passes an argument to a native program.
- **GID.** `$ImageGid` is 999, as observed in the focus run (register section 30.2). The pinned image cannot change its group database, so a different value in NV6 or NV7 means a different image or runtime behaviour. It is a **STOP** for owner review. `--user 10001` stays UID-only; the GID is never forced.

#### 27.4.1 Failed-volume quarantine (Q1 to Q6)

*Added 2026-12-05; revised 2026-12-06.* **TEMPLATE — NOT EXECUTED.** This is the named-volume form of sections 7 ("quarantine the directory") and 14.1. It applies to any Equity volume whose procedure is FAILED or uncertain: an NV, P1 or S1 failure on a served volume, a refused restore volume (section 27.8), or an interrupted run. It is **non-destructive**: nothing is deleted, pruned, repaired or resumed.

| # | Step | Requirement | STOP if |
| --- | --- | --- | --- |
| Q1 | Identify | **By `Invoke-NsPostRun`.** The subject volumes are named in `run-state.txt`. Each is identified by its anchor line (name, `CreatedAt`, labels), or recorded as never created if this run spent its name | — |
| Q2 | Stop use | **By `Invoke-NsPostRun`.** This run's created or exited helpers are recorded and removed by exact ID; running or ambiguous containers are never removed | A running or ambiguous container: **INCOMPLETE**; the run stays open |
| Q3 | Record | **By `Invoke-NsPostRun`.** `quarantine-<n>.txt` in `$Ev`: `QUARANTINED <name>`, its identity, the run and step. Written once, never rewritten; repeated recovery finds it and adds nothing. Also recorded as **QUARANTINED** in the governing record (A2 for P1 and S1, A6 for a restore). Docker labels cannot be changed, so the status lives only in the records | — |
| Q4 | Prohibitions | The volume is never mounted writable again, never mounted into E1, never sealed, backed up, restored from or served, and never adopted by a retry. Section 7: a new attempt needs a new A1 and a **new** volume name | — |
| Q5 | Diagnosis | Only read-only helpers (`readonly` at `/equity`, `$DataCover`), each separately approved by the owner and recorded | Any writable mount |
| Q6 | Disposition | **Owner only.** Keep it, or remove it by its exact name with a recorded owner authorization (`docker volume rm <exact name>`; never `--force`, never `prune`). After removal, the name stays in `volume-name.txt` and is **never reused** (NV1) | Removal without the authorization record |

**Not automatic:** no failed procedure is assumed to leave a clean state. Post-run reports what it cannot reconcile, and leaves it for the owner.

### 27.5 Provisioning container profile (interface to section 7)

Section 7 is unchanged: one build, a new target, no retry. On a named volume, the P1 helper has this profile. It is listed so that NV7 and SL2 have a defined predecessor; it is part of D05-X and is **not authorized**. TEMPLATE — NOT EXECUTED:

```powershell
$Step = 'p1-build'
$Mounts = @('--mount', "type=volume,source=$Served,target=/equity", '--mount', $DataCover)
$Command = @('sh', '-c', 'set -eu; test $(stat -c %u:%a /equity) = 10001:700; test $(ls -A /equity | wc -l) -eq 0; exec northstar-equity-operator journey build --database /equity/equity.sqlite3')
```

**Profile notes:**
- *2026-12-06:* the executable form, with the H-2 gate, is the P1 procedure script of section 27.5.1.
- **The pre-build guards are point-in-time observations.** Section 7 step 3 still applies: the guarantee comes from the new volume and exclusive access, not from `test`.
- **Network.** `--network none` meets section 20.3's "no network if feasible". The journey's synthetic sources read no file, environment or clock (acceptance plan section 4.1).
- **Expected inventory afterwards:** `equity.sqlite3` and `equity.sqlite3.equity-operator.lock`, both owned by UID 10001 with mode `0600` (F8). It is checked in SL3. *2026-12-05: and first in PB8 (section 27.5.1).*

#### 27.5.1 P1 procedure script (PB1 to PB9)

*Added 2026-12-05; revised 2026-12-06.* **TEMPLATE — NOT EXECUTED.** The named-volume form of section 7. It is part of D05-X and is **not authorized**: it needs A1, D05-R approved as executable, D05-X's own authorization, and a P0 record (E1 to E19) accepted by the owner (section 6). Section 7's rules are unchanged: one build, a new target, no retry, no adoption of an existing or partial target.

| # | Step | Requirement | Evidence | STOP if |
| --- | --- | --- | --- | --- |
| PB1 | Preconditions | A1 names the purpose, image ID, `<SERVED_EQUITY_VOLUME>`, its labels, the executor and `<RUN_ID>`; P0 accepted. `Start-NsRun` (H-0, FS1), naming the served volume for quarantine on failure | `run-state.txt`; `fs1-futures-before.txt` | Any H-0 or FS1 STOP |
| PB2 | Image identity | NV2 | `nv2-image.txt` | ID, user, volumes or entrypoint differ |
| PB3 | Volume name | NV1: the naming policy; no Futures, present or previously used name. **The name itself is an owner choice** (section 27.11, item 3) | `volume-name.txt` | Any refusal |
| PB4 | Initialization | NV3 to NV8 | NV evidence; `nv8-anchor.txt` | Any NV STOP |
| PB5 | Pre-build state | The volume equals its NV8 anchor; no container uses it | — | Any difference |
| PB6 | Build | `Invoke-NsHelper` `p1-build`: the H-2 gate checks the exact mount map (the volume writable at `/equity`, and `$DataCover`), the user, network, root filesystem, capabilities and environment before start. Started **once** | Helper evidence | Any gate difference, or a non-zero exit |
| PB7 | Acceptance | Section 7, step 6: nine `stage` lines with F3's outcomes in order; last line exactly `result: BUILT (stages recording new facts: 1,2,3,4,5,6,7,8,9)` | `pb7-accepted.txt` | Any difference, including `ALREADY_BUILT` (F4) or fewer stages (F5) |
| PB8 | Inventory | Read-only helper: exactly the database and lock file; `/equity` `700`; both files `600`; owner 10001; group `$ImageGid`; no sidecar | Helper output | Any other file or mode |
| PB9 | Record | The anchor unchanged. `Invoke-NsPostRun`: FS2, then `COMPLETE`. A2 is SUCCESS only after `COMPLETE` | `post-run-<n>.txt`; A2 | Any difference |

**On any STOP or interruption** the attempt is **FAILED**, and post-run (or the recovery script) quarantines the served volume (Q1 to Q3). It is never retried, and its name is never reused.

TEMPLATE — NOT EXECUTED (a complete saved script):

```powershell
# [od7-p1] P1 procedure script, PB1 to PB9 (section 27.5.1). TEMPLATE — NOT EXECUTED.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
# Paste here, verbatim: the settings block (27.2), the Futures block (27.3.1), the run library (27.3), Invoke-NsVolumeInit (27.4).
$P1Authorization = '<A1_REFERENCE>'
$Ev = $null; $Completed = $false
try {
    Start-NsRun -Procedure 'p1' -QuarantineOnFailure @($Served)          # PB1: H-0, FS1
    Invoke-NsVolumeInit -Vol $Served -Role 'served' -Authorization $P1Authorization   # PB2 to PB4: NV1 to NV8
    # PB5
    $script:NsCurrentStep = 'pb5'
    Assert-NsVolumeAnchor -Vol $Served -AnchorPath ([System.IO.Path]::Combine($Ev, 'nv8-anchor.txt'))
    $users = Invoke-NsDocker @('container', 'ls', '--all', '--no-trunc', '--filter', "volume=$Served", '--format', '{{.ID}}')
    if ($users.Count -ne 0) { throw 'STOP: a container uses the served volume before P1' }
    # PB6: one build, started once
    $r = Invoke-NsHelper -Step 'p1-build' -Mounts @('--mount', "type=volume,source=$Served,target=/equity", '--mount', $DataCover) `
        -Command @('sh', '-c', 'set -eu; test $(stat -c %u:%a /equity) = 10001:700; test $(ls -A /equity | wc -l) -eq 0; exec northstar-equity-operator journey build --database /equity/equity.sqlite3')
    # PB7: section 7, step 6
    $script:NsCurrentStep = 'pb7'
    $out = Read-NsLines $r.StdoutPath 'P1 output'
    $stages = @($out | Where-Object { $_ -cmatch '^stage [0-9]+ ' })
    $f3 = @('APPENDED', 'ISSUED', 'COMMITTED', 'PUBLISHED', 'DECLARED', 'COMMITTED', 'ISSUED', 'DECLARED', 'APPENDED')
    if ($stages.Count -ne 9) { throw 'STOP: P1 did not report nine stages; FAILED' }
    for ($i = 0; $i -lt 9; $i++) {
        if ($stages[$i] -cnotmatch ('^stage ' + ($i + 1) + ' .+: ' + $f3[$i] + '$')) { throw "STOP: stage $($i + 1) differs from F3; FAILED" }
    }
    if ($out.Count -eq 0 -or $out[$out.Count - 1] -cne 'result: BUILT (stages recording new facts: 1,2,3,4,5,6,7,8,9)') { throw 'STOP: not a full first build; FAILED' }
    Write-NsEvidence -Name 'pb7-accepted.txt' -Lines @('P1 accepted: nine stages per F3; BUILT 1 to 9')
    # PB8
    $r = Invoke-NsHelper -Step 'pb8-inventory' -Mounts @('--mount', "type=volume,source=$Served,target=/equity,readonly", '--mount', $DataCover) `
        -Command @('sh', '-c', 'set -eu; ls -A /equity; stat -c %n:%u:%g:%a:%s /equity /equity/equity.sqlite3 /equity/equity.sqlite3.equity-operator.lock')
    $out = Read-NsLines $r.StdoutPath 'P1 inventory'
    if ($out.Count -ne 5 -or $out[0] -cne 'equity.sqlite3' -or $out[1] -cne 'equity.sqlite3.equity-operator.lock' -or
        $out[2] -cnotmatch "^/equity:10001:${ImageGid}:700:[0-9]+$" -or
        $out[3] -cnotmatch "^/equity/equity\.sqlite3:10001:${ImageGid}:600:[0-9]+$" -or
        $out[4] -cnotmatch "^/equity/equity\.sqlite3\.equity-operator\.lock:10001:${ImageGid}:600:[0-9]+$") { throw 'STOP: the P1 inventory differs; FAILED' }
    # PB9: anchor unchanged; FS2 and the A2 outcome follow in Invoke-NsPostRun
    $script:NsCurrentStep = 'pb9'
    Assert-NsVolumeAnchor -Vol $Served -AnchorPath ([System.IO.Path]::Combine($Ev, 'nv8-anchor.txt'))
    $Completed = $true
} catch {
    if ($null -ne $Ev) { Write-NsFailure $_ }
    throw
} finally {
    if ($null -ne $Ev) { Invoke-NsPostRun -Completed $Completed }   # quarantines $Served unless completed
}
```

**Not proven by these checks** (section 7 still applies): the guards are point-in-time observations. Exclusive write access comes from the new volume, PB5's empty container list and the absence of any other writer, not from `test`.

#### 27.5.2 S1 candidate verification and byte-exact manifest capture (CV1 to CV9)

*Added 2026-12-05; revised 2026-12-06.* **TEMPLATE — NOT EXECUTED.** The named-volume form of section 8. **A candidate manifest is an observation, never an approval** (section 9; F16). Nothing in S1 makes it an approved A4 manifest: that needs the owner's acceptance in A4, and placement by MP1 to MP8.

**How the bytes are kept exact:**
- **Not through text.** The candidate is **not** collected through `docker container logs` or a PowerShell pipeline; both treat output as text lines.
- **Straight to a file.** Inside the helper, `sh` redirects T1's stdout into a new file named `candidate-manifest.json.partial`, in a new evidence folder, with `set -C` (no overwrite) and `umask 077`.
- **T1's own form.** T1 writes the canonical manifest with `sys.stdout.buffer`, as printable ASCII ending in exactly one LF (`manifest.encode`).
- **Final name last.** The host gives the file its final name (`[System.IO.File]::Move`, which never overwrites) only after CV5's checks. A failed or partial capture therefore never carries the name `candidate-manifest.json`.

| # | Step | Requirement | Evidence | STOP if |
| --- | --- | --- | --- | --- |
| CV1 | Preconditions | P1 accepted (A2 SUCCESS). `Start-NsRun` naming the served volume; the volume equals its NV8 anchor (`$ServedAnchorPath`); no container uses it | `run-state.txt` | Any unmet |
| CV2 | Capture folder | `New-NsOwnedFolder` creates `s1-capture` in `$Ev`: new, empty, inheriting `$Ev`'s entries | Folder | It exists, or its access entries differ |
| CV3 | Provenance | Image identity (NV2), and the T1 source revision from the recorded H2-P2 S2 image check (section 27.11, item 10) | `cv3-provenance.txt` | The ID differs; the revision is not recorded |
| CV4 | Candidate | Helper: the volume **read-only** at `/equity`; the capture folder **writable** at `/capture` (its only writable mount); `$DataCover`. It records the file identity, then runs `candidate`, writing stdout to `.partial` | Four files; helper evidence | Not a clean exit 0 |
| CV5 | Accept the capture | Exactly the four files; `candidate-exit.txt` is `0`; the result line is `"mode":"candidate","result":"VERIFIED"`; the `.partial` bytes are one ASCII JSON object with one trailing LF. Then it gets its final name, its SHA-256 is recorded, and the files are set read-only | `cv5-candidate-sha256.txt` | Any difference: **FAILED — NOT A MANIFEST** |
| CV6 | Self-check | Fresh helper: the volume read-only; the captured manifest as a **single-file read-only bind**; `$DataCover`. `verify --full` against it, with the file identity printed before and after | Helper evidence | Not exit 0; not `verify-full`/`VERIFIED` |
| CV7 | Unchanged | The three identity lines (CV4 before, CV6 before and after) are equal; the manifest SHA-256 still equals CV5's | `cv7-unchanged.txt` | Any difference |
| CV8 | Record | A3: T1 source revision and image; profile; file name, size and SHA-256 (from the manifest); candidate manifest SHA-256; both result lines and exit codes; outcome VERIFIED. Labelled **CANDIDATE — NOT APPROVED**. Post-run `COMPLETE` | A3 | Missing evidence |
| CV9 | Failure | DO NOT SEAL. The capture stays in place, recorded in A3 as **FAILED — NOT A MANIFEST**. Post-run quarantines the served volume: an S1 failure ends this provisioning event, and a new attempt is new provisioning (section 13) | A3; quarantine record | — |

TEMPLATE — NOT EXECUTED (a complete saved script):

```powershell
# [od7-s1] S1 procedure script, CV1 to CV9 (section 27.5.2). TEMPLATE — NOT EXECUTED.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
# Paste here, verbatim: the settings block (27.2), the Futures block (27.3.1) and the run library (27.3).
$Ev = $null; $Completed = $false
try {
    Start-NsRun -Procedure 's1' -QuarantineOnFailure @($Served)
    # CV1
    $script:NsCurrentStep = 'cv1'
    Assert-NsVolumeAnchor -Vol $Served -AnchorPath $ServedAnchorPath
    $users = Invoke-NsDocker @('container', 'ls', '--all', '--no-trunc', '--filter', "volume=$Served", '--format', '{{.ID}}')
    if ($users.Count -ne 0) { throw 'STOP: a container uses the served volume' }
    # CV2
    $capture = New-NsOwnedFolder -Root $Ev -Name 's1-capture'
    # CV3
    $script:NsCurrentStep = 'cv3'
    if ([string]::IsNullOrWhiteSpace($T1SourceRevision) -or $T1SourceRevision -match '[<>]') { throw 'STOP: the T1 source revision (H2-P2 S2 image check) is not recorded' }
    Write-NsEvidence -Name 'cv3-provenance.txt' -Lines @((Assert-NsImageIdentity), "T1 source revision $T1SourceRevision")
    # CV4: stdout goes to a .partial file; it gets its final name only after CV5's checks
    $r = Invoke-NsHelper -Step 'cv4-candidate' `
        -Mounts @('--mount', "type=volume,source=$Served,target=/equity,readonly", '--mount', "type=bind,source=$capture,target=/capture", '--mount', $DataCover) `
        -Command @('sh', '-c', 'set -eu; set -C; umask 077; test $(ls -A /capture | wc -l) -eq 0; stat -c %n:%u:%g:%a:%s:%Y:%i /equity/equity.sqlite3 >/capture/db-identity-before.txt; rc=0; northstar-equity-db-verify candidate --database /equity/equity.sqlite3 >/capture/candidate-manifest.json.partial 2>/capture/candidate-result.txt || rc=$?; echo $rc >/capture/candidate-exit.txt; exit $rc')
    # CV5
    $script:NsCurrentStep = 'cv5'
    $names = [string[]]@(Get-ChildItem -LiteralPath $capture -Force -Name)
    [System.Array]::Sort($names, [System.StringComparer]::Ordinal)
    if (($names -join ',') -cne 'candidate-exit.txt,candidate-manifest.json.partial,candidate-result.txt,db-identity-before.txt') { throw 'STOP: the capture folder holds other files; FAILED - NOT A MANIFEST' }
    $exit = Read-NsLines ([System.IO.Path]::Combine($capture, 'candidate-exit.txt')) 'candidate exit record'
    if ($exit.Count -ne 1 -or $exit[0] -cne '0') { throw 'STOP: candidate did not exit 0; FAILED - NOT A MANIFEST' }
    Assert-NsT1Result -StderrPath ([System.IO.Path]::Combine($capture, 'candidate-result.txt')) -Mode 'candidate'
    $partial = [System.IO.Path]::Combine($capture, 'candidate-manifest.json.partial')
    Assert-NsManifestBytes $partial
    $candidatePath = [System.IO.Path]::Combine($capture, 'candidate-manifest.json')
    try { [System.IO.File]::Move($partial, $candidatePath) } catch { throw "STOP: the candidate could not be given its final name: $($_.Exception.Message)" }
    $candidateSha256 = Get-NsSha256 $candidatePath 'candidate manifest'
    Write-NsEvidence -Name 'cv5-candidate-sha256.txt' -Lines @("$candidateSha256  candidate-manifest.json  CANDIDATE - NOT APPROVED")
    foreach ($file in @(Get-ChildItem -LiteralPath $capture -Force -File)) { $file.IsReadOnly = $true }
    # CV6: self-check through a single-file read-only bind
    $r = Invoke-NsHelper -Step 'cv6-self-check' `
        -Mounts @('--mount', "type=volume,source=$Served,target=/equity,readonly", '--mount', "type=bind,source=$candidatePath,target=/manifest/candidate-manifest.json,readonly", '--mount', $DataCover) `
        -Command @('sh', '-c', 'set -eu; stat -c %n:%u:%g:%a:%s:%Y:%i /equity/equity.sqlite3; rc=0; northstar-equity-db-verify verify --full --database /equity/equity.sqlite3 --manifest /manifest/candidate-manifest.json || rc=$?; stat -c %n:%u:%g:%a:%s:%Y:%i /equity/equity.sqlite3; exit $rc')
    Assert-NsT1Result -StderrPath $r.StderrPath -Mode 'verify-full'
    # CV7
    $script:NsCurrentStep = 'cv7'
    $before = Read-NsLines ([System.IO.Path]::Combine($capture, 'db-identity-before.txt')) 'database identity before'
    $around = Read-NsLines $r.StdoutPath 'database identity around the self-check'
    if ($before.Count -ne 1 -or $around.Count -ne 2 -or $around[0] -cne $before[0] -or $around[1] -cne $before[0]) { throw 'STOP: the database identity changed during S1' }
    if ((Get-NsSha256 $candidatePath 'candidate manifest') -cne $candidateSha256) { throw 'STOP: the captured manifest changed' }
    Write-NsEvidence -Name 'cv7-unchanged.txt' -Lines @($before[0], $candidateSha256)
    $Completed = $true                                                  # CV8: A3, labelled CANDIDATE - NOT APPROVED
} catch {
    if ($null -ne $Ev) { Write-NsFailure $_ }
    throw
} finally {
    if ($null -ne $Ev) { Invoke-NsPostRun -Completed $Completed }       # CV9: an S1 failure quarantines the served volume
}
```

**First-use prerequisites** (each a STOP if not met; no workaround):
- T1 and G2 run under the full H-1 profile, with a read-only root and no `/tmp` (register section 31.6, observation 6; section 27.11);
- `sh` redirection writes through the capture bind mount as UID 10001. The UID access test showed a plain file only.

#### 27.5.3 Approved manifest placement (MP1 to MP8)

*Added 2026-12-05; revised 2026-12-06.* **TEMPLATE — NOT EXECUTED. BLOCKED while OD-4 is open:** `<APPROVED_MANIFEST_PATH>` and the location of the independent A4 hash anchor are not selected (register section 31.4). The placeholders are kept, and `Resolve-NsFullPath` refuses them. *2026-12-06: the manifest folder is conditionally selected and the anchor model approved (register section 36). MP1 to MP8 stay **BLOCKED**: the folder does not exist and is not verified, and no A4 record or hash exists.*

**A4 inputs.** `$A4Reference`, `$A4Source`, `$A4ManifestSha256` and `$A4DatabaseSha256` are set **only** in the settings block, copied by the executor from the owner-signed A4 record. No script computes them.

`Assert-NsA4Inputs` STOPs if any of them is:
- undefined, or still a placeholder;
- a malformed hash (the hashes must be upper-case SHA-256);
- equal to the other hash;
- different from the values recorded at the start of the same run (`a4-inputs.txt`). A value assigned during a run is therefore refused.

`Assert-NsApprovedManifest` also requires the database SHA-256 that the approved manifest records to equal `$A4DatabaseSha256`. The same inputs serve MP, SL, B, R and every drill.

*Added 2026-12-07 ([register section 37](../product/Equity-Intraday-V1-EI7-Decision-Register.md#37-d05-r-executable-review-preparation-d05-r-p1-2026-12-07)).*
- **Two more A4 inputs.** `$A4ApprovalIdentity` and `$A4ManifestFileName` are required in the same way. The file name is the one A4 approves for this S1 candidate. It is never derived from the directory: `<APPROVED_MANIFEST_PATH>` is a **file** directly in the OD-4 directory, `$ApprovedManifestDir`.
- **Every use.** `Assert-NsApprovedManifest` also requires that file, at that place, with no reparse component in its path.
- **Authority.** `$A4Source` names the independent, owner-controlled A4 record, which is authoritative. A local anchor copy, if the owner allows one, is never a source of these values.
- **Still blocked.** No value exists before an authorized S1 and the owner's separate A4 approval, so MP1 to MP8 stay **BLOCKED**.

*Note, 2026-12-12 ([register section 40](../product/Equity-Intraday-V1-EI7-Decision-Register.md#40-c1-5-a4-custody-destination-conditional-personal-vault-selection-and-signed-approval-requirement-2026-12-12)).* A4 approvals must now be **signed**. The checks above verify the typed values' form and consistency only, not their authenticity. The proposed signature verification and its call sites are in the [C1-5 package, section 9](../product/Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md#9-exact-verifier-integration-requirements). **No template is changed.**

| # | Step | Requirement | STOP if |
| --- | --- | --- | --- |
| MP1 | Owner approval | A4 records the owner's acceptance (reference and time) of the **exact** candidate bytes: the CV5 SHA-256. The settings block carries it; `Start-NsRun -RequiresA4` records it. *A4-V2B-2:* `Start-NsRun` then runs the A4 gate on the accepted S1 capture: the production preflight must verify the signed approval | Any A4 input refused. *A4-V2B-2:* the A4 gate STOPs (always, while the production authority is unavailable) |
| MP2 | OD-4 decided | `<APPROVED_MANIFEST_PATH>` and the anchor location are recorded in A4. *A4-V2B-2:* the signed approval's `manifest-directory` and `manifest-file-name` must equal `$ApprovedManifestDir` and `$A4ManifestFileName` (V10) | Unresolved: **BLOCKED** |
| MP3 | Protected storage | The manifest folder is outside every Equity root, the backup root, the source workspace and the Futures paths; it passes `Assert-NsRestrictedRoot`; the target file does not exist. *2026-12-07:* the manifest file is named as A4 approves (`$A4ManifestFileName`), directly in `$ApprovedManifestDir`. `Assert-NsNoReparsePath` finds no reparse point in the folder or any ancestor, including the intermediate folder. The folder and the intermediate folder equal their approved entry sets exactly (`Assert-NsApprovedAcl`) | Overlap; wider access; the file exists (**never overwritten**). *2026-12-07:* a different folder or name; a reparse component; any ACL difference, including an extra principal on the intermediate folder |
| MP4 | Source check | The accepted candidate is an S1 `candidate-manifest.json` under the evidence root, read-only, with the A4 SHA-256 and the A4 database SHA-256. *A4-V2B-2:* these settings comparisons are cross-checks; the binding check is the run-start A4 gate on this capture (V10, V11) | Any difference |
| MP5 | Placement | `[System.IO.File]::Copy` with overwrite **false**: a byte copy. The new file inherits the folder's access entries, not the source's | The copy fails |
| MP6 | Verify | Inherited access entries only; read-only attribute set; `Assert-NsApprovedManifest` | Any difference: remove nothing. The procedure is FAILED, and post-run records `completed False`: the run is closed `RECOVERED`, or stays open `INCOMPLETE` (*wording corrected 2026-12-09*) |
| MP7 | Anchor | A4's SHA-256 is also recorded at the OD-4 anchor location, off the host's writable paths. *A4-V2B-2:* custody (V12) is not implemented; until it is, the production authority stays unavailable and MP7 cannot be met | Not recorded |
| MP8 | Use | Containers see the manifest only through `$ManifestMount` (single file, `readonly`; PV-7). `Assert-NsApprovedManifest` runs before SL1, SL4, SL7, B2, B4, B5, R6, R7, R12, drill 0 and every drill. *A4-V2B-2:* it ends with the A4 gate, and `Assert-NsMountPolicy` calls it for every helper that mounts the approved manifest | Any check fails: STOP; do not seal, back up, restore or serve; never regenerate the manifest (section 19, rows 18 and 19) |

**Replacement.** An approved manifest is **never** replaced, overwritten or deleted. A different manifest means a rebuild or a new acceptance (section 13): a new A4, a new file name, and the old file kept.

TEMPLATE — NOT EXECUTED (a complete saved script):

```powershell
# [od7-mp] Approved manifest placement, MP1 to MP8 (section 27.5.3). TEMPLATE — NOT EXECUTED. BLOCKED while OD-4 is open.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
# Paste here, verbatim: the settings block (27.2), the Futures block (27.3.1) and the run library (27.3).
$AcceptedCandidatePath = '<candidate-manifest.json of the S1 run that A4 accepts>'
$Ev = $null; $Completed = $false
try {
    Start-NsRun -Procedure 'mp' -RequiresA4                              # MP1: the A4 inputs, then the A4 gate on the accepted capture (A4-V2B-2)
    # MP2, MP3
    $script:NsCurrentStep = 'mp3'
    $manifestFull = Resolve-NsFullPath $Manifest 'approved manifest path (OD-4)'
    $manifestDir = [System.IO.Path]::GetDirectoryName($manifestFull)
    # 2026-12-07 (register section 37): the A4 file name, directly in the OD-4 directory; no reparse component in
    # the directory or any ancestor; the directory and its intermediate parent exactly as approved in A1
    Assert-NsManifestDirectory -ManifestFull $manifestFull
    if ([System.IO.File]::Exists($manifestFull)) { throw 'STOP: an approved manifest already exists at this path; never overwritten' }
    # MP4
    $script:NsCurrentStep = 'mp4'
    $candidate = Resolve-NsFullPath $AcceptedCandidatePath 'accepted candidate'
    if ([System.IO.Path]::GetFileName($candidate) -cne 'candidate-manifest.json' -or -not (Test-NsPathOverlap $candidate $EvidenceRoot 'accepted candidate' 'evidence root')) { throw 'STOP: the accepted candidate is not an S1 capture' }
    if (-not (Get-Item -LiteralPath $candidate).IsReadOnly) { throw 'STOP: the accepted candidate is not read-only' }
    if ((Get-NsSha256 $candidate 'accepted candidate') -cne $A4ManifestSha256) { throw 'STOP: the accepted candidate does not match A4' }
    if ((Get-NsManifestDatabaseSha256 $candidate) -cne $A4DatabaseSha256) { throw 'STOP: the accepted candidate and A4 disagree on the database SHA-256' }
    # MP5: a byte copy that never overwrites
    $script:NsCurrentStep = 'mp5'
    try { [System.IO.File]::Copy($candidate, $manifestFull, $false) } catch { throw "STOP: the manifest could not be placed: $($_.Exception.Message)" }
    # MP6
    $script:NsCurrentStep = 'mp6'
    Assert-NsInheritedChildAcl -Path $manifestFull -Root $manifestDir
    Set-ItemProperty -LiteralPath $manifestFull -Name IsReadOnly -Value $true
    Assert-NsApprovedManifest -Path $manifestFull
    Write-NsEvidence -Name 'mp6-manifest-placed.txt' -Lines @("$A4ManifestSha256  $manifestFull  A4 $A4Reference")
    $Completed = $true                                                   # MP7: the owner's anchor record (OD-4)
} catch {
    if ($null -ne $Ev) { Write-NsFailure $_ }
    throw
} finally {
    if ($null -ne $Ev) { Invoke-NsPostRun -Completed $Completed }
}
```

#### 27.5.4 Approved manifest recovery: failure routes 18 and 19 (MR1 to MR8)

*Added 2026-12-07 ([register section 37.3](../product/Equity-Intraday-V1-EI7-Decision-Register.md#373-runbook-section-24-criteria-assessment)).* **TEMPLATE — NOT EXECUTED.** It is not owner-reviewed and not host-verified. It gives section 19, routes 18 and 19, a written mechanism. "Recover the approved manifest from its protected record" means:
- **Values.** The authoritative values are those of the **independent, owner-controlled A4 record** (`$A4Source`; register section 36.2, decision 4).
- **Bytes.** The only defined source of the approved bytes is the **accepted S1 capture** (CV5): `candidate-manifest.json`, read-only, under the evidence root. Its SHA-256 must equal the A4 manifest SHA-256.
- **No other source.** Nothing is regenerated: running T1 `candidate` again would produce a new candidate, and that is a new acceptance (section 13).

**Detection and STOP** (existing; unchanged):
- **Where it STOPs.** `Assert-NsApprovedManifest` runs before every use of the approved manifest (MP8: SL1, SL4, SL7, B2, B4, B5, R6, R7, R12, drill 0 and every drill). It STOPs before any helper is created or any manifest is used:
  - **route 18:** the approved manifest is missing ("approved manifest … is missing");
  - **route 19:** a file is present but is not the approved one: not read-only, a SHA-256 or database SHA-256 different from A4, the wrong place or name, or a reparse component.
  - A T1 refusal with exit 11 inside a helper is also route 19.
- **What is recorded** (*wording corrected 2026-12-09* to match the run-state contract of section 27.3, H-0):
  - **Failure evidence.** The procedure's `catch` records the exact error and step in that run's `failure-<n>.txt` (`Write-NsFailure`). The procedure's outcome is **FAILED**. Nothing is changed.
  - **Run state.** Post-run (`Invoke-NsPostRun -Completed $false`) then writes `completed False` and one outcome. If reconciliation is clean, it writes `outcome RECOVERED` and the run is **closed**. If something cannot be reconciled, it writes `outcome INCOMPLETE` and the run stays **open**. Every new run, MR included, is then refused until the recovery script of section 27.3 ends `RECOVERED`.
  - **MR2** accepts only a failure run that is closed.
- **S4.** At the D1 pre-serve gate (section 15), exit 11 keeps E1 stopped. The gate's handling stays D1 design (OD-6).

**Recovery authority.** Recovery needs a **separate owner recovery authorization** (A6; section 3). No step below runs without it. This procedure never approves, regenerates, overwrites, moves or deletes a manifest.

| # | Step | Requirement | STOP if |
| --- | --- | --- | --- |
| MR1 | Authority and record | The owner's recovery authorization (`$ManifestRecoveryAuthorization`, A6), and confirmation that the A4 inputs were re-read for this recovery from the independent owner-controlled record (`$A4RecordConfirmation`). *A4-V2B-2:* that confirmation is a cross-check only; the run-start A4 gate verifies the signed approval on the accepted capture. Both are checked before any run folder, file or Docker call, together with `$A4Reference`, `$A4Source` and `$A4ApprovalIdentity` | Any is unset: the record cannot be verified |
| MR2 | Failure and original placement | `Start-NsRun -RequiresA4` runs the H-0 gates (reparse, ACL, isolation) and records the A4 inputs. *A4-V2B-2:* the original MP run's `a4-verified.txt` inventory must equal this run's. The failure run is closed and holds its failure records, which are copied into this run. The original MP run is COMPLETE, holding `mp6-manifest-placed.txt` and `a4-inputs.txt`. Its A4 inputs must equal this run's: recovery never changes the approved record | An open or unrecorded failure run; missing placement evidence; any A4 difference |
| MR3 | Directory gates and route | The MP3 gates (`Assert-NsManifestDirectory`). **Nothing at the approved path:** route 18, which continues. **Something present** (file, folder or reparse point): route 19. Its identity (attributes; SHA-256 and size if it is a plain file) is recorded, and the run **STOPs**; nothing present is touched | A directory gate fails; route 19 |
| MR4 | Source | The MP4 checks on the accepted S1 capture, plus no reparse component: under the evidence root, named `candidate-manifest.json`, read-only, with the A4 manifest SHA-256 and database SHA-256. *A4-V2B-2:* cross-checks; the binding check is the run-start A4 gate on this capture | Missing or different: **no verified source** |
| MR5 | Placement | MP5: a no-overwrite byte copy to `$Manifest` | The copy fails |
| MR6 | Verification of the recovered bytes | MP6: inherited access entries only; read-only; `Assert-NsApprovedManifest`, so the SHA-256 equals A4's, the recorded database SHA-256 equals A4's, and the place, name and reparse checks pass | Any difference: nothing is removed. The procedure is FAILED, and post-run records `completed False`: the run is closed `RECOVERED`, or stays open `INCOMPLETE` (*wording corrected 2026-12-09*) |
| MR7 | Gate for resumed use | `Assert-NsMountPolicy` accepts the manifest bind (`$ManifestMount`, `$DataCover`). No container is created. Recorded in `mr7-recovered.txt` with the authorization, the A4 reference, both runs and the source | Refused |
| MR8 | Resumption | The interrupted procedure is run again as a **new** run, never resumed in place. Its own `Assert-NsApprovedManifest` and T1 checks apply again | — |

**Manual STOP and owner escalation.** In each case below the procedure STOPs. Nothing is created, changed or retried, and no workaround is improvised. There is no template, by design:
- **Route 19 (MR3): an object is present at the approved path.** Templates never overwrite, move or delete an approved manifest (the Replacement rule above). The present object stays as evidence.
  - **Resuming** needs an owner disposition under the recovery authorization: preserve the object outside the manifest directory, by exact identity, with the move recorded. Its destination, `<QUARANTINE_LOCATION>` (section 4), is **not selected**.
  - **Alternatively,** the owner may decide a new acceptance (a new A4 and a new file name, section 13).
  - Only after the path is empty does a **new** MR run take route 18.
- **No verified source (MR4).** The S1 capture is missing or differs from A4. The OD-9 archive cannot supply it today: its decryption STOPs until a method is approved (section 27.14), and MP4 and MR4 accept only the S1 capture under the evidence root. A different manifest means a rebuild or a new acceptance (section 13).
- **The record or evidence cannot be verified (MR1, MR2).** The independent A4 record is unavailable, or disagrees with the original placement, or the placement evidence is missing.
- **A directory gate fails (MR3).** That is host preparation (section 27.13) and its owner decisions, not manifest recovery.

TEMPLATE — NOT EXECUTED (a complete saved script):

```powershell
# [od7-mr] Approved manifest recovery, routes 18 and 19, MR1 to MR8 (section 27.5.4). TEMPLATE — NOT EXECUTED.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
# Paste here, verbatim: the settings block (27.2), its A4 inputs re-read from the independent owner-controlled A4 record,
# the Futures block (27.3.1) and the run library (27.3).
$ManifestRecoveryAuthorization = '<OWNER RECOVERY AUTHORIZATION (A6) REFERENCE FOR THIS MANIFEST RECOVERY>'
$A4RecordConfirmation   = '<REFERENCE: THE A4 INPUTS WERE RE-READ FROM THE INDEPENDENT OWNER-CONTROLLED A4 RECORD FOR THIS RECOVERY>'
$ManifestFailureRunId   = '<RUN_ID of the closed run whose manifest check failed>'
$OriginalPlacementRunId = '<RUN_ID of the MP run that placed the approved manifest>'
$AcceptedCandidatePath  = '<candidate-manifest.json of the S1 run that A4 accepts>'
$Ev = $null; $Completed = $false; $script:NsCurrentStep = 'mr1'
try {
    # MR1: recovery authority and the independent record, before any run folder, file or Docker call
    foreach ($n in @('ManifestRecoveryAuthorization', 'A4RecordConfirmation', 'A4Reference', 'A4Source', 'A4ApprovalIdentity')) {
        $v = Get-Variable -Name $n -ValueOnly
        if ($v -isnot [string] -or [string]::IsNullOrWhiteSpace($v) -or $v -match '[<>]') { throw "STOP: `$$n is unset; manifest recovery needs the owner's recovery authorization and the independent A4 record" }
    }
    foreach ($r in @($ManifestFailureRunId, $OriginalPlacementRunId)) {
        if ($r -cnotmatch '^northstar-od7-[a-z0-9]+-[0-9]{8}t[0-9]{6}z-[0-9a-f]{8}$') { throw 'STOP: the failure run or the original placement run is not a run identity' }
    }
    Start-NsRun -Procedure 'mr' -RequiresA4                                  # H-0 gates; the A4 inputs recorded in a4-inputs.txt
    # MR2: the failure being recovered, and the original placement
    $script:NsCurrentStep = 'mr2'
    $failRun = [System.IO.Path]::Combine($EvidenceRoot, $ManifestFailureRunId)
    Assert-NsNoReparsePath $failRun 'failure run'
    if (-not (Test-NsRunClosed $failRun)) { throw 'STOP: the failure run is not closed; run the recovery script of section 27.3 first' }
    $failures = @(Get-ChildItem -LiteralPath $failRun -Filter 'failure-*.txt' -File)
    if ($failures.Count -eq 0) { throw 'STOP: the failure run records no failure' }
    foreach ($f in $failures) { Write-NsEvidence -Name "mr2-$($f.Name)" -Lines (Read-NsLines $f.FullName 'failure record') }
    $placeRun = [System.IO.Path]::Combine($EvidenceRoot, $OriginalPlacementRunId)
    Assert-NsNoReparsePath $placeRun 'original placement run'
    foreach ($req in @('run-complete.txt', 'mp6-manifest-placed.txt', 'a4-inputs.txt', 'a4-verified.txt')) {
        if (-not [System.IO.File]::Exists([System.IO.Path]::Combine($placeRun, $req))) { throw "STOP: the original placement run lacks $req; its evidence cannot be verified" }
    }
    # A4-V2B-2: the same signed approval and runtime copy as the original placement (verifier inventories, V14)
    $invOrig = @((Read-NsLines ([System.IO.Path]::Combine($placeRun, 'a4-verified.txt')) 'original A4 verification') | Where-Object { $_.StartsWith('inventory ', [System.StringComparison]::Ordinal) })
    $invNow = @((Read-NsLines ([System.IO.Path]::Combine($Ev, 'a4-verified.txt')) 'A4 verification of this run') | Where-Object { $_.StartsWith('inventory ', [System.StringComparison]::Ordinal) })
    if ($invOrig.Count -eq 0 -or ($invOrig -join "`n") -cne ($invNow -join "`n")) { throw 'STOP: the A4 verification inventory differs from the original placement' }
    $orig = (Read-NsLines ([System.IO.Path]::Combine($placeRun, 'a4-inputs.txt')) 'original A4 inputs') -join "`n"
    $now = (Read-NsLines ([System.IO.Path]::Combine($Ev, 'a4-inputs.txt')) 'A4 inputs of this run') -join "`n"
    if ($orig -cne $now) { throw 'STOP: the A4 inputs differ from those of the original placement; recovery never changes the approved record' }
    # MR3: the MP3 directory gates, then the route
    $script:NsCurrentStep = 'mr3'
    $manifestFull = Resolve-NsFullPath $Manifest 'approved manifest path (OD-4)'
    $manifestDir = [System.IO.Path]::GetDirectoryName($manifestFull)
    Assert-NsManifestDirectory -ManifestFull $manifestFull
    $present = Get-NsPathAttributes $manifestFull
    if ($null -ne $present) {
        $lines = @("route 19: an object is present at $manifestFull", "attributes $present", "a4-manifest-sha256 $A4ManifestSha256")
        if (([int]$present -band ([int][System.IO.FileAttributes]::ReparsePoint -bor [int][System.IO.FileAttributes]::Directory)) -eq 0) {
            $lines += "sha256 $(Get-NsSha256 $manifestFull 'present manifest file')"
            $lines += "bytes $((New-Object System.IO.FileInfo($manifestFull)).Length)"
        } else { $lines += 'a folder or reparse point: not opened and not followed' }
        Write-NsEvidence -Name 'mr3-route-19-present.txt' -Lines $lines
        throw 'STOP: route 19: an object is present at the approved manifest path. No script overwrites, moves or deletes it; its disposition is the owner''s (section 27.5.4)'
    }
    Write-NsEvidence -Name 'mr3-route-18-absent.txt' -Lines @("route 18: nothing is present at $manifestFull")
    # MR4: the only source: the accepted S1 capture, verified against the independent A4 values (MP4)
    $script:NsCurrentStep = 'mr4'
    $candidate = Resolve-NsFullPath $AcceptedCandidatePath 'accepted candidate'
    if ([System.IO.Path]::GetFileName($candidate) -cne 'candidate-manifest.json' -or -not (Test-NsPathOverlap $candidate $EvidenceRoot 'accepted candidate' 'evidence root')) { throw 'STOP: no verified source: the accepted candidate is not an S1 capture under the evidence root' }
    Assert-NsNoReparsePath $candidate 'accepted candidate' -Leaf File
    if (-not (Get-Item -LiteralPath $candidate).IsReadOnly) { throw 'STOP: no verified source: the accepted candidate is not read-only' }
    if ((Get-NsSha256 $candidate 'accepted candidate') -cne $A4ManifestSha256) { throw 'STOP: no verified source: the accepted candidate does not match the A4 manifest SHA-256' }
    if ((Get-NsManifestDatabaseSha256 $candidate) -cne $A4DatabaseSha256) { throw 'STOP: no verified source: the accepted candidate and A4 disagree on the database SHA-256' }
    # MR5: a byte copy that never overwrites (MP5)
    $script:NsCurrentStep = 'mr5'
    try { [System.IO.File]::Copy($candidate, $manifestFull, $false) } catch { throw "STOP: the manifest could not be placed: $($_.Exception.Message)" }
    # MR6: the recovered bytes against the independent A4 values (MP6)
    $script:NsCurrentStep = 'mr6'
    Assert-NsInheritedChildAcl -Path $manifestFull -Root $manifestDir
    Set-ItemProperty -LiteralPath $manifestFull -Name IsReadOnly -Value $true
    Assert-NsApprovedManifest -Path $manifestFull
    # MR7: the mount-policy gate for resumed use; no container is created
    $script:NsCurrentStep = 'mr7'
    Assert-NsMountPolicy -Step 'mr7-check' -Map (ConvertFrom-NsMountArgs @('--mount', $ManifestMount, '--mount', $DataCover))
    Write-NsEvidence -Name 'mr7-recovered.txt' -Lines @("recovered $A4ManifestSha256  $manifestFull  A4 $A4Reference", "recovery-authorization $ManifestRecoveryAuthorization",
        "a4-record-confirmation $A4RecordConfirmation", "failure-run $ManifestFailureRunId", "original-placement-run $OriginalPlacementRunId", "source $candidate")
    $Completed = $true                                                       # MR8: the interrupted procedure runs again as a new run
} catch {
    if ($null -ne $Ev) { Write-NsFailure $_ }
    throw
} finally {
    if ($null -ne $Ev) { Invoke-NsPostRun -Completed $Completed }
}
```

### 27.6 Sealing transition (OD-2, OD-3; SL1 to SL9)

**Target state** (section 10.1, unchanged):

| | Before sealing | After sealing |
| --- | --- | --- |
| Volume root `/equity` | UID 10001, `0700` | UID 10001, `0500` |
| `equity.sqlite3` | UID 10001, `0600` | UID 10001, `0400` |
| `equity.sqlite3.equity-operator.lock` | UID 10001, `0600` | Unchanged (V-7) |
| E1 | Not running | Mounts the sealed volume **read-only** (D1; not authorized) |

**Permission bits are not the seal.** The file's owner, UID 10001, may always change its modes back. E1 runs as the same UID. Any UID 10001 process with a **writable** mount could therefore undo `0400` and `0500`. Docker administrators can mount anything; that residual risk was accepted under Z5 (register section 24.3). The controls that actually prevent writes are two, and **both are mandatory**:
1. E1 and every later helper mount the served volume **read-only**;
2. no write-capable process may mount the volume after SL5.

The modes add a second barrier and make an unexpected writer visible. They cannot replace the read-only mount.

| # | Step | Requirement | STOP if |
| --- | --- | --- | --- |
| SL1 | Preconditions and manifest preservation | S1 passed (A3). The owner accepted the candidate manifest's exact bytes, with A4 drafted. The approved manifest is stored at `<APPROVED_MANIFEST_PATH>`, outside the volume and every backup folder, and its `Get-FileHash` SHA-256 equals A4's manifest identity. The backup and restore plan is complete (sections 11, 12, 27.7, 27.8). The sealing approval is in force | Any precondition unmet |
| SL2 | Stop and exclude writers | Every container that mounts the volume, in any state, is listed. Only this run's exited P1 and S1 helpers, by their recorded IDs, may appear, and none may be running. They are removed (H-4); the list must then be empty. The volume identity equals the NV8 anchor. Until SL8, only the SL5 helper may mount the volume | Any other container, a running one, or an identity change |
| SL3 | Sidecars and unresolved transactions | Read-only helper. The inventory is exactly the database and the lock file, with no `-journal`, `-wal` or `-shm`. In rollback-journal mode an unresolved transaction can only show as a `-journal` file; one is an incident, never deleted (section 14.1). Owner and modes recorded | Any other file |
| SL4 | Final T1 verification | `verify --full` against the approved manifest, volume read-only: exit 0 | Any non-zero exit |
| SL5 | Permission transition | The one writable helper. It checks the pre-seal owner and modes, then runs `chmod 0400` on the file and `chmod 0500` on the root, as UID 10001 | Exit non-zero, or output differs |
| SL6 | Verify ownership and modes | Fresh read-only helper: `/equity` is `10001:<IMAGE_GID>:500`; the database is `10001:<IMAGE_GID>:400`; the lock is `10001:<IMAGE_GID>:600`; the inventory is unchanged | Any difference |
| SL7 | Post-seal T1 | Two fresh read-only helpers: `verify --full`, then `verify` (pre-serve mode). Both exit 0 | Any non-zero exit |
| SL8 | No later writable mount | All helpers removed; the container list for the volume is empty; identity unchanged. From here on the served volume is mounted only `readonly`. A writable mount is allowed only in a separately authorized recovery step, never while E1 serves (section 10.1) | Any writable mount |
| SL9 | Record | A4 completed and signed off by the owner: modes before and after (SL3, SL6), the SL4 and SL7 result lines, the helper IDs, the volume identity, and the manifest hash re-confirmed | Missing evidence |

TEMPLATE — NOT EXECUTED (fragments; *revised 2026-12-06*: they run inside a procedure script shaped as in section 27.3, started with `Start-NsRun -RequiresA4`):

```powershell
# SL1: the approved manifest (section 27.5.3) and its A4 inputs
Assert-NsApprovedManifest -Path $Manifest

# SL2: no container mounts the volume, in any state (Invoke-NsHelper removed this run's P1 and S1 helpers); identity unchanged
$users = Invoke-NsDocker @('container', 'ls', '--all', '--no-trunc', '--filter', "volume=$Served", '--format', '{{.ID}} {{.Names}} {{.State}}')
if ($users.Count -ne 0) { throw "STOP: containers use the served volume: $($users -join '; ')" }
Assert-NsVolumeAnchor -Vol $Served -AnchorPath $ServedAnchorPath

# SL3 and SL6 (read-only). SL3 expects modes 700/600/600; SL6 expects 500/400/600
$Mounts = @('--mount', "type=volume,source=$Served,target=/equity,readonly", '--mount', $DataCover)
$Command = @('sh', '-c', 'set -eu; ls -A /equity; stat -c %n:%u:%g:%a:%s /equity /equity/equity.sqlite3 /equity/equity.sqlite3.equity-operator.lock')

# SL4 and SL7: T1 (read-only volume and manifest). Expected stderr:
#   {"detail":"the database matches the approved manifest.","mode":"verify-full","result":"VERIFIED"}
# (SL7 second helper: the same without --full; "mode":"verify")
$Mounts = @('--mount', "type=volume,source=$Served,target=/equity,readonly", '--mount', $ManifestMount, '--mount', $DataCover)
$Command = @('northstar-equity-db-verify', 'verify', '--full', '--database', '/equity/equity.sqlite3', '--manifest', '/manifest/approved-manifest.json')

# SL5: the only writable mount after provisioning
$Step = 'sl5-seal'
$Mounts = @('--mount', "type=volume,source=$Served,target=/equity", '--mount', $DataCover)
$Command = @('sh', '-c', 'set -eu; test $(stat -c %u:%a /equity) = 10001:700; test $(stat -c %u:%a /equity/equity.sqlite3) = 10001:600; chmod 0400 /equity/equity.sqlite3; chmod 0500 /equity; stat -c %n:%u:%g:%a /equity /equity/equity.sqlite3 /equity/equity.sqlite3.equity-operator.lock')
# Each block: $r = Invoke-NsHelper -Step $Step -Mounts $Mounts -Command $Command (H-1 to H-4, with the H-2 gate), then its output is checked
```

**No live sealing operation is authorized** by this section.

### 27.7 D05-09 named-volume backup (B1 to B7)

Section 11's requirements 1 to 8 and section 11.1 apply. This section is **stricter** than section 11.1 in one respect: the copy helper mounts no manifest, and T1 runs only in separate verification helpers.

**The backup root and its folders:**
- **Exposure.** The backup root is **never mounted** into any container. Each backup gets a **new** `<backup-id>` folder, created on the Windows side, and only that folder is mounted, so earlier backups are never exposed to a helper.
- **No overwrite.** `New-Item` fails if the folder exists, so a backup never overwrites another.
- **Never into E1.** The backup root and its folders are never mounted into E1.

| # | Step | Requirement | STOP if |
| --- | --- | --- | --- |
| B1 | Authorization, destination and source identity | A4 approved; the volume is sealed (SL6 state). A new, empty `<backup-id>` folder exists, and its access control matches the backup root's restriction (PV-10). The served volume's identity equals its anchor | The folder exists, is not empty, or has a wider ACL; identity differs |
| B2 | Source verification before the copy | SL4 template on the served volume: `verify --full` exits 0 | Any non-zero exit |
| B3 | Copy | Copy helper: served volume **read-only** at `/equity`; the new `<backup-id>` folder writable at `/backup`; `$DataCover`; nothing else. It copies `equity.sqlite3` only, never the lock file or a sidecar, into an empty folder | Exit non-zero; the listing is not exactly `equity.sqlite3` |
| B4 | Verification of the copy | Fresh helper: the `<backup-id>` folder **read-only**, the manifest, and `$DataCover`. The served volume is **not** mounted. `verify --full` on the copy exits 0 (PV-6) | Any non-zero exit |
| B5 | Source verification after the copy | Fresh helper; SL4 template: `verify --full` exits 0. The manifest fixes the SHA-256, so the source still has the approved SHA-256 | Any non-zero exit |
| B6 | Inventory and identity | On Windows, the folder holds exactly `equity.sqlite3`. Its length and `Get-FileHash` SHA-256 equal A4's size and SHA-256. This is independent of T1. The served volume identity is unchanged | Any difference |
| B7 | Record | A5 is COMPLETE only if B1 to B6 passed; otherwise FAILED, and the folder is kept for diagnosis and never restored. The FAILED status lives in A5; nothing is written into the folder to mark it | — |

TEMPLATE — NOT EXECUTED (fragments, run inside a procedure script started with `Start-NsRun -RequiresA4`; *revised 2026-12-06*):

```powershell
# B1
$BackupId  = '<BACKUP_ID>'                       # for example backup-<yyyymmddThhmmssZ>-<8 hex>; recorded in A5
Assert-NsRestrictedRoot -Path $BackupRoot
Assert-NsApprovedManifest -Path $Manifest
$BackupDir = New-NsOwnedFolder -Root $BackupRoot -Name $BackupId   # new, empty, inherits exactly the root's entries (PV-10); never reused
Assert-NsVolumeAnchor -Vol $Served -AnchorPath $ServedAnchorPath

# B3: copy helper
$Step = 'b3-copy'
$Mounts = @('--mount', "type=volume,source=$Served,target=/equity,readonly",
            '--mount', "type=bind,source=$BackupDir,target=/backup", '--mount', $DataCover)
$Command = @('sh', '-c', 'set -eu; umask 077; test $(ls -A /backup | wc -l) -eq 0; cp /equity/equity.sqlite3 /backup/equity.sqlite3; ls -A /backup')

# B4: T1 on the copy (read-only); expected "mode":"verify-full","result":"VERIFIED"
$Step = 'b4-verify-copy'
$Mounts = @('--mount', "type=bind,source=$BackupDir,target=/backup,readonly", '--mount', $ManifestMount, '--mount', $DataCover)
$Command = @('northstar-equity-db-verify', 'verify', '--full', '--database', '/backup/equity.sqlite3', '--manifest', '/manifest/approved-manifest.json')

# B6: independent of T1
$names = [string[]]@(Get-ChildItem -LiteralPath $BackupDir -Force -Name)
if ($names.Count -ne 1 -or $names[0] -cne 'equity.sqlite3') { throw 'STOP: the backup folder does not hold exactly equity.sqlite3' }
if ((Get-NsSha256 ([System.IO.Path]::Combine($BackupDir, 'equity.sqlite3')) 'backup copy') -cne $A4DatabaseSha256) { throw 'STOP: the backup copy does not match A4' }
Assert-NsVolumeAnchor -Vol $Served -AnchorPath $ServedAnchorPath
# Each helper: Invoke-NsHelper (H-1 to H-4). B2 and B5 use the SL4 block with their own $Step.
```

**Bind-mount notes:**
- **File modes mean nothing on the Windows side.** Inside a container, files on a Windows bind mount do not carry meaningful POSIX owner or mode bits. The copy is protected by the NTFS access control of the backup root, not by `chmod`.
- **The UID access test is not B4.** It established that UID 10001 can write and read a plain file through this bind mount with the ACL unchanged. It did **not** establish that T1 can open a SQLite file through a read-only bind mount (PV-6).
- *2026-12-05, later:* **The PV-6 run is not B3 or D05-09.** It showed T1 `verify --full` passing on a copy through a read-only bind mount of a temporary subfolder (register section 29.2). Its copy method, helper profile, manifest mount and folder access control were not those of B1, B3, B4 and B6, so it evidences only the T1-through-read-only-bind question of B4.
- **If B4 fails for an environmental reason,** for example exit 4 from SQLite locking on the host-path mount, the backup is **FAILED**, and no workaround is improvised. An alternative full verification of the copy (for example, verifying it only after a Stage A restore into a named volume) needs an owner decision (section 27.11).

### 27.8 D05-10 Stage A: isolated restore (R1 to R15)

Stage A is owed by D05-X (register section 27). R1 to R15 of section 12, as mapped to named volumes in section 12.1, apply. **E1 is not started and no volume is switched.** R16 is Stage B, owed by D1.

| # | Named-volume requirement on PARADOX | STOP if |
| --- | --- | --- |
| R1 | A6 drill authorization naming A4, a COMPLETE A5, the `<RESTORE_EQUITY_VOLUME>` name and labels, and `<RUN_ID>` | Missing |
| R2, R3 | No E1 container exists or runs, for either volume (D1 is not authorized). Container list recorded | Any E1 container |
| R4 | The served volume's identity and container list are recorded before the restore, and again at R15. **No restore helper mounts the served volume** | Any change |
| R5, R6 | Image identity from A4. The manifest's `Get-FileHash` equals A4's manifest identity | Mismatch |
| R7 | B4 template on the A5 `<backup-id>` folder (read-only): `verify --full` exits 0. B6 hash check repeated | Any non-zero exit or mismatch |
| R8 | NV1 to NV5 with `$Role = 'restore'`, a fresh name, and the A6 reference as the authorization label | The name exists; any identity difference |
| R9 | NV6 and NV7: the restore volume root is `10001:<IMAGE_GID>:700` and empty | Any difference |
| R10 | Restore helper: the `<backup-id>` folder **read-only** at `/backup`; the restore volume writable at `/equity`; `$DataCover`. It copies `equity.sqlite3` only, then applies the post-seal modes. This is the restore volume's last writable mount | Exit non-zero, or output differs |
| R11, R12 | Fresh read-only helpers. The modes are `500` and `400` (SL6 template on the restore volume). `verify --full` on the restore volume exits 0. Byte equality with the approved manifest covers size and SHA-256 (F14) | Any difference or non-zero exit |
| R13, R14 | Covered by R12. No new manifest is created; a `candidate` run, if any, is diagnostic only | A new manifest |
| R15 | A6 completed. The served volume is unchanged; helpers removed; the restore volume kept, never mounted into E1. Stage A also needs the drills of section 27.9 | Missing evidence |

TEMPLATE — NOT EXECUTED:

```powershell
# Fragments (revised 2026-12-06), run inside a procedure script started with
# Start-NsRun -Procedure 'restore' -QuarantineOnFailure @($Restore) -RequiresA4
$Restore   = '<RESTORE_EQUITY_VOLUME>'
$BackupDir = [System.IO.Path]::Combine((Resolve-NsFullPath $BackupRoot 'backup root'), '<BACKUP_ID>')   # the folder of a COMPLETE A5 backup
# R5, R6: the approved manifest and its A4 gate (MP8; made explicit A4-V2B-2). R7 and R12 re-verify through the mount policy
Assert-NsApprovedManifest -Path $Manifest

# R4 and R15
Assert-NsVolumeAnchor -Vol $Served -AnchorPath $ServedAnchorPath
$users = Invoke-NsDocker @('container', 'ls', '--all', '--no-trunc', '--filter', "volume=$Served", '--format', '{{.ID}} {{.Names}} {{.State}}')
Write-NsEvidence -Name 'r4-served-users.txt' -Lines $users
if ($users.Count -ne 0) { throw 'STOP: a container uses the served volume' }

# R8, R9: NV1 to NV8 with the restore volume
Invoke-NsVolumeInit -Vol $Restore -Role 'restore' -Authorization '<A6_REFERENCE>'

# R10: expected 'equity.sqlite3', '/equity:10001:<IMAGE_GID>:500', '/equity/equity.sqlite3:10001:<IMAGE_GID>:400'
$Step = 'r10-restore'
$Mounts = @('--mount', "type=bind,source=$BackupDir,target=/backup,readonly",
            '--mount', "type=volume,source=$Restore,target=/equity", '--mount', $DataCover)
$Command = @('sh', '-c', 'set -eu; umask 077; test $(stat -c %u:%a /equity) = 10001:700; test $(ls -A /equity | wc -l) -eq 0; cp /backup/equity.sqlite3 /equity/equity.sqlite3; chmod 0400 /equity/equity.sqlite3; chmod 0500 /equity; ls -A /equity; stat -c %n:%u:%g:%a /equity /equity/equity.sqlite3')

# R12: SL4 block with source=$Restore (read-only); expected "mode":"verify-full","result":"VERIFIED"
```

**Failure.** On any failure, STOP, and E1 stays stopped; it is not started in Stage A in any case.
- **The restore volume** is kept for diagnosis and never mounted into E1.
- **FAILED lives in A6.** Docker volume labels cannot be changed after creation, so the FAILED status is recorded in A6, not on the volume. Removing the volume needs its own authorization, by exact name.
- **Restored inventory:** `equity.sqlite3` only; the lock file is not part of the image (section 12).

### 27.9 D05-11 invalid-backup rejection drills

Section 12.3 applies. Drills use **separate disposable drill copies**, made on the Windows side from a COMPLETE A5 backup into new `drill-…` folders under the backup root.
- **Never used as a drill copy:** the A5 copy itself, the served volume, a restore volume, or E1.
- **Each drill stops at R7.** No restore volume is created for a drill.

**T1 behaviour, confirmed from source** (`verifier.verify_approved`, `storage.py`, northstar-api `3399233`):
- **Plain `verify`**, in order:
  1. manifest decoding and its built-in schema and evidence checks (11);
  2. database path (3, or 4 if permission is denied);
  3. **file name against the manifest (12)**;
  4. sidecars (6);
  5. header magic (5) and header bytes 18 and 19 (6);
  6. **size (12)**, **SHA-256 (12)** and header fields (12);
  7. journal mode (6) and schema (9 or 12);
  8. identity re-check (13).
- **`verify --full`**, in order:
  1. the same checks up to the file name (12);
  2. **every candidate check**, which can refuse with 4, 5, 6, 7, 8, 9 or 10;
  3. the identity re-check (13);
  4. only then, byte equality with the approved manifest (12).
- **Exit 12 is not guaranteed under `--full`.** A tampered copy can be refused before the comparison is reached, so **never assume exit 12** for a full-verification failure.
- **Any internal failure is exit 1.** Only exit 0 is success (F11).

| Drill | Drill copy | Plain `verify` (expected) | `verify --full` | Pass condition |
| --- | --- | --- | --- | --- |
| 1. One-byte tamper | Exactly one byte XOR `0x01`, at a recorded offset **at or above 100**, outside the SQLite header | **12** (SHA-256 differs; size and header intact) | **Non-zero**: 12 if every candidate check still passes, otherwise 4, 5, 7, 8, 9 or 10, depending on what the byte hits | Both exits non-zero; the restore stops at R7; nothing restored or served |
| 2. Mismatched size | One byte appended; header intact | **12** (size differs) | **Non-zero** (12, or a candidate-check code) | As drill 1 |
| 3. Mismatched file name | Identical bytes, named `equity-drill.sqlite3` | **12** | **12**. The name is compared before `--full` runs any check | As drill 1 |
| 4. Mismatched image | A different but valid image | Local evidence only: `m09` and `m04`, exit 12 in both modes | — | Not producible on PARADOX without a new provisioning event (section 13; the EI7-CF7-2 amendment stays inoperative). Owner decision (section 27.11). Never a Futures database |

**Drill 0: PV-6 positive checkpoint** (*added 2026-12-05; revised 2026-12-06; mandatory; register section 31.7*). **TEMPLATE — NOT EXECUTED.**
- **When.** At the first authorized D05-11 drill, **before** any altered drill copy is created or tested. The drill script below refuses to start until drill 0's evidence exists.
- **Why.** Drills 1 to 3 are refused on the file name, size or SHA-256 before T1 opens SQLite, so they cannot show plain `verify`'s SQLite path through a read-only bind mount. Drill 0 does.
- **Not a demonstration yet.** PV-6 stays **PARTIAL** until drill 0 has been executed with evidence.

| # | Requirement | STOP if |
| --- | --- | --- |
| D0-1 | `Assert-NsApprovedManifest`; the COMPLETE A5 copy's SHA-256 equals A4's; a new `drill-0-…` folder (`New-NsOwnedFolder`) holding a no-overwrite byte copy of it | Any check fails; the folder exists or differs in access entries |
| D0-2 | The drill-0 copy's SHA-256 equals A4's database SHA-256 | Any difference |
| D0-3 | `Invoke-NsHelper` `d0-plain-verify`: the drill-0 folder **read-only** at `/backup`, `$ManifestMount`, `$DataCover`; plain `verify` (no `--full`) | Not exit 0; the result line is not `"mode":"verify","result":"VERIFIED"` |
| D0-4 | Afterwards: the folder holds exactly `equity.sqlite3` (no sidecar created); its SHA-256 still equals A4's; `Assert-NsApprovedManifest` passes again; stdout and stderr kept in `$Ev` | Any difference |
| D0-5 | Recorded in A6 as the PV-6 runtime evidence (`d0-pv6-checkpoint.txt`), with the result line and exit code. The drill-0 folder is never altered, reused or restored, and stays until OD-9 sets retention | Missing evidence |

**On failure: STOP.** Drills 1 to 3 do not proceed, and no workaround is improvised. An environmental refusal, such as exit 4 from SQLite locking on the bind mount, is recorded for the owner's decision (section 27.11, item 7).

TEMPLATE — NOT EXECUTED (a complete saved script):

```powershell
# [od7-drill0] Drill 0, the PV-6 positive checkpoint (section 27.9). TEMPLATE — NOT EXECUTED.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
# Paste here, verbatim: the settings block (27.2), the Futures block (27.3.1) and the run library (27.3).
$A5BackupId = '<BACKUP_ID of a COMPLETE A5 backup>'
$Drill0Id   = '<DRILL_0_ID>'                                             # for example drill-0-<yyyymmddThhmmssZ>-<8 hex>
$Ev = $null; $Completed = $false
try {
    Start-NsRun -Procedure 'drill0' -RequiresA4
    # D0-1, D0-2
    $script:NsCurrentStep = 'd0-1'
    Assert-NsApprovedManifest -Path $Manifest
    $source = [System.IO.Path]::Combine((Resolve-NsFullPath $BackupRoot 'backup root'), $A5BackupId, 'equity.sqlite3')
    if ((Get-NsSha256 $source 'A5 backup copy') -cne $A4DatabaseSha256) { throw 'STOP: the A5 backup does not match A4' }
    $drill0Dir = New-NsOwnedFolder -Root (Resolve-NsFullPath $BackupRoot 'backup root') -Name $Drill0Id
    $copy = [System.IO.Path]::Combine($drill0Dir, 'equity.sqlite3')
    try { [System.IO.File]::Copy($source, $copy, $false) } catch { throw "STOP: the drill 0 copy failed: $($_.Exception.Message)" }
    if ((Get-NsSha256 $copy 'drill 0 copy') -cne $A4DatabaseSha256) { throw 'STOP: the drill 0 copy does not match A4' }
    # D0-3: plain verify through the read-only Windows bind
    $r = Invoke-NsHelper -Step 'd0-plain-verify' `
        -Mounts @('--mount', "type=bind,source=$drill0Dir,target=/backup,readonly", '--mount', $ManifestMount, '--mount', $DataCover) `
        -Command @('northstar-equity-db-verify', 'verify', '--database', '/backup/equity.sqlite3', '--manifest', '/manifest/approved-manifest.json')
    Assert-NsT1Result -StderrPath $r.StderrPath -Mode 'verify'
    # D0-4
    $script:NsCurrentStep = 'd0-4'
    $names = [string[]]@(Get-ChildItem -LiteralPath $drill0Dir -Force -Name)
    if ($names.Count -ne 1 -or $names[0] -cne 'equity.sqlite3') { throw 'STOP: the drill 0 folder holds other files' }
    if ((Get-NsSha256 $copy 'drill 0 copy') -cne $A4DatabaseSha256) { throw 'STOP: the drill 0 copy changed' }
    Assert-NsApprovedManifest -Path $Manifest
    Write-NsEvidence -Name 'd0-pv6-checkpoint.txt' -Lines @("drill 0 VERIFIED (plain verify, read-only bind) $drill0Dir $A4DatabaseSha256")
    $Completed = $true                                                   # D0-5: A6
} catch {
    if ($null -ne $Ev) { Write-NsFailure $_ }
    throw
} finally {
    if ($null -ne $Ev) { Invoke-NsPostRun -Completed $Completed }
}
```

**Notes on the drills:**
- **Tampering inside the header** (bytes 0 to 99) is not drill 1. Plain `verify` would refuse with 5 (magic) or 6 (bytes 18 and 19) before hashing, or 12 for other header bytes.
- **Truncation below 100 bytes** gives 5 in both modes, so it is not drill 2.
- **Unexpected codes.** A plain-mode code other than the expected one is still a refusal, but it differs from this runbook, so it is recorded as a deviation for owner review (section 5, rule 4).
- **Exit 0 on any drill copy is a critical STOP:** T1 did not refuse a copy known to be invalid.

TEMPLATE — NOT EXECUTED (PV-9; a complete saved script, one run per drill; *revised 2026-12-06*):

```powershell
# [od7-drill] Drills 1 to 3 (section 27.9). TEMPLATE — NOT EXECUTED. One run per drill, only after drill 0 passed.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
# Paste here, verbatim: the settings block (27.2), the Futures block (27.3.1) and the run library (27.3).
$DrillNumber    = '<1 | 2 | 3>'
$DrillId        = '<DRILL_ID>'                                           # for example drill-1-<yyyymmddThhmmssZ>-<8 hex>
$DrillOffset    = '<OFFSET>'                                             # drill 1 only: at least 100
$A5BackupId     = '<BACKUP_ID of a COMPLETE A5 backup>'
$Drill0Evidence = '<d0-pv6-checkpoint.txt of the passed drill 0 run>'
$Ev = $null; $Completed = $false
try {
    Start-NsRun -Procedure 'drill' -RequiresA4
    $script:NsCurrentStep = 'drill-setup'
    if (@('1', '2', '3') -cnotcontains $DrillNumber) { throw 'STOP: the drill number must be 1, 2 or 3' }
    if (-not (Test-NsPathOverlap $Drill0Evidence $EvidenceRoot 'drill 0 evidence' 'evidence root')) { throw 'STOP: the drill 0 evidence is not under the evidence root' }
    $d0 = Read-NsLines (Resolve-NsFullPath $Drill0Evidence 'drill 0 evidence') 'drill 0 evidence'
    if ($d0.Count -lt 1 -or -not $d0[0].StartsWith('drill 0 VERIFIED ', [System.StringComparison]::Ordinal)) { throw 'STOP: drill 0 has not passed' }
    Assert-NsApprovedManifest -Path $Manifest
    $root = Resolve-NsFullPath $BackupRoot 'backup root'
    $source = [System.IO.Path]::Combine($root, $A5BackupId, 'equity.sqlite3')
    if ((Get-NsSha256 $source 'A5 backup copy') -cne $A4DatabaseSha256) { throw 'STOP: the A5 backup does not match A4' }
    $drillDir = New-NsOwnedFolder -Root $root -Name $DrillId
    $file = [System.IO.Path]::Combine($drillDir, 'equity.sqlite3')
    try { [System.IO.File]::Copy($source, $file, $false) } catch { throw "STOP: the drill copy failed: $($_.Exception.Message)" }
    if ((Get-NsSha256 $file 'drill copy') -cne $A4DatabaseSha256) { throw 'STOP: the drill copy does not match A4 before its alteration' }
    # The one alteration of this drill, recorded
    $script:NsCurrentStep = "drill$DrillNumber-alter"
    $name = 'equity.sqlite3'
    if ($DrillNumber -ceq '1') {
        try { $offset = [int64]$DrillOffset } catch { throw 'STOP: the drill 1 offset is not a number' }
        if ($offset -lt 100 -or $offset -ge (New-Object System.IO.FileInfo($file)).Length) { throw 'STOP: the drill 1 offset is outside the file or inside the SQLite header' }
        $fs = [System.IO.File]::Open($file, 'Open', 'ReadWrite', 'None')
        try { $fs.Position = $offset; $old = $fs.ReadByte(); $fs.Position = $offset; $fs.WriteByte($old -bxor 0x01) } finally { $fs.Dispose() }
        $what = "offset $offset old $old new $($old -bxor 0x01)"
    } elseif ($DrillNumber -ceq '2') {
        $fs = [System.IO.File]::Open($file, 'Append', 'Write', 'None')
        try { $fs.WriteByte(0) } finally { $fs.Dispose() }
        $what = 'appended 1 byte'
    } else {
        $name = 'equity-drill.sqlite3'
        Rename-Item -LiteralPath $file -NewName $name
        $what = "renamed to $name"
    }
    Write-NsEvidence -Name 'drill-alteration.txt' -Lines @("drill $DrillNumber", $what, "sha256-after $(Get-NsSha256 ([System.IO.Path]::Combine($drillDir, $name)) 'altered drill copy')")
    # Both T1 modes must refuse. Exit 0 is a critical STOP; any non-zero code is a refusal, recorded.
    $mounts = @('--mount', "type=bind,source=$drillDir,target=/backup,readonly", '--mount', $ManifestMount, '--mount', $DataCover)
    $plain = Invoke-NsHelper -Step "d$DrillNumber-verify" -Mounts $mounts -Command @('northstar-equity-db-verify', 'verify', '--database', "/backup/$name", '--manifest', '/manifest/approved-manifest.json') -ExpectedExitCodes (1..13)
    $full = Invoke-NsHelper -Step "d$DrillNumber-verify-full" -Mounts $mounts -Command @('northstar-equity-db-verify', 'verify', '--full', '--database', "/backup/$name", '--manifest', '/manifest/approved-manifest.json') -ExpectedExitCodes (1..13)
    $deviation = ''
    if ($plain.ExitCode -ne 12) { $deviation = 'DEVIATION for owner review: plain verify did not exit 12' }
    if ($DrillNumber -ceq '3' -and $full.ExitCode -ne 12) { $deviation = 'DEVIATION for owner review: verify --full did not exit 12 for a renamed copy' }
    Write-NsEvidence -Name 'drill-result.txt' -Lines @("plain exit $($plain.ExitCode)", "full exit $($full.ExitCode)", $deviation)
    $Completed = $true
} catch {
    if ($null -ne $Ev) { Write-NsFailure $_ }
    throw
} finally {
    if ($null -ne $Ev) { Invoke-NsPostRun -Completed $Completed }
}
```

**Recording.** Each drill records in A6: the drill folder, the alteration (offset, old and new byte, or the appended length), the hashes before and after, both result lines and exit codes, and the pass condition.
- **Drill folders.** They stay in place until the owner sets retention (OD-9).
- **No reuse.** A drill copy is never reused for another drill, and never restored.

### 27.10 PARADOX validation items

Each item must be established before the step that depends on it is executed. How and when they are validated is an owner decision (section 27.11). **None was run for this section, and the UID access test is not to be repeated.** *2026-12-05, later: operator-reported PV runs are reconciled below; the templates themselves were not executed.*

| # | To establish | Blocks |
| --- | --- | --- |
| PV-1 | Docker Desktop and Engine versions; support for `--pull never`, the tmpfs `--mount` options and `--filter volume=` | All |
| PV-2 | The pinned image's configuration (NV2) and the presence of `sh`, `stat`, `chmod`, `cp`, `ls` and `wc` in it | All helpers |
| PV-3 | NV6's copy behaviour: the volume root becomes UID 10001 with `<IMAGE_GID>`; the copied mode is recorded; `chmod 0700` by UID 10001 succeeds | NV6, R9 |
| PV-4 | A tmpfs at `/data` stops anonymous volume creation at `docker container create` | Every `/equity` helper |
| PV-5 | What `docker container inspect` shows for a created, unstarted helper, including tmpfs mounts | H-2 |
| PV-6 | T1 `verify` and `verify --full` on a SQLite file through a **read-only** Windows bind mount, including SQLite locking on that mount | B4, R7, drills |
| PV-7 | A single-file read-only bind mount of the manifest appears to T1 as a regular, non-symlink file | All T1 helpers |
| PV-8 | The PowerShell edition, and that the H-3 collection keeps stderr intact | H-3 |
| PV-9 | The drill alteration templates change exactly what they state, on a drill copy only | Drills |
| PV-10 | A new `<backup-id>` or `drill-…` folder gets the backup root's restriction, with no wider access-control entry | B1, drills |

**Evidence reconciliation, 2026-12-05** (register section 29; updated in place later on 2026-12-05 from register section 30). The table above is unchanged. Each item is assessed against existing evidence only; implementation in source is not counted as runtime validation, and a subcheck is not counted as the whole item. All PASS entries are **OPERATOR-REPORTED** at the stated scope, with no archived evidence independently reviewed. H2-B, the UID access test and PV-6 are not reopened or repeated. Runs: focus `northstar-od7-pvfocus-20261205t120708z-b5f3a911` (register section 30.2); host-only `northstar-od7-pv9pv10-20261205t122448z-491ce742` (register section 30.3).

| PV | Existing evidence | Class | Assessment | Remaining gap | Recommended action |
| --- | --- | --- | --- | --- | --- |
| PV-1 | Focus run: Docker CLI and Engine 29.8.0, context `desktop-linux`; outcome `OD7 PV1-5-7-8 FOCUS PASS` | Operator-reported | **PASS** (focused disposable scope) | Docker Desktop application version not reported | Reuse. Record the runtime identity in A1 |
| PV-2 | Focus run: pinned image `sha256:9328a76a…7246a25`; required tools present; UID 10001, GID 999 | Operator-reported | **PASS** (focused disposable scope) | None for the item. `<IMAGE_GID>` is still read in NV6 and NV7; GID 10001 is not assumed | Reuse |
| PV-3 | Focus run: disposable named volume root mode `0700` | Operator-reported | **PASS** (focused disposable scope) | The mode before `chmod` is not reported | Reuse. NV6 records it at first use |
| PV-4 | Focus run: tmpfs at `/data`; no unplanned anonymous volume; Docker volume inventory unchanged | Operator-reported | **PASS** (focused disposable scope) | None | Reuse |
| PV-5 | Focus run: requested and effective mount inspections passed before container start | Operator-reported | **PASS** (focused disposable scope) | None. H-2 still applies to every helper | Reuse |
| PV-6 | Run `northstar-od7-pv6-20261205t074324z-dfa631db`: `verify --full` **VERIFIED** on a copy through a read-only bind mount of a backup-location subfolder; SHA-256 and inventory unchanged. Plain `verify`: not run; its file and SQLite operations are a subset of `--full`'s (`verifier.py`, `storage.py` at `3399233`). The focus run adds no plain-`verify`-through-bind evidence | Operator-reported (`--full`); source-confirmed (plain subset, not runtime proof) | **PARTIAL** | Plain `verify` at runtime. B4 and R7 use `--full` only; plain `verify` is needed only for the drills | **Do not repeat PV-6.** Owner accepts the source finding, or plain `verify` is checked at the first drill under the STOP rules of sections 27.7 and 27.9. *2026-12-05, later:* drills 1 to 3 refuse before SQLite is opened, so they cannot show the SQLite path. A pre-alteration plain `verify` (exit 0) is **PROPOSED** ([register section 31.7](../product/Equity-Intraday-V1-EI7-Decision-Register.md#317-pv-6-disposition-proposed)). *Template completion:* written as drill 0 (section 27.9); mock-tested, **not executed**. PV-6 stays **PARTIAL**. *2026-12-06, owner decision (register section 33.2, decision 3):* PV-6 stays **PARTIAL**. The positive plain `verify` of drill 0 is **mandatory** at the first authorized drill, before any altered copy; failure is a STOP |
| PV-7 | Focus run: a read-only single-file manifest bind was a regular, non-symbolic-link file; T1 **VERIFIED**. The exported manifest (SHA-256 `C8A281EA…EF7720F2`) is disposable test evidence, **not** an A4 manifest | Operator-reported | **PASS** (focused disposable scope) | T1 mode not reported. OD-4 unaffected | Reuse |
| PV-8 | Focus run: Windows PowerShell 5.1.26100.9818; stderr captured byte-exact, separately from stdout | Operator-reported | **PASS** (focused disposable scope) | Whether the script used H-3's `cmd` redirection exactly is not reported | Reuse. Align H-3 with the tested capture at template review (section 27.11, item 1) |
| PV-9 | Host-only run, scratch fixtures: exact one-byte change at offset 512 (size and prefix unchanged); one-byte append (prefix preserved); wrong file name (identical bytes); exact two-byte mismatch with a different SHA-256. No Docker or database | Operator-reported | **PASS** (host-only fixture scope) | Not on drill copies of a COMPLETE A5 backup. **The T1 rejection outcomes of section 27.9 are not demonstrated** | Reuse for the alteration mechanics. T1 outcomes only in D05-11 drills under D05-X |
| PV-10 | Host-only run: a `<backup-id>` folder and four `drill-…` folders inherited exactly the three approved entries and rights; root access control unchanged; root empty | Operator-reported | **PASS** (host-only access-control scope) | None. B1 still checks each new folder | Reuse |

**Summary.** PV-1 to PV-5, PV-7 and PV-8 pass at focused disposable scope; PV-9 and PV-10 pass at host-only scope; PV-6 stays **PARTIAL**. None of these runs is operational provisioning, and none is a D05-09 (B1, B3, B4, B6), D05-10 or D05-11 execution. No T1 rejection of a drill copy has been demonstrated.

### 27.11 Remaining prerequisites before a D05-X authorization

These are existing obligations, or details that the existing ones leave open; no new milestone is created. **OD-7 is not closed** by this section.

**Owner reviews and decisions:**
1. Review and approval of this section's templates. This is the review half of OD-7 and section 24, criterion 10. *2026-12-06: **APPROVED** as documentation-ready only (register section 33.2, decision 1).*
2. How the PV items are validated. Either a narrowly scoped, separately authorized validation, or as STOP-gated checkpoints at the start of D05-X. *2026-12-06: **APPROVED** for PV-1 to PV-5 and PV-7 to PV-10, strictly within their demonstrated scopes. PV-6 stays PARTIAL, with the mandatory drill 0 checkpoint (register section 33.2, decisions 2 and 3).*
3. The served and restore volume names, and their label values.
4. The location and protection of `<APPROVED_MANIFEST_PATH>`, related to OD-4. *2026-12-06: the protection policy is **APPROVED** (register section 34.2); the path and the anchor location are pending. 2026-12-06, later: the folder is **conditionally selected** and the anchor model approved (register section 36). Creation, ACL, isolation and reparse verification, and the A4 values, are pending.*
5. `<EVIDENCE_DIR>`, and evidence and backup retention (OD-9). *2026-12-06: the evidence and retention policy is **APPROVED** (register section 34.3). `<EVIDENCE_DIR>`, the off-host destination, the transfer method and the access controls are pending. 2026-12-06, later: the off-host destination is **conditionally selected**, personal Microsoft OneDrive, for encrypted A1 to A7 evidence archives only (register section 35). `<EVIDENCE_DIR>`, the transfer method, the access controls and the conditions of register section 35.4 are pending. Database backups, and so item 8, are unaffected. 2026-12-06, later still: `<EVIDENCE_DIR>` and the OneDrive archive folder are **conditionally selected** (register section 36). Creation, ACL, isolation and reparse verification, the transfer method and the conditions of register section 35.4 are pending.*
6. Drill 4: accept the local `m09` and `m04` evidence, or authorize a separately provisioned disposable image.
7. If PV-6 fails: the alternative full verification of a backup copy. *2026-12-05: not triggered; PV-6 passed for `verify --full` (section 27.10). B4's STOP rule still applies at first use.*
8. Whether D05-X proceeds with a same-device local backup only. The backup-destination policy *prefers* a different physical device (register section 26.2), and the selected folder is a local drill destination, not disaster recovery.

*2026-12-05:* the shortest outstanding checklist, after the PV reconciliation of section 27.10, is in [register section 29.4](../product/Equity-Intraday-V1-EI7-Decision-Register.md#294-shortest-outstanding-checklist-for-od-7). The same-device limitation is accepted for local backup and restore drills only; that acceptance does not extend to independent disaster recovery. *2026-12-05, later:* after the focused and host-only runs, the technical checklist is [register section 30.5](../product/Equity-Intraday-V1-EI7-Decision-Register.md#305-remaining-od-7-checklist). For item 2, whether the operator-reported runs are accepted as the PV validation, and how PV-6 is disposed, remain owner decisions. Items 1 to 6 and 8 stay open.

**Facts to record:**
9. The `<IMAGE_GID>` of the pinned image. *2026-12-05: observed as 999 (OPERATOR-REPORTED, register section 30.2).*
10. The H2-P2 S2 image check of the pinned image: its four package source hashes, UID 10001 and its entry points (register section 24.2; P0 E13 to E15).
11. The Futures protected-resource snapshot method.

**Procedures not yet written:**
12. Byte-exact capture of the S1 candidate manifest on PARADOX (section 8). H-3 is not suitable.
13. The S1 and P1 host templates beyond the profile of section 27.5.

**D05-R and authorization:**
14. D05-R's other open criteria: section 24, criteria 2 and 4 to 9.
15. The conditions of the EI7-CF7-2 amendment (register section 20.4).
16. A1, and D05-X's own explicit owner authorization.

*2026-12-05, owner readiness ([register section 31](../product/Equity-Intraday-V1-EI7-Decision-Register.md#31-od-7-owner-decision-and-closure-readiness-reconciliation-2026-12-05)); nothing above is decided by it:*
- **Decision matrix.** Items 2, 3 (constraints only), 6 and 8, the OD-4 and OD-9 policies, and the PV-6 checkpoint are **PROPOSED**. Item 1 is **BLOCKED** until items 11 to 13 are written and the review findings below are corrected. Item 7 is not triggered.
- **Template review findings** (templates not changed; corrections are proposals for item 1):
  1. `Compare-Object` in H-2 and H-4 throws in Windows PowerShell 5.1 when `docker volume ls --quiet` prints nothing. Wrap both sides in `@( … )`.
  2. `$Ev` is never created. Add `New-Item -ItemType Directory -Path $Ev -ErrorAction Stop` at the start of each run.
  3. No step places the accepted S1 capture at `<APPROVED_MANIFEST_PATH>` with a hash check before SL1 (item 12; OD-4).
  4. Quarantine of a failed named volume (sections 7 and 14.1) has no named-volume statement.
- **OD-7 closure scope.** Items 3 to 6, 8, 10 and 14 to 16 are D05-X prerequisites, not OD-7 closure conditions ([register section 31.2](../product/Equity-Intraday-V1-EI7-Decision-Register.md#312-what-od-7-closure-requires)).

*2026-12-05, template completion ([register section 32](../product/Equity-Intraday-V1-EI7-Decision-Register.md#32-od-7-host-template-completion-2026-12-05)); nothing above is decided by it:*
- **Written** (TEMPLATE — NOT EXECUTED; not reviewed):
  - item 11: the Futures snapshot (section 27.3.1);
  - item 12: byte-exact S1 capture (section 27.5.2);
  - item 13: the P1 and S1 host templates (sections 27.5.1, 27.5.2);
  - approved manifest placement (section 27.5.3);
  - failed-volume quarantine (section 27.4.1);
  - the PV-6 checkpoint as drill 0 (section 27.9).
- **Corrected:** findings 1 and 2 (H-0 to H-4, section 27.3), 3 (section 27.5.3) and 4 (section 27.4.1).
- **Item 1** is no longer blocked by missing templates. It is **OPEN** for the owner's review.
- **Still blocking execution, not template writing:**
  - OD-9 (`<EVIDENCE_DIR>`) blocks H-0, and so every procedure;
  - OD-4 blocks MP1 to MP8 and every step that uses the approved manifest;
  - item 3 (the naming policy) blocks NV1;
  - item 10 blocks CV3;
  - the Futures snapshot scope and `.env` handling block FS1.
- *2026-12-06:* revised after an independent safety review. Its BLOCKERS 1 to 3 and MAJOR 4 are resolved, and MINOR 10, 13 and 14 are owner decisions. The full table and the proposed wording are in [register section 32](../product/Equity-Intraday-V1-EI7-Decision-Register.md#32-od-7-host-template-completion-2026-12-05) (sections 32.4 and 32.8).

**Carried to D1, not D05-X:** the staged D1-A overlay mounts a tmpfs at `/tmp` but **not** at `/data`, so under that overlay E1 would create an anonymous volume for `VOLUME ["/data"]` (E18). D1 needs to address `/data` when it declares the named volume (`external: true`). This is recorded only; nothing is changed, and D1 stays **NOT AUTHORIZED**.

### 27.12 Status

| Item | Status |
| --- | --- |
| Section 27 templates | **PREPARED — TEMPLATE — NOT EXECUTED**; not reviewed; not validated on PARADOX. *2026-12-06:* **accepted as documentation-ready only**; still **NOT EXECUTED**; no runtime acceptance (register section 33) |
| Backup root | **Selected** by the owner (register section 28.2); local drill destination, not disaster recovery |
| UID access test | **OPERATOR-REPORTED** (register section 28.3); not a validation of this section |
| PV-6 (2026-12-05) | **OPERATOR-REPORTED PASS for `verify --full`** (register section 29.2); plain `verify` not run; not a validation of D05-09 |
| PV-1 to PV-10 (2026-12-05) | Reconciled (section 27.10): none demonstrated as worded; PV-2, PV-3, PV-6 partial; seven not tested. *Later:* PV-1 to PV-5, PV-7, PV-8 **OPERATOR-REPORTED PASS** (focused disposable scope); PV-9, PV-10 **OPERATOR-REPORTED PASS** (host-only scope; not drill acceptance); PV-6 **PARTIAL** (register section 30) |
| OD-7 | **OPEN**. *2026-12-05:* not ready for closure; blockers in [register section 31.8](../product/Equity-Intraday-V1-EI7-Decision-Register.md#318-od-7-closure-matrix). *2026-12-06:* **CLOSED WITH DOCUMENTED LIMITATIONS**, at documentation level ([register section 33.4](../product/Equity-Intraday-V1-EI7-Decision-Register.md#334-verdict)) |
| Section 27.11 owner decisions (2026-12-05) | Recommendations **PROPOSED**; none approved. Item 1 **BLOCKED** (register section 31.3). *Template completion:* item 1 **OPEN** for owner review (register section 32) |
| Templates completed (2026-12-05) | P1 (27.5.1), S1 (27.5.2), manifest placement (27.5.3, **BLOCKED** by OD-4), Futures snapshot (27.3.1), quarantine (27.4.1), drill 0 (27.9), H-0 to H-4 corrected: **TEMPLATE — NOT EXECUTED**; not reviewed. *2026-12-06:* revised after the independent safety review: run library, executable H-2 gate, post-STOP and recovery handling, drills 1 to 3 as a script; mock-tested 68 of 68 (register section 32.3); **not host-verified** |
| OD-4, OD-9 (2026-12-06) | **POLICY APPROVED, HOST DETAILS PENDING**; not operationally closed ([register section 34](../product/Equity-Intraday-V1-EI7-Decision-Register.md#34-od-4-and-od-9-policy-approval-2026-12-06)). `<APPROVED_MANIFEST_PATH>`, `<EVIDENCE_DIR>` and the A4 inputs stay unfilled. H-0 and MP1 to MP8 stay **BLOCKED** |
| OD-9 off-host destination (2026-12-06) | **CONDITIONALLY SELECTED**: personal Microsoft OneDrive, for encrypted A1 to A7 evidence archives only ([register section 35](../product/Equity-Intraday-V1-EI7-Decision-Register.md#35-od-9-off-host-destination-conditional-onedrive-selection-2026-12-06)). Operational acceptance **NOT GIVEN**: conditions 1 to 7 of register section 35.4 pending. Database backups out of scope. OD-9 not operationally closed; `<EVIDENCE_DIR>` unfilled; H-0 stays **BLOCKED** |
| OD-4, OD-9 host paths (2026-12-06) | **APPROVED CONDITIONAL PATH SELECTION**; **not** an operationally verified host configuration ([register section 36](../product/Equity-Intraday-V1-EI7-Decision-Register.md#36-od-4-and-od-9-conditional-host-path-selection-2026-12-06)). The directories do not exist. Futures locations, isolation and reparse checks, ACLs, the A4 hashes and the OneDrive conditions are pending; BitLocker **UNKNOWN**. Placeholders unfilled; H-0 and MP1 to MP8 stay **BLOCKED** |
| D05-09, D05-10 (Stage A and Stage B), D05-11 | **PLANNED** |
| D05-R | **DRAFTED; NOT AUTHORIZED FOR EXECUTION** |
| D05-X; D1 activation; V1 | **NOT AUTHORIZED** |
| EI7E-D05 | **NOT SATISFIED** |
| A4 runbook integration (A4-V2B-2, 2026-12-13) | The A4 gate is in the run library: at run start, in `Assert-NsApprovedManifest` and in the mount policy ([register section 45](../product/Equity-Intraday-V1-EI7-Decision-Register.md#45-ic-16-and-ic-17-approved-a4-v2b-2-fail-closed-runbook-integration-2026-12-13)). **Every A4-gated procedure STOPs** while the production A4 authority is unavailable; *T32 correction:* the run-start refusal comes before the run folder and any Docker call. Synthetic runbook tests only; **TEMPLATE — NOT EXECUTED** on PARADOX |
| D05-R-P1 executable-review preparation (2026-12-07) | Reparse-safe path gate, exact ACL checks and the A1 and A4 fields added. Host-directory preparation (section 27.13) and the OD-9 archive (section 27.14) written. All are **TEMPLATE — NOT EXECUTED**, mock-tested only, **not owner-reviewed** and **not host-verified**. This is a delta to the templates accepted on 2026-12-06; OD-7 is not reopened ([register section 37](../product/Equity-Intraday-V1-EI7-Decision-Register.md#37-d05-r-executable-review-preparation-d05-r-p1-2026-12-07)) |

### 27.13 Host-directory preparation (HP1 to HP8)

*Added 2026-12-07 ([register section 37](../product/Equity-Intraday-V1-EI7-Decision-Register.md#37-d05-r-executable-review-preparation-d05-r-p1-2026-12-07)).* **TEMPLATE — NOT EXECUTED.** It creates the three conditionally selected OD-4 and OD-9 folders (register section 36):
- `C:\ProgramData\Northstar-Equity`, the intermediate folder;
- `C:\ProgramData\Northstar-Equity\approved-manifest` (OD-4);
- `C:\Northstar-Equity-Evidence` (OD-9).

**Authority.** It needs a **separate owner host-operation authorization**, and an **owner-approved ACL entry set** for each folder, recorded in A1. Neither exists.
- **Nothing assumed.** No account, SID or right is assumed here. Each entry set is the owner's list of `Get-NsAclLines` lines, and a placeholder STOPs.
- **Bind mounts not assumed.** Whether Docker Desktop can bind these folders under the approved access control is a separate runtime verification (register section 37.8). This procedure does not show it.

**What it never does:**
- run a Docker command;
- read or change a Futures, volume, database, backup or OneDrive resource;
- adopt, change or delete an existing folder;
- widen any access control.

**A4 pre-run work root (`$A4PreRunWorkRoot`): a mandatory prerequisite, not prepared here.** *Added 2026-12-13 (A4-V2B-2, T32 correction; [register section 45](../product/Equity-Intraday-V1-EI7-Decision-Register.md#45-ic-16-and-ic-17-approved-a4-v2b-2-fail-closed-runbook-integration-2026-12-13)).* Every procedure that needs A4 verifies its A4 approval before it creates its run folder (section 27.3, H-0). The verifier's transient work directory for that check is `$A4PreRunWorkRoot`. HP1 to HP8 do **not** create it, and this text authorizes nothing.
1. **The PARADOX directory is not chosen.** Its exact path is **PENDING** the owner's selection and authorization, recorded in A1. The settings placeholder STOPs until then. *Note, 2026-12-22 ([register section 47](../product/Equity-Intraday-V1-EI7-Decision-Register.md#47-paradox-two-account-architecture-conditionally-approved-host-preparation-package-2026-12-22)):* a path, owner and entry set are **PROPOSED**, not approved, in the [PARADOX two-account host preparation, section 6](Equity-Intraday-V1-EI7E-D05-PARADOX-Two-Account-Host-Preparation.md#6-a4-pre-run-work-root), as its phase H5. This text and the code are unchanged. *Note, 2026-12-23 ([register section 48](../product/Equity-Intraday-V1-EI7-Decision-Register.md#48-single-account-v1-host-model-on-paradox-two-account-direction-superseded-for-v1-2026-12-23)):* V1 runs under one Windows account, `PARADOX\dhrub`; no deployment account is created. The proposed path stays **PROPOSED**. The package's runner entry set is superseded, and the owner and entry set are **PENDING REASSESSMENT**. Items 2 to 7 are unchanged; item 4's evidence can no longer show separation from the owner account.
2. **It must already exist** before any A4-required procedure begins.
3. **What it must be:**
   - empty;
   - reparse-safe: no junction, symbolic link, mount point or other reparse point in the directory or any ancestor, on a local fixed drive (`Assert-NsNoReparsePath`);
   - outside every operational Equity root: the evidence root, the backup root, the Futures deployment and evidence paths, the source workspace and the OD-4 approved manifest directory;
   - outside the A4 input paths: the A4 runtime copy directory and the A4 module directory.
4. **Verified by host-preparation evidence, recorded in A1:** its owner; its effective NTFS permissions (the `Get-NsAclLines` entry set, owner-approved); the safety of every ancestor; and who can create, modify, replace or delete it and its contents.
5. **No operational command creates or repairs it.** No procedure, recovery script or helper creates, empties, adopts or repairs the directory or its access control. A leftover entry is the owner's to dispose of.
6. **Fail-closed.** The run-start A4 check STOPs before the run folder and any Docker call when the work root is:
   - unset;
   - missing;
   - not empty;
   - not reparse-safe;
   - overlapping an Equity root or an A4 input path (`Get-NsA4PreRunWorkRoot`).

   **Not yet enforced in code:** the owner and access-control checks of item 4. The run library does not compare the work root's entry set with an approved one. Until a reviewed change adds that check, unauthorized access control is caught only by the host-preparation evidence, and this is an **open item**. The executable PowerShell is unchanged here.
7. **Preparing it** needs the **separate owner PARADOX host-preparation authorization**, like HP1 to HP8. Neither that authorization nor an approved entry set exists.
8. **Nothing is authorized here.** No host preparation, directory creation or access-control change on PARADOX is authorized by this text.

| # | Step | Requirement | STOP if |
| --- | --- | --- | --- |
| HP1 | Authorization | `$HostPrepAuthorization` set; a console session (`Assert-NsSession`); `<RUN_ID>` of the form `northstar-od7-hostprep-…` | Unset; malformed |
| HP2 | Approved entry sets | Each passes `Assert-NsApprovedAclSpec`. The manifest folder and the evidence root are roots: protected, explicit Allow entries, inherited by children, no broad principal, no generic right. The intermediate folder gives no broad principal a write-capable right | A placeholder; malformed; refused |
| HP3 | Compared paths | The backup root, the Futures deployment and evidence paths and the source workspace, as confirmed in A1, exist and pass `Assert-NsNoReparsePath`. No target overlaps any of them, and the evidence root does not overlap the manifest folders | A placeholder; missing; a reparse component; overlap |
| HP4 | Absence and ancestors | `Assert-NsNoReparsePath -AllowMissing`. Every existing ancestor is a plain directory on a local fixed drive. The intermediate folder and the evidence root are each their own first missing component, and the manifest folder's first missing component is the intermediate folder | A target exists (never adopted); a missing parent; a reparse ancestor; unreadable metadata |
| HP5 | Intermediate folder | `New-NsApprovedDirectory`: created in one call with its approved explicit entries and protection. Then: no reparse point, empty, and its descriptor, owner included, equal to the approved set | Any difference |
| HP6 | Manifest folder | As HP5, as a root (`Assert-NsRestrictedRoot` also runs) | Any difference |
| HP7 | Evidence root | As HP6 | Any difference |
| HP8 | Record | A run folder `<RUN_ID>` in the new evidence root (`New-NsOwnedFolder`), holding the authorization, each folder's `Get-NsAclLines` and the path checks, then `run-complete.txt`. The run is closed, so later `Start-NsRun` calls accept it | Missing evidence |

**On failure:**
- **Keep what exists.** Nothing created is removed, and nothing is retried in place. HP4 refuses the existing folders on a later run, and their disposition is the owner's.
- **Where it is recorded.** If the run folder exists, the failure is recorded there, and the run stays open until the recovery script of section 27.3 closes it. Otherwise the owner records the console message in A1.

**Race.** `CreateDirectory` returns an existing folder without error. A folder created by someone else between HP4 and HP5 is therefore caught by the exact descriptor and emptiness checks of HP5 to HP7, not by creation.

TEMPLATE — NOT EXECUTED (a complete saved script):

```powershell
# [od7-hostprep] Host-directory preparation, HP1 to HP8 (section 27.13). TEMPLATE — NOT EXECUTED.
# Needs its own owner host-operation authorization. Runs no Docker command; changes no Futures, volume, database,
# backup or OneDrive resource; creates exactly three new folders and adopts none.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
# Paste here, verbatim: the settings block (27.2), holding the A1-confirmed backup, Futures and source-workspace paths and
# the three approved entry sets, and the run library (27.3). The Futures block is not needed: no FS1 is taken.
$HostPrepAuthorization = '<OWNER HOST-OPERATION AUTHORIZATION REFERENCE>'
$HpEvidenceRoot = 'C:\Northstar-Equity-Evidence'                          # OD-9; conditionally selected (register section 36)
$HpManifestDir  = 'C:\ProgramData\Northstar-Equity\approved-manifest'     # OD-4; conditionally selected (register section 36)
$Ev = $null; $Completed = $false; $script:NsCurrentStep = 'hp1'
try {
    # HP1: session, authorization and run identity
    Assert-NsSession
    if ([string]::IsNullOrWhiteSpace($HostPrepAuthorization) -or $HostPrepAuthorization -match '[<>]') { throw 'STOP: no owner host-operation authorization for host preparation' }
    if ($RunId -cnotmatch '^northstar-od7-hostprep-[0-9]{8}t[0-9]{6}z-[0-9a-f]{8}$') { throw 'STOP: <RUN_ID> is not a hostprep run identity' }
    # HP2: the approved entry sets, before anything is created
    $script:NsCurrentStep = 'hp2'
    Assert-NsApprovedAclSpec -Approved $ApprovedAclManifestParent -What 'intermediate directory'
    Assert-NsApprovedAclSpec -Approved $ApprovedAclManifestDir -What 'approved manifest directory' -Root
    Assert-NsApprovedAclSpec -Approved $ApprovedAclEvidenceRoot -What 'evidence root' -Root
    # HP3: the paths compared against (A1): existing, no reparse component, no overlap
    $script:NsCurrentStep = 'hp3'
    $evidence = Resolve-NsFullPath $HpEvidenceRoot 'evidence root'
    $manifestDir = Resolve-NsFullPath $HpManifestDir 'approved manifest directory'
    $parent = [System.IO.Path]::GetDirectoryName($manifestDir)
    $others = @(@($BackupRoot, 'backup root'), @($FuturesDeploy, 'Futures deployment folder'), @($FuturesEvidenceRoot, 'Futures evidence root'), @($SourceWorkspace, 'source workspace'))
    foreach ($o in $others) {
        Assert-NsNoReparsePath $o[0] $o[1]
        foreach ($t in @(@($evidence, 'evidence root'), @($parent, 'intermediate directory'))) {
            if (Test-NsPathOverlap $t[0] $o[0] $t[1] $o[1]) { throw "STOP: the $($t[1]) overlaps the $($o[1])" }
        }
    }
    if (Test-NsPathOverlap $evidence $parent 'evidence root' 'intermediate directory') { throw 'STOP: the evidence root and the manifest folders overlap' }
    # HP4: absence; every existing ancestor is a plain directory on a local fixed drive
    $script:NsCurrentStep = 'hp4'
    foreach ($t in @(@($parent, $parent, 'intermediate directory'), @($manifestDir, $parent, 'approved manifest directory'), @($evidence, $evidence, 'evidence root'))) {
        $first = Assert-NsNoReparsePath $t[0] $t[2] -AllowMissing
        if ($null -eq $first -or $first -ine $t[1]) { throw "STOP: the $($t[2]) already exists, or a parent is missing; nothing is adopted or created" }
    }
    # HP5 to HP7: one folder at a time, each verified before the next
    $script:NsCurrentStep = 'hp5'
    [void](New-NsApprovedDirectory -Path $parent -Approved $ApprovedAclManifestParent -What 'intermediate directory')
    $script:NsCurrentStep = 'hp6'
    [void](New-NsApprovedDirectory -Path $manifestDir -Approved $ApprovedAclManifestDir -What 'approved manifest directory' -Root)
    $script:NsCurrentStep = 'hp7'
    [void](New-NsApprovedDirectory -Path $evidence -Approved $ApprovedAclEvidenceRoot -What 'evidence root' -Root)
    # HP8: the record, in a closed run folder of the new evidence root
    $script:NsCurrentStep = 'hp8'
    $script:Ev = New-NsOwnedFolder -Root $evidence -Name $RunId
    Write-NsEvidence -Name 'run-state.txt' -Lines @("run $RunId", 'procedure hostprep', 'quarantine-on-failure ', "authorization $HostPrepAuthorization",
        "started-utc $([DateTime]::UtcNow.ToString('o'))", "powershell $($PSVersionTable.PSVersion)")
    Write-NsEvidence -Name 'hp8-acl-intermediate.txt' -Lines (Get-NsAclLines $parent)
    Write-NsEvidence -Name 'hp8-acl-manifest-dir.txt' -Lines (Get-NsAclLines $manifestDir)
    Write-NsEvidence -Name 'hp8-acl-evidence-root.txt' -Lines (Get-NsAclLines $evidence)
    Write-NsEvidence -Name 'hp8-paths.txt' -Lines @("intermediate $parent", "manifest-dir $manifestDir", "evidence-root $evidence",
        'each: created new; no reparse component; local fixed drive, not SUBST; empty; descriptor equal to its approved entry set',
        "compared-without-overlap $(@($others | ForEach-Object { $_[0] }) -join '; ')")
    Write-NsEvidence -Name 'run-complete.txt' -Lines @("run $RunId complete")
    $Completed = $true
} catch {
    if ($null -ne $Ev) { Write-NsFailure $_ }
    Write-Host "HOST PREPARATION STOPPED at step $($script:NsCurrentStep): $($_.Exception.Message)"
    throw
}
```

### 27.14 OD-9 encrypted evidence archive (AR1 to AR11)

*Added 2026-12-07 ([register section 37](../product/Equity-Intraday-V1-EI7-Decision-Register.md#37-d05-r-executable-review-preparation-d05-r-p1-2026-12-07)).* **TEMPLATE — NOT EXECUTED.** It makes one encrypted archive of **one closed run folder** of the evidence root, `C:\Northstar-Equity-Evidence`. The destination is the conditionally selected off-host folder, `Northstar-Equity-OD9-Archives` under the personal OneDrive root (register sections 35 and 36). **Database backups are out of scope** (register section 35.5): nothing under the backup root is archived here.

**Blocked until the owner decides** (register section 37.7, checkpoint 1). Every one of these is a placeholder or a STOP until then:
- **the client-side encryption method.** `Invoke-NsApprovedEncryption` and `Invoke-NsApprovedDecryption` STOP until a reviewed amendment writes the approved method into them;
- **recovery-key custody,** independent of PARADOX, the evidence root and OneDrive;
- **the archive identity convention;**
- **the retention mechanism;**
- **the transfer method;**
- **the restoration approach;**
- **the archive staging folder** and its approved entry set.

**What sync does not prove:**
- **Sync is not backup.** A file in the local OneDrive folder, or a sync status icon, is not the off-host copy. AR9 needs an observation of the cloud copy from outside this computer's sync client.
- **The recycle bin is not retention.** OneDrive's recycle bin and version history do not meet the approved retention policy (register section 35.4).
- **Deletion propagates.** Deleting the local copy also removes the cloud copy, so this procedure deletes nothing. Retention rests on the owner-approved mechanism (`$RetentionMechanism`).

**Boundaries:**
- **The evidence root is read, never written.** The archived run folder is not modified; AR6 re-inventories it, and any difference STOPs.
- **No new folder in the evidence root.** `Start-NsRun` refuses an unclosed folder there, so staging is in a separate, owner-selected, access-controlled folder.
- **OneDrive has its own boundary.** The OneDrive root is a Cloud Files location, and `Assert-NsNoReparsePath` is **not** applied to it. The local checks stop at the destination folder's existence and its separation from every Equity, backup and Futures path. Acceptance of the destination rests on AR9 and AR10.
- **No overwrite, no reuse.** A staging folder or destination file with the same archive identity STOPs; a retry uses a new identity.
- **No key on disk.** No key, passphrase or recovery key is written to the evidence root, the staging folder, OneDrive or any record. Only the custody reference in the approval is recorded.
- **No unencrypted content reaches OneDrive.**

| # | Step | Requirement | STOP if |
| --- | --- | --- | --- |
| AR1 | Authorization and inputs | Archive approval, host-operation authorization, retention mechanism and OneDrive root set. The run identity, archive identity and ciphertext name are well formed, and the name begins with the identity | Any unset or malformed |
| AR2 | Local roots | The evidence root and the staging folder pass `Assert-NsNoReparsePath` and equal their approved entry sets, as roots. The staging folder overlaps no Equity, backup, manifest, source-workspace or Futures path | Any failure |
| AR3 | Destination and run | The OneDrive root overlaps none of those paths, nor the staging folder, and `Northstar-Equity-OD9-Archives` exists in it. The run folder has no reparse component, inherits the evidence root's entries, and is **closed** (`run-complete.txt` or `RECOVERED`) | Missing; overlap; an open run |
| AR4 | New identity | No staging folder and no destination file of this identity exists. A new staging folder is made (`New-NsOwnedFolder`) | Either exists |
| AR5 | Integrity inventory | The SHA-256, size and relative path of every file in the run folder. A reparse point inside STOPs | Any failure |
| AR6 | Client-side encryption | The approved method reads the run folder only and writes one ciphertext file. Afterwards the staging folder holds only the expected files, the ciphertext is not empty, and the run folder's inventory is unchanged | The stub is not replaced; extra files; empty; the run folder changed |
| AR7 | Capacity | The ciphertext is smaller than the observed free OneDrive space, recorded with where and when it was observed | Unset; not smaller |
| AR8 | Local transfer | A no-overwrite byte copy into the destination folder, whose SHA-256 equals the ciphertext's. A `restore-download` folder is made for AR10. Recorded as **cloud completion NOT YET VERIFIED** | The copy fails; a mismatch |
| AR9 | Cloud completion (phase B) | The cloud copy was observed outside this computer's sync client, at its exact size. The local copy is unchanged. The destination's sharing and account access state is recorded | Unset; the size differs |
| AR10 | Off-host restoration | The archive is downloaded from the cloud, not copied from the local folder, into `restore-download`, where it must be the only file, with the ciphertext's SHA-256. The approved method decrypts it into a new `restore-content` folder, whose inventory must equal AR5's | Any difference |
| AR11 | Record | `archive-record.txt`, written once: COMPLETE; the identities and hashes; the destination by folder and file name only, never the profile path; the retention class (register section 34.3, element 4) and mechanism; the cloud observation; the restoration result | It already exists |

**Restoration frequency.** Every archive is restored in AR10 until the owner approves otherwise (register section 37.7).

**Failure:**
- **Recorded, nothing removed.** The failure is recorded in the archive's staging folder (`failure-<n>.txt`). Nothing is deleted or overwritten: not the staging folder, the local destination file or the cloud copy.
- **Not verified.** An archive without `archive-record.txt` is not a verified off-host copy. A retry uses a new identity.

TEMPLATE — NOT EXECUTED (the archive functions, pasted verbatim into both archive scripts):

```powershell
# [od9-lib] OD-9 archive functions (section 27.14). TEMPLATE — NOT EXECUTED.
# Pasted verbatim into the two archive scripts, after the settings block (27.2) and the run library (27.3).
# They run no Docker command.

function Invoke-NsApprovedEncryption {
    # The owner-approved client-side encryption method, written in here only by a reviewed amendment
    # (register section 37.7). Contract: read $RunPath only; write exactly one new file, $OutputPath;
    # write no key, passphrase or recovery key to disk.
    param([string]$RunPath, [string]$OutputPath)
    throw 'STOP: no client-side encryption method is approved for OD-9 archives; this step is not written'
}

function Invoke-NsApprovedDecryption {
    # The matching decryption, written in by the same amendment. Contract: read $CiphertextPath only; recreate
    # the archived run folder's files directly in the new, empty $OutputFolder.
    param([string]$CiphertextPath, [string]$OutputFolder)
    throw 'STOP: no client-side encryption method is approved for OD-9 archives; restoration is not written'
}

function Get-NsTreeInventory {
    # 'dir - <relative path>' for each folder and '<SHA-256> <bytes> <relative path>' for each file, ordinally
    # sorted. It walks the folders itself and STOPs on any reparse point, so no link is followed.
    param([string]$Root)
    $reparse = [int][System.IO.FileAttributes]::ReparsePoint
    $lines = New-Object 'System.Collections.Generic.List[string]'
    $pending = New-Object 'System.Collections.Generic.Stack[string]'
    $pending.Push($Root)
    while ($pending.Count -gt 0) {
        $dir = $pending.Pop()
        $rel = $dir.Substring($Root.Length).TrimStart([char]'\'); if ($rel -eq '') { $rel = '.' }
        $lines.Add("dir - $rel")
        foreach ($item in @(Get-ChildItem -LiteralPath $dir -Force)) {
            if (([int]$item.Attributes -band $reparse) -ne 0) { throw "STOP: $($item.FullName) is a reparse point; an archive inventory follows no link" }
            if ($item.PSIsContainer) { $pending.Push($item.FullName); continue }
            $lines.Add("$(Get-NsSha256 $item.FullName 'archived file') $($item.Length) $($item.FullName.Substring($Root.Length).TrimStart([char]'\'))")
        }
    }
    $arr = $lines.ToArray(); [System.Array]::Sort($arr, [System.StringComparer]::Ordinal)
    return ,$arr
}

function Initialize-NsArchive {
    # AR1 to AR3: authorization, the local roots, the destination boundary and the run. Creates nothing.
    Assert-NsSession
    $script:NsCurrentStep = 'ar1'
    foreach ($n in @('ArchiveApproval', 'ArchiveHostAuthorization', 'RetentionMechanism', 'OneDriveRoot')) {
        $v = Get-Variable -Name $n -ValueOnly
        if ($v -isnot [string] -or [string]::IsNullOrWhiteSpace($v) -or $v -match '[<>]') { throw "STOP: archive input `$$n is unset" }
    }
    if ($ArchiveRunId -cnotmatch '^northstar-od7-[a-z0-9]+-[0-9]{8}t[0-9]{6}z-[0-9a-f]{8}$') { throw 'STOP: the run to archive is not a run identity' }
    if ($ArchiveId -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') { throw 'STOP: the archive identity is unset or not allowed' }
    if ($ArchiveCiphertextName -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$' -or -not $ArchiveCiphertextName.StartsWith("$ArchiveId.", [System.StringComparison]::Ordinal)) {
        throw 'STOP: the ciphertext name must be a plain name beginning with the archive identity'
    }
    # AR2: the local roots
    $script:NsCurrentStep = 'ar2'
    $script:ArEvidenceRoot = Resolve-NsFullPath $EvidenceRoot 'evidence root'
    Assert-NsNoReparsePath $script:ArEvidenceRoot 'evidence root'
    Assert-NsApprovedAcl -Path $script:ArEvidenceRoot -Approved $ApprovedAclEvidenceRoot -What 'evidence root' -Root
    $script:ArStaging = Resolve-NsFullPath $ArchiveStagingRoot 'archive staging folder'
    Assert-NsNoReparsePath $script:ArStaging 'archive staging folder'
    Assert-NsApprovedAcl -Path $script:ArStaging -Approved $ApprovedAclArchiveStaging -What 'archive staging folder' -Root
    $local = @(@($script:ArEvidenceRoot, 'evidence root'), @($BackupRoot, 'backup root'), @($ApprovedManifestDir, 'approved manifest directory'),
               @($SourceWorkspace, 'source workspace'), @($FuturesDeploy, 'Futures deployment folder'), @($FuturesEvidenceRoot, 'Futures evidence root'))
    foreach ($o in $local) { if (Test-NsPathOverlap $script:ArStaging $o[0] 'archive staging folder' $o[1]) { throw "STOP: the archive staging folder overlaps the $($o[1])" } }
    # AR3: the destination (Cloud Files: separation only, no reparse gate) and the closed run
    $script:NsCurrentStep = 'ar3'
    $oneDrive = Resolve-NsFullPath $OneDriveRoot 'OneDrive root'
    if (Test-NsPathOverlap $oneDrive $script:ArStaging 'OneDrive root' 'archive staging folder') { throw 'STOP: the OneDrive root overlaps the archive staging folder' }
    foreach ($o in $local) { if (Test-NsPathOverlap $oneDrive $o[0] 'OneDrive root' $o[1]) { throw "STOP: the OneDrive root overlaps the $($o[1])" } }
    $script:ArDestination = [System.IO.Path]::Combine($oneDrive, 'Northstar-Equity-OD9-Archives')
    if (-not [System.IO.Directory]::Exists($script:ArDestination)) { throw 'STOP: the OneDrive folder Northstar-Equity-OD9-Archives does not exist' }
    $script:ArRun = [System.IO.Path]::Combine($script:ArEvidenceRoot, $ArchiveRunId)
    Assert-NsNoReparsePath $script:ArRun 'archived run folder'
    Assert-NsInheritedChildAcl -Path $script:ArRun -Root $script:ArEvidenceRoot
    if (-not (Test-NsRunClosed $script:ArRun)) { throw "STOP: run $ArchiveRunId is not closed; only a closed run is archived" }
    $script:ArFolder = [System.IO.Path]::Combine($script:ArStaging, $ArchiveId)
    $script:ArCipher = [System.IO.Path]::Combine($script:ArFolder, $ArchiveCiphertextName)
    $script:ArDestFile = [System.IO.Path]::Combine($script:ArDestination, $ArchiveCiphertextName)
}
```

TEMPLATE — NOT EXECUTED (phase A, a complete saved script):

```powershell
# [od9-archive] OD-9 archive, phase A: AR1 to AR8 (section 27.14). TEMPLATE — NOT EXECUTED.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
# Paste here, verbatim: the settings block (27.2), the run library (27.3) and the archive functions (27.14).
$ArchiveApproval           = '<OWNER OD-9 ARCHIVE APPROVAL REFERENCE: method, key custody, identity, retention, transfer, restoration>'
$ArchiveHostAuthorization  = '<OWNER HOST-OPERATION AUTHORIZATION REFERENCE>'
$RetentionMechanism        = '<OWNER-APPROVED RETENTION MECHANISM REFERENCE>'
$ArchiveStagingRoot        = '<ARCHIVE STAGING FOLDER (owner decision)>'
$ApprovedAclArchiveStaging = @('<OWNER-APPROVED ACL ENTRY SET OF THE ARCHIVE STAGING FOLDER>')
$OneDriveRoot              = '<PERSONAL ONEDRIVE ROOT AS OBSERVED ON PARADOX; kept in the local archive record, never in governance>'
$ArchiveRunId              = '<RUN_ID of the closed run to archive>'
$ArchiveId                 = '<ARCHIVE_ID under the approved convention>'
$ArchiveCiphertextName     = '<ARCHIVE_ID>.<extension of the approved method>'
$ObservedFreeBytes         = '<FREE ONEDRIVE BYTES, observed for this archive>'
$ObservedFreeSource        = '<WHERE AND WHEN THE FREE SPACE WAS OBSERVED>'
$Ev = $null
try {
    Initialize-NsArchive                                                             # AR1 to AR3
    # AR4: a new identity; nothing existing is reused or overwritten
    $script:NsCurrentStep = 'ar4'
    if ([System.IO.Directory]::Exists($script:ArFolder) -or [System.IO.File]::Exists($script:ArFolder)) { throw "STOP: archive $ArchiveId already exists in staging; an identity is never reused" }
    if (@(Get-ChildItem -LiteralPath $script:ArDestination -Force -Filter "$ArchiveId*").Count -ne 0) { throw "STOP: the destination already holds an archive named $ArchiveId*; never overwritten or reused" }
    $script:Ev = New-NsOwnedFolder -Root $script:ArStaging -Name $ArchiveId
    Write-NsEvidence -Name 'archive-state.txt' -Lines @("archive $ArchiveId", "run $ArchiveRunId", "approval $ArchiveApproval",
        "authorization $ArchiveHostAuthorization", "started-utc $([DateTime]::UtcNow.ToString('o'))")
    # AR5: the integrity inventory of the closed run
    $script:NsCurrentStep = 'ar5'
    $before = Get-NsTreeInventory $script:ArRun
    Write-NsEvidence -Name 'ar5-inventory.txt' -Lines $before
    # AR6: client-side encryption, by the approved method only
    $script:NsCurrentStep = 'ar6'
    Invoke-NsApprovedEncryption -RunPath $script:ArRun -OutputPath $script:ArCipher
    $names = @(Get-ChildItem -LiteralPath $Ev -Force | ForEach-Object { $_.Name } | Sort-Object)
    $expected = @(@('ar5-inventory.txt', 'archive-state.txt', $ArchiveCiphertextName) | Sort-Object)
    if (($names -join '|') -cne ($expected -join '|')) { throw "STOP: the staging folder holds other than the expected files: $($names -join ', ')" }
    if (((Get-NsTreeInventory $script:ArRun) -join "`n") -cne ($before -join "`n")) { throw 'STOP: the archived run folder changed during encryption' }
    $cipherSha = Get-NsSha256 $script:ArCipher 'ciphertext'
    $cipherLen = (New-Object System.IO.FileInfo($script:ArCipher)).Length
    if ($cipherLen -le 0) { throw 'STOP: the ciphertext is empty' }
    Write-NsEvidence -Name 'ar6-ciphertext.txt' -Lines @("$cipherSha $cipherLen $ArchiveCiphertextName")
    # AR7: capacity, against the observed free space
    $script:NsCurrentStep = 'ar7'
    if ($ObservedFreeBytes -cnotmatch '^[0-9]{1,18}$' -or [string]::IsNullOrWhiteSpace($ObservedFreeSource) -or $ObservedFreeSource -match '[<>]') { throw 'STOP: the observed free OneDrive space is not recorded' }
    if ($cipherLen -ge [int64]$ObservedFreeBytes) { throw 'STOP: the archive does not fit the observed free OneDrive space' }
    Write-NsEvidence -Name 'ar7-capacity.txt' -Lines @("ciphertext-bytes $cipherLen", "observed-free-bytes $ObservedFreeBytes", "observed $ObservedFreeSource")
    # AR8: a byte copy into the destination that never overwrites; the local copy is NOT the off-host copy
    $script:NsCurrentStep = 'ar8'
    try { [System.IO.File]::Copy($script:ArCipher, $script:ArDestFile, $false) } catch { throw "STOP: the archive could not be copied to the destination: $($_.Exception.Message)" }
    if ((Get-NsSha256 $script:ArDestFile 'local destination copy') -cne $cipherSha) { throw 'STOP: the local destination copy differs from the ciphertext' }
    [void](New-NsOwnedFolder -Root $Ev -Name 'restore-download')
    Write-NsEvidence -Name 'ar8-transfer.txt' -Lines @("destination Northstar-Equity-OD9-Archives\$ArchiveCiphertextName", "local-copy-sha256 $cipherSha",
        'cloud completion NOT YET VERIFIED (AR9); restoration NOT YET TESTED (AR10)')
} catch {
    if ($null -ne $Ev) { Write-NsFailure $_ }
    throw
}
```

TEMPLATE — NOT EXECUTED (phase B, a complete saved script, run after the cloud copy has been observed and downloaded):

```powershell
# [od9-verify] OD-9 archive, phase B: AR9 to AR11 (section 27.14). TEMPLATE — NOT EXECUTED.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
# Paste here, verbatim: the settings block (27.2), the run library (27.3), the archive functions (27.14) and the
# phase A inputs of this archive, unchanged.
$CloudObservation   = '<WHERE AND WHEN THE CLOUD COPY WAS SEEN, OUTSIDE THIS COMPUTER''S SYNC CLIENT>'
$CloudObservedBytes = '<BYTE SIZE OF THE CLOUD COPY AS SEEN>'
$AccessObservation  = '<SHARING AND ACCOUNT ACCESS STATE OF THE DESTINATION, AS RECORDED BY THE OWNER>'
$DownloadedFileName = '<NAME OF THE FILE DOWNLOADED FROM THE CLOUD INTO restore-download>'
$Ev = $null
try {
    Initialize-NsArchive                                                             # AR1 to AR3 again
    # AR9: cloud completion, observed outside the sync client
    $script:NsCurrentStep = 'ar9'
    Assert-NsNoReparsePath $script:ArFolder 'archive staging folder of this archive'
    Assert-NsInheritedChildAcl -Path $script:ArFolder -Root $script:ArStaging
    $script:Ev = $script:ArFolder
    if (-not [System.IO.File]::Exists([System.IO.Path]::Combine($Ev, 'ar8-transfer.txt'))) { throw 'STOP: phase A did not complete for this archive' }
    if ([System.IO.File]::Exists([System.IO.Path]::Combine($Ev, 'archive-record.txt'))) { throw 'STOP: this archive is already recorded; a record is never rewritten' }
    foreach ($n in @('CloudObservation', 'AccessObservation')) {
        $v = Get-Variable -Name $n -ValueOnly
        if ([string]::IsNullOrWhiteSpace($v) -or $v -match '[<>]') { throw "STOP: `$$n is not recorded" }
    }
    $c = (Read-NsLines ([System.IO.Path]::Combine($Ev, 'ar6-ciphertext.txt')) 'ciphertext record')[0].Split([char]' ')
    $cipherSha = $c[0]; $cipherLen = [int64]$c[1]
    if ($CloudObservedBytes -cnotmatch '^[0-9]{1,18}$' -or [int64]$CloudObservedBytes -ne $cipherLen) { throw 'STOP: the cloud copy was not observed at the exact ciphertext size' }
    if ((Get-NsSha256 $script:ArDestFile 'local destination copy') -cne $cipherSha) { throw 'STOP: the local destination copy changed' }
    Write-NsEvidence -Name 'ar9-cloud.txt' -Lines @("observed $CloudObservation", "bytes $CloudObservedBytes", "access $AccessObservation")
    # AR10: restoration from the cloud copy
    $script:NsCurrentStep = 'ar10'
    if ($DownloadedFileName -cnotmatch '^[^\\/:*?"<>|]+$') { throw 'STOP: the downloaded file name is unset or not a plain name' }
    $dlDir = [System.IO.Path]::Combine($Ev, 'restore-download')
    $items = @(Get-ChildItem -LiteralPath $dlDir -Force)
    if ($items.Count -ne 1 -or $items[0].Name -cne $DownloadedFileName) { throw 'STOP: restore-download must hold exactly the downloaded archive' }
    $dl = [System.IO.Path]::Combine($dlDir, $DownloadedFileName)
    Assert-NsNoReparsePath $dl 'downloaded archive' -Leaf File
    if ((Get-NsSha256 $dl 'downloaded archive') -cne $cipherSha) { throw 'STOP: the archive downloaded from the cloud differs from the ciphertext' }
    $out = New-NsOwnedFolder -Root $Ev -Name 'restore-content'
    Invoke-NsApprovedDecryption -CiphertextPath $dl -OutputFolder $out
    $orig = @((Read-NsLines ([System.IO.Path]::Combine($Ev, 'ar5-inventory.txt')) 'AR5 inventory') | Where-Object { $_ -ne '' })
    if (((Get-NsTreeInventory $out) -join "`n") -cne ($orig -join "`n")) { throw 'STOP: the restored content differs from the AR5 inventory' }
    Write-NsEvidence -Name 'ar10-restoration.txt' -Lines @('restored from the cloud copy; inventory equals ar5-inventory.txt', "ciphertext-sha256 $cipherSha")
    # AR11: the record, written once
    $script:NsCurrentStep = 'ar11'
    Write-NsEvidence -Name 'archive-record.txt' -Lines @('outcome COMPLETE', "archive $ArchiveId", "run $ArchiveRunId", "ciphertext-sha256 $cipherSha", "bytes $cipherLen",
        "destination Northstar-Equity-OD9-Archives\$ArchiveCiphertextName", "approval $ArchiveApproval",
        "retention OD-9 policy (register section 34.3, element 4); mechanism $RetentionMechanism; no automatic deletion",
        "cloud $CloudObservation", 'restoration VERIFIED (AR10)', "utc $([DateTime]::UtcNow.ToString('o'))")
} catch {
    if ($null -ne $Ev) { Write-NsFailure $_ }
    throw
}
```

## Appendix A: record templates

Blank future templates. **None has been filled in.** Do not record credentials, tokens or unnecessary personal or host details.

### A1. Provisioning authorization record

| Field | Value |
| --- | --- |
| Owner approval reference and date | |
| Approved purpose | Sealed synthetic Equity demonstration database (EI7E-D05A) |
| Event type | First provisioning / rebuild (new image) |
| Approved database target (`<EQUITY_HOST_DIR>`, `<EQUITY_DATABASE_PATH>`) | |
| Image and source identity (image digest; operator and verifier source revisions) | |
| Environment identity (host, runtime, storage form) | |
| Authorized executor | |
| Time window and scope | One build only; no retry |
| Preflight record E1 to E19 attached | |

*Fields added 2026-12-07 ([register section 37](../product/Equity-Intraday-V1-EI7-Decision-Register.md#37-d05-r-executable-review-preparation-d05-r-p1-2026-12-07)).*
- **Observed facts only.** Each value is an observation on PARADOX, with its source and time. A fact not established is written **UNKNOWN**, never assumed.
- **Fills the settings block.** These fields fill the matching settings (section 27.2). An unfilled field leaves its placeholder, and the first function that needs it STOPs.

| Field | Value |
| --- | --- |
| Source workspace path (`<NORTHSTAR_SOURCE_WORKSPACE>`): the actual path, and how it was established | |
| Active Futures deployment path (`<FUTURES_DEPLOY_DIR>`): the path, and the authoritative source that confirms it (for example the Compose project labels of the running Futures containers) | |
| Futures evidence path or paths (`<FUTURES_EVIDENCE_ROOT>`): each active location, and the authoritative source that confirms it. Any other Futures location seen, such as a staging folder, with its status | |
| Futures scheduled-task scope: `Northstar India Operations`, and any additional CME task confirmed on the host by its exact name, or ABSENT, or UNKNOWN | |
| Futures snapshot scope approval (`$FuturesScopeApproval`) and `.env` handling (`$FuturesEnvMode`), each by owner reference (section 27.3.1) | |
| Equity roots: the evidence root, the approved manifest directory and its intermediate parent, the backup root, and the OD-9 archive staging folder, as applicable | |
| For each Equity root: the approved ACL entry set (owner reference) and the actual `Get-NsAclLines` output, with the host-preparation run (section 27.13, HP8) | |
| Filesystem and reparse isolation evidence: `Assert-NsNoReparsePath` results for every Equity root and every compared path; drive type and SUBST check; overlap results | |
| OD-9 archive: destination folder name (`Northstar-Equity-OD9-Archives`, never the profile path); archive approval and readiness references; the first verified archive (section 27.14, AR11) | |
| BitLocker protection of the drive holding each root: **as observed**, with the command, time and result, or **UNKNOWN** | |
| *A4-V2B-2:* the A4 module directory (`$A4ModuleRoot`) and the upper-case SHA-256 of the reviewed `NorthstarA4Verifier.psm1` and `NorthstarA4Preflight.psm1` | |
| *A4-V2B-2:* the A4 runtime copy directory (`$A4RuntimeDir`), the approval, chain and reference file names, and the `ssh-keygen.exe` path (HE-1) | |
| *A4-V2B-2, T32 correction:* the A4 pre-run work root (`$A4PreRunWorkRoot`): an existing, empty, reparse-free directory outside every Equity root and A4 input directory, writable by the deployment account. A mandatory prerequisite of every A4-required procedure; its path, owner and verified access control are **PENDING** (section 27.13). It is not created by HP1 to HP8 or by any procedure | |
| *A4-V2B-2:* the candidate's S1 `RUN_ID` (`$A4CandidateRunId`) and the A1 reference the A4 approval names (`$A4A1Reference`) | |

### A2. Provisioning execution record

| Field | Value |
| --- | --- |
| A1 reference | |
| Exact command and arguments | |
| Exit status | |
| Nine stage outcomes as printed | |
| Result line as printed | |
| Directory inventory before and after | |
| Image identity used | |
| Outcome | SUCCESS / FAILED (reason) |
| Operator identity | |

### A3. Verification record

| Field | Value |
| --- | --- |
| T1 source revision and image | |
| Verification profile | `northstar.equity-sealed-journey-profile/1` |
| Mode | candidate / verify / verify-full |
| Database file name, size, SHA-256 | |
| Candidate manifest SHA-256 (captured bytes) | |
| Checks performed | Per F12 or F13 |
| Result line (stderr) and exit status | |
| Self-check (`verify --full` on the capture) result | |
| Outcome | VERIFIED / refused (code) |

### A4. Sealing approval record

| Field | Value |
| --- | --- |
| Candidate manifest reference (A3) and SHA-256 | |
| Owner acceptance reference and time | |
| Approved image: file name, size, SHA-256 | |
| Approved content scope | SYNTHETIC; profile `northstar.equity-sealed-journey-profile/1` |
| Source and build identity | |
| Approved manifest storage location | |
| *Added 2026-12-07 ([register section 37](../product/Equity-Intraday-V1-EI7-Decision-Register.md#37-d05-r-executable-review-preparation-d05-r-p1-2026-12-07)):* approved manifest directory (OD-4; `$ApprovedManifestDir`). A directory, never the manifest's path | |
| Manifest file name approved for this S1 candidate (`$A4ManifestFileName`) | |
| Full approved manifest **file** path: the directory plus that file name (`$Manifest`) | |
| Approved manifest SHA-256: the exact candidate bytes accepted (`$A4ManifestSha256`) | |
| Approved database SHA-256 (`$A4DatabaseSha256`) | |
| Independent owner-controlled record location (`$A4Source`). **Authoritative** | |
| Record reference (`$A4Reference`) and approval identity (`$A4ApprovalIdentity`) | |
| Local anchor copy (optional): reference and protection. **NOT AUTHORITATIVE**: never a source of the A4 inputs | |
| *A4-V2B-2:* A4 gate evidence of each run (`a4-verified.txt`, `a4-use-<n>.txt`): factual results of a production VERIFIED only. **Never a trust anchor** | |
| Approved directory inventories (original; restored) | |
| Read-only transition evidence | |
| Sealing helpers (section 27.6): IDs, SL3 and SL6 owner and mode output, SL4 and SL7 result lines, removal | |
| Recovery restrictions | Identical image only; rebuild is new provisioning |

### A5. Backup record

| Field | Value |
| --- | --- |
| Approved image reference (A4) | |
| Backup identity and location | |
| Source `verify` result before and after the copy | |
| Size and SHA-256: source; copy | |
| `verify --full` on the copy: result line and exit status | |
| Integrity evidence | Per `verify --full` |
| Source named-volume identity (name, creation time, labels), before and after (section 11.1) | |
| Copy helper identity: image ID, user, mount map verified before start (section 11.1) | |
| `<backup-id>` folder: created new, empty, access control checked (section 27.7, B1) | |
| Windows length and `Get-FileHash` SHA-256 of the copy (section 27.7, B6) | |
| Outcome | COMPLETE / FAILED (reason) |

### A6. Restore and restore-drill record

| Field | Value |
| --- | --- |
| Authorization reference (drill or recovery) | |
| Reason | |
| Source backup (A5) and target identities | |
| Verification before (R7) and after (R11, R12) | |
| Historical N and W comparison with A4 | |
| Failure conditions met, if any | |
| Restore volume identity: name, labels, created for this A6 (section 12.1, R8) | |
| Served volume untouched: identity before and after (section 12.1, R4) | |
| Switch-over (OD-5) | Not performed unless separately authorized under D1 |
| Invalid-backup drill results (section 12.3), if a drill | |
| Drill copies (section 27.9): folder, alteration, hashes before and after, plain and `--full` result lines and exit codes | |
| Helper IDs, mount maps and removal (section 27.3) | |
| *Added 2026-12-07:* manifest recovery (section 27.5.4), if any: the route (18 or 19), the failure run, the recovery authorization, the A4 record confirmation, the MR run and its outcome; for route 19, the owner's disposition of the object present | |
| Final acceptance by the owner | |

### A7. Pre-serve record

| Field | Value |
| --- | --- |
| Approved manifest identity (A4 SHA-256) and its check | |
| Exact database served | |
| T1 `verify` result line and exit status | |
| Mount and permission check | |
| Startup decision | Started / not started |
| E1 readiness | |

## Appendix B: verifier and operator result reference

**T1** (`northstar-equity-db-verify`, F11). Result line on stderr: `{"detail":"…","mode":"…","result":"<OUTCOME>"}`.

| Exit | Outcome | Typical cause |
| --- | --- | --- |
| 0 | VERIFIED | Every check passed |
| 1 | INTERNAL_ERROR | Unexpected failure; fail closed |
| 2 | USAGE_ERROR | Unsupported command line |
| 3 | PATH_REFUSED | Empty, relative, symbolic-link, missing or non-regular path |
| 4 | DATABASE_UNAVAILABLE | Unreadable, busy or locked |
| 5 | NOT_SQLITE_DATABASE | Not a SQLite file |
| 6 | JOURNAL_INVALID | Sidecar, WAL, not rollback journal, hot journal |
| 7 | INTEGRITY_INVALID | `integrity_check` failure, corruption |
| 8 | FOREIGN_KEY_INVALID | `foreign_key_check` rows |
| 9 | SCHEMA_INVALID | Not exactly the accepted Equity schema |
| 10 | DOMAIN_EVIDENCE_INVALID | Not the sealed journey, or refused authority |
| 11 | MANIFEST_INVALID | Missing, malformed, unsupported or non-canonical manifest |
| 12 | MANIFEST_MISMATCH | The database is not the image the manifest describes |
| 13 | DATABASE_CHANGED | The file changed during the run |

**Operator** (`northstar-equity-operator`, F6): 0 SUCCESS (`BUILT` or `ALREADY_BUILT`; section 7 accepts only the full `BUILT`), 1 INTERNAL, 2 INPUT, 3 TARGET, 4 JOURNEY, 5 STATE.

## Related documents

- [EI-7 Decision Register](../product/Equity-Intraday-V1-EI7-Decision-Register.md): sections 14.3 (EI7-CF5), 15.5 (EI7E-D04), 15.6 (EI7E-D05), 17.3 (EI7-CF7-2), 17.7 (EI7-CF7-6), 20 to 27, 28 (OD-7 preparation), 29 (OD-7 PV evidence reconciliation), 30 (OD-7 focused and host-only PV results), 31 (OD-7 owner decision and closure readiness), 32 (OD-7 host template completion), 33 (OD-7 owner acceptance), 34 (OD-4 and OD-9 policy approval), 35 (OD-9 off-host destination), 36 (OD-4 and OD-9 conditional host-path selection) and 37 (D05-R executable-review preparation)
- [EI7E-D05 Sealed Synthetic Database Acceptance Plan](../product/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md)
- [EI7E-D05 PARADOX Two-Account Host Preparation](Equity-Intraday-V1-EI7E-D05-PARADOX-Two-Account-Host-Preparation.md) (PROPOSED, register section 47; its two-account execution plan superseded for V1, register section 48)
- [EI-7 Private API and Web Design v1.0](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md): sections 24.9, 25.4, 25.10 and 29
- [EI-7H Local Integrated Engineering Acceptance Record](../product/Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md)
- [ADR-024: Equity Intraday V1 Recommendation Issuance and Lifecycle Architecture](../adr/ADR-024-Equity-Intraday-V1-Recommendation-Issuance-and-Lifecycle-Architecture.md), section 7
- [Indian Futures: Windows SQLite Backup and Isolated Restore Drill](Indian-Futures-Windows-SQLite-Backup-and-Restore-Drill.md) (Futures precedent only; not applicable to Equity)
