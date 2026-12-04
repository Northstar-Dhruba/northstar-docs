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

**Read this first.**
- Nothing in this document has been run. It is not a validated procedure.
- Every command in it is a **TEMPLATE — NOT EXECUTED**. Placeholders in `<ANGLE_BRACKETS>` are not configured values.
- No command, path or step here grants authority. Authority comes only from the owner records listed in section 3, created at the time.
- The EI7-CF7-2 amendment that would let the G2 operator provision this database stays **INOPERATIVE** ([register section 20.4](../product/Equity-Intraday-V1-EI7-Decision-Register.md#204-amendment-of-ei7-cf7-2-inoperative)). This runbook alone does not activate it.

**Governing documents.** Where this runbook and these documents disagree, they win:
- [EI-7 Decision Register, section 20](../product/Equity-Intraday-V1-EI7-Decision-Register.md#20-ei7e-d05-sealed-synthetic-database-decisions-d05a-to-d05f-2026-11-30) (EI7E-D05A to D05F) [section 21](../product/Equity-Intraday-V1-EI7-Decision-Register.md#21-ei7e-d05-progress-record-d05-v-z1-to-z5-d05-t1-and-d05-r-2026-12-01) (D05-V, Z1 to Z5, D05-T1, D05-R), [section 22](../product/Equity-Intraday-V1-EI7-Decision-Register.md#22-ei7e-d05-t1-c-merge-and-ci-evidence-closeout-2026-12-01) (D05-T1 merge and CI evidence), [section 23](../product/Equity-Intraday-V1-EI7-Decision-Register.md#23-ei7e-d05-t2-c-filesystem-reliability-evidence-closeout-2026-12-02) (D05-T2 merge and CI evidence), [section 24](../product/Equity-Intraday-V1-EI7-Decision-Register.md#24-ei7e-d05-h2-x-option-b-storage-evidence-and-z5-host-access-risk-acceptance-2026-12-04) (H2-X Option B storage evidence and the Z5 host-access risk acceptance), [section 25](../product/Equity-Intraday-V1-EI7-Decision-Register.md#25-z5-final-storage-decision-h2-x-evidence-scope-and-option-b-selection-2026-12-04) (Z5 final storage decision: Option B) and [section 26](../product/Equity-Intraday-V1-EI7-Decision-Register.md#26-d05-x-named-volume-backup-and-restore-policies-od-2-od-3-od-5-and-backup-destination-2026-12-05) (named-volume backup and restore policies: OD-2, OD-3, OD-5 and the backup destination);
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
| `<SEALED_BACKUP_LOCATION>` | Root of the sealed-image backups | Outside `<EQUITY_HOST_DIR>` (register section 20.7; V-7); not mounted into E1 |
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
| E5 | Separation of database, approved manifest, backups, evidence and quarantine locations. *2026-12-05: backup-destination policy approved (section 4 notes); the physical location is still to be selected and recorded* | V-7; register section 20.7 | Section 4 |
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
| E18 | The image's anonymous `/data` volume: present or not, and never used for Equity | INFERENCE V-6 | V-6 |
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
10. The host-specific command sequences (OD-7) are written and reviewed.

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
| OD-4 | How the startup gate establishes the approved manifest's authenticity (A4 manifest SHA-256), and how its storage is protected | Owner, in D1 design | S4 |
| OD-5 | Restore switch-over: new directory and mount switch, or in-place replacement, after the host's rename and mount semantics are verified. *2026-12-05: **policy approved**: restore into a fresh, isolated named volume; never overwrite the served volume; switch only through the approved D1 configuration and the pre-serve gate; no switch-over authorized (section 12.1; register section 26)* | Owner | Section 12 |
| OD-6 | Restart policy and failure behaviour of the pre-start gate, avoiding uncontrolled loops (Z4) | Owner, in D1 | S4 |
| OD-7 | Host-specific command sequences (OS, shell) for P1 to S3. *2026-12-05: still **OPEN**. The named-volume prerequisites of sections 10.1, 11.1 and 12.1 must be resolved, and the commands written, reviewed and validated* | Owner, after OD-1 | Section 24, criterion 10 |
| OD-8 | D05-T2: Option A, B or C. *2026-12-02: disposed. The owner authorized D05-T2 on 2026-12-01, and it is merged (section 23)* | Owner | Section 24, criterion 3 (met) |
| OD-9 | Retention period and location of evidence records | Owner | Appendix A |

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

- [EI-7 Decision Register](../product/Equity-Intraday-V1-EI7-Decision-Register.md): sections 14.3 (EI7-CF5), 15.5 (EI7E-D04), 15.6 (EI7E-D05), 17.3 (EI7-CF7-2), 17.7 (EI7-CF7-6), 20, 21, 22 and 23
- [EI7E-D05 Sealed Synthetic Database Acceptance Plan](../product/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md)
- [EI-7 Private API and Web Design v1.0](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md): sections 24.9, 25.4, 25.10 and 29
- [EI-7H Local Integrated Engineering Acceptance Record](../product/Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md)
- [ADR-024: Equity Intraday V1 Recommendation Issuance and Lifecycle Architecture](../adr/ADR-024-Equity-Intraday-V1-Recommendation-Issuance-and-Lifecycle-Architecture.md), section 7
- [Indian Futures: Windows SQLite Backup and Isolated Restore Drill](Indian-Futures-Windows-SQLite-Backup-and-Restore-Drill.md) (Futures precedent only; not applicable to Equity)
