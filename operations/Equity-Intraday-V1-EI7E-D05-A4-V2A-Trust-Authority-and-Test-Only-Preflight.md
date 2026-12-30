# Equity Intraday V1 — EI7E-D05 A4-V2A Trust Authority and Test-Only Preflight

## Status

| Item | Status |
| --- | --- |
| **Status** | **ENGINEERING SLICE A4-V2A — TEST-ONLY PREFLIGHT. NOT INTEGRATED. NOT AUTHORIZED FOR OPERATIONAL USE** |
| Builds on | [A4-V1 Signed Approval Verifier](Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md), merged as northstar-docs #101 (`3944087`). **The A4-V1 module is unchanged, byte for byte** |
| Code | [`equity-d05-a4-verifier/NorthstarA4Preflight.psm1`](equity-d05-a4-verifier/NorthstarA4Preflight.psm1) (new); 30 new cases in [`tests/Invoke-NsA4VerifierTests.ps1`](equity-d05-a4-verifier/tests/Invoke-NsA4VerifierTests.ps1) |
| Production | **Always NOT_AUTHORIZED.** The production authority resolver is **UNAVAILABLE** until A4-P11 is approved and host protection is demonstrated (section 5) |
| Results | **120 of 120 PASS**: the 90 A4-V1 cases plus 30 A4-V2A cases, on the engineering machine, synthetic only (section 6) |
| Decisions | **None made here.** A4-P4 and A4-P11 resolutions are **PROPOSED** (sections 2 and 5); IC-1 to IC-11 are reconciled, not approved (section 3). *2026-12-13:* the owner **APPROVED P4-1** only: epoch-aware key revocation and recovery ([register section 43](../product/Equity-Intraday-V1-EI7-Decision-Register.md#43-p4-1-approved-epoch-aware-a4-key-revocation-and-recovery-2026-12-13); section 9). A4-P4 otherwise, and A4-P11, stay **PENDING** |
| *Update, 2026-12-20* | The owner **conditionally approved the design directions** of A4-P4 and A4-P11 ([register section 46](../product/Equity-Intraday-V1-EI7-Decision-Register.md#46-a4-p4-and-a4-p11-design-directions-conditionally-approved-a4-v3a-signed-authority-verification-2026-12-20)). A4-V3A implements PA-1, PA-2 and PA-4 synthetically, in a separate module ([verifier record, section 15](Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#15-a4-v3a-owner-signed-authority-statement-and-trust-verification)). This module and the resolver are **unchanged**: production is still **NOT_AUTHORIZED** |

**Contents:**
1. [Contract reconciliation](#1-contract-reconciliation)
2. [A4-P4: proposed resolution](#2-a4-p4-proposed-resolution)
3. [IC-1 to IC-11 reconciliation](#3-ic-1-to-ic-11-reconciliation)
4. [Trust-authority interface and test-only preflight](#4-trust-authority-interface-and-test-only-preflight)
5. [A4-P11: proposed production boundary](#5-a4-p11-proposed-production-boundary)
6. [Tests and coverage](#6-tests-and-coverage)
7. [Remaining production prerequisites](#7-remaining-production-prerequisites)
8. [Next runbook integration changes](#8-next-runbook-integration-changes)
9. [P4-1 approved: changes required in the next slice](#9-p4-1-approved-changes-required-in-the-next-slice)

## 1. Contract reconciliation

Merged A4-V1 (`NorthstarA4Verifier.psm1` at `3944087`) against the [C1-5 package](../product/Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md):

| Area | Package (proposed) | Merged A4-V1 | Difference | Security effect |
| --- | --- | --- | --- | --- |
| `APPROVAL` schema | Format `northstar-a4-record 1`; 28 fields in order (section 5.3) | The same 28 keys in the same order; fixed literals for `record-type`, `status`, `scope`, `content-profile`, `manifest-format`, `environment`, `target`, `database-file-name` | `approver-principal` is the fixed literal `northstar-owner`, where the package said "recommended". Value patterns are added where the package gave none (identifiers, RUN_ID from the runbook, volume, directory, sizes); `sequence` is at most 9 digits | Narrower; fails closed |
| `REVOCATION` and current reference | 10 and 11 fields (sections 5.3 and 5.6) | Identical keys and order; the cross-field rules for `none` | — | None |
| Canonical bytes | EB1 to EB7 (section 5.5) | EB1 to EB5 and EB7 enforced. EB6 offered as `Test-NsA4RecordFile` | — | None |
| Namespaces and signer | Four namespaces; principal `northstar-owner`; the exact anchor line of TA4 | `northstar-a4-record@1` and `northstar-a4-current@1` verified. The anchor line must carry exactly the record, receipt and current namespaces, and no other option. Security-key types only in production | The receipt namespace is accepted in the anchor but not used (V12 absent) | None |
| Current reference (V8) | Trusted sequence and SHA-256, current approval and its SHA-256; `none` STOPs | As specified | — | None |
| Reference chain | `previous-reference-sha256` field | Format and the `none`-exactly-at-1 rule only; the reference chain is not walked | The package's V-steps do not require walking it | None today; rollback rests on V8 and V13 |
| High-water (V13) | Highest `reference-sequence` of closed runs | Compared against a **caller-supplied, unlabelled** `HighWater` | The source is not authenticated in A4-V1. **A4-V2A takes it only from the authority resolution** (section 4) | Closed at the preflight boundary; the production source is A4-P11 |
| Key states | `ACTIVE`, `RETIRED after sequence <n>`, `REVOKED` (section 6.5) | `<fp> ACTIVE` / `RETIRED <n>` / `REVOKED` (IC-1). References need an `ACTIVE` key (IC-2) | Line form; IC-2 is stricter | Narrower |
| **Key revocation and recovery** | Section 6.5: any record signed by a revoked key STOPs, whatever its sequence; **recovery** re-approves the candidate as a new `APPROVAL` that supersedes the old one | Every chain record is verified, so a historical record signed by a key later `REVOKED` STOPs the **whole chain**, superseded or not | **The package is internally inconsistent.** Its recovery path can never pass, because the superseded record stays in the chain. A4-V1 implements the strict reading | Fail-closed, but **revocation and lost-key recovery are blocked** without dropping history, which retention forbids. **This portion was STOPPED for owner decision** (section 2). *2026-12-13:* **P4-1 APPROVED** ([register section 43](../product/Equity-Intraday-V1-EI7-Decision-Register.md#43-p4-1-approved-epoch-aware-a4-key-revocation-and-recovery-2026-12-13)); the code keeps the strict behaviour until the replacement is tested (section 9) |
| Custody (V12) | Receipt and read-back evidence required | Not implemented | Incomplete | A production prerequisite. Production is NOT_AUTHORIZED today |
| Authority kinds | — | Production set empty; `TestOnly` accepts `TEST-MOCK` | — | No path to VERIFIED |

**No difference weakens the security boundary.** One difference blocks an intended recovery path (key revocation), and is reported rather than changed.

## 2. A4-P4: proposed resolution

**PROPOSED — NOT APPROVED.** Accept the merged A4-V1 contract as **A4-P4's V1 baseline**:
- the schemas, patterns and fixed literals of section 1;
- EB1 to EB7;
- TA2 to TA7;
- V1 to V11, V13 and V14;
- IC-1 to IC-11 as reconciled in section 3.

**Two open points.** P4-1 is now decided; P4-2 still needs an owner decision before the baseline is complete:

| # | Open point | Options |
| --- | --- | --- |
| P4-1 | **Key-revocation recovery** (section 1) | (a) **Keep strict**: a `REVOKED` key forces a new chain genesis under a new trust-anchor decision, with the old chain kept read-only as history. (b) Tolerate historical records signed by a `REVOKED` key only when they are superseded or revoked by records signed by an `ACTIVE` key, and never as current; that weakens the package's "whatever its sequence" rule. **Recommendation: (a).** It keeps every record verifiable as history and never weakens revocation |
| P4-1 | *Decided 2026-12-13* | **APPROVED as epoch-aware revocation and recovery** ([register section 43](../product/Equity-Intraday-V1-EI7-Decision-Register.md#43-p4-1-approved-epoch-aware-a4-key-revocation-and-recovery-2026-12-13)). The owner's eight rules **supersede both options above**: normal retirement and prospective revocation keep history auditable; compromise is quarantined and fail-closed, with independently authenticated recovery; loss of all authority needs a separately authenticated new epoch; anti-rollback survives every epoch. The approved rules are more nuanced than recommendation (a) |
| P4-2 | V12 custody receipt and the reference chain | Implement before any production enablement (section 7) |

## 3. IC-1 to IC-11 reconciliation

None is approved. Each is recommended for inclusion in the A4-P4 V1 baseline, with the notes shown.

| IC | Choice (A4-V1 document, section 11) | Package position | Effect | Recommendation |
| --- | --- | --- | --- | --- |
| IC-1 | Key-state line form `<fp> ACTIVE \| REVOKED \| RETIRED <n>` | Line form unspecified | Format only | Accept |
| IC-2 | A reference must be signed by an `ACTIVE` key | Silent | Stricter | Accept |
| IC-3 | `manifest-directory` compared exactly, case-sensitively | Silent; the runbook compares case-insensitively | False STOP only | Accept. Integration passes `$ApprovedManifestDir` exactly as recorded |
| IC-4 | No production authority kind; `TestOnly` accepts only `TEST-MOCK` | Silent | Production cannot pass | Accept until A4-P11 |
| IC-5 | A supplied `ProcessRunner` caps the outcome below VERIFIED | Silent | No test seam authorizes | Accept |
| IC-6 | Exactly one success line on stdout, nothing on stderr | HE-5 pending | May cause false STOPs with real security keys | Accept provisionally; re-check against HE-5 |
| IC-7 | 60-second `ssh-keygen` timeout | Silent | Bounded | Accept |
| IC-8 | Preamble-free stdin; non-UTF-8 preambles refused | Implied by EB3 | Required for binary safety | Accept; mandatory for every stdin-fed integration |
| IC-9 | The presented approval must be byte-identical to its chain copy | Silent | Stricter | Accept |
| IC-10 | `s1-capture-path` = `<s1-run-id>/s1-capture/candidate-manifest.json` | Section 5.3, field 17 | Exact | Accept |
| IC-11 | Size bounds of 8 KiB, 4 KiB, 64 KiB and 1 MiB | 8 KiB for records only | Bounded reads | Accept |

## 4. Trust-authority interface and test-only preflight

**Authority classes.** One typed object, `Northstar.A4.AuthorityResolution`, with a `Class` and a `Status`.

| Class | Produced by | Accepted by | Best outcome |
| --- | --- | --- | --- |
| A. `INDEPENDENTLY-AUTHENTICATED` | `Resolve-NsA4ProductionAuthority` only. It is **UNAVAILABLE** in A4-V2A, reads nothing (no file, setting, environment variable or argument; not even its `-Request`, which is checked statically) and returns no trust value | Only `Invoke-NsA4Preflight`, which resolves it **internally**. No entrypoint takes a class-A object from a caller | NOT_AUTHORIZED |
| B. `TEST-ONLY-SIMULATED` | `New-NsA4TestOnlySimulatedAuthority`, for disposable fixtures | Only `Invoke-NsA4TestOnlyPreflight` | VERIFIED_TEST_ONLY |
| C. `UNAUTHENTICATED` | `New-NsA4UnauthenticatedAuthority`: executor-supplied values such as a settings block | Nothing: always `AUTHORITY_UNAUTHENTICATED` | STOP |

**Required independently authenticated data:** every field is mandatory, and none is ever filled from the request.

| Group | Fields |
| --- | --- |
| Accepted signers and key states; anchor identity | `SignerLines`, `KeyStateLines`, `AllowedSignersSha256`, `KeyStatesSha256` |
| Current signed approval reference | `ReferenceSequence`, `ReferenceSha256`, `CurrentApprovalId`, `CurrentRecordSha256` |
| Protected high-water | `HighWaterNoPriorRun`, `HighWaterSequence`, `HighWaterSha256` |
| Expected candidate and applicability | `Target`, `ExpectedRunId`, `ExpectedA1Reference`, `ExpectedManifestSha256`, `ExpectedDatabaseSha256` |
| Provenance | `DecisionReference`, `AuthorityRevision`, `ResolvedBy` |

**Request.** `New-NsA4PreflightRequest` holds the executor's proposal: the candidate identities (`RunId`, `A1Reference`, `ServedVolume`, the manifest path, directory and file name, the served-volume anchor, `CandidateDatabaseSha256`), the local runtime copies (records, signatures, reference, `allowed_signers`, `key-states.txt`), `SshKeygenPath`, `WorkRoot` and `PriorInventory`. **All of it is untrusted.**

**Entrypoints:**

| Function | Behaviour |
| --- | --- |
| `Invoke-NsA4Preflight -Request` | **Production.** Its only parameter is `Request`: no authority, policy, resolver, runner, switch or environment input. It resolves class A internally, which is UNAVAILABLE, so it returns `NOT_AUTHORIZED` / `PRODUCTION_AUTHORITY_UNAVAILABLE`, `MayProceed = $false`. It calls no verifier and writes nothing |
| `Assert-NsA4Preflight -Request` | The gate a later operational step would call. It throws `STOP: A4 preflight <Code> at <Step>: <Reason>` unless the outcome is production `VERIFIED` with `MayProceed`. It accepts no result object, so a test-only success cannot be presented to it. **It always STOPs in A4-V2A** |
| `Invoke-NsA4TestOnlyPreflight -Request -Authority [-ProcessRunner]` | **Test-only.** It accepts class B only and always calls A4-V1 with the `TestOnly` policy |

**Test-only preflight steps.** Each failure returns `Outcome = STOP` with `Code`, `Step` and `Reason`, and `MayProceed` is always `$false`.

| Step | Check | Codes |
| --- | --- | --- |
| P1 | The request is typed; RUN_ID, A1 and the database identity are well formed | `REQUEST_INVALID` |
| P2 | The authority is present, typed, of the accepted class, `RESOLVED` and complete | `AUTHORITY_MISSING`, `AUTHORITY_INVALID`, `AUTHORITY_UNAUTHENTICATED`, `AUTHORITY_CLASS_INVALID`, `AUTHORITY_UNAVAILABLE` |
| P3 | The authority names this RUN_ID and A1; the proposed database identity equals the authorized one | `CANDIDATE_NOT_AUTHORIZED`, `DATABASE_IDENTITY_MISMATCH` |
| P4 | A4-V1 `Invoke-NsA4Verification`, with **every** trust input taken from the authority: anchor, reference, high-water, and the expected manifest and database hashes as the settings comparators. Its BOM-safe, binary-safe SSHSIG handling is unchanged | Any A4-V1 code, as `P4/<V-step>` |
| P5 | The verified approval, manifest and database equal the authorized ones | `CANDIDATE_NOT_AUTHORIZED`; success `VERIFIED_TEST_ONLY` |

**What the preflight never does:**
- sign;
- derive an approved value from the candidate;
- write or modify the manifest, the database or any input. A4V2A-28 snapshots every file before and after a failed, a passed and a production preflight;
- create state: the only write is A4-V1's private work directory, which is removed;
- reach any MP or MR template.

## 5. A4-P11: proposed production boundary

**PROPOSED — NOT APPROVED.** The production resolver stays UNAVAILABLE until this is decided and evidenced.

*Update, 2026-12-20.* The owner **conditionally approved this direction** ([register section 46](../product/Equity-Intraday-V1-EI7-Decision-Register.md#46-a4-p4-and-a4-p11-design-directions-conditionally-approved-a4-v3a-signed-authority-verification-2026-12-20)). The text below is not rewritten. A4-V3A ([verifier record, section 15](Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#15-a4-v3a-owner-signed-authority-statement-and-trust-verification)):
- **PA-1, PA-2, PA-4:** implemented, synthetically. PA-1's namespace stays out of TA4's record anchor line: the statement has its own trust anchor (AS-3).
- **PA-3:** modelled as a TEST-ONLY input. No store exists.
- **PA-5, PA-6:** unchanged.
- **Host protection evidence, items 1 to 6:** still **PENDING**.

*Update, 2026-12-23.* PA-3 and host evidence items 1 to 3 assume a separate owner Windows account, which the single-account decision of [register section 48](../product/Equity-Intraday-V1-EI7-Decision-Register.md#48-single-account-v1-host-model-on-paradox-two-account-direction-superseded-for-v1-2026-12-23) removes (48D-1, 48D-3). A single-account proposal is in the [A4-P11 single-account production authority decision package](../product/Equity-Intraday-V1-EI7E-D05-A4-P11-Single-Account-Production-Authority-Decision-Package.md) ([register section 49](../product/Equity-Intraday-V1-EI7-Decision-Register.md#49-a4-p11-single-account-production-authority-decision-package-proposed-2026-12-23)): **PROPOSED — OWNER DECISION PENDING**. The text below is not rewritten.

**The problem.** Signatures prove authenticity, not freshness. Every older reference and authority statement stays validly signed for ever. A production authority therefore needs a freshness anchor that the deployment account can neither substitute nor roll back.

**Candidate channels for the expected values and the high-water:**

| Channel | Can a deployment process substitute or roll it back? | Verdict |
| --- | --- | --- |
| A Git file in a local clone on PARADOX | **Yes.** It is a local file under the executor's account; `git checkout` or `reset` restores older content | **Not independent** |
| The Decision Register on GitHub | **Yes, if** any credential on PARADOX can push, merge, or rewrite history. With a single owner account that also works on PARADOX, a deployment process could open and merge a change | Independent only with host evidence that no write credential exists on PARADOX, plus branch protection against force-push and self-merge. **Not sufficient alone** |
| A local Windows file (settings block, evidence) | **Yes**, if the deployment account can write it, or is an administrator | Independent only under a verified separate-account ACL (section 7). Today's account model is **UNKNOWN** |
| The OneDrive or Personal Vault copy on PARADOX | **Yes.** The sync client runs in the user session, and an unlocked vault is exposed (register section 39.4) | **Not independent** on PARADOX |
| Executor-typed values | Typed by the same executor | **Never an authority** (class C) |
| A FIDO2 signature counter | It orders signatures, but its highest value must still be stored somewhere protected, and its behaviour is device-specific | **An ordering aid only** |

**Proposed contract:**

| # | Element |
| --- | --- |
| PA-1 | **Owner-signed authority statement.** A canonical record, `northstar-a4-authority 1`, signed by an `ACTIVE` owner hardware key in a **new namespace** `northstar-a4-authority@1`, carrying exactly the class-A fields of section 4 plus `valid-for-a1` (the A1 authorization it serves) and a strictly increasing `authority-revision` (the owner-approved revision identity). Adding the namespace changes TA4's anchor line, so it is part of A4-P4 v2 |
| PA-2 | **Separately authenticated expected sequence and SHA-256.** The statement carries the reference sequence and SHA-256, and the verifier still requires them to equal the signed reference (V8). Typed values alone are never accepted |
| PA-3 | **Protected high-water state** on PARADOX. It holds the highest `authority-revision` and reference sequence and SHA-256, is writable **only by a separate owner Windows account**, and is readable by the deployment account. The resolver refuses any statement or reference below it |
| PA-4 | **No silent fallback.** A missing, unreadable, older or replaced statement or high-water STOPs, and no earlier signed statement is ever tried |
| PA-5 | **Revocation.** RT-1 delayed revocation, as accepted (register section 41.2, decision 7). A new statement and high-water advance bind every later run |
| PA-6 | **Off-host confirmation.** At each authorization the owner confirms the Personal Vault head before signing the statement |

**The exact owner decision needed** (proposed wording):

> "A4-P11: the production A4 authority is an owner-signed authority statement (namespace `northstar-a4-authority@1`, strictly increasing revision, bound to one A1), verified against the protected trust anchor. Its freshness is enforced by a high-water store on PARADOX writable only by a separate owner account. The resolver STOPs on any missing, older or substituted statement, reference or high-water."

**Host protection evidence needed before enabling it.** All on PARADOX, under a separate host-preparation authorization, with TEST keys:
1. The account model: the deployment account is distinct from the owner account and is not an administrator (`whoami /groups`, recorded).
2. The high-water store's exact ACL output: owner account write, deployment account read only.
3. Refused writes: as the deployment account, attempts to write, replace, delete or restore an older copy of the store are refused.
4. HE-1 to HE-6 with a TEST security key (signing, PIN and touch, verification output).
5. Refusals end to end with TEST statements: an older valid statement, a replaced statement, a lowered high-water, and a statement for another A1.
6. No GitHub or OneDrive write credential usable by the deployment account, if either is ever used as a channel.

## 6. Tests and coverage

**Results.** Engineering machine, 2026-12-13: Windows PowerShell 5.1.26100.10229 and OpenSSH_for_Windows_9.5p2. This is **not** PARADOX evidence.

| Run | Result |
| --- | --- |
| Child `powershell.exe -File`; console input UTF-8 with a 3-byte preamble | **120 total, 120 PASS, 0 FAIL, 0 NOT RUN**; exit 0 |
| In the calling process; console input preamble 0 bytes (A4V2A-24 forces a BOM encoding and checks that it is restored) | **120 total, 120 PASS, 0 FAIL, 0 NOT RUN**; exit 0 |
| `ssh-keygen` unavailable | 120 total, **16 PASS, 0 FAIL, 104 NOT RUN**; exit 2: a limitation, not a full run |

**Side effects:** no test directory remained, the user TEMP was unchanged, `~/.ssh` was absent before and after, and the `ssh-agent` service was unchanged. The A4-V1 module is unchanged.

**A4-V2A cases** (the 90 A4-V1 cases are unchanged):

| Case | Required test | Expected | Scenarios |
| --- | --- | --- | --- |
| A4V2A-01 | Valid synthetic preflight | `VERIFIED_TEST_ONLY`, `MayProceed $false` | A4-T01 |
| 02 | Missing authority | `AUTHORITY_MISSING` | A4-R16 |
| 03 | Unauthenticated authority (untyped object) | `AUTHORITY_INVALID` | A4-R16 |
| 04 | Executor-typed authority | `AUTHORITY_UNAUTHENTICATED` | A4-R16 |
| 05 | Forged class-A object at the test entrypoint | `AUTHORITY_CLASS_INVALID` | A4-T52 |
| 06 | Unresolved authority | `AUTHORITY_UNAVAILABLE` | A4-R16 |
| 07 | Missing expected value (never derived) | `AUTHORITY_INVALID` | A4-R16 |
| 08 | Missing provenance | `AUTHORITY_INVALID` | A4-R16 |
| 09 | Invalid signed reference | `SIGNATURE_INVALID` (P4/V3) | A4-T02 |
| 10 | Incorrect signer | `SIGNER_MISMATCH` | A4-T03 |
| 11 | Wrong trust-anchor SHA-256 and fingerprint | `TRUST_ANCHOR_INVALID` | A4-T57 |
| 12 | Key-state fork | `TRUST_ANCHOR_INVALID` | A4-T57, A4-T16 |
| 13 | Current-reference substitution | `REFERENCE_MISMATCH` | A4-T53, A4-T22 |
| 14, 15 | Incorrect candidate (authority; signed approval) | `CANDIDATE_NOT_AUTHORIZED`; `CANDIDATE_MISMATCH` | A4-T10 |
| 16 | Manifest hash mismatch | `HASH_MISMATCH` | A4-T07 |
| 17 | Database hash mismatch | `DATABASE_IDENTITY_MISMATCH`; `HASH_MISMATCH` | A4-T08, A4-T09 |
| 18 | High-water rollback | `ROLLBACK_DETECTED` | A4-T15 |
| 19 | Valid but superseded approval | `APPROVAL_NOT_CURRENT` | A4-T13 |
| 20 | Revoked signing key | `KEY_STATE_REFUSED` | A4-T23 |
| 21 | Chain gap | `CHAIN_INVALID` | A4-T16 |
| 22 | Invalid canonical bytes | `ENCODING_INVALID` | A4-T17 |
| 23 | Missing `ssh-keygen` | `TOOL_UNAVAILABLE` | A4-T28 |
| 24 | UTF-8 BOM regression | `VERIFIED_TEST_ONLY`; encoding restored | A4-T29 |
| 25 | Repeated consistency; re-signed approval | Equal inventories; `SUBSTITUTION_DETECTED` | A4-T30, A4-T21 |
| 26 | Production-mode refusal | `NOT_AUTHORIZED` / `PRODUCTION_AUTHORITY_UNAVAILABLE`; Assert STOPs; no bypass parameter | A4-T52, A4-T48 |
| 27 | A test-only success cannot authorize | `MayProceed $false`; set only from production VERIFIED | A4-T48 |
| 28 | No side effect after a failed, a passed or a production preflight | File snapshots identical | A4-T48 |
| 29 | Static: no signing, writes, environment reads or top-level execution; the resolver does not read the request | Clean | A4-T48, A4-T35 |
| 30 | The resolver manufactures no trust (request, environment) | `UNAVAILABLE`, no values | A4-R16 |

**Coverage delta for A4-T01 to A4-T58: no status changes.** The 32 / 5 / 21 split of the package matrix stands. A4-V2A adds preflight-level evidence to A4-T01, T02, T03, T07 to T10, T13, T15 to T17, T21 to T23, T28 to T30, T35, T48, T52, T53 and T57. T25, T30, T35, T51 and T54 stay PARTIAL: their host, D1 and template parts are untested.

**Historical 90-case runbook baseline** (register section 37.9): **NOT RERUN.**
- **Why.** That harness was composed in scratch folders from runbook text and removed, like the earlier 68-case harness (register section 37.9, "Limits"). No commit, on any branch of northstar-docs, has ever held a PowerShell file other than the A4 verifier files.
- **What that means.** It cannot be rerun unchanged, and no claim is made that those 90 cases pass now.
- **Mitigation.** The runbook templates are unchanged by A4-V1 and A4-V2A, so the cases have nothing new to fail.

## 7. Remaining production prerequisites

1. The owner's **A4-P4** decision, including P4-2. *P4-1 is APPROVED (2026-12-13); its implementation is section 9.*
2. The owner's **A4-P11** decision (section 5), and a reviewed implementation of PA-1 to PA-4 in place of the UNAVAILABLE resolver.
3. **V12** (custody receipt and read-back evidence), and walking the reference chain.
4. **Host protection evidence**, section 5 items 1 to 6, under a separate host-preparation authorization.
5. Hardware-key **procurement and enrollment** (A4-P12) and the trust-anchor publication.
6. The **runbook integration slice** (section 8), its documentation-ready review, and a re-established template mock baseline.
7. Criterion 6 stage 6A, D05-R executable approval, then D05-X. D1 and V1 are separate.

## 8. Next runbook integration changes

These are proposed; none is made here.

*Update, 2026-12-13 (A4-V2B-2):* made, fail-closed ([A4-V1 verifier record, section 14](Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#14-a4-v2b-2-fail-closed-runbook-integration); [register section 45](../product/Equity-Intraday-V1-EI7-Decision-Register.md#45-ic-16-and-ic-17-approved-a4-v2b-2-fail-closed-runbook-integration-2026-12-13)). Differences from the table below:
- **MP7** is unchanged: V12 is not implemented.
- **MR1** keeps `$A4RecordConfirmation` as an executor-recorded reference; the run-start A4 gate is the authority check.
- **Appendix A4** records the gate evidence; the signed record contract stays in the package.
- **Section 19** STOP rows are grouped, rather than one per code.

| Runbook place | Change |
| --- | --- |
| Section 27.2 settings | Keep `$A4ManifestSha256`, `$A4DatabaseSha256` and the others as **class C** inputs, for display and cross-check only. Add the request fields: `$A4RuntimeDir` and the copy paths, `$SshKeygenPath`, `$CandidateDatabaseSha256` |
| Section 27.3 run library | Load the two modules once per procedure script. **`Start-NsRun -RequiresA4`**: build the request and call `Assert-NsA4Preflight`; on success, write `a4-verified.txt` once with the verifier inventory. **`Assert-NsApprovedManifest`**: call `Assert-NsA4Preflight` again with `PriorInventory` from `a4-verified.txt` before every MP8 use (SL1, SL4, SL7, B2, B4, B5, R6, R7, R12, drill 0, drills 1 to 3) |
| Section 27.5.3 MP1, MP2, MP4, MP7 | MP1 and MP4: the preflight's P3 to P5. MP2: the authority's expected manifest identity. MP7: V12 once implemented |
| Section 27.5.4 MR1, MR2, MR4 | MR1: `Assert-NsA4Preflight` in place of `$A4RecordConfirmation`. MR2: the original MP run's `a4-verified.txt` must equal this run's inventory |
| Section 19 | New STOP rows for every P2 and P3 code, and for `PRODUCTION_AUTHORITY_UNAVAILABLE` |
| Appendix A1 and A4 | A1: the authority decision reference and revision. A4: the signed record contract |
| Preserved | Drill 0, SL6 to SL8, and the D1 and V1 write-refusal evidence stay mandatory and unchanged |

## 9. P4-1 approved: changes required in the next slice

*Implemented 2026-12-13 in A4-V2B-1* ([A4-V1 verifier record, section 13](Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#13-a4-v2b-1-epoch-aware-revocation-and-recovery); [register section 44](../product/Equity-Intraday-V1-EI7-Decision-Register.md#44-a4-v2b-1-synthetic-implementation-of-p4-1-epoch-aware-revocation-and-recovery-2026-12-13)). The table rows below are now implemented in the verifier and the preflight. The preflight authority also carries `TrustEpoch`, `EpochTransitionEvidence` and an epoch-aware high-water (`HighWaterTrustEpoch`, `HighWaterAuthorityRevision`, `HighWaterKeyStatesSha256`), all mandatory and never taken from the request. The "Not implemented on this branch" text below is historical. The version-1 key-state form was kept, not changed, so the existing tests listed for "new vocabulary" were reviewed and left unchanged (verifier record, section 13.7).

*Added 2026-12-13* ([register section 43](../product/Equity-Intraday-V1-EI7-Decision-Register.md#43-p4-1-approved-epoch-aware-a4-key-revocation-and-recovery-2026-12-13)).

**Not implemented on this branch.**
- **Strict behaviour stays.** The merged A4-V1 behaviour is unchanged: a `REVOKED` key refuses **every** chain record it signed, which is stricter than approved rule 2. Every test keeps its current expectation until replacement code and its tests pass.
- **What is pending.** The exact key-state vocabulary, the epoch identifier and the epoch-transition evidence are **A4-P4 v2 contract details, still pending**. The production source of the boundaries is A4-P11, also pending.

**Verifier, `NorthstarA4Verifier.psm1`** (line numbers are those of the merged file):

| Site | Today | Required change | Rules |
| --- | --- | --- | --- |
| `Read-NsA4TrustAnchor`, key-state parsing (lines 295 to 306) | `ACTIVE`, `REVOKED`, `RETIRED <n>` (IC-1) | An epoch-aware vocabulary distinguishing normal retirement, **prospective revocation** with an authenticated sequence boundary, and **compromise** with an authenticated quarantine boundary, each bound to a trust epoch. Boundaries come only from the authority, never from a record or a timestamp | 1, 2, 3, 6 |
| `Invoke-NsA4Verification` V3 key check (line 676) | A reference needs an `ACTIVE` key (IC-2) | `ACTIVE` **in the current epoch**, and not quarantined | 3, 4, 5 |
| V5 and V6 loop (lines 678 to 687) | `REVOKED` refuses any record; `RETIRED n` allows sequences up to `n` | Separate **historical validity** (a record within its key's authenticated boundary stays auditable) from **current authorization** (only keys valid for authorization in the current epoch). Compromise: records after the boundary STOP, and earlier ones are history only | 1, 2, 3, 5, 6 |
| V7 chain (lines 689 to 711) | One chain from sequence 1 | Per-epoch chains linked to their predecessor and retained immutably. Recommended: `sequence` continues across epochs and is never reset | 4, 5, 7, 8 |
| V8 and V9 (lines 713 to 735) | The current approval is named by the trusted reference and is not superseded or revoked | Also in the current epoch, signed by a key valid for authorization, and, after a compromise, re-approved after the authenticated boundary under an independently authenticated recovery | 3, 5, 6 |
| V13 and `New-NsA4HighWater` (lines 519 to 529, 761 to 766) | A reference-sequence high-water | An epoch-aware high-water that survives recovery and every epoch change. A lower epoch, a reset sequence or a replaced reference STOPs | 7, 8 |
| `$script:SchemaApproval`, `SchemaRevocation`, `SchemaCurrent` (lines 76 to 101) | No epoch field | An epoch field and any epoch-transition record type, as an A4-P4 v2 contract change (pending) | 4, 8 |
| The authority gate | Production kinds empty | Unchanged. A new epoch's trust anchors are accepted **only** from the independently authenticated authority (A4-P11), never from the epoch's own records | 4, 8 |

**Preflight, `NorthstarA4Preflight.psm1`:**

| Site | Required change | Rules |
| --- | --- | --- |
| `$script:AuthorityFields` (line 45) | Add the trust epoch, the key-state boundaries per epoch, the epoch-transition evidence reference and the high-water epoch | 4, 6, 7 |
| `Assert-NsA4Authority` (around line 183) | Validate the new fields; refuse a transition with no independent evidence | 4, 6, 8 |
| `Invoke-NsA4PreflightCore` (line 214) | Pass the epoch-aware high-water and boundaries to the verifier | 7 |

**Existing tests whose expectation or fixtures must be revised** (in `tests/Invoke-NsA4VerifierTests.ps1`; unchanged on this branch):

| Test | Why |
| --- | --- |
| A4V1-22, A4V2A-20 (revoked key) | Split into: a record after the boundary STOPs; a record before it stays valid history but is not current |
| A4V1-04, A4V1-23, A4V1-24 (retired key) | Semantics kept (rule 1); key-state line form changes |
| A4V1-16, A4V1-17, A4V2A-12 (anchor and key-state form) | New vocabulary |
| A4V1-60, A4V1-61, A4V1-62, A4V2A-18 (high-water) | Add the epoch dimension |

**New tests needed:**
1. Prospective revocation keeps history auditable and refuses later authorization (rule 2).
2. A historically valid record is not current authorization (rule 5).
3. A compromise boundary quarantines and fails closed (rule 3).
4. Recovery re-approval passes only with independent authority, and fails before the boundary (rule 3).
5. A timestamp alone cannot move a boundary (rule 6).
6. The loss of all keys is accepted only with an authenticated new epoch (rule 4).
7. An epoch that self-authorizes its trust anchor is refused (rule 8).
8. A sequence reset in a new epoch is refused (rule 8).
9. The high-water survives an epoch change (rule 7).
10. Historical chains stay immutable across epochs (rule 5).
11. An earlier epoch's approval is never current (rules 4 and 5).

**Package scenarios affected:**
- **Revised:** A4-T15, A4-T16, A4-T23, A4-T24, A4-T25, A4-T26 and A4-T41.
- **New scenarios** are needed for rules 3 to 8. They will be added with the next slice, not here.
