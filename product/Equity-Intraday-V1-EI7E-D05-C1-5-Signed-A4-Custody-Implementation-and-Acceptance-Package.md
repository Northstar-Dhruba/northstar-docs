# Equity Intraday V1 — EI7E-D05 C1-5 Signed A4 Custody Implementation and Acceptance Package

## Status

| Item | Status |
| --- | --- |
| **Status** | **PROPOSED — FOR OWNER REVIEW.** Nothing in this package is approved unless [register section 40](Equity-Intraday-V1-EI7-Decision-Register.md#40-c1-5-a4-custody-destination-conditional-personal-vault-selection-and-signed-approval-requirement-2026-12-12) or [section 41](Equity-Intraday-V1-EI7-Decision-Register.md#41-c1-5-design-direction-approval-and-a4-v1-mock-verifier-slice-2026-12-12) records it as approved. *2026-12-12:* the design direction is approved, and A4-P6 is decided as RT-1; the other detailed decisions stay open (section 41.3) |
| Purpose | One bounded, implementation-ready package for C1-5 ([register section 37.7](Equity-Intraday-V1-EI7-Decision-Register.md#377-consolidated-owner-decision-package-proposed--none-made)): authoritative A4 custody, signed approval, independent verification, recovery and acceptance |
| Prepared | 2026-12-12, documentation only |
| Repository state read | northstar-docs `bf3f89c` (`develop`, including register section 39 as northstar-docs #99); northstar-api `3399233`; northstar-core `29bd34a`; northstar-application `1d17499`; northstar-infrastructure `0998d42`; northstar-web `1800537` (each `origin/develop`) |
| Revised | 2026-12-12, later: the owner-reported PARADOX software evidence (section 6.2), and four design corrections: independent key enrollment (section 6.7); a separate current-approval reference (sections 5.6 and 9.5); vault read-back verification (section 7.5); exact-byte handling and protected trust anchors (sections 5.5 and 6.8) |
| PARADOX signing software (2026-12-12) | **SOFTWARE PREREQUISITES VERIFIED** (owner-reported; section 6.2). **Physical hardware signing is NOT VERIFIED**: no security key has been used, enrolled or bought |
| Executed | **Nothing.** No PARADOX operation, key, signature, approval record, hash, directory, ACL, OneDrive action or deployment artifact was made |
| Tests | *Updated 2026-12-13 (A4-V1; [register section 41](Equity-Intraday-V1-EI7-Decision-Register.md#41-c1-5-design-direction-approval-and-a4-v1-mock-verifier-slice-2026-12-12)):* 32 scenarios **VERIFIED — A4-V1 verifier scope**, 5 **PARTIAL — A4-V1**, 21 **PLANNED** (section 11). Verifier scope means synthetic records and test-only keys in an isolated verifier: no device, custody, host, PARADOX, runbook or D1 part is verified *A4-V2B-1 (2026-12-13):* 64 scenarios: 38 VERIFIED, 7 PARTIAL and 19 PLANNED, all synthetic verifier scope where verified. *A4-V2B-2 (2026-12-13; [register section 45](Equity-Intraday-V1-EI7-Decision-Register.md#45-ic-16-and-ic-17-approved-a4-v2b-2-fail-closed-runbook-integration-2026-12-13)):* 69 scenarios: 45 VERIFIED, 9 PARTIAL and 15 PLANNED. The new ones are runbook integration and static template scope, synthetic, with no host. *A4-V3A (2026-12-20; [register section 46](Equity-Intraday-V1-EI7-Decision-Register.md#46-a4-p4-and-a4-p11-design-directions-conditionally-approved-a4-v3a-signed-authority-verification-2026-12-20)):* 78 scenarios: 54 VERIFIED, 9 PARTIAL and 15 PLANNED. The new ones, A4-T70 to A4-T78, are owner-signed authority-statement verification against TEST-ONLY trust inputs: synthetic, with no production authority |
| D05-R | **DRAFT — NOT AUTHORIZED FOR EXECUTION** |
| D05-X; D1 activation; V1 | **NOT AUTHORIZED** |
| EI7E-D05 | **NOT SATISFIED** |

**Read this first.**
- **This is a recommendation package.** The signing mechanism, the record contract, the verifier design, the custody workflow and the recovery design are all **PROPOSED**. The owner decides them separately (section 15).
- **Labels are local.** The labels used here (`A4-R…` requirements, `A4-T…` scenarios, `A4-P…` pending decisions, `A4-G…` gaps, `HE-…` host evidence, `V…` verification steps) are package labels, not governance identifiers.
- **Governing documents win.** Where this package and the [EI-7 Decision Register](Equity-Intraday-V1-EI7-Decision-Register.md) or the [EI7E-D05 Operational Runbook](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md) disagree, they win.
- **Templates are not rewritten here.** Section 9 states the changes the runbook's PowerShell templates would need. None is made.

## Contents

1. [Scope and authorization boundaries](#1-scope-and-authorization-boundaries)
2. [Approved decisions and pending decisions](#2-approved-decisions-and-pending-decisions)
3. [Existing implementation gap analysis](#3-existing-implementation-gap-analysis)
4. [Trust and threat model](#4-trust-and-threat-model)
5. [Signed record contract](#5-signed-record-contract)
6. [Key isolation and lifecycle design](#6-key-isolation-and-lifecycle-design)
7. [Personal Vault custody workflow](#7-personal-vault-custody-workflow)
8. [Independent recovery and retention](#8-independent-recovery-and-retention)
9. [Exact verifier integration requirements](#9-exact-verifier-integration-requirements)
10. [End-to-end operational workflow](#10-end-to-end-operational-workflow)
11. [Acceptance matrix](#11-acceptance-matrix)
12. [D05-R criterion 6 mapping](#12-d05-r-criterion-6-mapping)
13. [Consolidated C1-4 to C1-10 decisions](#13-consolidated-c1-4-to-c1-10-decisions)
14. [Implementation sequence](#14-implementation-sequence)
15. [Remaining blockers and owner approvals](#15-remaining-blockers-and-owner-approvals)

## 1. Scope and authorization boundaries

**In scope:**
- the custody, signing, verification, recovery and retention of the **A4 sealing approval record** (runbook section 9 and Appendix A4);
- its integration with the existing gates: `Assert-NsA4Inputs`, `Assert-NsApprovedManifest`, MP1 to MP8, MR1 to MR8, and the D1 pre-serve gate (runbook section 15);
- the acceptance evidence that would show these controls work.

**Out of scope:**
- **OD-9 evidence archiving.** The OD-9 off-host archive (register sections 35 and 36; runbook section 27.14) keeps its own scope: encrypted A1 to A7 evidence archives in `Northstar-Equity-OD9-Archives`. This package neither uses that folder for A4 nor places OD-9 archives in the Personal Vault. Section 13 (C1-9) treats OD-9 separately.
- **Database backups.** They stay as recorded (register section 35.5).
- **T1.** The verifier's contract is unchanged. T1 never approves (runbook section 3; F16), and nothing here adds approval semantics to it.
- **Futures.** No Futures resource is read, changed or depended on.

**What this package does not authorize** (register section 40):
- storing any actual A4 approval;
- creating or using any signing key, including test keys on PARADOX;
- deploying or merging any verifier change;
- PARADOX host preparation, D05-R execution, D05-X, the D1 activation or V1.

**Development machine.** No step in this package needs the development machine. Its owner-created `A4-Approvals` folder stays as register section 39.5 records: not the authoritative operational location, with no migration or deletion authorized.

## 2. Approved decisions and pending decisions

**Approved by the owner on 2026-12-12** (register sections 39 and 40):

| # | Approved | Source |
| --- | --- | --- |
| 1 | PARADOX is the operational machine. A4 operations are managed on PARADOX, with no development-machine dependency | Register sections 39.2 and 39.3; section 40.2, item 1 |
| 2 | The independent-approval security requirement, and the eight custody principles | Register section 39.3 |
| 3 | **Conditional** selection of the owner's personal OneDrive **Personal Vault** on PARADOX as the off-host authoritative A4 custody destination | Register section 40.2, item 3 |
| 4 | A4 approvals must be **signed** and **owner-controlled** | Register section 40.2, item 4 |
| 5 | **Independently protected recovery** is mandatory | Register section 40.2, item 5 |
| 6 | Criterion 6's staged A4 and S1 interpretation | Register section 38.2 |

**Owner-reported host facts (2026-12-12).** This package observed neither of them:
- the Personal Vault on PARADOX is available and can be unlocked;
- the OpenSSH software prerequisites are present: **SOFTWARE PREREQUISITES VERIFIED** (section 6.2). Physical hardware signing is **not** verified.

**Not yet approved.** Each item is a recommendation here, decided separately:

| # | Pending decision | Recommended in |
| --- | --- | --- |
| A4-P1 | The signing algorithm and tooling | Section 6.2 |
| A4-P2 | Private-key custody and the lost-key recovery arrangement, including any new hardware | Sections 6.3 and 6.6 |
| A4-P3 | The final verifier architecture, for D05-X and for D1 | Section 9 |
| A4-P4 | The record format, and the off-host bundle and retention procedure. *2026-12-20: design direction approved, conditionally: the merged versioned contract as the proposed V1 baseline, subject to IC-by-IC reconciliation (register section 46)* | Sections 5, 7 and 8 |
| A4-P5 | The final location of the local A4 runtime copy | Section 7.6 |
| A4-P6 | The runtime freshness interpretation: authenticated local copy versus mandatory off-host retrieval. *Decided 2026-12-12: RT-1, with delayed revocation accepted (register section 41)* | Section 9.5 |
| A4-P7 | The Personal Vault placement method (web or local unlock) | Section 7.3 |
| A4-P8 | The independent recovery medium and its encryption | Section 8 |
| A4-P9 | The home of the PowerShell mock test harness | Section 11 |
| A4-P10 | Operational execution of any of it | Section 14 |
| A4-P11 | The publication channel of the authoritative current-approval reference. *2026-12-20: design direction approved, conditionally: an independently authenticated, owner-signed authority statement in `northstar-a4-authority@1` (register section 46). Synthetic implementation: [verifier record, section 15](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#15-a4-v3a-owner-signed-authority-statement-and-trust-verification). No production source is established* | Sections 5.6 and 9.5 |
| A4-P12 | Purchase and independent enrollment of the primary and backup keys, and their trust-anchor publication | Section 6.7 |

## 3. Existing implementation gap analysis

### 3.1 Where A4 values enter today

All runbook items below are **TEMPLATE — NOT EXECUTED**.

| Point | Where | What happens |
| --- | --- | --- |
| Entry | Runbook section 27.2, settings block: `$A4Reference`, `$A4Source`, `$A4ApprovalIdentity`, `$A4ManifestFileName`, `$A4ManifestSha256`, `$A4DatabaseSha256` | **Typed by the executor**, "copied from the owner-signed A4 record". No script reads the record |
| Form check | `Assert-NsA4Inputs` (section 27.3) | Defined and not a placeholder; no `<`, `>` or `\|`; a plain file name; upper-case 64-hex hashes; the two hashes differ |
| In-run stability | `Assert-NsA4Inputs`: `a4-inputs.txt` | Written at the first check of the run; any later difference STOPs |
| Run start | `Start-NsRun -RequiresA4` | Calls `Assert-NsA4Inputs` |
| Every use | `Assert-NsApprovedManifest` | The file is in `$ApprovedManifestDir` with the A4 name, reparse-free and read-only. Its SHA-256 equals `$A4ManifestSha256`, and the database SHA-256 it records equals `$A4DatabaseSha256` |
| Call sites of `Assert-NsApprovedManifest` | MP6; SL1, SL4, SL7 (section 27.6); B2, B4, B5 (27.7); R6, R7, R12 (27.8); drill 0 (D0-1, D0-4); drills 1 to 3 (27.9); MR6 (27.5.4) | As above |
| Source checks | MP4 and MR4 | The accepted S1 `candidate-manifest.json` has the A4 SHA-256 and the A4 database SHA-256 |
| Recovery | MR1 | `$ManifestRecoveryAuthorization` and `$A4RecordConfirmation` are set (references only) |
| Serving | Runbook section 15 (S4) | **NOT IMPLEMENTED.** The staged overlay (northstar-api `deploy/india/compose.equity.staged.yaml`) starts `northstar-equity-api` directly, with no manifest check |

### 3.2 What happens if the values are substituted

- **Consistent substitution passes.** Suppose someone sets the settings values to a different candidate's hashes, and that candidate's capture exists under the evidence root. MP4, MP6 and every later `Assert-NsApprovedManifest` then pass. Nothing ties the values to the owner.
- **The identity is unauthenticated.** `$A4ApprovalIdentity` and `$A4Source` are free text. `$A4RecordConfirmation` (MR1) is a statement, not a check.
- **Some substitutions are caught:** a change during a run (`a4-inputs.txt`), a malformed hash, and a manifest file that disagrees with the typed values.
- **Conclusion.** Checking locally copied A4 values, alone, does **not** establish independent authenticity. It shows consistency with whatever the executor typed (register section 39.6, observation 1).

### 3.3 Implemented versus documented

| Capability | Status | Evidence |
| --- | --- | --- |
| Canonical candidate manifest, and byte equality with an approved manifest (`verify --full`) | **IMPLEMENTED** | northstar-api `src/northstar_api/equity_db_verify/` (`manifest.encode` and `decode`; `verifier.verify_approved`), merged at `3399233` with Linux CI (register section 37.4) |
| Database SHA-256, header, sidecar and schema checks before serving (`verify`) | **IMPLEMENTED in T1**; not wired to any start | As above; runbook section 15 |
| Typed outcomes and exit codes 0 to 13 | **IMPLEMENTED** | `outcomes.py` |
| A4 form, stability and manifest-match checks | **DOCUMENTED** (template; mock-tested 90 of 90, register section 37.9) | Runbook section 27.3 |
| Cryptographic signature of any Northstar record | **MISSING.** No Northstar repository implements signing or signature verification. A search of every repository's `develop` found only `inspect.signature` uses, and northstar-api has no cryptographic dependency (`pyproject.toml`) | — |
| A public-key trust anchor | **MISSING** | — |
| Owner identity bound to the approval | **MISSING** (free text only) | — |
| Supersession, revocation and rollback detection | **MISSING.** Only the "never replace" rule and no-overwrite copies exist (runbook section 27.5.3, "Replacement") | — |
| Custody receipt for an off-host record | **MISSING** | — |
| Independent recovery copy of A4 | **MISSING.** The OD-9 archive's encryption STOPs until a method is approved (runbook section 27.14) | — |
| D1 pre-serve gate | **MISSING** (runbook section 15) | — |

**Reusable components:**
- **T1** stays the database and manifest verifier, unchanged. Its canonical encoding fixes the exact bytes the A4 record hashes.
- **The run library's patterns**: fail-closed STOPs, write-once evidence and the no-overwrite copy.
- **The ADRs' authority pattern**: authorization bound to the exact content, never to an identity alone (ADR-024, section 4, item 3; ADR-023, section 4), and validation before any connection or use (ADR-023, section 6).
- **No existing cryptographic verifier can be reused.** The ADR-022 DQ9 and ADR-024 section 14 trust models are explicitly not cryptographic. This package adds cryptography for the A4 approval only, and does not change those models.

## 4. Trust and threat model

**Assets:**
1. The owner's approval of exactly one S1 candidate.
2. The authoritative record of that approval, and its history.
3. The trust anchor: which public keys speak for the owner.
4. The approved manifest bytes (protected by OD-4).

**Actors and trust:**

| Actor | Trusted for | Not trusted for |
| --- | --- | --- |
| Owner, acting in person | Approving, signing, custody, recovery | — |
| Hardware signing key (recommended, section 6) | Holding the private key; requiring PIN and touch for each signature | Showing *what* it signs: the owner checks that |
| PARADOX deployment scripts (run library, procedure scripts) | Executing reviewed checks | Creating, signing, approving, overwriting or replacing an A4 record; holding owner cloud credentials |
| PARADOX user session and OneDrive sync client | Transport of non-authoritative copies | Independent custody (register section 39.4) |
| Personal Vault (cloud side) | Off-host, owner-authenticated storage of signed bundles | Long-term retention (version history limited), or protection while unlocked on PARADOX |
| Recovery medium (section 8) | Independent, offline copy | Being present during a run |
| The Decision Register (GitHub-hosted, merged by reviewed PR) | Publishing the trusted key fingerprints and their states | — |

**Threats and controls:**

| # | Threat | Control | Residual |
| --- | --- | --- | --- |
| T-1 | A script self-approves (creates and signs a record) | No signing command in any template. The private key is on hardware that needs PIN and touch (section 6) | A "confused touch": the owner touches for a signature a script requested. Mitigation: the owner signs only in a signing session they started, and inspects the record before and after (section 10, step D) |
| T-2 | Substitution of the local record, manifest or values | Signature verified against the anchored key. The record binds the exact candidate (section 5). `Assert-NsA4Inputs` values must equal the verified record | None for authenticity. Rollback: T-3 |
| T-3 | Rollback to an older valid approval, or hiding a revocation. Every older record, receipt and reference stays validly signed, so a signature alone cannot detect this | Hash chain and sequence (section 5.4). A **separate authoritative current-approval reference**, published off PARADOX and typed into each run (sections 5.6 and 9.5). The evidence high-water (V13) | Revocation takes effect on PARADOX at the next run start, when the run's typed reference changes (section 9.5) |
| T-4 | Trust-anchor substitution (a script adds its own key, or swaps an anchor file between check and use) | The full public-key lines, their computed fingerprints, their key types and states, and the anchor file's SHA-256 are published in the Decision Register and copied into A1. Only security-key types are accepted. The verifier uses a per-run, write-once copy of the checked bytes (section 6.8) | An actor who can change both the run library and A1 on PARADOX defeats host-side checks. That is outside the ADR-022 and ADR-024 trust boundary (privileged local modification), and is recorded as a limitation |
| T-5 | Cloud record replaced or deleted | Every record is signed and chained. Bundles are supersets (section 7.4). The recovery medium is independent (section 8) | Detection, not prevention, inside the cloud account |
| T-6 | Exposure while the vault is unlocked on PARADOX | Recommended web placement keeps the local vault locked (section 7.3, method W). The local method has attended-interval conditions | **Not technically preventable** on PARADOX during a local unlock (gap A4-G1) |
| T-7 | Loss of the key, record or account | Two enrolled hardware keys. Vault plus recovery medium. Signatures verify from any copy | Loss of both keys needs a new trust-anchor ceremony (section 6.6) |
| T-8 | Encoding ambiguity (CRLF, BOM, case) | One canonical byte form. Anything else is refused, never normalized (section 5.2) | None |

**Not protected against** (as in ADR-024, section 14): malicious code with full control of PARADOX during the owner's signing session; a compromised owner; physical coercion.

## 5. Signed record contract

### 5.1 Form

| Element | Rule |
| --- | --- |
| Record file | `<approval-id>.a4.txt`: one record per file, never edited after signing |
| Signature | A **detached** OpenSSH signature (SSHSIG), `<approval-id>.a4.txt.sig`, made over the exact file bytes |
| Signature namespace | One namespace per object type, and a signature in one never verifies in another: `northstar-a4-record@1` (records); `northstar-a4-receipt@1` (custody receipts, section 7.5); `northstar-a4-current@1` (current-approval references, section 5.6); `northstar-a4-enroll@1` (enrollment statements, section 6.7) |
| Why not JSON | T1's canonical JSON (sorted keys, compact, ASCII, one LF) suits Python. Windows PowerShell 5.1's `ConvertTo-Json` cannot reproduce it byte for byte. A fixed-order line format is canonical by construction, and both PowerShell and Python check it with one regular expression per line |

### 5.2 Canonical serialization

The signed bytes are the file's exact bytes, and they are valid only if every rule below holds. **Any deviation is refused, never normalized.**
- **Encoding.** ASCII only (0x20 to 0x7E, plus LF). No BOM, no CR, no tab, no NUL.
- **Lines.** Each line is `<key> <value>`: the key matches `^[a-z0-9][a-z0-9-]*$`, then exactly one space, then the value. The value has no leading or trailing space and none of `<`, `>`, `|`. Each line ends in LF, and so does the file, which has no empty lines.
- **Field set.** The first line is the format line. Then exactly the fields of the record type (section 5.3), in that order. No field is missing, extra, repeated or reordered.
- **Size.** At most 8 KiB.
- **Hashes.** SHA-256 as exactly 64 **lower-case** hex characters. This matches T1's manifest (`database.sha256`, `schema.sha256`) and the bytes T1 emits. Upper-case is refused. The runbook's existing upper-case settings values are compared after `ToUpperInvariant()` of the verified value, never the other way round.
- **Times.** UTC as `YYYY-MM-DDTHH:MM:SSZ`. A time is the owner's statement, not a trusted timestamp.
- **Integers.** Decimal, with no sign and no leading zero.
- **No defaults.** Every field is mandatory. Where a field does not apply, its value is the literal `none`, and only for fields that allow it. No field is ever derived when absent.

### 5.3 Fields

**Format line:** `northstar-a4-record 1`. Any other value STOPs as an unsupported version.

**Record type `APPROVAL`**, in order:

| # | Key | Value | Binds |
| --- | --- | --- | --- |
| 1 | `record-type` | `APPROVAL` | — |
| 2 | `approval-id` | `a4-<YYYYMMDD>-<NNN>`, unique and never reused | Approval identifier |
| 3 | `sequence` | Integer ≥ 1. Exactly one more than the previous record of any type | Order |
| 4 | `previous-record-sha256` | The SHA-256 of the previous record's exact bytes, or `none` for sequence 1 only | History |
| 5 | `status` | `APPROVED`: the owner's explicit approval | Approval status |
| 6 | `supersedes` | The `approval-id` this replaces, or `none` | Supersession |
| 7 | `approver-principal` | The owner's signer principal, `northstar-owner` (recommended) | Owner approval identity |
| 8 | `approved-utc` | Time of approval | Approval time |
| 9 | `signing-key-fingerprint` | `SHA256:<base64>`, as `ssh-keygen -l` prints it | Signing-key identifier |
| 10 | `scope` | `SYNTHETIC` | Scope |
| 11 | `content-profile` | `northstar.equity-sealed-journey-profile/1` | Scope |
| 12 | `manifest-format` | `northstar.equity-sealed-database-manifest/1` | Manifest identity |
| 13 | `environment` | `PARADOX` | Environment |
| 14 | `target` | `equity-d05-sealed-synthetic` | Scope |
| 15 | `a1-reference` | The A1 provisioning authorization reference | Provenance |
| 16 | `s1-run-id` | The S1 run's `RUN_ID` | S1 execution provenance; RUN_ID |
| 17 | `s1-capture-path` | `<RUN_ID>/s1-capture/candidate-manifest.json`, relative to the evidence root | Exact candidate identity |
| 18 | `s1-image-id` | `sha256:<64 hex>`, the image identity of CV3 | Provenance |
| 19 | `t1-source-revision` | The 40-hex T1 source revision of CV3 | Provenance |
| 20 | `served-volume` | The served named volume (C1-8 naming) | Database snapshot identity |
| 21 | `served-volume-anchor-sha256` | The SHA-256 of the A2 run's `nv8-anchor.txt` | Database snapshot identity |
| 22 | `manifest-directory` | The OD-4 directory (`$ApprovedManifestDir`) | Manifest location |
| 23 | `manifest-file-name` | The approved file name (C1-6) | Manifest identity |
| 24 | `manifest-sha256` | The SHA-256 of the exact CV5 bytes | Manifest SHA-256 |
| 25 | `database-file-name` | `equity.sqlite3` | Database identity |
| 26 | `database-size-bytes` | The manifest's `database.size_bytes` | Database identity |
| 27 | `database-sha256` | The manifest's `database.sha256` | Database SHA-256 |
| 28 | `schema-sha256` | The manifest's `schema.sha256` | Database identity |

**Record type `REVOCATION`.** Format line as above, then in order:
1. `record-type REVOCATION`;
2. `approval-id`: the revocation record's own identifier;
3. `sequence`;
4. `previous-record-sha256`;
5. `status REVOKED`;
6. `revokes`: the `approval-id` withdrawn, never `none`;
7. `approver-principal`;
8. `approved-utc`;
9. `signing-key-fingerprint`;
10. `reason-reference`: an owner decision reference.

**Consistency rules** (the verifier checks every one):
- **Fields 24 to 28** must equal the manifest's bytes and contents: its SHA-256, and its `database.file_name`, `database.size_bytes`, `database.sha256` and `schema.sha256`.
- **Field 9** must equal the fingerprint that verification reports for the signature.
- **Field 7** must be the principal the signature verified for.
- **No real candidate is approved here.** No example values are given, so that nothing resembling a real record exists.

### 5.4 History, supersession and revocation

- **One chain.** All records, of both types, form one chain by `sequence` and `previous-record-sha256`. A gap, a fork (two records with one sequence) or a broken hash STOPs every use until the owner resolves it.
- **Superseded.** An `APPROVAL` is **superseded** if a later `APPROVAL` in the chain names it in `supersedes`.
- **Revoked.** An `APPROVAL` is **revoked** if a later `REVOCATION` names it.
- **Usable.** An `APPROVAL` is **usable** only if:
  - it is in the chain;
  - it is neither superseded nor revoked;
  - it is the approval named by the **current-approval reference** (section 5.6), whose sequence and SHA-256 equal the values the run was given from the authoritative publication.

  *Corrected 2026-12-12:* the custody receipt no longer decides currency. It shows custody only (section 7.5).
- **Never deleted.** No record is ever edited or deleted. History is kept by appending (section 8.3).

### 5.5 Exact-byte handling

*Added 2026-12-12.* The signed bytes, the hashed bytes, the parsed bytes and the bytes passed to `ssh-keygen` must be **the same bytes, read once**.

| # | Rule |
| --- | --- |
| EB1 | **One read.** The verifier reads each record, receipt, reference, signature and anchor file once, with `[System.IO.File]::ReadAllBytes` (PowerShell) or `Path.read_bytes` (Python), and never re-reads it. `Get-Content`, `ConvertFrom-Json`, text readers and the PowerShell pipeline are never used on signed content: they decode, re-encode or normalize line endings |
| EB2 | **Check bytes, not text.** The canonical rules of section 5.2 are checked on the byte array: every byte is 0x0A or 0x20 to 0x7E, the last byte is 0x0A, and no 0x0A follows another. Only then is the array decoded as ASCII for parsing |
| EB3 | **Same bytes everywhere.** The SHA-256 is computed on that array, and the same array is written to `ssh-keygen`'s standard input (section 9.3). A file changed after the read cannot affect the result: the next use reads it again, and V14 catches the difference |
| EB4 | **Per-run copies.** `ssh-keygen` reads the signature and the allowed-signers file from disk. The verifier therefore writes the bytes it has checked into new, write-once, read-only files in the run's evidence folder, and passes **those** paths. It never passes the runtime-copy paths (section 6.8) |
| EB5 | **Signatures are opaque.** A signature file must be at most 4 KiB, begin with `-----BEGIN SSH SIGNATURE-----` and end with `-----END SSH SIGNATURE-----` and LF. It is otherwise passed unchanged, never re-armoured or re-encoded |
| EB6 | **Composition.** The owner composes records with a reviewed, non-signing draft helper. It writes bytes with `[System.IO.File]::WriteAllBytes`, never with an editor that may add CR or a BOM. Before signing, the owner runs the same canonical checker the verifier uses. A non-canonical file that is signed anyway is still refused (A4-T17) |
| EB7 | **Hash text.** SHA-256 values are written and compared as 64 lower-case hex characters. Only for comparison with an existing upper-case runbook value is a verified value upper-cased, never the reverse (section 5.2) |

### 5.6 Current-approval reference

*Added 2026-12-12* (correction 2). An older approval, receipt or reference stays validly signed for ever, so rollback and hidden revocation cannot be detected from signed objects alone. A **separate, authoritative current-approval reference** therefore states which approval is current.

**The signed object.** A reference file, `<reference-id>.a4c.txt`, under the canonical rules of section 5.2, signed in `northstar-a4-current@1`. Its format line is `northstar-a4-current 1`, then, in order:

| # | Key | Value |
| --- | --- | --- |
| 1 | `reference-id` | `a4c-<YYYYMMDD>-<NNN>` |
| 2 | `reference-sequence` | Integer ≥ 1. Exactly one more than the previous reference |
| 3 | `previous-reference-sha256` | The SHA-256 of the previous reference, or `none` for sequence 1 |
| 4 | `target` | `equity-d05-sealed-synthetic` |
| 5 | `current-approval-id` | The usable `APPROVAL`, or `none` when no approval is current (for example after a revocation without a successor) |
| 6 | `current-record-sha256` | That record's SHA-256, or `none` together with field 5 |
| 7 | `chain-head-sequence` | The record chain's last sequence |
| 8 | `chain-head-record-sha256` | The SHA-256 of that last record |
| 9 | `approver-principal` | `northstar-owner` |
| 10 | `signing-key-fingerprint` | The signing key |
| 11 | `issued-utc` | Time of issue |

**The authoritative publication (A4-P11).**
- **What is published.** Each new reference's `reference-sequence` and SHA-256 are published by the owner in a Decision Register section, merged through a reviewed PR. Its `current-approval-id` and `current-record-sha256` are published with them.
- **Why the Register.** It is independent of both PARADOX and the OneDrive account, append-only in GitHub's history, and already the place where the owner's decisions are authoritative. The Personal Vault holds the signed reference files as custody, inside each bundle.
- **No new service.** Nothing fetches the publication automatically. The owner reads it and types its values into the run's settings (section 9.2).

**When a new reference is issued:**
- with every new `APPROVAL`;
- with every `REVOCATION`;
- when the owner wants to re-confirm the current state (a reference with the same approval and the next sequence).

**Revocation effect.** A revocation is a `REVOCATION` record, plus a new reference whose `current-approval-id` is the successor or `none`, plus its publication. From then on:
- a run given the new reference's values STOPs if PARADOX still holds the old reference (V8);
- a run given the old values STOPs once PARADOX holds the new reference (V8);
- a run's typed values come from the Register at the run's authorization, so the old values may no longer be used after publication (section 9.5).

## 6. Key isolation and lifecycle design

### 6.1 Options evaluated

| # | Option | Enforces "scripts cannot sign"? | Verdict |
| --- | --- | --- | --- |
| K1 | A software key (file or `ssh-agent`) in the PARADOX user profile | No. Any process of that user can use it | **UNSUITABLE** |
| K2 | A non-exportable key in the Windows certificate store or TPM, for the same Windows user (for example a `SignedCms` signature from PowerShell 5.1) | No. Non-exportable stops theft, not use, by any process of that user. A strong-protection prompt is a dialog, not an isolation boundary | **UNSUITABLE** while deployment runs as the owner's user. The PARADOX account model is **UNKNOWN** |
| K3 | As K2, under a separate Windows signing account, with the deployment account unable to act as it | Only if the deployment account is not an administrator and cannot reach that account's keys. Neither fact is known | **CONDITIONAL**; not recommended. It depends on an account model that does not exist, and adds account administration |
| K4 | A passphrase-protected software key on owner-held removable media, attached only to sign | Partly. An ordinary script cannot supply the passphrase. Same-user malware can copy the key while the media is attached and capture the passphrase | **CONDITIONAL FALLBACK** only, with a documented limitation |
| K5 | **A FIDO2 hardware security key, OpenSSH `ed25519-sk` (or `ecdsa-sk`), created with PIN verification required** | **Yes.** The private key never leaves the device. Each signature needs the device present, its PIN and a physical touch. The on-disk key handle is useless without the device | **RECOMMENDED** |
| K6 | A Windows Hello platform authenticator through OpenSSH `ecdsa-sk` | Yes for presence. But the key is bound to PARADOX's TPM: no second copy, and PARADOX's loss loses the key. Support in Windows OpenSSH is not verified | **NOT RECOMMENDED** |
| K7 | GnuPG, or an OpenPGP smartcard | Yes with a card. But it adds a toolchain absent from PARADOX and every Northstar stack | **NOT RECOMMENDED** (complexity) |
| K8 | An Authenticode code-signing certificate (`signtool`, `Set-AuthenticodeSignature`) | No better than K2. It is designed for code files, and `signtool` needs the Windows SDK | **UNSUITABLE** |
| K9 | A cloud KMS or HSM service | Yes, but it adds a service, credentials and a network dependency, and a script holding those credentials could sign | **NOT RECOMMENDED** (a new service) |
| K10 | HMAC with a shared secret | No. The verifier would hold the signing secret | **UNSUITABLE** |

### 6.2 Recommendation (A4-P1): OpenSSH SSHSIG with a FIDO2 key

**Algorithm.** OpenSSH signatures (`ssh-keygen -Y sign` and `-Y verify`) with an `sk-ssh-ed25519@openssh.com` key. `sk-ecdsa-sha2-nistp256@openssh.com` is the fallback, decided **per device** at enrollment if that device does not support EdDSA (section 6.7). Both types are advertised by the PARADOX software (below). Whether a given device supports them is hardware evidence, not yet available.

**Why this one:**
- **No new software.** OpenSSH for Windows is already installed on PARADOX (owner-reported, below), so no Python package and no service is added. Its path is recorded in A1 (`$SshKeygenPath`), never assumed.
- **Verification is software-only.** Verifying needs only the public key, so no runtime path touches a private key.
- **Isolation without an account model.** The PIN and touch requirement isolates signing from the deployment account, even when that is the owner's own Windows user.

**The one new dependency.** Two FIDO2 security keys that support user verification (PIN), and preferably EdDSA. No vendor is selected.
- **Why it is needed.** Without a separate machine or a verified separate account, every software-only option is unsuitable or conditional (K1 to K4).
- **Why two.** The second key is the lost-key recovery path (section 6.6).

**PARADOX software evidence (OWNER-REPORTED, 2026-12-12).** This package did not observe it.

| Fact | Value |
| --- | --- |
| OpenSSH version | `OpenSSH_for_Windows_9.5p2` |
| Installed binaries | `ssh.exe`; `ssh-keygen.exe`; `ssh-sk-helper.exe` (the security-key helper) |
| Security-key types advertised | `sk-ssh-ed25519`; `sk-ecdsa-sha2-nistp256` |
| Status | **SOFTWARE PREREQUISITES VERIFIED.** The software needed for security-key signing is present and advertises both key types |
| Not shown | **Physical hardware signing is NOT VERIFIED.** No device has been bought, attached, enrolled or used. No signature has been made or verified, and no `-Y` command has been reported run |

**Host evidence.** Remaining items are taken under the C1-10 host-preparation authorization, using **TEST** keys only.

| # | Evidence | Status (2026-12-12) |
| --- | --- | --- |
| HE-1 | The PARADOX `ssh-keygen` version, and that `-Y sign`, `-Y verify` and `-Y find-principals` work | Version and binaries: **VERIFIED (owner-reported)**. The `-Y` functions: **PENDING** (functional checks, TEST keys) |
| HE-2 | `ssh-keygen -t ed25519-sk -O verify-required` creates a key with the chosen device through Windows' security-key support (`ssh-sk-helper.exe`). If not, the same with `ecdsa-sk` | Software support for both types: **VERIFIED (owner-reported)**. Creation with a physical device: **NOT VERIFIED** |
| HE-3 | A signature attempt without touch, or without the PIN, produces no signature | **NOT VERIFIED** (needs a device) |
| HE-4 | `-Y verify` refuses a one-byte change, a wrong namespace, a wrong principal and an unlisted key | **PENDING** |
| HE-5 | The exact form of the verification output (stdout or stderr; the "Good … signature for … with … key SHA256:…" line), fixed for the parser as a first-use prerequisite, like the Docker formats of register section 32.8 | **PENDING** |
| HE-6 | Whether this `ssh-keygen` honours the `verify-required` option in an allowed-signers line, and whether `-Y verify` refuses a security-key signature that lacks the user-presence flag. If not, user verification rests on HE-3 alone | **PENDING**: the version is known, but the behaviour is not observed |

The version is recorded, not relied on. The functional checks above are the requirement.

### 6.3 Private-key custody (A4-P2)

| Key | Custody | Use |
| --- | --- | --- |
| **Primary** FIDO2 key | Held by the owner. Attached to PARADOX only for an owner signing session | Signing approvals, revocations and receipts |
| **Backup** FIDO2 key | Stored away from PARADOX, and apart from the recovery medium | Signing only if the primary is lost or revoked |
| Key handle files (`id_…_sk`) | *Corrected 2026-12-12:* one per device, kept apart. The primary's is in the owner's profile on PARADOX. The backup's is with the backup key, never on PARADOX between uses. With resident credentials (section 6.7) either can be regenerated from its device, so neither is a single point of failure. Not secret without the device. Never in a repository | Passed to `ssh-keygen -f` when signing |
| Device PINs | One per device, set independently. Known to the owner only. Never written to PARADOX, a repository, OneDrive or any record | — |

**Enrollment.** Both keys are enrolled **independently** and **at the same time**, before any approval, as section 6.7 sets out. A backup enrolled only after the primary is lost would need a new trust anchor with no existing key to vouch for it.

### 6.4 Signer identity, trust anchor and deployment isolation

**Principal.** `northstar-owner` is the only principal. Each enrolled key is one allowed-signers line:

```text
northstar-owner namespaces="northstar-a4-record@1,northstar-a4-receipt@1,northstar-a4-current@1" <key-type> <base64-public-key>
```

**Publication of the anchor.** *Corrected 2026-12-12:* each key's **full allowed-signers line**, its key type, its computed fingerprint and its state are published in a Decision Register section. That is an owner decision merged through a reviewed PR, and GitHub's hosted history is the off-PARADOX anchor (section 6.8). The states are:
- `ACTIVE`;
- `RETIRED after sequence <n>`;
- `REVOKED`.

**Runtime copy of the anchor.**
- **Inputs.** A1 carries the exact allowed-signers lines and key states, matching that publication. The settings block holds them as `$A4TrustedSignerLines` and `$A4KeyStates`.
- **Checks.** The run library verifies that the runtime allowed-signers file equals those lines exactly, and that each key's fingerprint equals its published state. A difference is an **unauthorized key change** and STOPs. The full protection is in section 6.8.

**Deployment isolation:**
- **No signing command in any procedure template.** A static scenario (A4-T35) checks that no template contains `-Y sign`.
- **No owner credentials.** Deployment scripts never receive the PIN, the OneDrive credentials or the vault.
- **Read-only runtime copy.** The deployment account has read access only to the A4 runtime directory (section 7.6).

**Owner interaction.** Signing is an interactive owner act at a console (section 10, steps C and D). The owner types the command; it is never in a saved script that a procedure calls.

### 6.5 Rotation and revocation

*Note, 2026-12-13.* Revocation and recovery semantics are governed by [register section 43](Equity-Intraday-V1-EI7-Decision-Register.md#43-p4-1-approved-epoch-aware-a4-key-revocation-and-recovery-2026-12-13) (P4-1). They are implemented synthetically in A4-V2B-1, with epochs, prospective revocation boundaries and compromise quarantine ([verifier record, section 13](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#13-a4-v2b-1-epoch-aware-revocation-and-recovery)). The table below is not rewritten.

| Event | Procedure | Verifier effect |
| --- | --- | --- |
| **Planned rotation** | Enroll a new key (`ACTIVE`). Mark the old one `RETIRED after sequence <n>`, where `<n>` is the last sequence it signed. Publish both in a Decision Register section; update A1 | Records signed by the retired key with sequence ≤ `<n>` stay valid. A retired-key record with a higher sequence STOPs. No timestamp is trusted for this |
| **Revocation** (compromise or doubt) | Mark the key `REVOKED` in a Decision Register section; update A1. Every approval it signed is re-approved by an `ACTIVE` key as a new `APPROVAL` that `supersedes` it, after the owner re-reviews the candidate | Any record signed by a revoked key STOPs, whatever its sequence |
| **Unauthorized rotation** | — | A key, line or state not in A1 STOPs (A4-T06) |

### 6.6 Lost-key recovery

| Case | Recovery |
| --- | --- |
| Primary lost; backup available | Revoke the primary (recommended default; `RETIRED` only if the owner is certain it was destroyed). The backup is already enrolled and published (section 6.7), so it signs at once, with no new anchor. Then enroll a new backup independently: its enrollment statement is signed by the new key and by the surviving `ACTIVE` key (section 6.7, step 5). Publish, and re-approve as in section 6.5 |
| Both keys lost | No signature can be made. Enroll two new keys through a new Decision Register trust-anchor section; revoke or retire the old ones. Existing records stay **verifiable** with the retained public keys, but they are usable only as section 6.5 allows. Until then every A4-gated procedure STOPs |
| Key handle file lost | Restore it from the recovery medium. For a resident credential, regenerate it from the device (HE-2) |
| PIN forgotten or device locked | Treat as a lost key |

### 6.7 Independent enrollment of the primary and backup keys

*Added 2026-12-12* (correction 1). **PROPOSED.** Neither the purchase nor the enrollment is approved (A4-P12), and no key exists.

**Independence.** Each key is created on its own device, alone:
- **its own PIN;**
- **its own key generation;**
- **its own handle**, with nothing copied or derived between devices.

FIDO2 private keys cannot be exported, so the two keys are necessarily different. Enrollment still checks that their fingerprints differ.

**Steps** (owner-only, interactive, at a PARADOX console, with no Northstar run open):

| # | Step | Evidence |
| --- | --- | --- |
| 1 | Set the device PIN | — (the PIN is never recorded) |
| 2 | `ssh-keygen -t ed25519-sk -O resident -O verify-required -O application=ssh:northstar-a4 -f <handle>`. If this device refuses EdDSA, the same with `-t ecdsa-sk` (the **per-device fallback**). The dedicated `application` string keeps this credential apart from any other SSH use of the device | The public key; its type |
| 3 | Write an **enrollment statement** (section 5.2 rules). Format line `northstar-a4-enroll 1`, then: `enrollment-id`, `principal northstar-owner`, `key-role PRIMARY` or `BACKUP`, `key-type`, `public-key` (base64 blob), `fingerprint`, `application ssh:northstar-a4`, `user-verification required`, `enrolled-utc`. Sign it with **that** key in `northstar-a4-enroll@1`, which needs its PIN and touch | Statement and signature: **proof of possession**, and the first real HE-2 and HE-3 evidence for that device |
| 4 | Verify each statement against an allowed-signers file holding **only its own** line, then confirm the two fingerprints differ | Verification output |
| 5 | **Later enrollments only** (a replacement): the new key's statement is also signed by an existing `ACTIVE` key, for continuity. If no `ACTIVE` key exists (both lost, section 6.6), the publication in step 6 alone is the anchor, recorded as an explicit **break in continuity** | Both signatures, or the recorded break |
| 6 | **Publish** both keys in one Decision Register section (owner decision; section 6.8, TA1). Both start `ACTIVE`, with roles `PRIMARY` and `BACKUP` | The merged Register section |
| 7 | **Separate storage.** The backup device and its handle leave PARADOX and are kept apart from the primary and from the recovery medium. The statements and their signatures go into the next bundle and onto the recovery medium | The receipt (section 7.5) |

**ECDSA fallback rules:**
- **Per device.** The type is chosen per device and published per key. Mixed types (one `ed25519-sk` key and one `ecdsa-sk` key) are allowed.
- **Security keys only.** A device supporting neither type is unsuitable. A software key type is never enrolled (section 6.8, TA4).
- **Pinned type.** The verifier accepts each key only with its published type.

### 6.8 Protected public-key trust anchors

*Added 2026-12-12* (correction 4). The trust anchor is the set of public keys, and their states, that may speak for the owner. It is protected as follows:

| # | Rule |
| --- | --- |
| TA1 | **Authoritative publication.** A Decision Register section records each key's full allowed-signers line, its type, its computed fingerprint, its role and its state, together with the SHA-256 of the exact runtime allowed-signers file and of the key-states file. A change is a new Register section (rotation, section 6.5) |
| TA2 | **Run inputs.** A1 carries those exact lines, the states and both file SHA-256 values, typed by the owner from the Register (`$A4TrustedSignerLines`, `$A4KeyStates`, `$A4TrustAnchorSha256`, `$A4KeyStatesSha256`; section 9.2) |
| TA3 | **Runtime file.** `allowed_signers` and `key-states.txt` live in `$A4RuntimeDir` (owner write, deployment read; section 7.6). They are never the authority |
| TA4 | **Exact form.** Each line must be exactly `northstar-owner namespaces="northstar-a4-record@1,northstar-a4-receipt@1,northstar-a4-current@1" <type> <blob>`. `<type>` must be `sk-ssh-ed25519@openssh.com` or `sk-ecdsa-sha2-nistp256@openssh.com`, as published for that key. Any other option (for example `cert-authority`, `valid-after`, `valid-before`), any other principal, a duplicate key or a software key type STOPs. The enrollment namespace is never in the runtime file |
| TA5 | **Independent fingerprint.** The verifier computes each fingerprint itself: `SHA256:` plus the unpadded base64 of the SHA-256 of the decoded key blob. It must equal the published fingerprint, and equal `ssh-keygen`'s reported fingerprint for each signature |
| TA6 | **Exact bytes, then a per-run copy.** Both files are read once (EB1). Their SHA-256 values must equal TA2's, and their lines must equal TA2's exactly. The checked bytes are written to write-once, read-only files in the run's evidence folder, and only those are passed to `ssh-keygen` (EB4), so a swap after the check has no effect |
| TA7 | **No other source.** No record, receipt, reference, bundle or vault file can add, re-type or re-state a key. Keys enter only by TA1 |
| TA8 | **Residual.** An actor who can change the run library and A1 together on PARADOX defeats these checks (section 4, T-4) |

## 7. Personal Vault custody workflow

### 7.1 Facts and limits

| Fact | Source | Effect |
| --- | --- | --- |
| The vault is available and can be unlocked on PARADOX | Owner-reported, 2026-12-12 | Selection is conditional (register section 40) |
| A local OneDrive sync folder is not an independent authority | Register section 39.4 | The local vault folder is never the authority, and never read by a verifier |
| Unlocking on PARADOX does not isolate the vault from other local software during the unlocked interval | Owner instruction, 2026-12-12 | Gap A4-G1; method W is recommended (section 7.3) |
| Without a qualifying Microsoft 365 subscription, Personal Vault holds at most **three files**. The account is the personal OneDrive of register section 35.3 (5 GB total), so the limit is assumed to apply | Owner instruction; register section 35.3 | One-file bundles (section 7.4) |
| OneDrive version history covers **30 days** | Owner instruction | Insufficient for retention. Version history is never relied on (section 8) |
| Sync and the recycle bin are not backup or retention | Register section 35.4; runbook section 27.14 | The recovery medium is mandatory (section 8) |

**Unverified behaviour** (host evidence HE-7 to HE-10):
- **HE-7:** whether the three-file count includes the vault's recycle-bin items;
- **HE-8:** the auto-lock interval and the lock state on PARADOX after a web placement;
- **HE-9:** whether a file placed through the web is exposed locally while the local vault is locked;
- **HE-10:** the vault's download path for a receipt check.

### 7.2 Custody principles

- **Owner-placed only.** The owner places records manually and interactively. **No unattended or scripted upload**, and no owner credential or token in any script or configuration.
- **Scripts never write the authority.** Deployment scripts never read from or write to the vault, and no verifier needs it.
- **Signed content only.** The vault holds signed content: the authority is the signature, and the vault is its owner-controlled, off-host custody.

### 7.3 Placement methods (A4-P7)

| Method | Steps | Exposure | Verdict |
| --- | --- | --- | --- |
| **W: web placement** | The owner signs in to OneDrive on the web from PARADOX, unlocks Personal Vault there with its identity verification, uploads the bundle, verifies it (section 7.5), then locks the vault and signs out. **The local vault on PARADOX stays locked** | The browser session only. No local vault folder is exposed to PARADOX processes (HE-9) | **RECOMMENDED** |
| **L: local unlock** | The owner unlocks the local vault on PARADOX, copies the bundle in, waits for sync, then locks it | During the unlocked interval every process of the owner's user, and any administrator, can read, change or delete vault files, and the sync propagates such changes | **CONDITIONAL.** Only while no Northstar run is open (`Start-NsRun` refuses an open run), with the owner present throughout. Needs the owner's explicit acceptance of the residual risk (A4-G1) |

**Lock and close** (both methods):
- **Lock immediately.** The vault is locked straight after placement and verification: "Lock Personal Vault" locally, or locking and signing out on the web.
- **Recorded in the receipt.** The locked state is observed and recorded in the receipt.
- **Never during a run.** No Northstar procedure runs while the vault is unlocked.

### 7.4 Bundle format, identity and the three-file limit

- **One file per bundle.** A bundle is a single ZIP file, `a4-bundle-<NNNNNN>.zip`, with a six-digit generation number that is never reused.
- **Contents.** Flat entries, with no folders, so PowerShell 5.1's `Compress-Archive` path-separator behaviour is avoided:
  - every record and its `.sig`;
  - every current-approval reference and its `.sig` (section 5.6);
  - every earlier custody receipt and its `.sig`;
  - every enrollment statement and its `.sig` (section 6.7);
  - `allowed_signers-history.txt`: every trusted-signer line ever published, with its state.
- **Superset rule.** Bundle *N* contains every entry of bundle *N − 1*, byte-identical, plus the new entries. The owner's receipt check (section 7.5) verifies this before any older bundle leaves the vault.
- **No container signature.** Every entry is individually signed or published, and the signed receipt states the bundle's SHA-256.

**Vault slots** (three at most):

| State | Slot 1 | Slot 2 | Slot 3 |
| --- | --- | --- | --- |
| Steady | Bundle *N* (current) | Bundle *N − 1* (previous) | Empty |
| Transition | Bundle *N* | Bundle *N − 1* | Bundle *N + 1* uploaded |
| After the receipt for *N + 1* is verified, *N − 1* is on the recovery medium, and the owner deletes *N − 1* | *N + 1* | *N* | Empty |

- **Deletion is never automatic.** It is an owner act, by exact name, after the checks above.
- **History is never lost.** Each bundle is a superset, and every bundle is kept on the recovery medium (section 8).
- **If HE-7 shows** that deleted items keep counting against the limit, the transition is blocked until they clear. That is gap A4-G2.

### 7.5 Upload read-back verification and custody receipt

*Corrected 2026-12-12* (correction 3).

**Custody versus authenticity.** These are two separate facts, and **both** are required. Neither implies the other.

| Question | Shown by | What it does not show |
| --- | --- | --- |
| **Authenticity**: did the owner approve exactly these bytes? | Each object's signature, verified against the protected anchor (sections 6.8 and 9.3, V3 to V5) | That an off-host copy exists, survives, or can be retrieved |
| **Custody**: is a byte-identical copy held off-host under the owner's control, and can it be retrieved? | The read-back below, recorded in the receipt | That the content is approved. A perfect read-back of an unsigned or wrongly signed object is still refused at V3 to V5 |

**Read-back procedure** (owner-only, interactive; method W or L):

| # | Step | STOP if |
| --- | --- | --- |
| RB1 | **Before upload.** Record the local bundle's name, size and SHA-256 (EB1), and verify every signature in it and the superset rule against bundle *N − 1*. That is the authenticity check of the content about to be placed | Any signature, chain or superset failure: nothing is uploaded |
| RB2 | **Upload** the bundle under its own name. An existing file of that name is never replaced | The name exists |
| RB3 | **First read-back, from the cloud.** In the same web session, download the bundle from the cloud into a new empty folder: never from the local vault folder, the OneDrive sync cache or the upload source. Its size and SHA-256 must equal RB1's | Any difference, or a download from a non-cloud source |
| RB4 | **Lock** the vault and sign out. Observe the locked state (HE-8) | It cannot be locked |
| RB5 | **Second read-back, from a new session.** Sign in again, unlock, and download into a second new folder. Size and SHA-256 must equal RB1's. This shows the copy persisted beyond the upload session. Lock and sign out again | Any difference |
| RB6 | **Recovery medium** (section 8.2). The read-back from the medium must equal RB1's SHA-256 | Any difference |
| RB7 | **Receipt.** Write and sign the custody receipt below. It is **custody evidence only**. It never names the current approval: that is the current-approval reference (section 5.6) | — |

**Receipt fields** (same canonical rules as section 5.2). Format line `northstar-a4-receipt 1`, then in order:

| # | Key | Value |
| --- | --- | --- |
| 1 | `receipt-id` | `a4r-<YYYYMMDD>-<NNN>` |
| 2 | `receipt-sequence` | One more than the previous receipt |
| 3 | `bundle-file-name` | `a4-bundle-<NNNNNN>.zip` |
| 4 | `bundle-size-bytes` | RB1 |
| 5 | `bundle-sha256` | RB1 |
| 6 | `bundle-chain-head-sequence` | The record chain's last sequence in this bundle |
| 7 | `bundle-chain-head-record-sha256` | That record's SHA-256 |
| 8 | `bundle-reference-sha256` | The SHA-256 of the newest current-approval reference in this bundle |
| 9 | `placement-method` | `W` or `L` |
| 10 | `readback-1-sha256` | RB3; must equal `bundle-sha256` |
| 11 | `readback-2-sha256` | RB5; must equal `bundle-sha256` |
| 12 | `readback-source` | `CLOUD-WEB` (the only accepted value) |
| 13 | `vault-locked-observed-utc` | RB4 |
| 14 | `recovery-medium-sha256` | RB6; must equal `bundle-sha256` |
| 15 | `approver-principal` | `northstar-owner` |
| 16 | `signing-key-fingerprint` | The signing key |
| 17 | `receipt-utc` | Time of the receipt |

**Use of the receipt:**
- **Verification.** The receipt is the custody evidence verification requires (V12). The next bundle includes it.
- **Not authority.** A valid receipt never makes a record usable. A record is usable only through its own signature (authenticity) and the current-approval reference (currency, section 5.6).

### 7.6 PARADOX runtime copy (A4-P5)

- **Recommended location.** `C:\ProgramData\Northstar-Equity\a4-runtime`, a sibling of the OD-4 manifest directory under the intermediate `C:\ProgramData\Northstar-Equity`, whose access is already part of C4 (register section 36.4).
- **Access.** Owner write; the deployment account read-only. Its entry set is a C1-4 item. It must pass `Assert-NsNoReparsePath` and the overlap checks of `Assert-NsManifestDirectory`.
- **Contents:**
  - every chain record, with its signature;
  - the current-approval reference named by the Register publication, with its signature (section 5.6);
  - the current receipt and its signature;
  - `allowed_signers` and `key-states.txt` (section 6.8).
- **Not authoritative.** It is placed by the owner (copied from the verified cloud download) and verified on every use. It is never a source of truth (register section 36.2, decision 4; section 39.3, principle 2).
- **Write-protected from scripts.** No template writes it. Each run records its file inventory and SHA-256 values in evidence (section 9.3, V13).

## 8. Independent recovery and retention

### 8.1 Recovery medium (A4-P8)

| Element | Recommendation |
| --- | --- |
| Medium | One dedicated removable drive, the **A4 recovery medium**. It holds every bundle, every receipt, every current-approval reference, every enrollment statement, the allowed-signers and key-state history, the primary's key handle file, and a copy of each published trust-anchor and reference section. The backup's handle stays with the backup key (section 6.3) |
| Independence | Never attached during a Northstar run. Never synchronized by OneDrive or any other client. Stored physically away from PARADOX. Written only by the owner, manually |
| Encryption | BitLocker To Go, with a password known only to the owner |
| Recovery key | **Printed** on paper and stored apart from the drive. Never saved to the Microsoft account (that is the OneDrive account, so it would not be independent), to PARADOX, to OneDrive or to any repository |
| Fallback | If PARADOX's Windows edition cannot create BitLocker To Go volumes (unknown; register section 36.4, C7), use the encryption method approved for C1-9, with the same key-custody rules |

**Gap A4-G3.** Until one encryption method is available on PARADOX, the recovery copy cannot be made, and the custody arrangement cannot be verified.

### 8.2 Write and verification

After each new bundle and before its receipt is signed, the owner:
1. attaches the medium;
2. copies the bundle there under its own name, with no overwrite;
3. reads it back and computes its SHA-256 (`recovery-medium-sha256`);
4. detaches the medium.

**Every bundle generation is kept**; none is deleted from the medium.

### 8.3 Retention

- **Period.** A4 records are acceptance-critical evidence. They follow OD-9 element 4 (register section 34.3): kept for the life of the image, its backups and its successors, plus 12 months after final retirement.
- **No automatic deletion.** Deleting an A4 record from the recovery medium needs an explicit owner decision by exact identity, and is not proposed.
- **Version history and the recycle bin** are never relied on.

### 8.4 Restoration

| Case | Restore from | Verification |
| --- | --- | --- |
| Lost runtime copy | Cloud download, or the recovery medium | All signatures and the chain. The current-approval reference equals the published values (V8). The restored file set equals the receipt's bundle |
| Cloud bundle lost or replaced | The recovery medium; the owner re-places it as bundle *N + 1*, a superset | Superset rule; a new receipt |
| Recovery medium lost | The vault holds full history in its current bundle | Make a new medium; re-copy and verify every available bundle |
| Restoration drill | Once at host preparation (A4-T40), then at each new bundle until the owner approves otherwise | `recovery-medium-sha256` read back; the decrypted bundle verifies |

## 9. Exact verifier integration requirements

### 9.1 Architecture (A4-P3)

| Stage | Verifier | Why |
| --- | --- | --- |
| **D05-X** (host procedures) | **New run-library functions in PowerShell 5.1**, calling Windows' `ssh-keygen.exe -Y verify` | Every D05-X call site is a run-library template. Changing the pinned helper image (`sha256:9328a76a…7246a25`) would invalidate its H2-P2 S2 provenance check (register section 38.2, criterion 4). No Python is assumed on the PARADOX host |
| **D1** (every E1 start and restart, runbook section 15) | **A new, separate northstar-api package**, `northstar_api.equity_a4_verify`, with a CLI in T1's outcome and exit-code style, run by the D1 verify-then-exec wrapper **before** T1 `verify` | The gate runs inside the container on restarts without the host. T1 stays approval-free (F16), and neither package imports the other |
| D1 signature primitive | **Recommended:** `ssh-keygen -Y verify` from the image's OpenSSH client package (a Dockerfile change), so there is one signature implementation everywhere. **Alternative:** the `cryptography` package with SSHSIG parsing, which is a new dependency and bespoke parsing | A D1 design decision; it does not block D05-R |

**Contract parity.** Both verifiers implement section 5 exactly, and are tested against one shared set of golden vectors (A4-T47).
- **TEST-ONLY keys.** The vectors are made with **TEST-ONLY** security keys, labelled untrusted and never listed in any production allowed-signers file.
- **Hardware needed.** Section 6.8, TA4, accepts security-key types only, so real vectors need a test device. They are made under the C1-10 host-preparation authorization.
- **Until then.** The M-layer harness uses a mocked `ssh-keygen` that replays recorded outputs.

### 9.2 Settings and inputs (runbook section 27.2)

These are proposed additions; none is made. Each is a fail-closed placeholder until A1 or the authoritative publication supplies it.

| Setting | Source | Note |
| --- | --- | --- |
| `$A4RuntimeDir` | A1 (A4-P5) | The runtime copy directory |
| `$A4RecordFileName` | The Register's current-approval publication (`current-approval-id`) | `<approval-id>.a4.txt` |
| `$A4ReceiptFileName` | Owner | `<receipt-id>.a4r.txt` |
| `$A4CurrentReferenceFileName` | The Register publication | `<reference-id>.a4c.txt` |
| `$A4CurrentReferenceSequence`; `$A4CurrentReferenceSha256` | **Typed by the owner from the Register publication** (section 5.6) at the run's authorization | *Corrected 2026-12-12:* the separate current-approval reference. Replaces `$A4ExpectedHeadRecordSha256` |
| `$A4CurrentApprovalId`; `$A4CurrentRecordSha256` | As above | Must equal the reference's fields 5 and 6 |
| `$A4TrustedSignerLines`; `$A4KeyStates`; `$A4TrustAnchorSha256`; `$A4KeyStatesSha256` | A1, typed from the Register's trust-anchor publication | Section 6.8, TA1 and TA2 |
| `$SshKeygenPath` | A1 (HE-1) | Absolute path; no `PATH` lookup |
| Existing `$A4Reference`, `$A4Source`, `$A4ApprovalIdentity`, `$A4ManifestFileName`, `$A4ManifestSha256`, `$A4DatabaseSha256` | Kept | Must equal the verified record: `approval-id`, the vault reference, `approver-principal`, `manifest-file-name`, and the hashes (upper-cased) |

### 9.3 Verification steps

`Assert-NsSignedA4` (new) runs these, in order. Any failure STOPs.

| # | Check | Owner item | STOP reason |
| --- | --- | --- | --- |
| V1 | `$SshKeygenPath`, the runtime directory and every named file exist; no reparse component; the directory passes its approved entry set | 7 | Missing approval; unavailable authority |
| V2 | *Corrected 2026-12-12.* The trust anchor per section 6.8: `allowed_signers` and `key-states.txt` read once; their SHA-256 values equal `$A4TrustAnchorSha256` and `$A4KeyStatesSha256`; their lines equal `$A4TrustedSignerLines` and `$A4KeyStates` exactly; exact line form and security-key types only (TA4); computed fingerprints equal the published ones (TA5); per-run copies written (TA6) | 2, 5 | Missing or untrusted key; unauthorized rotation; anchor substitution |
| V3 | The receipt, and the current-approval reference: bytes pass the canonical rules (EB2). Signatures verify for `northstar-owner` in `northstar-a4-receipt@1` and `northstar-a4-current@1` respectively | 1, 2, 7 | Invalid signature; altered record |
| V4 | Every chain record's bytes pass the canonical rules (section 5.2; EB2) | 1 | Incorrect canonical encoding |
| V5 | Each record's signature verifies for `northstar-owner` in `northstar-a4-record@1`. The reported fingerprint equals both `signing-key-fingerprint` and the computed fingerprint of a published key (TA5) | 2 | Invalid signature; wrong signer |
| V6 | Key states, for every signed object: no `REVOKED` key; a `RETIRED` key only up to its sequence | 5 | Revoked or retired key |
| V7 | The record chain is complete from sequence 1: no gap, no fork, every `previous-record-sha256` correct. The reference's `chain-head-sequence` and `chain-head-record-sha256` equal the chain's last record | 6 | Rollback or substitution |
| V8 | *Corrected 2026-12-12.* **Current approval.** The reference's `reference-sequence` and SHA-256 equal `$A4CurrentReferenceSequence` and `$A4CurrentReferenceSha256`, typed from the authoritative publication. Its `current-approval-id` and `current-record-sha256` equal `$A4CurrentApprovalId` and `$A4CurrentRecordSha256`, and name a record in the chain. `current-approval-id none` STOPs | 5, 6 | Stale or superseded approval; rollback; local copy substitution |
| V9 | The current record is an `APPROVAL` with status `APPROVED`, neither superseded nor revoked in the chain | 1, 5 | Superseded or revoked approval |
| V10 | Exact candidate: `environment`, `target` and `scope` as section 5.3. `s1-run-id`, `served-volume` and `a1-reference` equal the run's settings and A1. `served-volume-anchor-sha256` equals the NV8 anchor file. `manifest-directory` equals `$ApprovedManifestDir` | 3 | Wrong candidate or `RUN_ID` |
| V11 | Hashes: the settings values equal the verified record (upper-cased; EB7). For MP4 and MR4, the accepted capture's SHA-256 and contents equal fields 24 to 28 | 4 | Mismatched hashes; wrong identity |
| V12 | *Corrected 2026-12-12.* **Custody, separately from authenticity.** The receipt's `bundle-chain-head-record-sha256` and `bundle-reference-sha256` equal the chain head and the current reference. `readback-1-sha256`, `readback-2-sha256` and `recovery-medium-sha256` all equal `bundle-sha256`; `readback-source` is `CLOUD-WEB`; the lock was observed. A passing V12 adds no authority (section 7.5) | 7 | Missing custody evidence; invalid recovery state |
| V13 | No rollback: the reference sequence is ≥ the highest `reference-sequence` in any closed run's `a4-verified.txt`. If equal, the reference's SHA-256 is identical | 6 | Rollback |
| V14 | Record once per run: `a4-verified.txt`, written once, with the inventory and SHA-256 of every runtime-copy file and the typed reference values. Each later use re-reads (EB1) and re-hashes the files, and must match | 6 | Substitution during the run |

**Calling `ssh-keygen`** (*revised 2026-12-12*; section 5.5):
- **Same bytes on stdin.** The message reaches `-Y verify` on stdin. The verifier writes the **same byte array** it hashed and checked (EB1 to EB3) to the standard-input base stream of a `System.Diagnostics.Process`. **Never through the PowerShell pipeline**: Windows PowerShell 5.1 re-encodes text sent to native commands, which would change the signed bytes. This is the same lesson as the S1 capture (runbook section 27.5.2).
- **Per-run copies only.** `-s` and `-f` name the per-run, write-once copies of the signature and the allowed-signers file (EB4; TA6), never the runtime-copy files.
- **Fixed arguments.** `-Y verify -f <copy> -I northstar-owner -n <namespace> -s <copy>`, with nothing taken from the record.
- **Output.** Exit code 0 is required, and the output line must match HE-5 exactly. Its fingerprint must equal TA5's.
- **What it never does.** It runs no network call, reads no vault path and uses no private key.

### 9.4 Required changes by repository

Nothing below is implemented or authorized.

| Repository | File or module | Interface | Validation responsibility | Failure disposition | Test location |
| --- | --- | --- | --- | --- | --- |
| northstar-docs | Runbook section 27.2 (settings) | The settings of section 9.2 | Fail-closed placeholders | STOP on unset | PowerShell mock harness (A4-P9) |
| northstar-docs | Runbook section 27.3 (run library) | New: `Read-NsA4Record` (strict parse), `Invoke-NsSshKeygenVerify` (byte-exact stdin), `Assert-NsSignedA4` (V1 to V14). Changed: `Assert-NsA4Inputs` calls `Assert-NsSignedA4` and compares the existing inputs with the verified record | V1 to V14; the existing form checks kept | STOP; `Write-NsFailure` records the V-step; post-run unchanged | As above |
| northstar-docs | Runbook section 27.3, `Start-NsRun -RequiresA4`; `Assert-NsApprovedManifest` | Unchanged signatures; they now reach V1 to V14 through `Assert-NsA4Inputs` | Every MP8 call site | As existing | As above |
| northstar-docs | Runbook section 27.5.3 (MP1, MP2, MP4, MP7) | MP1: the verified current approval (V8, V9). MP2: the record names the directory, and the receipt names the custody. MP4: V11 against the capture. MP7: met by the receipt and the recovery medium (V12) | As listed | As existing STOP cells | As above |
| northstar-docs | Runbook section 27.5.4 (MR1, MR2, MR4) | MR1: `$A4RecordConfirmation` becomes the verified current-approval reference and receipt, typed from the publication and re-checked by V1 to V14. MR2: the original MP run's `a4-verified.txt` must equal this run's | As listed | STOP; no recovery without a verified record | As above |
| northstar-docs | Runbook section 19 | New rows: A4 record missing or invalid; untrusted key; rollback; custody evidence missing. Each STOPs with the owner as recovery authority, and no automatic fallback | — | STOP | — |
| northstar-docs | Runbook Appendix A1 and A4 | A1: trusted signer lines, key states, runtime directory, `ssh-keygen` path. A4: replaced by the signed record contract (section 5), with its receipt reference | — | — | — |
| northstar-docs | Runbook, new owner-procedure section | Draft, sign, place, receipt and recovery-medium steps (section 10). **Owner-run, never pasted into a procedure script** | — | — | Host evidence (A4-T35 to A4-T43) |
| northstar-api | New `src/northstar_api/equity_a4_verify/` (D1) | `northstar-equity-a4-verify verify --record PATH --signature PATH --reference PATH --reference-signature PATH --receipt PATH --receipt-signature PATH --allowed-signers PATH --key-states PATH --manifest PATH`, plus the expected reference sequence and SHA-256 and the anchor SHA-256 values from the D1 configuration; typed outcomes; exit 0 only on success | Section 5 contract, including section 5.5's exact-byte rules; V2 to V12, and V13 against the D1-configured reference | Non-zero exit keeps E1 stopped. Restart-loop handling is OD-6 (D1) | `tests/test_ei7e_d05_a4_signed_approval.py`, with shared vectors |
| northstar-api | `deploy/Dockerfile.api`; `deploy/india/compose.equity.staged.yaml` (D1) | OpenSSH client in the E1 image (if recommended). Read-only mounts of the runtime copy. A wrapper: A4 verify, then T1 `verify`, then exec E1 | Every start and restart (Z4) | No E1 on any refusal | `tests/test_ei7e_d1a_india_equity_gateway.py` (static), extended |
| northstar-api | `src/northstar_api/equity_db_verify/` (T1) | **No change** | — | — | Existing tests unchanged |
| northstar-core, northstar-application, northstar-infrastructure, northstar-web | — | **No change** | — | — | — |

### 9.5 Runtime freshness: the decision (A4-P6)

**The question.** Principle 6 (register section 39.3) requires verification "against the independent A4 authority". Is an authenticated, signed local copy acceptable at runtime, or must each use retrieve the record off-host?

| Interpretation | What it gives | What it costs | Verdict |
| --- | --- | --- | --- |
| **RT-1: authenticated local copy, with a separate authoritative current-approval reference** (*corrected 2026-12-12*). Every use verifies signatures against the protected anchor (V1 to V14). **Currency** comes from the signed reference (section 5.6). Its sequence and SHA-256 are published off PARADOX in the Decision Register and typed into each run at its authorization (V8), with the evidence high-water (V13) as a second, local control | Authenticity is the same as off-host retrieval: the signature, not the transport, proves the owner approved these bytes. **Rollback is closed**: an older valid reference, record or receipt fails V8 against the typed values, whatever is in the runtime copy. No credentials on PARADOX | **Revocation latency.** A revocation binds PARADOX from the first run whose typed reference values are taken after its publication. A run already open keeps its start-time values, so the revocation procedure also STOPs any open run, and no new run is authorized with the old values. D1 restarts bind once the D1 configuration carries the new reference (D1 design) | **RECOMMENDED** |
| RT-2: mandatory automated off-host retrieval per use | Freshest | The verifier would need owner cloud credentials or an unlocked vault. That contradicts the owner's prohibitions and register section 39.4. D1 restarts have no owner present | **UNSUITABLE** |
| RT-3: mandatory manual off-host retrieval per use | Freshest, without credentials | The owner would retrieve before each of SL1, SL4, SL7, B2, B4, B5, R6, R7, R12 and every drill, and before every D1 restart. That is impractical, and impossible for unattended restarts | **NOT RECOMMENDED** |

**Not chosen silently.** Under RT-1, three things have three separate sources:

| Question | Source |
| --- | --- |
| **Authenticity** | The owner's signature, verified against keys anchored in the Decision Register |
| **Currency** | The signed current-approval reference, whose values are published in the Decision Register (A4-P11) |
| **Custody** | The Personal Vault, with the receipt as evidence of its state |

This is weaker than RT-2 only in revocation freshness within an open run. The owner must decide it explicitly (A4-P6), together with the publication channel (A4-P11).

**Alternative channel (not recommended).** The reference values could come only from the Personal Vault, read back by the owner at each run's authorization. That avoids a Register merge per approval. But currency would then sit in the same OneDrive account as custody, so one account compromise could hide a revocation.

## 10. End-to-end operational workflow

**Not permitted now.** Every step below is **NOT PERMITTED** today. The "Authorization" column says what each needs. No step creates an owner approval automatically: drafting is optional, and an unsigned draft has no effect.

**Prerequisite.** Both keys are enrolled independently and published before step A (section 6.7). That enrollment is not approved (A4-P12).

| Step | Actor | Action | Authorization |
| --- | --- | --- | --- |
| **A** | Executor | An authorized S1 completes: CV1 to CV9 pass, the capture is read-only, and A3 is recorded **CANDIDATE — NOT APPROVED** | D05-X (A1) |
| **B** | Owner, at the console | **Independent presentation.** The owner computes, by hand, the SHA-256 of `candidate-manifest.json` (`Get-FileHash`), and reads its `database.sha256`, `size_bytes` and `schema.sha256`. These are compared with `cv5-candidate-sha256.txt`, A3 and the CV6 and CV7 evidence. Any difference ends the attempt (CV9). *Limitation:* the recomputation runs on PARADOX, so it is independent of the scripts but not of the host | D05-X |
| **C** | Owner | **Express approval.** The owner composes the `APPROVAL` record (section 5.3), by hand or from an optional unsigned draft (a reviewed draft helper may fill the fields from evidence, but never signs). The owner checks every field against step B | D05-X; the owner's D-1 and D-2 (register section 37.7) |
| **D** | Owner, with the hardware key | **Sign.** First run the canonical checker on the record (EB6). Then `ssh-keygen -Y sign -f <key-handle> -n northstar-a4-record@1 <approval-id>.a4.txt`, entering the PIN and touching the key. Then `-Y verify` of the result, and a re-read of the record on screen. *Revised 2026-12-12:* compose and sign the new current-approval reference the same way (section 5.6; `northstar-a4-current@1`) | D05-X; owner only |
| **E** | Owner | **Off-host custody.** Build bundle *N + 1* (section 7.4), check it (RB1), and place it by method W (or L, if approved). Then the two cloud read-backs and the lock (RB2 to RB5). The read-backs show **custody**, not authenticity (section 7.5) | D05-X; the conditions of register section 40.3 met |
| **F** | Owner | **Recovery copy.** Write and read back the bundle on the recovery medium (section 8.2; RB6), then detach it. Write and sign the custody receipt (RB7) | D05-X |
| **G** | Owner | **Publish and reference.** *Revised 2026-12-12:* publish the new reference's sequence and SHA-256, its current approval and that record's SHA-256, in a Decision Register section (A4-P11). Copy the chain records, the reference, the receipt, `allowed_signers` and `key-states.txt` from the verified cloud read-back into `$A4RuntimeDir`. Type the current-reference values from the **merged publication**, and set the existing A4 settings from the verified record | D05-X; the publication merged |
| **H** | Run library | **Authenticate.** `Start-NsRun -Procedure 'mp' -RequiresA4` → `Assert-NsA4Inputs` → `Assert-NsSignedA4` (V1 to V14) | D05-X; the templates amended and owner-reviewed (section 14) |
| **I** | Run library | **Exact match.** MP4 (V11) against the accepted capture; MP3 directory gates | As H |
| **J** | Run library | **Proceed only if every gate passes.** MP5 to MP8, then SL1 and later stages, each through `Assert-NsApprovedManifest` (V1 to V14 again) | As H; then each stage's own gates. Drill 0, SL6 to SL8 and the D1 and V1 write-refusal evidence stay mandatory |

**Permitted now:** reading and reviewing this package. Nothing operational.

## 11. Acceptance matrix

**Layers:**
- **M:** the PowerShell mock harness, in the style of register section 37.9. Its home is decision A4-P9.
- **S:** static checks of template text.
- **P:** Python unit tests (northstar-api; at D1).
- **H:** PARADOX host evidence under the C1-10 host-preparation authorization, with **TEST keys and synthetic records only**.
- **X:** D05-X runtime.
- **D:** D1 runtime.

**Owning repository:** northstar-docs (runbook) for M, S, H and X; northstar-api for P and D. **Every scenario's status was PLANNED.**

*Status update, 2026-12-13 ([A4-V1 verifier](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#9-coverage-of-a4-t01-to-a4-t58); register section 41).* The status column now reflects the A4-V1 slice:
- **VERIFIED — A4-V1 verifier scope:** the scenario's verifier behaviour is demonstrated by the A4-V1 tests, with synthetic records and test-only keys. Its runbook integration, host and runtime parts are **not** verified.
- **PARTIAL — A4-V1:** part of the scenario is demonstrated; the rest stays PLANNED.
- **Mapping.** The test-to-scenario mapping is in the verifier record, section 9.
- **Counts.** 32 VERIFIED — A4-V1 verifier scope, 5 PARTIAL — A4-V1, 21 PLANNED. No scenario is added or removed.

*Status labels added 2026-12-13 (A4-V2B-2; [verifier record, section 14](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#14-a4-v2b-2-fail-closed-runbook-integration)):*
- **VERIFIED — A4-V2B-2 integration scope** means **synthetic integration acceptance only**. The runbook's own PowerShell blocks run in fresh PowerShell 5.1 processes against disposable fixtures:
  - Docker is mocked to refuse every call except inventory listing; ACL preparation and the Futures snapshot are mocked.
  - A result that only a future production authority could give comes from a **harness-only double** of the production preflight.
  - It is **not** production, PARADOX, host, hardware or custody acceptance. Where a scenario's verified path depends on the double, the production part stays PLANNED.
- **VERIFIED — A4-V2B-2 static template scope:** shown by static checks of the template text: code identity and scans.

*Status label added 2026-12-20 (A4-V3A; [verifier record, section 15](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#15-a4-v3a-owner-signed-authority-statement-and-trust-verification)):*
- **VERIFIED — A4-V3A verifier scope** means synthetic owner-signed authority statements, signed with TEST-ONLY software keys and verified against TEST-ONLY-SIMULATED trust anchors, current evidence and high-waters.
- It is **not** production authority, trust-anchor custody, host, hardware or Personal Vault acceptance. No production source for any of those inputs exists.

| ID | Scenario | Requirement | Layer | Preconditions | Expected result | Required evidence | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A4-T01 | Valid signed approval | V1–V14 | M | TEST key; canonical record, receipt and chain; matching capture | Passes; `a4-verified.txt` written once | Harness log; evidence files | VERIFIED — A4-V1 verifier scope |
| A4-T02 | One byte of the signed payload changed | V5 | M | As T01, one byte changed after signing | STOP: invalid signature | Failure record, V5 | VERIFIED — A4-V1 verifier scope |
| A4-T03 | Signature by an unlisted key (wrong signer) | V2, V5 | M | Signed by a second TEST key not in `allowed_signers` | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T04 | Wrong principal or namespace (record signed as a receipt) | V5 | M | Signed in `northstar-a4-receipt@1` | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T05 | Trust anchor missing | V1, V2 | M | `allowed_signers` absent, or `$A4TrustedSignerLines` unset | STOP before any Docker call | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T06 | Unauthorized key added to `allowed_signers` | V2 | M | An extra line not in A1 | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T07 | Incorrect manifest hash | V11 | M | Record `manifest-sha256` ≠ the capture | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T08 | Incorrect database hash | V11 | M | Record `database-sha256` ≠ the manifest's | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T09 | Settings values differ from the verified record | V11 | M | `$A4ManifestSha256` typed differently | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T10 | Wrong candidate or `RUN_ID` | V10 | M | `s1-run-id` or `served-volume` ≠ the run | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T11 | Wrong manifest directory or file name | V10; MP3 | M | Record names another directory or name | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T12 | Missing approval record or signature | V1 | M | Either file absent | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T13 | Superseded approval presented | V9 | M | A later `APPROVAL` supersedes the presented approval | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T14 | Revoked approval | V8, V9 | M | A later `REVOCATION` names it. *Refined 2026-12-12:* both with the old reference still typed, and with the new reference typed | STOP in both cases | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T15 | Rollback: an older valid record, reference and receipt | V8, V13 | M | *Refined 2026-12-12:* (a) the runtime copy rolled back while the run's typed reference values are the published ones; (b) a closed run recorded a higher `reference-sequence` | STOP: (a) at V8; (b) at V13 | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T16 | Chain gap, fork or broken `previous-record-sha256` | V7 | M | Each variant | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T17 | Non-canonical encoding: CRLF; BOM; trailing space; tab | V4 | M | Each variant, correctly signed over the deviant bytes | STOP (refused, not normalized) | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T18 | Upper-case hex in the record | V4 | M | As T17 | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T19 | Missing, extra, repeated or reordered field; unknown version | V4 | M | Each variant, signed | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T20 | Status other than `APPROVED`, or a `REVOCATION` named as the current approval | V9 | M | Signed | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T21 | Local copy substituted mid-run | V14 | M | A runtime file changed after `a4-verified.txt` | STOP at the next use | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T22 | Local copy substituted with another valid record that is not the current approval | V8 | M | *Refined 2026-12-12:* a validly signed record ≠ `$A4CurrentRecordSha256` | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T23 | Revoked key | V6 | M | The signing fingerprint is `REVOKED` | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T24 | Retired key beyond its sequence | V6 | M | `RETIRED after sequence n`; record n + 1 | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T25 | Key rotation, valid | V2, V6 | M, H | New key `ACTIVE`, old `RETIRED` at its last sequence | Old approvals pass; new ones by the new key pass | Harness log; host log | PARTIAL — A4-V1 |
| A4-T26 | Key revocation end to end | Section 6.5 | H, M | A TEST key revoked; its approval re-approved by another | Old STOP; new pass | Host log | PARTIAL — A4-V2B-1 |
| A4-T27 | Custody evidence missing or inconsistent in the receipt | V12 | M | *Refined 2026-12-12:* `readback-1-sha256`, `readback-2-sha256` or `recovery-medium-sha256` ≠ `bundle-sha256`; `readback-source` other than `CLOUD-WEB`; the bundle summary ≠ the chain head or reference; a field absent | STOP | Failure record | PLANNED |
| A4-T28 | `ssh-keygen` absent, or unexpected output | V1; section 9.3 | M | Mock missing; mock output differs | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T29 | Message passed byte-exact | Section 9.3 | M | A record whose bytes a pipeline would change | Passes only through the base-stream path | Harness log | VERIFIED — A4-V1 verifier scope |
| A4-T30 | Restart and repeated verification | V14; Z4 | M, D | Two runs; every MP8 call site; D1 restart | Same result each time; nothing written after the first record | Harness log; D1 log | PARTIAL — A4-V1 |
| A4-T31 | MP1 to MP8 integration | Section 9.4 | M | Verified head; empty OD-4 directory | Manifest placed read-only; MP6 passes | Harness log | PARTIAL — A4-V2B-2 |
| A4-T32 | MR1 to MR8 integration: route 18 with a verified record; MR with an invalid record | Section 9.4 | M | As MR fixtures (register section 37.9) | Route 18 re-places identical bytes; an invalid record STOPs before any run folder or Docker call | Harness log | PARTIAL — A4-V2B-2 |
| A4-T33 | Existing D05-R STOP behaviour preserved | Runbook sections 5 and 27 | M | The 90 existing cases (register section 37.9) | All pass; code identity of unchanged functions | Harness log | PLANNED |
| A4-T34 | Drill 0, SL6 to SL8 unchanged | Register section 38.2 | S, M | Amended templates | Byte-identical, apart from `Assert-NsApprovedManifest`'s added verification | Code-identity check | VERIFIED — A4-V2B-2 static template scope |
| A4-T35 | Deployment script attempts self-approval | Section 6.4 | S, H | Static: no template contains `-Y sign`. Host: a script invokes `-Y sign` with a TEST sk key and nobody touches it | No signature produced; the static scan is clean | Scan output; host log | PARTIAL — A4-V1 |
| A4-T36 | Unauthorized signing-key access | HE-3 | H | The key handle copied, device absent; and device present without the PIN | No signature | Host log | PLANNED |
| A4-T37 | Vault locked or unavailable | Sections 7.3 and 9.5 | H, S | Vault locked | The owner cannot make a receipt, so G cannot complete. The verifier never accesses the vault (static) | Host observation; scan | PLANNED |
| A4-T38 | Cloud record replaced | Section 7.5 | H | A TEST bundle replaced in the vault by an altered or older one | Receipt check fails (hash, superset or signature) | Host log | PLANNED |
| A4-T39 | Lost approval recovery | Section 8.4 | H | TEST runtime copy deleted | Restored from the cloud and from the medium; V1 to V14 pass | Host log | PLANNED |
| A4-T40 | Encrypted recovery-copy restoration | Section 8 | H | TEST bundle on an encrypted medium | Unlocks; read-back SHA-256 equal; verifies | Host log | PLANNED |
| A4-T41 | Lost primary key | Sections 6.6 and 6.7 | H, M | TEST primary unavailable; TEST backup already enrolled and published independently | *Refined 2026-12-12:* the backup signs at once with no new anchor; revocation as T26; a replacement backup's enrollment is signed by it and by the surviving key | Host log | PARTIAL — A4-V2B-1 |
| A4-T42 | Three-file limit and bundle transition | Section 7.4; HE-7 | H | TEST bundles 1 to 3 | At most three files at any time; superset verified; no history lost | Host observation | PLANNED |
| A4-T43 | Web placement leaves the local vault locked | HE-9 | H | Method W | No local exposure of the placed file | Host observation | PLANNED |
| A4-T44 | Independent presentation of the candidate | Section 10, B | X | Authorized S1 | The owner's hand-computed values equal CV5 and A3 | A4 review evidence | PLANNED |
| A4-T45 | Actual A4 and placement | Section 10, C to J | X | D05-X authorized | MP1 to MP8 pass with the signed current approval | A4; MP run | PLANNED |
| A4-T46 | D1 gate refuses an invalid A4 before T1 and E1 | Section 9.1 | D | D1 authorized | E1 does not start; result line kept | D1 evidence | PLANNED |
| A4-T47 | Python and PowerShell verifiers agree on the shared vectors | Section 9.1 | P, M | Vectors from a TEST-only key | Identical accept and refuse results for every vector | Both test logs | PLANNED |
| A4-T48 | No private key, credential or vault path in any verifier | A4-R12 | S | Amended templates and package | Scan clean | Scan output | VERIFIED — A4-V1 verifier scope |
| A4-T49 | No development-machine dependency | Register section 39.3, principle 8 | S | Amended runbook | No step names the development machine | Scan output | VERIFIED — A4-V2B-2 static template scope |
| A4-T50 | Independent enrollment and proof of possession | Section 6.7 | H | Two TEST devices, each with its own PIN | Each statement verifies only with its own key; the fingerprints differ; a duplicate fingerprint stops enrollment | Host log; statements | PLANNED |
| A4-T51 | ECDSA fallback per device, and type pinning | Sections 6.7 and 6.8 (TA4) | H, M | A TEST `ecdsa-sk` key published as `ecdsa-sk` | Verifies. The same key listed with another type STOPs | Host log; harness log | PARTIAL — A4-V1 |
| A4-T52 | Software key type in the anchor | Section 6.8 (TA4) | M | An `ssh-ed25519` line present in both A1 and `allowed_signers` | STOP: never accepted, even if listed | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T53 | Stale or premature current-approval reference | Sections 5.6 and 9.3 (V8) | M | (a) An older valid reference in the runtime copy, the newer one typed; (b) the newer one in the runtime copy, an older one typed | STOP in both cases | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T54 | Revocation through the reference, end to end | Section 5.6 | M, H | `REVOCATION` plus a reference with `current-approval-id none`, published | STOP at V8 for every new run; the revocation procedure stops an open run | Harness log; host log | PARTIAL — A4-V1 |
| A4-T55 | Read-back failures, and custody kept separate from authenticity | Section 7.5 | H, M | (a) RB3 or RB5 differs; (b) a read-back from the sync cache; (c) a perfect read-back of a wrongly signed bundle | (a) and (b) no receipt, and V12 STOPs; (c) V3 to V5 STOP whatever V12 shows | Host log; failure records | PLANNED |
| A4-T56 | Anchor or signature swapped between check and use | Sections 5.5 (EB4) and 6.8 (TA6) | M | The runtime `allowed_signers` or `.sig` replaced after V2 and before `ssh-keygen` runs | No effect on that verification (per-run copies); the next use STOPs at V14 | Harness log | VERIFIED — A4-V1 verifier scope |
| A4-T57 | Trust-anchor form and fingerprint mismatch | Section 6.8 (TA1 to TA5) | M | A computed fingerprint ≠ the published one; an extra option (`cert-authority`, `valid-before`); an anchor SHA-256 ≠ A1's | STOP | Failure record | VERIFIED — A4-V1 verifier scope |
| A4-T58 | Single exact-byte read | Section 5.5 (EB1 to EB3) | S, M | Static: no `Get-Content`, `ConvertFrom-Json` or pipeline use on signed content. Harness: a signed file containing 0x0D, or a non-ASCII byte | Scan clean; the file is refused at EB2, never normalized | Scan output; harness log | VERIFIED — A4-V1 verifier scope |
| A4-T59 | Historical validity is not current authorization | Register section 43, rules 1, 2 and 5 | M | A retired or prospectively revoked key's earlier approval, superseded by an approval of an ACTIVE key | The earlier record is AUDITABLE history and not current; an approval signed by a revoked key cannot remain current | RecordAudit lines; harness log | VERIFIED — A4-V2B-1 verifier scope |
| A4-T60 | Compromise quarantine | Register section 43, rule 3 | M | A COMPROMISED key, with or without an authenticated boundary | Records at or after the boundary are QUARANTINED. While the compromised key's epoch is current nothing is authorized (`AUTHORITY_QUARANTINED`), and a quarantined approval is never current | Failure records; RecordAudit | VERIFIED — A4-V2B-1 verifier scope |
| A4-T61 | Recovery through an independently authenticated new epoch | Register section 43, rules 3 to 5 | M | Format-2 key states, authenticated by the (TEST-MOCK) authority, open epoch 2 at an EPOCH-TRANSITION signed by a new-epoch key; the candidate is re-approved in epoch 2 | `VERIFIED_TEST_ONLY` for COMPROMISE, LOSS, REVOCATION and ROTATION; cause preconditions enforced | Harness log | VERIFIED — A4-V2B-1 verifier scope |
| A4-T62 | A self-authorized or unauthenticated epoch is refused | Register section 43, rules 4, 6 and 8 | M | An epoch declared without the authority; a wrong or self-made transition; a transition signed by an earlier-epoch, unlisted or tampered key; version-1 states with a transition; untrusted recovery evidence | `TRUST_ANCHOR_INVALID`, `EPOCH_TRANSITION_UNAUTHORIZED`, `EPOCH_TRANSITION_INVALID`, `KEY_EPOCH_MISMATCH`, `SIGNATURE_INVALID` or `AUTHORITY_INVALID` | Failure records | VERIFIED — A4-V2B-1 verifier scope |
| A4-T63 | Epoch rollback refused; high-water continuity across epochs | Register section 43, rules 7 and 8 | M | A sequence reset; a non-advancing revision; malformed epochs; a lower epoch; a lower revision; replaced key states at the same revision; a reference-sequence reset; a missing epoch-aware high-water | `ROLLBACK_DETECTED`, `TRUST_ANCHOR_INVALID` or `INPUT_INVALID`; continuity across recovery passes | Failure records; harness log | VERIFIED — A4-V2B-1 verifier scope |
| A4-T64 | An old approval is never current after supersession or an epoch change | Register section 43, rule 5 | M | An epoch-1 approval named current after recovery or rotation; a superseded approval | `APPROVAL_NOT_CURRENT` | Failure records | VERIFIED — A4-V2B-1 verifier scope |
| A4-T65 | Every A4 procedure STOPs at the runbook gate without a production authority | A4-R20 | M | Composed MP, MR, SL and drill 0 scripts; production preflight; disposable fixtures | *T32 correction:* STOP `PRODUCTION_AUTHORITY_UNAVAILABLE` at `h0-a4`, before any run folder or Docker call; nothing in the fixture changed; a run that did record a failure is still recovered | Console STOP; Docker log; snapshots; post-run | VERIFIED — A4-V2B-2 integration scope |
| A4-T66 | Re-verification before every manifest use | A4-R20; V14 | M | Synthetic: composed MP and SL scripts, disposable fixtures, the harness-only double of the production preflight | The gate runs at run start, MP6, SL1 and the SL4 mount; each later use passes the first inventory | Gate log; evidence files | VERIFIED — A4-V2B-2 integration scope |
| A4-T67 | The gate accepts only a production VERIFIED result | A4-R20 | M, S | Test-only, NOT_AUTHORIZED and wrong-provenance results; each gate condition alone; environment variables set | STOP in every case; no test-only entrypoint, signing call or environment read in the run library | Failure records; scan output | VERIFIED — A4-V2B-2 integration scope |
| A4-T68 | `a4-verified.txt` is factual evidence, never written on failure | A4-R20 | M | Synthetic: composed MP and SL scripts, disposable fixtures; a passing use under the harness-only double of the production preflight, then an input changed between uses | First use: `a4-verified.txt` with provenance and inventory; later uses `a4-use-<n>.txt`; a failed use writes nothing | Evidence files | VERIFIED — A4-V2B-2 integration scope |
| A4-T69 | Procedures that do not require A4 are not gated | A4-R20 | M | A non-A4 procedure with the A4 settings left unset | Completes; no preflight call; no `a4-inputs.txt` | Post-run; gate log | VERIFIED — A4-V2B-2 integration scope |
| A4-T70 | Valid owner-signed authority statement against an independent trust anchor | A4-R21 | M | A TEST-ONLY anchor, current evidence and high-water; a genesis statement, and a chain from an earlier run's high-water | `AUTHORITY_VERIFIED_TEST_ONLY`; never `Authorized`; the 24 preflight values; a proposed high-water, never written | Harness log | VERIFIED — A4-V3A verifier scope |
| A4-T71 | Statement authenticity and exact bytes | A4-R21 | M | An altered payload or signature; the record, current or receipt namespace; another principal or signer; unsigned; CRLF, trailing space, tab, BOM or no final LF; repeated, reordered, missing or extra fields; another version; a failing or unexpected `ssh-keygen` | `AUTHORITY_INVALID` or `AUTHORITY_UNAVAILABLE`, refused and never normalized. A BOM console encoding still verifies byte-exact | Failure records; harness log | VERIFIED — A4-V3A verifier scope |
| A4-T72 | The trust anchor is independent and exact | A4-R21 | M | A record key the statement binds; an untrusted key; an anchor from the candidate, the statement, settings, a writable file, Git or OneDrive; extra options, duplicates, unknown states, a type downgrade, `ssh-rsa`; untrusted evidence | `AUTHORITY_UNTRUSTED` | Failure records | VERIFIED — A4-V3A verifier scope |
| A4-T73 | A valid signature is not currency | A4-R21 | M | An older, newer or equal-revision conflicting statement; a replay with a later `issued-utc`; a lowered high-water or evidence; a re-signed statement within a run | `AUTHORITY_STALE`, or `SUBSTITUTION_DETECTED` at the next use; no timestamp is used | Failure records | VERIFIED — A4-V3A verifier scope |
| A4-T74 | Statement chain integrity | A4-R21 | M | `none` at revision 2; a chain that misses the high-water or revision 1; a wrong link; a gap; a reversed order | `CHAIN_INVALID` or `SCHEMA_INVALID` | Failure records | VERIFIED — A4-V3A verifier scope |
| A4-T75 | Exact bindings and explicit status | A4-R21 | M | Another A1, RUN_ID, database, approval, reference, record allowed_signers or key states; version-1 or other-revision key states; other verifier or preflight modules; `WITHDRAWN`; another or inconsistent status | `BINDING_MISMATCH`, `PROVENANCE_MISMATCH`, `AUTHORITY_WITHDRAWN` or `SCHEMA_INVALID`; the verifier's V8 catches the rest | Failure records | VERIFIED — A4-V3A verifier scope |
| A4-T76 | Authority key lifecycle, epochs and owner-controlled recovery | A4-R21; A4-R19 | M | Retired, revoked and compromised authority keys; a substituted, reinstating or rolled-back anchor; a replacement signer; a self-declared epoch; a wrong transition; an old-epoch signer; a recovery from an unauthenticated source or reopening recorded revisions; a recovery with re-approval | Refused with `AUTHORITY_UNTRUSTED`, `AUTHORITY_STALE` or `REAPPROVAL_REQUIRED`; a valid recovery passes, also through the preflight; history stays auditable | Failure records; StatementAudit | VERIFIED — A4-V3A verifier scope |
| A4-T77 | Production fails closed; no test-only leak | A4-R21; A4-R20 | M, S | Test-only or forged inputs offered to production; no anchor; the production preflight and resolver; static scans; snapshots; a composed runbook procedure with the module present | `TEST_ONLY_TRUST_REFUSED`, `TRUST_ANCHOR_UNTRUSTED` or `PRODUCTION_AUTHORITY_UNAVAILABLE`; NOT_AUTHORIZED / STOP; no file changed; no wiring; the base modules byte-identical | Failure records; scan output; snapshots | VERIFIED — A4-V3A verifier scope |
| A4-T78 | Composition with the unchanged epoch-aware verifier | A4-R21 | M | A verified statement passed as a TEST-ONLY-SIMULATED authority to the test-only preflight | `VERIFIED_TEST_ONLY`, `MayProceed $false`. An approval identifier, reference sequence or epoch-1 approval the statement misstates STOPs at V8 | Harness log | VERIFIED — A4-V3A verifier scope |

**Counts:** 64 scenarios. Before A4-V1 all were **PLANNED**. *Since A4-V1 (2026-12-13):* 32 VERIFIED — A4-V1 verifier scope, 5 PARTIAL — A4-V1, 21 PLANNED, of 58. *Since A4-V2B-1 (2026-12-13):* 38 VERIFIED (32 A4-V1 plus 6 A4-V2B-1 verifier scope), 7 PARTIAL (5 A4-V1 plus 2 A4-V2B-1) and 19 PLANNED, of 64. *Since A4-V2B-2 (2026-12-13):* 45 VERIFIED (plus 2 static template scope and 5 integration scope), 9 PARTIAL (plus 2 A4-V2B-2) and 15 PLANNED, of 69. *Since A4-V3A (2026-12-20):* 54 VERIFIED (plus 9 A4-V3A verifier scope), 9 PARTIAL and 15 PLANNED, of 78.
- **A4-V3A changes.** Added T70 to T78 (owner-signed authority statement; register section 46). No existing status changes. Production authority, trust-anchor custody, the evidence source and the high-water store are **not** verified ([verifier record, section 15.9](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#15-a4-v3a-owner-signed-authority-statement-and-trust-verification)).
- **A4-V2B-2 changes.** Added T65 to T69 (runbook integration). A4-T31 and A4-T32 move from PLANNED to PARTIAL. *T32 correction (2026-12-13):* A4-T32's ordering requirement is now demonstrated (an invalid MR record STOPs before any run folder or Docker call), and so is route 18 with a verified record, but only under the harness double; A4-T32 stays PARTIAL for that reason, as A4-T31 does. A4-T34 and A4-T49 move from PLANNED to VERIFIED, static template scope. A4-T33 stays PLANNED: the historical 90 cases were not retained ([verifier record, section 14.8](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#14-a4-v2b-2-fail-closed-runbook-integration)).
- **A4-V2B-1 changes.** Added T59 to T64 (P4-1). A4-T26 and A4-T41 move from PLANNED to PARTIAL: their revocation and recovery logic is now demonstrated synthetically, while the host and hardware parts stay PLANNED. The scope of A4-T15, T16, T23, T24 and T25 is extended by the epoch-aware tests, with their statuses unchanged ([verifier record, section 13.8](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#13-a4-v2b-1-epoch-aware-revocation-and-recovery)).
- **Preserved.** The original 49 (T01 to T49) are all kept.
- **Refined 2026-12-12.** T14, T15, T22, T27 and T41.
- **Added 2026-12-12.** T50 to T58, for the four corrections.

| Layer | Scenarios |
| --- | --- |
| M | 64 (T01–T34, T41, T47, T51–T78) |
| S | 8 (T34, T35, T37, T48, T49, T58, T67, T77) |
| H | 15 (T25, T26, T35–T43, T50, T51, T54, T55) |
| X | 2 (T44, T45) |
| P | 1 (T47) |
| D | 2 (T30, T46) |

Some scenarios have several layers, so the layer counts (92) sum to more than 78.

**Requirement index:**

| Requirement | Section | Scenarios |
| --- | --- | --- |
| A4-R01 Canonical bytes and encoding | 5.2 | T17–T19, T29 |
| A4-R02 Mandatory fields, no defaults, explicit status | 5.3 | T19, T20 |
| A4-R03 Signature and namespace; fail closed when the record, signature or tool is missing | 5.1, 9.3 (V1, V3, V5) | T01–T04, T12, T28 |
| A4-R04 Trust anchor and key states | 6.4, 6.5 | T05, T06, T23–T26 |
| A4-R05 Exact candidate binding | 5.3, 9.3 (V10, V11); 10 (B to J) | T07–T11, T44, T45 |
| A4-R06 History, supersession, rollback | 5.4, 9.3 (V7–V9, V13) | T13–T16, T22 |
| A4-R07 Per-use re-verification | 9.3 (V14) | T21, T30 |
| A4-R08 Custody and receipt | 7 | T27, T37, T38, T42, T43 |
| A4-R09 Recovery and retention | 8 | T39–T41 |
| A4-R10 Existing gates preserved | 9.4 | T31–T34 |
| A4-R11 No script self-approval | 6.4 | T35, T36 |
| A4-R12 No private key, credential or vault access at runtime | 9.3 | T48 |
| A4-R13 D1 parity | 9.1 | T46, T47 |
| A4-R14 No development-machine dependency | 1 | T49 |
| A4-R15 Independent key enrollment and per-device fallback | 6.7 | T41, T50, T51 |
| A4-R16 Separate authoritative current-approval reference | 5.6, 9.3 (V8, V13), 9.5 | T14, T15, T22, T53, T54 |
| A4-R17 Custody read-back, separate from authenticity | 7.5, 9.3 (V12) | T27, T38, T55 |
| A4-R18 Exact-byte handling and protected trust anchors | 5.5, 6.8, 9.3 (V2) | T29, T52, T56, T57, T58 |
| A4-R19 Epoch-aware key revocation and recovery (P4-1; register section 43) | 6.5, 6.6 | T15, T16, T23, T24, T26, T41, T59–T64, T76 |
| A4-R20 Fail-closed runbook A4 entry boundary (A4-V2B-2; register section 45) | 9.2, 9.4 | T31, T32, T34, T65–T69, T77 |
| A4-R21 Owner-signed authority statement, independent trust anchor and authenticated freshness (A4-P11 direction; register section 46) | 5.6, 9.5 | T70–T78 |

## 12. D05-R criterion 6 mapping

**Interpretation:** the staged interpretation of register section 38.2 stays **APPROVED**.
- **Stage 6A (D05-R executable approval)** needs the custody arrangement decided and verified: register section 39.7, items 1 to 8.
- **Stage 6B (D05-X)** needs item 9, with MP1 to MP8.

| Section 39.7 item | Package answer | Decision needed | Host evidence | Status |
| --- | --- | --- | --- | --- |
| 1 Local runtime copy location | `C:\ProgramData\Northstar-Equity\a4-runtime` (section 7.6) | A4-P5; C1-4 entry set | Reparse, ACL, overlap | **PENDING** |
| 2 Off-host authoritative location | Personal Vault, conditionally selected (register section 40); bundles (section 7.4) | A4-P4, A4-P7 | HE-7 to HE-10 | **CONDITIONALLY SELECTED; NOT VERIFIED** |
| 3 Owner-only approval and write model | Hardware-key signatures from independently enrolled keys; owner-only placement (sections 6, 6.7 and 7) | A4-P1, A4-P2, A4-P12 | HE-1 to HE-6. The software side is **VERIFIED (owner-reported)**; hardware signing is **not** | **PENDING** |
| 4 Prevention of script modification | Signatures make change detectable; scripts never sign or access the vault; read-only runtime copy; a protected anchor with per-run copies (section 6.8) | A4-P1, A4-P5 | A4-T35, T36, T48, T56, T57 | **PENDING** |
| 5 Encryption and recovery-key custody | BitLocker To Go medium; printed recovery key (section 8.1) | A4-P8 | A4-T40 | **PENDING** (gap A4-G3) |
| 6 Independent backup and retention | Recovery medium; superset bundles; OD-9 element 4 period (section 8) | A4-P4, A4-P8 | A4-T39, T42 | **PENDING** |
| 7 Retrieval and verification procedure | V1 to V14; RT-1 with the separate current-approval reference (sections 5.6 and 9); exact-byte handling (section 5.5); the vault read-back for custody (section 7.5) | A4-P3, A4-P6, A4-P11 | Mock M-layer; host H-layer | **PENDING** |
| 8 Access control and restoration verification | Sections 7.6 and 8.4 | C1-4 | A4-T39 to T43 | **PENDING** |
| 9 Actual A4 record | Section 10, A to J | D-1, D-2 (D05-X) | A4-T44, T45 | **PENDING; D05-X only** |

**Result:**
- **Criterion 6 is NOT MET.**
- **Stage 6A becomes eligible only when:**
  - the owner approves this package's recommendations, or replacements for them;
  - the runbook amendment of section 9.4 is written and owner-reviewed as documentation-ready;
  - the H-layer scenarios have passed under a separately authorized host preparation.

## 13. Consolidated C1-4 to C1-10 decisions

**None is approved by this table.** "Blocks D05-R" follows register section 37.7, which places all of these at checkpoint 1. Under criterion 8's staged mandatory-gate approach (register section 38.2), the owner may instead classify some as D05-X STOP gates; that classification is itself an owner decision.

| Item | Existing approved facts | Recommended concrete choice | Remaining unknowns | Safety implications | Host evidence needed | Blocks D05-R | Exact owner decision required |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **C1-4** ACL entry sets | Exact-match checks (`Get-NsAclLines`, `Assert-NsApprovedAcl`) and HP1 to HP8 accepted as documentation-ready (register section 38.2, criterion 10). The backup root's pattern is the only one with Docker bind evidence (register section 28.2) | Capture each folder's proposed set on PARADOX in host preparation, modelled on the backup root's pattern. Add `a4-runtime` (owner write, deployment read) to the sets already listed (evidence root, manifest directory, intermediate directory, archive staging). Approve the captured lines verbatim | The PARADOX owner and principals; the account model; Docker Desktop's bind needs | Too broad: scripts or other users could change protected folders. Too narrow: binds fail (a STOP, not a risk) | HP8 output; bind tests at the new roots | Yes, as checkpoint 1 is recorded | "Approve these `Get-NsAclLines` entry sets for: the evidence root, the manifest directory, the intermediate directory, the archive staging folder and the A4 runtime directory." |
| **C1-5** A4 custody | Register sections 39 and 40: PARADOX model; Personal Vault conditionally selected; signed, owner-controlled approval and independent recovery required | This package: A4-P1 to A4-P8, A4-P11 and A4-P12 | HE-1 to HE-10; the account model; the recovery-medium encryption | Sections 4 and 9.5 | Sections 6.2 and 7.1; A4-T25 to A4-T43 | **Yes**: criterion 6, stage 6A | "Approve A4-P1 to A4-P8, A4-P11 and A4-P12 as recommended in the C1-5 package, or as amended, and authorize their host verification within C1-10." |
| **C1-6** Manifest file-name convention | The file name is an A4 input (G1, register section 37.6); the regex of `Assert-NsA4Inputs` | `approved-manifest-<RUN_ID>.json`: unique per S1 and traceable to the record's `s1-run-id` | None | Low. A wrong name STOPs | None | No (optional) | "Approved manifest files are named `approved-manifest-<RUN_ID>.json`", or "fixed per A4" |
| **C1-7** Futures snapshot scope and `.env` | Runbook section 27.3.1 alternatives; FS1 STOPs until decided | Scope (a), as written. `.env`: `metadata` (length and last-write time), with its missed-same-length-rewrite limitation recorded. This keeps no hash of a secrets file in Equity evidence | Whether a CME stack or task exists on PARADOX (A1) | `hash` detects more but stores a secret's digest. `exclude` detects nothing | A1 confirmations; FS1 on PARADOX | Yes, as recorded | The wording of runbook section 27.3.1 with `.env` = `metadata` (or the owner's choice) |
| **C1-8** Volume naming | Register section 32.8, item 3: `run-id` recommended | `run-id`: `equity-served-<RUN_ID>`, `equity-restore-<RUN_ID>`. The A4 record's `served-volume` then follows | None | Unique by construction; no reuse | NV1 at first use | Yes, as recorded | The wording of register section 32.8, item 3 |
| **C1-9** OD-9 archive approach | OD-9 policy (register section 34.3); OneDrive archive folder conditionally selected (sections 35 and 36); AR1 to AR11 with encryption stubs | **Separate from A4.** Encryption: Windows PowerShell 5.1's built-in `Protect-CmsMessage` to a document-encryption certificate whose private key is held off PARADOX, so PARADOX can encrypt but not decrypt. Recovery-key custody: the exported key on owner-held offline media, with its passphrase on paper. Identity `<RUN_ID>-od9-<NNN>`. Retention: keep every archive, with no deletion, per register section 34.3. Transfer: AR8. Restoration: AR10 for every archive, with the private key attached by the owner | `Protect-CmsMessage` size limits on PARADOX; capacity (register section 35.4, condition 2); where the decryption happens | AR10 needs the private key on PARADOX during restoration: an attended interval | AR round trip with synthetic content | Yes, as recorded | "Approve the OD-9 archive method: <method>, key custody <…>, identity <…>, retention <…>, transfer AR8, restoration AR10 for every archive, staging folder <path>." |
| **C1-10** Host-preparation scope | Proposed contents in register section 37.7 | That list, **plus** the C1-5 host evidence: HE-1 to HE-10 (the software parts of HE-1 and HE-2 are already owner-reported) and A4-T25, T26, T35 to T43, T50, T51, T54 and T55, with **TEST keys and synthetic records only**. No real key enrollment, A4 or manifest | PARADOX facts generally | Bounded and read-only except for the three folders (HP), `a4-runtime`, and TEST artefacts removed afterwards by exact identity | — | Yes, as recorded | "Authorize one bounded PARADOX host-preparation phase with exactly this scope: <list>." |

## 14. Implementation sequence

Each step needs its own owner decision or authorization. Nothing here starts any of them.

| # | Step | Repository | Needs |
| --- | --- | --- | --- |
| 1 | Owner review of this package: decide A4-P1 to A4-P9, A4-P11 and A4-P12 | — | Owner decisions |
| 2 | Hardware procurement (two FIDO2 keys), if A4-P2 is approved as recommended | — | Owner |
| 3 | **Runbook amendment slice**: settings, run-library functions and changed `Assert-NsA4Inputs` (section 9.4); MP, MR, section 19 and Appendix A1 and A4 updates; the owner-procedure section; the M- and S-layer scenarios in the chosen harness | northstar-docs | An owner authorization for the slice; then owner review as documentation-ready |
| 4 | **Host preparation** (C1-10), including HE-1 to HE-10 and the H-layer scenarios, with TEST keys only | — (PARADOX) | A separate host-operation authorization |
| 5 | **Trust-anchor enrollment**: the owner enrolls the two real keys **independently** (section 6.7) and publishes their full lines, types, fingerprints and states in a Decision Register section (section 6.8, TA1) | northstar-docs | An owner decision (A4-P12); enrollment needs no S1 |
| 6 | Criterion 6, stage 6A determination; the remaining checkpoint 1 decisions; **D05-R executable approval** | northstar-docs | Owner decisions |
| 7 | **D05-X**: section 10, A to J, then the later stages | — (PARADOX) | D05-X authorization (A1) |
| 8 | **D1**: `equity_a4_verify`, the image and compose changes, the shared vectors, P- and D-layer scenarios | northstar-api | D1 authorization (OD-6 included) |

## 15. Remaining blockers and owner approvals

**Design gaps:**

| # | Gap | Blocking? | Resolution |
| --- | --- | --- | --- |
| A4-G1 | A local vault unlock exposes the vault to every same-user process and administrator on PARADOX | Not if method W is approved and HE-9 passes. **Blocking** for method L unless the owner accepts the residual risk | A4-P7; HE-9 |
| A4-G2 | The three-file limit may count deleted items (HE-7) | **Blocking** for bundle transitions until observed | HE-7; if it counts them, wait for them to clear before each transition |
| A4-G3 | No recovery-medium encryption is confirmed on PARADOX | **Blocking** for criterion 6, stage 6A (register section 39.7, item 5) | A4-P8; an edition check, or the C1-9 method |
| A4-G4 | The recommended signing needs new hardware | **Blocking** until the owner decides A4-P2. Without hardware, only K4 remains, with a documented limitation | A4-P2 |
| A4-G5 | *Narrowed 2026-12-12.* The Windows OpenSSH software is **VERIFIED (owner-reported)**: `OpenSSH_for_Windows_9.5p2`, `ssh-sk-helper.exe`, both security-key types advertised. Still unverified: physical hardware signing, the `-Y` functions, the output form and the user-presence behaviour (HE-1 functional part, HE-2 device part, HE-3 to HE-6) | **Blocking** for K5 until those pass | Host preparation, with a TEST device |
| A4-G6 | The PARADOX account model is unknown | Not for signing (K5 does not depend on it). It does affect C1-4 | C1-4 |
| A4-G7 | Runtime freshness (RT-1) is weaker than per-use retrieval in revocation latency | Owner decision; RT-2 is unsuitable. *2026-12-12: **accepted** by the owner (register section 41.2, decision 7)* | A4-P6 |
| A4-G8 | No repository home for the PowerShell mock harness | Not blocking design; needed for step 3 | A4-P9 |
| A4-G9 | The D1 verifier primitive (OpenSSH in the image, or `cryptography`) | Not for D05-R | D1 |
| A4-G10 | Publishing each current-approval reference in the Decision Register adds one reviewed merge per approval or revocation | Not blocking; a process cost. The alternative channel is weaker (section 9.5) | A4-P11 |

**Owner approvals still required.** None is given by this package:
1. A4-P1 to A4-P9, A4-P11 and A4-P12 (section 2), including the key purchase, the independent enrollment and the precise recovery method, none of which is approved.
2. The remaining checkpoint 1 items, C1-4 and C1-6 to C1-10 (section 13).
3. Authorization of the runbook amendment slice, then its documentation-ready review.
4. Authorization of host preparation (C1-10).
5. Trust-anchor enrollment and its publication.
6. Criterion 6, stage 6A, and D05-R executable approval.
7. D05-X, then D1 and V1, each separately.

**Preserved:**
- OD-7: **CLOSED WITH DOCUMENTED LIMITATIONS**.
- OD-4 and OD-9: conditional; host checks pending.
- D05-R: **DRAFT — NOT AUTHORIZED**.
- D05-X, D1 and V1: **NOT AUTHORIZED**.
- EI7E-D05: **NOT SATISFIED**.
- Criterion 6: staged interpretation **APPROVED**; preparation controls **NOT SATISFIED**.
- The actual A4 hashes exist only after an authorized S1.
- Drill 0, SL6 to SL8 and the D1 and V1 write-refusal evidence stay mandatory.
