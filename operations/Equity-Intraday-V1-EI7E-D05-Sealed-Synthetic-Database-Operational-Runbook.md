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
| OD-7 host-specific templates | *2026-12-05:* **PREPARED — TEMPLATE — NOT EXECUTED** ([section 27](#27-od-7-host-specific-procedures-on-paradox-templates-2026-12-05)). Not reviewed; not validated on PARADOX. OD-7 stays **OPEN**. *2026-12-05, later:* PV-6 operator-reported for `verify --full`; PV-1 to PV-10 reconciled in section 27.10 (none fully demonstrated). OD-7 stays **OPEN**. *2026-12-05, later still:* PV-1 to PV-5 and PV-7 to PV-10 operator-reported PASS at focused or host-only scope; PV-6 **PARTIAL** (section 27.10). OD-7 stays **OPEN**. *2026-12-05, owner readiness:* decision matrix, OD-4 and OD-9 recommendations, template review findings and closure matrix prepared, none decided ([register section 31](../product/Equity-Intraday-V1-EI7-Decision-Register.md#31-od-7-owner-decision-and-closure-readiness-reconciliation-2026-12-05)). OD-7 stays **OPEN** |

**Read this first.**
- Nothing in this document has been run. It is not a validated procedure.
- Every command in it is a **TEMPLATE — NOT EXECUTED**. Placeholders in `<ANGLE_BRACKETS>` are not configured values.
- No command, path or step here grants authority. Authority comes only from the owner records listed in section 3, created at the time.
- The EI7-CF7-2 amendment that would let the G2 operator provision this database stays **INOPERATIVE** ([register section 20.4](../product/Equity-Intraday-V1-EI7-Decision-Register.md#204-amendment-of-ei7-cf7-2-inoperative)). This runbook alone does not activate it.

**Governing documents.** Where this runbook and these documents disagree, they win:
- [EI-7 Decision Register, section 20](../product/Equity-Intraday-V1-EI7-Decision-Register.md#20-ei7e-d05-sealed-synthetic-database-decisions-d05a-to-d05f-2026-11-30) (EI7E-D05A to D05F) [section 21](../product/Equity-Intraday-V1-EI7-Decision-Register.md#21-ei7e-d05-progress-record-d05-v-z1-to-z5-d05-t1-and-d05-r-2026-12-01) (D05-V, Z1 to Z5, D05-T1, D05-R), [section 22](../product/Equity-Intraday-V1-EI7-Decision-Register.md#22-ei7e-d05-t1-c-merge-and-ci-evidence-closeout-2026-12-01) (D05-T1 merge and CI evidence), [section 23](../product/Equity-Intraday-V1-EI7-Decision-Register.md#23-ei7e-d05-t2-c-filesystem-reliability-evidence-closeout-2026-12-02) (D05-T2 merge and CI evidence), [section 24](../product/Equity-Intraday-V1-EI7-Decision-Register.md#24-ei7e-d05-h2-x-option-b-storage-evidence-and-z5-host-access-risk-acceptance-2026-12-04) (H2-X Option B storage evidence and the Z5 host-access risk acceptance), [section 25](../product/Equity-Intraday-V1-EI7-Decision-Register.md#25-z5-final-storage-decision-h2-x-evidence-scope-and-option-b-selection-2026-12-04) (Z5 final storage decision: Option B), [section 26](../product/Equity-Intraday-V1-EI7-Decision-Register.md#26-d05-x-named-volume-backup-and-restore-policies-od-2-od-3-od-5-and-backup-destination-2026-12-05) (named-volume backup and restore policies: OD-2, OD-3, OD-5 and the backup destination), [section 27](../product/Equity-Intraday-V1-EI7-Decision-Register.md#27-staged-d05-10-restore-acceptance-and-d1-sequencing-2026-12-05) (staged D05-10 restore acceptance) and [section 28](../product/Equity-Intraday-V1-EI7-Decision-Register.md#28-od-7-host-specific-procedure-preparation-backup-location-and-uid-access-evidence-2026-12-05) (OD-7 preparation: the selected backup location and the UID access evidence) and [section 29](../product/Equity-Intraday-V1-EI7-Decision-Register.md#29-od-7-pv-1-to-pv-10-evidence-reconciliation-and-pv-6-read-only-bind-result-2026-12-05) (OD-7 PV evidence reconciliation and the PV-6 result) and [section 30](../product/Equity-Intraday-V1-EI7-Decision-Register.md#30-od-7-focused-and-host-only-pv-validation-results-2026-12-05) (OD-7 focused and host-only PV results) and [section 31](../product/Equity-Intraday-V1-EI7-Decision-Register.md#31-od-7-owner-decision-and-closure-readiness-reconciliation-2026-12-05) (OD-7 owner decision and closure readiness, proposals only);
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
6. Manifest approval is independently controlled (section 9; OD-4 decided).
7. Every failure and recovery route in section 19 has an owner and an approved mechanism.
8. Storage, ownership and deployment prerequisites (section 6; OD-1 to OD-3, OD-5) are resolved, or explicitly defined as mandatory pre-execution gates. *Status 2026-12-04: **not met**. OD-1 is resolved (Z5 Option B, register section 25); OD-2, OD-3 and OD-5 stay open. Status 2026-12-05: OD-2, OD-3 and OD-5 are decided **as policy** (register section 26). Their mechanisms are documented as mandatory pre-execution gates (sections 10.1, 11.1, 12.1), pending OD-7. Whether this meets the criterion is for the owner's executable review; it is not assessed as met here.*
9. No unapproved operational capability is assumed.
10. The host-specific command sequences (OD-7) are written and reviewed. *Status 2026-12-05: **written as templates** (section 27); **not reviewed** and not validated on PARADOX. **Not met**. 2026-12-05, later: still **not met**. S1, P1 and Futures snapshot commands are not written, and the review found defects to correct ([register section 31.6](../product/Equity-Intraday-V1-EI7-Decision-Register.md#316-runbook-template-review-no-template-executed)).*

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
| OD-4 | How the startup gate establishes the approved manifest's authenticity (A4 manifest SHA-256), and how its storage is protected. *2026-12-05: still **OPEN**. A storage and authenticity recommendation is **PROPOSED**, not decided; the path and the independent anchor location are owner choices ([register section 31.4](../product/Equity-Intraday-V1-EI7-Decision-Register.md#314-od-4-approved-manifest-storage-and-authenticity-proposed))* | Owner, in D1 design | S4 |
| OD-5 | Restore switch-over: new directory and mount switch, or in-place replacement, after the host's rename and mount semantics are verified. *2026-12-05: **policy approved**: restore into a fresh, isolated named volume; never overwrite the served volume; switch only through the approved D1 configuration and the pre-serve gate; no switch-over authorized (section 12.1; register section 26)* | Owner | Section 12 |
| OD-6 | Restart policy and failure behaviour of the pre-start gate, avoiding uncontrolled loops (Z4) | Owner, in D1 | S4 |
| OD-7 | Host-specific command sequences (OS, shell) for P1 to S3. *2026-12-05: still **OPEN**. The named-volume prerequisites of sections 10.1, 11.1 and 12.1 must be resolved, and the commands written, reviewed and validated. 2026-12-05, later: templates written (section 27); review, PARADOX validation (PV-1 to PV-10) and the items of section 27.11 remain. Still **OPEN**. 2026-12-05, PV reconciliation: PV-6 operator-reported for `verify --full`; PV-2, PV-3 and PV-6 partial; seven items not tested (section 27.10; register section 29). Still **OPEN**. 2026-12-05, focused and host-only runs: PV-1 to PV-5 and PV-7 to PV-10 operator-reported PASS at their stated scope; PV-6 **PARTIAL** (section 27.10; register section 30). Template review and the remaining items of section 27.11 remain. Still **OPEN**. 2026-12-05, owner readiness: closure blockers identified: the S1, P1 and Futures snapshot commands; review findings 1 to 4; the owner's template review and PV acceptance ([register section 31.8](../product/Equity-Intraday-V1-EI7-Decision-Register.md#318-od-7-closure-matrix)). Still **OPEN**.* | Owner, after OD-1 | Section 24, criterion 10 |
| OD-8 | D05-T2: Option A, B or C. *2026-12-02: disposed. The owner authorized D05-T2 on 2026-12-01, and it is merged (section 23)* | Owner | Section 24, criterion 3 (met) |
| OD-9 | Retention period and location of evidence records. *2026-12-05: still **OPEN**. A recommendation is **PROPOSED**, not decided; the path, the off-host destination and the retention period are owner choices ([register section 31.5](../product/Equity-Intraday-V1-EI7-Decision-Register.md#315-od-9-evidence-location-and-retention-proposed))* | Owner | Appendix A |

## 27. OD-7 host-specific procedures on PARADOX (templates, 2026-12-05)

**Every command in this section is a TEMPLATE — NOT EXECUTED.** None of it has been run, on PARADOX or anywhere else. This section prepares the host-specific command sequences that OD-7 requires, for the owner's review. It does not close OD-7, and it authorizes no step: D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**, and D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**. The governing record is [register section 28](../product/Equity-Intraday-V1-EI7-Decision-Register.md#28-od-7-host-specific-procedure-preparation-backup-location-and-uid-access-evidence-2026-12-05).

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
| `<APPROVED_MANIFEST_PATH>` | A host file outside every volume and every `<backup-id>` folder | **Location not selected** (section 27.11) |
| `<EVIDENCE_DIR>` | Host folder for records and captured output | **Not selected** (OD-9) |
| `<IMAGE_GID>` | The GID observed in NV6 | Recorded, never assumed. *2026-12-05:* observed as 999 in a disposable run (OPERATOR-REPORTED, register section 30.2); still read in NV6 and NV7 of each run |
| `<RUN_ID>` | One per procedure run, in the form of the UID access test: `northstar-od7-<procedure>-<yyyymmddThhmmssZ, lower case>-<8 hex>` | Recorded in the record that run fills |

**Settings block** (TEMPLATE — NOT EXECUTED). Every step below assumes these variables:

```powershell
# TEMPLATE — NOT EXECUTED. Values in <ANGLE_BRACKETS> are fixed only in the authorization record.
$Image      = 'sha256:9328a76ac6396ed024e4897ee28ae5a3049cf39924d28343d80529cee7246a25'
$BackupRoot = 'C:\Local Disk(E)\Codes\Northstar-Equity-Backups'
$Served     = '<SERVED_EQUITY_VOLUME>'
$Manifest   = '<APPROVED_MANIFEST_PATH>'     # host file; its SHA-256 equals A4's manifest identity
$RunId      = '<RUN_ID>'
$Ev         = Join-Path '<EVIDENCE_DIR>' $RunId
$ManifestMount = "type=bind,source=$Manifest,target=/manifest/approved-manifest.json,readonly"
$DataCover     = 'type=tmpfs,target=/data,tmpfs-size=1048576,tmpfs-mode=0700'
```

### 27.3 Standard helper profile, pre-start inspection and owned cleanup

Every container in this section is a **one-shot helper** created from the pinned image. It is created, inspected, started once, read and removed by its exact ID. `docker run`, `--rm`, `-v` and `--volume` are not used: `--rm` would remove the evidence before inspection, and `-v` silently creates a missing volume or host folder.

**Mount rules (all helpers):**
- An Equity named volume is mounted at **`/equity`**, the path of the D1-A overlay (F21). The only exception is the ownership initialization NV6 (section 27.4).
- Because `/equity` is not the image's `VOLUME` path, **every** helper that mounts the volume at `/equity` also mounts `$DataCover`, a tmpfs at `/data`. Without it, Docker creates an anonymous volume for `VOLUME ["/data"]` (F22, E18; PV-4). The tmpfs is root-owned with mode `0700`, so UID 10001 cannot write to it.
- Read-only mounts carry `readonly`. A writable mount is used only in NV6, P1, SL5, B3 (the new backup folder only) and R10 (the new restore volume only).
- No Futures volume, path, setting or credential, and no `NORTHSTAR_*` environment variable, is ever given to a helper (section 18; E12).

**H-1: create.** TEMPLATE — NOT EXECUTED:

```powershell
# $Step names the step (for example 'b2-verify-source'); $Mounts and $Command are set by the step.
$VolumesBefore = docker volume ls --quiet
$Id = docker container create --pull never `
    --name "$RunId-$Step" `
    --label "northstar.od7.run=$RunId" --label "northstar.od7.step=$Step" `
    --user 10001 --network none --read-only `
    --cap-drop ALL --security-opt no-new-privileges:true --restart no `
    @Mounts $Image @Command
if ($LASTEXITCODE -ne 0) { throw "STOP: $Step was not created" }
```

`--user 10001` names the UID only. Docker then takes the primary group from the image's user database, which gives `<IMAGE_GID>`; no group is forced. `--network none` applies to every helper: no step needs network access, and none is approved.

**H-2: inspect before start.** TEMPLATE — NOT EXECUTED:

```powershell
docker container inspect $Id --format '{{json .Mounts}}' | Set-Content -Encoding UTF8 "$Ev\$Step.mounts.json"
docker container inspect $Id --format '{{.Image}} {{.Config.User}} {{.HostConfig.NetworkMode}} {{.HostConfig.ReadonlyRootfs}} {{.HostConfig.Privileged}} {{json .HostConfig.CapDrop}} {{json .HostConfig.CapAdd}} {{json .HostConfig.SecurityOpt}} {{json .HostConfig.Mounts}}' | Set-Content -Encoding UTF8 "$Ev\$Step.config.txt"
docker container inspect $Id --format '{{json .Config.Env}}' | Set-Content -Encoding UTF8 "$Ev\$Step.env.json"
Compare-Object $VolumesBefore (docker volume ls --quiet)   # must print nothing
```

The helper may be started only if **all** of the following hold:
- the image equals `$Image`;
- the user is `10001`;
- the network mode is `none`;
- the root filesystem is read-only, and the helper is not privileged;
- the dropped capabilities are `["ALL"]`, with none added;
- the security options are `["no-new-privileges:true"]`;
- the environment holds no `NORTHSTAR_*` variable;
- the mount list equals the step's mount map exactly: type, volume name or host source, destination and read-write flag, with nothing more;
- no Docker volume appeared.

Whether `.Mounts` lists the tmpfs mount for a container that has not started is PV-5. `.HostConfig.Mounts` lists every requested mount either way. **On any difference, STOP:** remove the unstarted helper (H-4) and record the difference.

**H-3: start once and collect.** TEMPLATE — NOT EXECUTED:

```powershell
docker container start --attach $Id
docker container inspect $Id --format '{{.State.Status}} {{.State.ExitCode}} {{.State.OOMKilled}}' | Set-Content -Encoding UTF8 "$Ev\$Step.state.txt"
cmd /d /c "docker container logs $Id 1> `"$Ev\$Step.stdout.txt`" 2> `"$Ev\$Step.stderr.txt`""
```

- **The recorded exit code is the one from `inspect`.** The state must read `exited <code> false`.
- `cmd` does the redirection so that Windows PowerShell 5.1 does not rewrite stderr as error records (PV-8).
- **Not for manifest capture.** This collection is for result lines and listings only. A candidate manifest's stdout must be captured byte for byte; that method is not covered here (section 27.11).
- **Never restarted.** A helper is never started a second time.

**H-4: owned cleanup.** TEMPLATE — NOT EXECUTED:

```powershell
docker container rm $Id                                    # no --force, no --volumes; never prune
docker container inspect $Id 2>$null; if ($LASTEXITCODE -eq 0) { throw "STOP: $Step still exists" }
Compare-Object $VolumesBefore (docker volume ls --quiet)   # nothing, except a volume this run created explicitly (NV4)
```

**Cleanup boundaries:**
- **Exact IDs only.** Only a helper this run created, identified by its exact ID and its `northstar.od7.run` label, is removed.
- **Never deleted:**
  - a named volume (not even a FAILED restore volume, section 27.8);
  - a backup or drill folder;
  - any other container.
- **Anonymous volume.** If an anonymous volume appeared despite the tmpfs cover, `rm` without `--volumes` leaves it in place. That is a **STOP**: record its name; it may be removed only by that exact name, with the owner's approval.
- **Futures.** The protected Futures resources are snapshotted before and after every procedure, and must be unchanged. The snapshot method is the one H2-B v8 and the UID access test used. Its exact commands are not recorded in governance (section 27.11).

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
| NV1 | Authorization and snapshot | A1 (served volume) or A6 (restore volume) names the volume name, labels, image ID and `<RUN_ID>`. Futures snapshot taken | Any field missing |
| NV2 | Image identity | Image configuration as below | ID, user or volumes differ |
| NV3 | Name absent | `docker volume inspect` must fail. `docker volume create` returns an existing volume of the same name **without an error**, so creation alone proves nothing | The name exists |
| NV4 | Explicit creation | `docker volume create` with the labels | Non-zero exit |
| NV5 | Identity | Name, driver `local`, scope `local`, `CreatedAt` after NV3, exactly the three labels, no options. The volume list gained exactly this name | Any difference |
| NV6 | Ownership initialization | Helper mounting the volume at `/data` (writable), with no other mount | Exit non-zero, or output differs |
| NV7 | Independent check | Fresh helper; volume **read-only** at `/equity`; `$DataCover` | Not `10001`, `<IMAGE_GID>`, `700`, empty |
| NV8 | Record | Helpers removed (H-4); identity (name, `CreatedAt`, labels) recorded as the volume's anchor for every later re-check; Futures snapshot unchanged | Any difference |

TEMPLATE — NOT EXECUTED:

```powershell
# NV2: expected 'sha256:9328a76a…7246a25 northstar {"/data":{}} null'
docker image inspect $Image --format '{{.Id}} {{.Config.User}} {{json .Config.Volumes}} {{json .Config.Entrypoint}}'

# NV3 to NV5 ($Vol is $Served, or the restore volume in section 27.8; $Role is 'served' or 'restore')
docker volume inspect $Vol 2>$null
if ($LASTEXITCODE -eq 0) { throw 'STOP: the volume name already exists' }
docker volume create --driver local --label "northstar.equity.role=$Role" `
    --label "northstar.equity.authorization=<A1 or A6 reference>" --label "northstar.od7.run=$RunId" $Vol
docker volume inspect $Vol --format '{{.Name}} {{.Driver}} {{.Scope}} {{.CreatedAt}} {{json .Labels}} {{json .Options}}'

# NV6: the only mount of a volume at /data. Expected last line: /data:10001:<IMAGE_GID>:700:directory
$Step = 'nv6-init'
$Mounts = @('--mount', "type=volume,source=$Vol,target=/data")
$Command = @('sh', '-c', 'set -eu; stat -c %u:%g:%a /data; test $(stat -c %u /data) = 10001; test $(ls -A /data | wc -l) -eq 0; chmod 0700 /data; stat -c %n:%u:%g:%a:%F /data')
# H-1, H-2, H-3, H-4

# NV7: expected '/equity:10001:<IMAGE_GID>:700:directory' then '0'
$Step = 'nv7-check'
$Mounts = @('--mount', "type=volume,source=$Vol,target=/equity,readonly", '--mount', $DataCover)
$Command = @('sh', '-c', 'set -eu; stat -c %n:%u:%g:%a:%F /equity; ls -A /equity | wc -l')
# H-1, H-2, H-3, H-4
```

The sh scripts contain no double quotes and their `stat` formats contain no spaces. This is deliberate: Windows PowerShell 5.1 does not escape embedded double quotes when it passes an argument to a native program.

### 27.5 Provisioning container profile (interface to section 7)

Section 7 is unchanged: one build, a new target, no retry. On a named volume, the P1 helper has this profile. It is listed so that NV7 and SL2 have a defined predecessor; it is part of D05-X and is **not authorized**. TEMPLATE — NOT EXECUTED:

```powershell
$Step = 'p1-build'
$Mounts = @('--mount', "type=volume,source=$Served,target=/equity", '--mount', $DataCover)
$Command = @('sh', '-c', 'set -eu; test $(stat -c %u:%a /equity) = 10001:700; test $(ls -A /equity | wc -l) -eq 0; exec northstar-equity-operator journey build --database /equity/equity.sqlite3')
```

**Profile notes:**
- **The pre-build guards are point-in-time observations.** Section 7 step 3 still applies: the guarantee comes from the new volume and exclusive access, not from `test`.
- **Network.** `--network none` meets section 20.3's "no network if feasible". The journey's synthetic sources read no file, environment or clock (acceptance plan section 4.1).
- **Expected inventory afterwards:** `equity.sqlite3` and `equity.sqlite3.equity-operator.lock`, both owned by UID 10001 with mode `0600` (F8). It is checked in SL3.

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

TEMPLATE — NOT EXECUTED:

```powershell
# SL1: manifest identity (compare with A4, case-insensitively)
(Get-FileHash -Algorithm SHA256 -LiteralPath $Manifest).Hash

# SL2: every container that mounts the volume, in any state
docker container ls --all --filter "volume=$Served" --format '{{.ID}} {{.Names}} {{.State}} {{.Label "northstar.od7.run"}}'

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
# Each block: H-1, H-2, H-3, H-4, with its own $Step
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

TEMPLATE — NOT EXECUTED:

```powershell
# B1
$BackupId  = '<BACKUP_ID>'                       # for example backup-<yyyymmddThhmmssZ>-<8 hex>; recorded in A5
$BackupDir = Join-Path $BackupRoot $BackupId
New-Item -ItemType Directory -Path $BackupDir -ErrorAction Stop | Out-Null   # fails if it exists: never reuse
(Get-ChildItem -LiteralPath $BackupDir -Force | Measure-Object).Count      # must be 0
(Get-Acl -LiteralPath $BackupDir).Access | Format-Table IdentityReference, FileSystemRights, AccessControlType, IsInherited
docker volume inspect $Served --format '{{.Name}} {{.CreatedAt}} {{json .Labels}}'   # equals the anchor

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
Get-ChildItem -LiteralPath $BackupDir -Force | Select-Object Name, Length
(Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $BackupDir 'equity.sqlite3')).Hash
# Each helper: H-1, H-2, H-3, H-4. B2 and B5 use the SL4 block with their own $Step.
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
$Restore   = '<RESTORE_EQUITY_VOLUME>'
$BackupDir = Join-Path $BackupRoot '<BACKUP_ID>'   # the folder of a COMPLETE A5 backup
# R4 and R15
docker volume inspect $Served --format '{{.Name}} {{.CreatedAt}} {{json .Labels}}'
docker container ls --all --filter "volume=$Served" --format '{{.ID}} {{.Names}} {{.State}}'

# R8, R9: NV1 to NV7 with $Vol = $Restore, $Role = 'restore'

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

**Notes on the drills:**
- **Tampering inside the header** (bytes 0 to 99) is not drill 1. Plain `verify` would refuse with 5 (magic) or 6 (bytes 18 and 19) before hashing, or 12 for other header bytes.
- **Truncation below 100 bytes** gives 5 in both modes, so it is not drill 2.
- **Unexpected codes.** A plain-mode code other than the expected one is still a refusal, but it differs from this runbook, so it is recorded as a deviation for owner review (section 5, rule 4).
- **Exit 0 on any drill copy is a critical STOP:** T1 did not refuse a copy known to be invalid.

TEMPLATE — NOT EXECUTED (PV-9):

```powershell
# One new drill folder per drill, holding one drill copy; apply ONLY that drill's alteration.
# $BackupDir is the folder of a COMPLETE A5 backup. The copy's hash must equal A4 before the alteration.
$DrillDir = Join-Path $BackupRoot '<DRILL_ID>'               # for example drill-1-<yyyymmddThhmmssZ>-<8 hex>
New-Item -ItemType Directory -Path $DrillDir -ErrorAction Stop | Out-Null
Copy-Item -LiteralPath (Join-Path $BackupDir 'equity.sqlite3') -Destination (Join-Path $DrillDir 'equity.sqlite3')
(Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $DrillDir 'equity.sqlite3')).Hash

# Drill 1: one byte at a recorded offset of at least 100, with its old and new values recorded
$Offset = <OFFSET>
$f = [System.IO.File]::Open((Join-Path $DrillDir 'equity.sqlite3'), 'Open', 'ReadWrite', 'None')
try { $f.Position = $Offset; $old = $f.ReadByte(); $f.Position = $Offset; $f.WriteByte($old -bxor 0x01) } finally { $f.Dispose() }

# Drill 2: append one byte
$f = [System.IO.File]::Open((Join-Path $DrillDir 'equity.sqlite3'), 'Append', 'Write', 'None')
try { $f.WriteByte(0) } finally { $f.Dispose() }

# Drill 3: the copy under another name
Rename-Item -LiteralPath (Join-Path $DrillDir 'equity.sqlite3') -NewName 'equity-drill.sqlite3'

# T1 on the drill copy: the B4 block with source=$DrillDir, in two fresh helpers:
#   'verify --database /backup/<file> ...' and 'verify --full --database /backup/<file> ...'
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
| PV-6 | Run `northstar-od7-pv6-20261205t074324z-dfa631db`: `verify --full` **VERIFIED** on a copy through a read-only bind mount of a backup-location subfolder; SHA-256 and inventory unchanged. Plain `verify`: not run; its file and SQLite operations are a subset of `--full`'s (`verifier.py`, `storage.py` at `3399233`). The focus run adds no plain-`verify`-through-bind evidence | Operator-reported (`--full`); source-confirmed (plain subset, not runtime proof) | **PARTIAL** | Plain `verify` at runtime. B4 and R7 use `--full` only; plain `verify` is needed only for the drills | **Do not repeat PV-6.** Owner accepts the source finding, or plain `verify` is checked at the first drill under the STOP rules of sections 27.7 and 27.9. *2026-12-05, later:* drills 1 to 3 refuse before SQLite is opened, so they cannot show the SQLite path. A pre-alteration plain `verify` (exit 0) is **PROPOSED** ([register section 31.7](../product/Equity-Intraday-V1-EI7-Decision-Register.md#317-pv-6-disposition-proposed)) |
| PV-7 | Focus run: a read-only single-file manifest bind was a regular, non-symbolic-link file; T1 **VERIFIED**. The exported manifest (SHA-256 `C8A281EA…EF7720F2`) is disposable test evidence, **not** an A4 manifest | Operator-reported | **PASS** (focused disposable scope) | T1 mode not reported. OD-4 unaffected | Reuse |
| PV-8 | Focus run: Windows PowerShell 5.1.26100.9818; stderr captured byte-exact, separately from stdout | Operator-reported | **PASS** (focused disposable scope) | Whether the script used H-3's `cmd` redirection exactly is not reported | Reuse. Align H-3 with the tested capture at template review (section 27.11, item 1) |
| PV-9 | Host-only run, scratch fixtures: exact one-byte change at offset 512 (size and prefix unchanged); one-byte append (prefix preserved); wrong file name (identical bytes); exact two-byte mismatch with a different SHA-256. No Docker or database | Operator-reported | **PASS** (host-only fixture scope) | Not on drill copies of a COMPLETE A5 backup. **The T1 rejection outcomes of section 27.9 are not demonstrated** | Reuse for the alteration mechanics. T1 outcomes only in D05-11 drills under D05-X |
| PV-10 | Host-only run: a `<backup-id>` folder and four `drill-…` folders inherited exactly the three approved entries and rights; root access control unchanged; root empty | Operator-reported | **PASS** (host-only access-control scope) | None. B1 still checks each new folder | Reuse |

**Summary.** PV-1 to PV-5, PV-7 and PV-8 pass at focused disposable scope; PV-9 and PV-10 pass at host-only scope; PV-6 stays **PARTIAL**. None of these runs is operational provisioning, and none is a D05-09 (B1, B3, B4, B6), D05-10 or D05-11 execution. No T1 rejection of a drill copy has been demonstrated.

### 27.11 Remaining prerequisites before a D05-X authorization

These are existing obligations, or details that the existing ones leave open; no new milestone is created. **OD-7 is not closed** by this section.

**Owner reviews and decisions:**
1. Review and approval of this section's templates. This is the review half of OD-7 and section 24, criterion 10.
2. How the PV items are validated. Either a narrowly scoped, separately authorized validation, or as STOP-gated checkpoints at the start of D05-X.
3. The served and restore volume names, and their label values.
4. The location and protection of `<APPROVED_MANIFEST_PATH>`, related to OD-4.
5. `<EVIDENCE_DIR>`, and evidence and backup retention (OD-9).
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

**Carried to D1, not D05-X:** the staged D1-A overlay mounts a tmpfs at `/tmp` but **not** at `/data`, so under that overlay E1 would create an anonymous volume for `VOLUME ["/data"]` (E18). D1 needs to address `/data` when it declares the named volume (`external: true`). This is recorded only; nothing is changed, and D1 stays **NOT AUTHORIZED**.

### 27.12 Status

| Item | Status |
| --- | --- |
| Section 27 templates | **PREPARED — TEMPLATE — NOT EXECUTED**; not reviewed; not validated on PARADOX |
| Backup root | **Selected** by the owner (register section 28.2); local drill destination, not disaster recovery |
| UID access test | **OPERATOR-REPORTED** (register section 28.3); not a validation of this section |
| PV-6 (2026-12-05) | **OPERATOR-REPORTED PASS for `verify --full`** (register section 29.2); plain `verify` not run; not a validation of D05-09 |
| PV-1 to PV-10 (2026-12-05) | Reconciled (section 27.10): none demonstrated as worded; PV-2, PV-3, PV-6 partial; seven not tested. *Later:* PV-1 to PV-5, PV-7, PV-8 **OPERATOR-REPORTED PASS** (focused disposable scope); PV-9, PV-10 **OPERATOR-REPORTED PASS** (host-only scope; not drill acceptance); PV-6 **PARTIAL** (register section 30) |
| OD-7 | **OPEN**. *2026-12-05:* not ready for closure; blockers in [register section 31.8](../product/Equity-Intraday-V1-EI7-Decision-Register.md#318-od-7-closure-matrix) |
| Section 27.11 owner decisions (2026-12-05) | Recommendations **PROPOSED**; none approved. Item 1 **BLOCKED** (register section 31.3) |
| D05-09, D05-10 (Stage A and Stage B), D05-11 | **PLANNED** |
| D05-R | **DRAFTED; NOT AUTHORIZED FOR EXECUTION** |
| D05-X; D1 activation; V1 | **NOT AUTHORIZED** |
| EI7E-D05 | **NOT SATISFIED** |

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

- [EI-7 Decision Register](../product/Equity-Intraday-V1-EI7-Decision-Register.md): sections 14.3 (EI7-CF5), 15.5 (EI7E-D04), 15.6 (EI7E-D05), 17.3 (EI7-CF7-2), 17.7 (EI7-CF7-6), 20 to 27, 28 (OD-7 preparation), 29 (OD-7 PV evidence reconciliation), 30 (OD-7 focused and host-only PV results) and 31 (OD-7 owner decision and closure readiness)
- [EI7E-D05 Sealed Synthetic Database Acceptance Plan](../product/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md)
- [EI-7 Private API and Web Design v1.0](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md): sections 24.9, 25.4, 25.10 and 29
- [EI-7H Local Integrated Engineering Acceptance Record](../product/Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md)
- [ADR-024: Equity Intraday V1 Recommendation Issuance and Lifecycle Architecture](../adr/ADR-024-Equity-Intraday-V1-Recommendation-Issuance-and-Lifecycle-Architecture.md), section 7
- [Indian Futures: Windows SQLite Backup and Isolated Restore Drill](Indian-Futures-Windows-SQLite-Backup-and-Restore-Drill.md) (Futures precedent only; not applicable to Equity)
