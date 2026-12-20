# Equity Intraday V1 — EI7E-D05 A4-V1 Signed Approval Verifier

## Status

| Item | Status |
| --- | --- |
| **Status** | **ENGINEERING SLICE A4-V1 — SYNTHETIC MOCK ACCEPTANCE ONLY. NOT INTEGRATED. NOT AUTHORIZED FOR OPERATIONAL USE** |
| Authority | The owner's C1-5 design-direction approval and A4-V1 engineering instruction of 2026-12-12 ([register section 41](../product/Equity-Intraday-V1-EI7-Decision-Register.md#41-c1-5-design-direction-approval-and-a4-v1-mock-verifier-slice-2026-12-12)) |
| Design source | [C1-5 Signed A4 Custody Implementation and Acceptance Package](../product/Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md), sections 5, 6.8 and 9 |
| Code | [`equity-d05-a4-verifier/NorthstarA4Verifier.psm1`](equity-d05-a4-verifier/NorthstarA4Verifier.psm1); tests in [`equity-d05-a4-verifier/tests/Invoke-NsA4VerifierTests.ps1`](equity-d05-a4-verifier/tests/Invoke-NsA4VerifierTests.ps1) |
| Result on the engineering machine | 90 of 90 tests PASS (section 8). **Synthetic records and test-only keys only.** No physical security key, no PARADOX, no custody and no runbook integration was tested |
| Production outcome | In A4-V1 the production policy can end at most **NOT_AUTHORIZED**, never VERIFIED: no production authority for the trust anchor or the current-approval reference is established (section 4) |
| D05-R; D05-X; D1; V1 | D05-R **DRAFT — NOT AUTHORIZED**. D05-X, D1 and V1 **NOT AUTHORIZED** |
| *Update, 2026-12-20, A4-V3A* | **Owner-signed authority statement, synthetically verified** (section 15; [register section 46](../product/Equity-Intraday-V1-EI7-Decision-Register.md#46-a4-p4-and-a4-p11-design-directions-conditionally-approved-a4-v3a-signed-authority-verification-2026-12-20)). A new, separate module, `NorthstarA4Authority.psm1`, verifies `northstar-a4-authority@1` statements against a TEST-ONLY trust anchor. This module, the preflight module and the runbook are **unchanged, byte for byte**. Production stays **NOT_AUTHORIZED**. The suite holds 224 cases: the 179 earlier ones and 45 A4-V3A cases |
| *Update, 2026-12-13, A4-V2B-2* | **Wired into the D05 runbook, fail-closed** (section 14; [register section 45](../product/Equity-Intraday-V1-EI7-Decision-Register.md#45-ic-16-and-ic-17-approved-a4-v2b-2-fail-closed-runbook-integration-2026-12-13)). Every A4 procedure asks the production preflight at run start and before every manifest use, and STOPs while the production authority is UNAVAILABLE. This module is unchanged. The suite holds 179 cases: the 150 earlier ones and 29 runbook integration cases. *T32 correction:* a run-start A4 refusal now comes before the run folder and any Docker call (section 14.9) |
| *Update, 2026-12-13, A4-V2B-1* | **P4-1 epoch-aware revocation and recovery is synthetically implemented** in this module and the A4-V2A preflight (section 13; [register section 44](../product/Equity-Intraday-V1-EI7-Decision-Register.md#44-a4-v2b-1-synthetic-implementation-of-p4-1-epoch-aware-revocation-and-recovery-2026-12-13)). The suite holds 150 cases: 90 A4-V1, 30 A4-V2A and 30 A4-V2B-1. Production stays **NOT_AUTHORIZED** |
| *Update, 2026-12-13* | The suite now also holds 30 A4-V2A cases (120 in all); this module is unchanged. The authority boundary, the test-only preflight and the A4-P4 and A4-P11 proposals are in the [A4-V2A note](Equity-Intraday-V1-EI7E-D05-A4-V2A-Trust-Authority-and-Test-Only-Preflight.md) |

**Read this first.**
- **Not wired in.** This is a separately callable library. It is **not** wired into MP1 to MP8, MR1 to MR8 or any runbook template, and no runbook template is changed.
- **No real A4 can pass.** It cannot verify a real A4: there is none. Even a perfectly signed record ends NOT_AUTHORIZED in production mode until a later, reviewed slice establishes the production authorities.
- **Test keys are boxed in.** Test keys are accepted **only** under the explicit `TestOnly` policy, whose best outcome is `VERIFIED_TEST_ONLY`. That outcome is never an authorization.

## Contents

1. [Scope](#1-scope)
2. [Files](#2-files)
3. [Public interface](#3-public-interface)
4. [Trusted inputs and trust boundaries](#4-trusted-inputs-and-trust-boundaries)
5. [Verification order and failure results](#5-verification-order-and-failure-results)
6. [SSHSIG and exact-byte handling](#6-sshsig-and-exact-byte-handling)
7. [Test execution](#7-test-execution)
8. [Results](#8-results)
9. [Coverage of A4-T01 to A4-T58](#9-coverage-of-a4-t01-to-a4-t58)
10. [Synthetic-only limitations](#10-synthetic-only-limitations)
11. [Implementation choices not decided by the owner](#11-implementation-choices-not-decided-by-the-owner)
12. [Future integration responsibilities](#12-future-integration-responsibilities)
13. [A4-V2B-1: epoch-aware revocation and recovery](#13-a4-v2b-1-epoch-aware-revocation-and-recovery)
14. [A4-V2B-2: fail-closed runbook integration](#14-a4-v2b-2-fail-closed-runbook-integration)
15. [A4-V3A: owner-signed authority statement and trust verification](#15-a4-v3a-owner-signed-authority-statement-and-trust-verification)

## 1. Scope

**Implemented** (package section references):
- **The record contract:** the `APPROVAL` and `REVOCATION` records and the current-approval reference, exactly as package sections 5.3 and 5.6 list them, with their cross-field rules.
- **Exact-byte rules EB1 to EB5 and EB7.** EB6 is provided as the owner's pre-signing checker, `Test-NsA4RecordFile`.
- **Trust-anchor rules TA2 to TA7,** against independently supplied expected values.
- **Verification steps V1 to V11, V13 and V14,** and a final authority gate.

**Not implemented in A4-V1:**
- **V12** (the custody receipt and its read-back evidence, package section 7.5);
- the reference's own chain (`previous-reference-sha256` is format-checked only);
- ACL entry-set and ancestor reparse checks of the runtime directory (the runbook's `Assert-NsApprovedAcl` and `Assert-NsNoReparsePath` remain the integration's job);
- writing `a4-verified.txt` (the caller receives the inventory);
- every D1 or Python element.

## 2. Files

| File | Role |
| --- | --- |
| `operations/equity-d05-a4-verifier/NorthstarA4Verifier.psm1` | The verifier module, Windows PowerShell 5.1. Pure ASCII. Importing it defines functions and constants only |
| `operations/equity-d05-a4-verifier/NorthstarA4Authority.psm1` | *Added 2026-12-20 (A4-V3A; section 15).* The authority-statement verifier. Pure ASCII. Not imported by the preflight module or the runbook |
| `operations/equity-d05-a4-verifier/tests/Invoke-NsA4VerifierTests.ps1` | The synthetic acceptance harness. Self-contained: no Pester or other module is required |
| This document | Interface, trust boundaries, results and coverage |

No key, record, signature or fixture is stored in the repository. The harness generates everything in a new temporary directory and removes it.

## 3. Public interface

**Input objects.** Each is created by an explicit constructor and type-tagged; plain hashtables are refused.

| Function | Returns | Holds |
| --- | --- | --- |
| `New-NsA4TrustAnchor` | `Northstar.A4.TrustAnchor` | `AllowedSignersPath`, `KeyStatesPath`; the trusted `ExpectedAllowedSignersSha256`, `ExpectedKeyStatesSha256`, `ExpectedSignerLines`, `ExpectedKeyStateLines`; `AuthorityKind`, `AuthorityEvidence` |
| `New-NsA4TrustedReference` | `Northstar.A4.TrustedReference` | The trusted `ReferenceSequence`, `ReferenceSha256`, `CurrentApprovalId`, `CurrentRecordSha256` (`none` allowed, as a pair); `AuthorityKind`, `AuthorityEvidence` |
| `New-NsA4Candidate` | `Northstar.A4.Candidate` | The run's own view: `RunId`, `ServedVolume`, `A1Reference`, `ServedVolumeAnchorPath`, `ManifestPath`, `ManifestDirectory`, `ManifestFileName`, `SettingsManifestSha256`, `SettingsDatabaseSha256` (upper-case, as the runbook settings) |
| `New-NsA4HighWater` | `Northstar.A4.HighWater` | `-NoPriorRun` (explicit), or `ReferenceSequence` and `ReferenceSha256` of the highest reference recorded by a closed run |

**Verification:**

| Function | Behaviour |
| --- | --- |
| `Invoke-NsA4Verification` | Returns a typed `Northstar.A4.VerificationResult` and never throws. Parameters: `SshKeygenPath`, `WorkRoot`, `ApprovalRecordPath`, `ApprovalSignaturePath`, `ChainRecordPaths[]`, `ChainSignaturePaths[]`, `CurrentReferencePath`, `CurrentReferenceSignaturePath`, `TrustedReference`, `TrustAnchor`, `Candidate`, `HighWater`, optional `PriorInventory[]`, `KeyPolicy` (`Production`, the default, or `TestOnly`) and the test seam `ProcessRunner` |
| `Assert-NsSignedA4` | The runbook-facing assertion of package section 9.3. **Production policy and the real `ssh-keygen` only**: it has no `KeyPolicy` and no `ProcessRunner` parameter. It returns the result only when `Outcome` is `VERIFIED`; otherwise it throws `STOP: A4 <Code> at <Step>: <Detail>`. In A4-V1 it therefore always STOPs |
| `Test-NsA4RecordFile` | EB6: the owner's pre-signing checker for a record or reference file (`-Kind RECORD` or `CURRENT`). It never signs |

**Result object:**

| Field | Meaning |
| --- | --- |
| `Outcome` | `VERIFIED` (production; unreachable in A4-V1); `VERIFIED_TEST_ONLY`; `NOT_AUTHORIZED`; `REFUSED` |
| `Authorized` | `$true` only with `VERIFIED` |
| `Code` | The typed result (section 5) |
| `Step` | Where it stopped: `V1` to `V14`, or `GATE` |
| `Detail` | A fixed, safe sentence. It never contains a key, and the work directory is masked |
| Other fields | `KeyPolicy`; `ApprovalId`, `ApprovalRecordSha256`, `ReferenceSequence`, `ReferenceSha256`, `ManifestSha256`, `DatabaseSha256` (set once V14 is passed); `Inventory` (one `role sha256 length` line per input file, in fixed order); `CleanupComplete` |

## 4. Trusted inputs and trust boundaries

| Question | Answered by | Never by |
| --- | --- | --- |
| **Authenticity**: did the owner sign these exact bytes? | `ssh-keygen -Y verify` against the trust anchor, whose bytes must equal the independently supplied expected SHA-256 values and lines (TA2, TA6) | Anything in the record |
| **Currency**: is this the current approval? | The signed current-approval reference, whose sequence and SHA-256, and whose current approval and that record's SHA-256, must equal the independently supplied `TrustedReference` (V8) | The local files alone |
| **Rollback** across runs | `HighWater`, supplied by the caller from closed-run evidence (V13) | — |
| **Candidate identity** | `Candidate`, from the run's own values and files (V10, V11) | The record |

**Authority kinds.** Every trust input states its `AuthorityKind`:

| Policy | Accepted kinds | Best outcome |
| --- | --- | --- |
| `TestOnly` | `TEST-MOCK` only. Anything else is `AUTHORITY_KIND_INVALID` | `VERIFIED_TEST_ONLY` |
| `Production` | **None is established in A4-V1** (`$script:ProductionAuthorityKinds` is empty). `TEST-MOCK`, executor-entered values and any other kind end `NOT_AUTHORIZED` / `AUTHORITY_NOT_ESTABLISHED`, even after every other check passes | `NOT_AUTHORIZED` |

**What is never trusted:**
- **Executor values.** Values an executor types are not treated as independently authenticated. The future integration must add a reviewed authority kind, with its own validation, before production can ever be VERIFIED (section 12).
- **The process seam.** Supplying a `ProcessRunner` also caps the outcome below `VERIFIED`.

**Key types (TA4):**

| Policy | Accepted types |
| --- | --- |
| `Production` | `sk-ssh-ed25519@openssh.com` and `sk-ecdsa-sha2-nistp256@openssh.com` only |
| `TestOnly` | Additionally `ssh-ed25519` and `ecdsa-sha2-nistp256` |

Any other type (for example `ssh-rsa`) is refused under both policies.

## 5. Verification order and failure results

The order is fixed, so the same inputs always give the same `Code` and `Step`. Every failure is `Outcome = REFUSED`.

| Step | Checks | Codes |
| --- | --- | --- |
| V1 | All objects present and type-tagged; trust values well formed; authority kinds stated; `ssh-keygen` at the absolute path (real runner); work root is an existing, plain, absolute directory; chain paths in pairs. EB1: every input is read **once**, as bytes, from an absolute path naming a plain (non-reparse) file of bounded size | `TRUST_ANCHOR_MISSING`, `REFERENCE_AUTHORITY_MISSING`, `INPUT_MISSING`, `INPUT_INVALID`, `TOOL_UNAVAILABLE` |
| V2 | TA2 SHA-256 values and exact lines; EB2 canonical bytes; TA4 exact line form and permitted types; the blob's embedded type; TA5 fingerprints computed from the blob; one state per key; no duplicates | `TRUST_ANCHOR_INVALID`, `KEY_TYPE_NOT_PERMITTED`, `ENCODING_INVALID` |
| V3, V4 | EB2 and the schema of the reference (V3) and of every record (V4): format line and version, exact fields in order, fixed literals, patterns, UTC validity, cross-field rules. EB5 for every signature | `ENCODING_INVALID`, `SCHEMA_INVALID`, `SIGNATURE_INVALID` |
| V3 | The reference signature in `northstar-a4-current@1`; then its key must be `ACTIVE` (V6) | `SIGNATURE_INVALID`, `SIGNER_MISMATCH`, `KEY_TYPE_MISMATCH`, `VERIFIER_PROCESS_FAILED`, `VERIFIER_OUTPUT_UNEXPECTED`, `KEY_STATE_REFUSED` |
| V5, V6 | Every chain record's signature in `northstar-a4-record@1`; then not `REVOKED`, and `RETIRED n` only up to sequence `n` | As V3 |
| V7 | One chain from sequence 1: no gap or fork, `previous-record-sha256` links, unique identifiers, `supersedes` and `revokes` naming earlier approvals; the reference's chain head equals the chain's last record | `CHAIN_INVALID` |
| V8 | The reference equals the trusted sequence and SHA-256 and names the trusted current approval and its SHA-256. `none` is refused. The presented approval is that record, byte-identical to its chain copy, with the same signature | `REFERENCE_MISMATCH`, `APPROVAL_NOT_CURRENT`, `CHAIN_INVALID` |
| V9 | The current approval is neither superseded nor revoked in the chain | `APPROVAL_NOT_CURRENT` |
| V10 | `s1-run-id`, `served-volume`, `a1-reference`, the served-volume anchor's SHA-256, `manifest-directory` and `manifest-file-name` against the candidate | `CANDIDATE_MISMATCH` |
| V11 | The manifest bytes' SHA-256; the manifest's format, profile, database file name, size and SHA-256 and schema SHA-256; the upper-case settings values (EB7) | `HASH_MISMATCH` |
| V13 | The reference sequence against the high-water; same sequence means same SHA-256 | `ROLLBACK_DETECTED` |
| V14 | The inventory equals `PriorInventory` when supplied; the held per-run copies are unchanged | `SUBSTITUTION_DETECTED` |
| GATE | Authority kinds and policy (section 4) | `VERIFIED_TEST_ONLY`; `AUTHORITY_KIND_INVALID`; `NOT_AUTHORIZED` / `AUTHORITY_NOT_ESTABLISHED`; `VERIFIED` (unreachable in A4-V1) |

An unexpected exception is `REFUSED` / `INTERNAL_ERROR`. The work directory is always removed (`CleanupComplete`).

## 6. SSHSIG and exact-byte handling

**The call.** `ssh-keygen -Y verify -f <copy of allowed_signers> -I northstar-owner -n <namespace> -s <copy of signature>`. The arguments are fixed, and nothing is taken from the record.

**Success** requires all of these:
- exit code 0;
- an empty stderr;
- exactly one stdout line, `Good "<namespace>" signature for northstar-owner with <TYPE> key SHA256:<fp>`, followed by CRLF or LF.

Then:
- the fingerprint must be a trusted key and equal the record's `signing-key-fingerprint`;
- `<TYPE>` must be the trusted key's type (`ED25519-SK`, `ECDSA-SK`; `ED25519`, `ECDSA` under `TestOnly`).

**On a non-zero exit,** the detail carries the first line of stderr, bounded to 160 characters, with the work directory masked.

**Exact bytes:**

| Rule | Implementation |
| --- | --- |
| EB1 one read | `FileStream` reads with a size bound. No `Get-Content`, `ReadAllText`, `StreamReader` or pipeline on signed content (checked statically, A4V1-87). `ConvertFrom-Json` is used once, on the candidate manifest only, after its bytes are hashed |
| EB2 bytes, not text | Every byte must be 0x0A or 0x20 to 0x7E, with a final LF and no empty line, before any decoding |
| EB3 same bytes | The array that is hashed and parsed is the one written to `ssh-keygen`'s stdin |
| EB4 / TA6 per-run copies | The checked bytes of `allowed_signers` and of each signature are written to a new, private `a4v1-<guid>` directory under `WorkRoot`. Each copy is marked read-only and **held open with `FileShare.Read`** while `ssh-keygen` runs, so it cannot be written, replaced, renamed or deleted (shown in A4V1-77). It is re-hashed through the held handle after every call. Only these copies are passed to `ssh-keygen`; they are removed afterwards |
| Binary-safe stdin | Bytes are written to the process's standard-input **base stream**, never the PowerShell pipeline. **Finding (2026-12-13):** .NET Framework writes `[Console]::InputEncoding`'s preamble to the child's stdin as soon as the process starts. On a console whose input encoding is UTF-8 with a BOM, every signature therefore failed with "incorrect signature". The verifier now switches to the preamble-free UTF-8 encoding of the same code page for the duration of `Process.Start` only, restores it, and refuses if the stdin writer would still prefix a preamble. The suite passes under both console states (section 8) |
| EB5 signatures | At most 4 KiB, canonical bytes, armoured `-----BEGIN/END SSH SIGNATURE-----`, passed on unchanged |
| EB7 hash text | 64 lower-case hex characters in records. Only a verified value is upper-cased, for comparison with a runbook setting |

## 7. Test execution

From Windows PowerShell 5.1, on any machine with OpenSSH for Windows. No administrator rights are needed, and nothing is installed.

```powershell
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\operations\equity-d05-a4-verifier\tests\Invoke-NsA4VerifierTests.ps1
```

| Parameter | Use |
| --- | --- |
| `-SshKeygenPath` | Absolute path of `ssh-keygen.exe`. Default: the one on `PATH`. Without it, tests needing real OpenSSH report **NOT RUN**, never PASS |
| `-TestRoot` | Parent of the temporary test directory. Default: the user's temporary directory |
| `-Only` | Comma-separated test identifiers, for diagnosis. A filtered run always exits non-zero |

**Exit codes:**
- 0: every test ran and passed;
- 1: any test failed;
- 2: any test did not run, or the run was filtered.

**Test-only material:**
- **Keys.** Software ed25519, ECDSA P-256 and RSA keys are generated with `ssh-keygen` inside the temporary directory, commented `northstar-a4-TEST-ONLY-NOT-TRUSTED`.
- **Signatures.** Records are signed with `ssh-keygen -Y sign` there.
- **Security keys.** These are synthetic **public** blobs with no private key. Their "signatures" are a synthetic armour that only the mock runner sees.
- **Cleanup.** No key is added to an agent, no key or record is printed, and the directory is removed at the end (A4V1-90).

## 8. Results

Engineering machine, 2026-12-13: Windows PowerShell `5.1.26100.10229`; `OpenSSH_for_Windows_9.5p2, LibreSSL 3.8.2` (`C:\WINDOWS\System32\OpenSSH\ssh-keygen.exe`), the same OpenSSH version the owner reported for PARADOX. This is **not** PARADOX evidence.

| Run | Result |
| --- | --- |
| Child `powershell.exe -File`; console input encoding UTF-8 **with** a 3-byte preamble | **90 total, 90 PASS, 0 FAIL, 0 NOT RUN**; exit 0 |
| In the calling PowerShell process; console input preamble 0 bytes | **90 total, 90 PASS, 0 FAIL, 0 NOT RUN**; exit 0 |
| `-SshKeygenPath` set to a non-existent path | 90 total, **14 PASS, 0 FAIL, 76 NOT RUN**; exit 2. The 14 are the mock-process, production-policy and static tests: A4V1-13, 69 to 74, 82 to 85, 87, 88 and 90 |

**Side effects checked:**
- after every verification, the work root is empty;
- after every run, no test directory remains;
- `%USERPROFILE%\.ssh` was absent before and after;
- the `ssh-agent` service was unchanged (Stopped, Disabled).

**Demonstrated security failure cases** (all fail closed):

| Area | Refused |
| --- | --- |
| Payload and signature | An altered payload (record and reference); an altered detached signature |
| Signer | An untrusted key; a trusted key naming the other key; a wrong namespace either way; a wrong key type in the verifier output |
| Trust anchor | `ssh-rsa` in the anchor; a modified `allowed_signers`, with and without a matching SHA-256; an extra `cert-authority` option; a key-state fingerprint not matching the blob; a blob whose type differs from its line; a missing anchor or file |
| Key states | `REVOKED`; `RETIRED` beyond its sequence; a reference signed by a retired key |
| Canonical form | CRLF, BOM, trailing space, tab and a missing final LF (each signed over the deviant bytes); upper-case hex; duplicated, reordered, missing or extra fields; version 2; status `DRAFT` |
| Candidate and hashes | A wrong manifest, database SHA-256, settings value, `RUN_ID`, served volume, anchor bytes, manifest directory or file name |
| Missing inputs | A missing record, signature or reference; a missing or unstated reference authority; a missing high-water |
| Currency and chain | An old or superseded approval; a revoked approval (with and without a current reference); a `REVOCATION` named as current; rollback by a validly signed older copy; a newer local copy against older trusted values; a reference digest mismatch; a high-water rollback; a chain gap, fork or broken link; a missing chain head; a substituted signed approval |
| Process | Process start failure; timeout; incomplete result; unexpected output; stderr text; non-zero exit; a missing `ssh-keygen` |
| Substitution | Per-run copies cannot be overwritten, deleted or renamed during the call; a source swap during the call has no effect and is refused at the next use; a valid re-signed approval within a run is caught by V14 |
| Policy | Test keys refused in production; a security-key world passing every check still `NOT_AUTHORIZED`; `Assert-NsSignedA4` always STOPs and exposes no bypass |

## 9. Coverage of A4-T01 to A4-T58

**Status vocabulary:**
- **VERIFIED — A4-V1 verifier scope:** the scenario's verifier behaviour is demonstrated by the tests listed, with synthetic records and test-only keys. Its runbook integration, host and runtime parts are **not**.
- **PARTIAL — A4-V1:** part of the scenario is demonstrated; the rest stays PLANNED.
- **PLANNED:** not demonstrated.

| Scenario | Tests (A4V1-) | Status |
| --- | --- | --- |
| A4-T01 | 01 | VERIFIED — A4-V1 verifier scope |
| A4-T02 | 05, 06, 07 | VERIFIED — A4-V1 verifier scope |
| A4-T03 | 08, 09 | VERIFIED — A4-V1 verifier scope |
| A4-T04 | 10, 11 | VERIFIED — A4-V1 verifier scope |
| A4-T05 | 19, 20 | VERIFIED — A4-V1 verifier scope ("before any Docker call" is integration) |
| A4-T06 | 14, 15 | VERIFIED — A4-V1 verifier scope |
| A4-T07 | 38 | VERIFIED — A4-V1 verifier scope |
| A4-T08 | 39 | VERIFIED — A4-V1 verifier scope |
| A4-T09 | 40, 41 | VERIFIED — A4-V1 verifier scope |
| A4-T10 | 42, 43, 44 | VERIFIED — A4-V1 verifier scope |
| A4-T11 | 45, 46 | VERIFIED — A4-V1 verifier scope (MP3 is integration) |
| A4-T12 | 47, 48, 49 | VERIFIED — A4-V1 verifier scope |
| A4-T13 | 03, 53, 54 | VERIFIED — A4-V1 verifier scope |
| A4-T14 | 55, 56 | VERIFIED — A4-V1 verifier scope |
| A4-T15 | 52, 57, 60, 61, 62, 66 | VERIFIED — A4-V1 verifier scope (the high-water is caller-supplied) |
| A4-T16 | 63, 64, 65, 66 | VERIFIED — A4-V1 verifier scope |
| A4-T17 | 25 to 29 | VERIFIED — A4-V1 verifier scope |
| A4-T18 | 30 | VERIFIED — A4-V1 verifier scope |
| A4-T19 | 31 to 35 | VERIFIED — A4-V1 verifier scope |
| A4-T20 | 36, 89 | VERIFIED — A4-V1 verifier scope |
| A4-T21 | 78, 80 | VERIFIED — A4-V1 verifier scope (`a4-verified.txt` is integration) |
| A4-T22 | 53, 67, 68 | VERIFIED — A4-V1 verifier scope |
| A4-T23 | 22 | VERIFIED — A4-V1 verifier scope |
| A4-T24 | 23, 24 | VERIFIED — A4-V1 verifier scope |
| A4-T25 | 04 | PARTIAL — A4-V1: mock-layer rotation; host evidence PLANNED |
| A4-T26 | — | PLANNED (host) |
| A4-T27 | — | PLANNED (V12 not implemented) |
| A4-T28 | 69 to 75 | VERIFIED — A4-V1 verifier scope |
| A4-T29 | 76 | VERIFIED — A4-V1 verifier scope, under both console encodings |
| A4-T30 | 79 | PARTIAL — A4-V1: repeated verification; D1 restart PLANNED |
| A4-T31 | — | PLANNED (MP integration) |
| A4-T32 | — | PLANNED (MR integration) |
| A4-T33 | — | PLANNED. No template was changed, so the 90 earlier template cases were not rerun |
| A4-T34 | — | PLANNED (amended templates do not exist) |
| A4-T35 | 87 | PARTIAL — A4-V1: the verifier contains no signing or agent command; templates and host PLANNED |
| A4-T36 to A4-T43 | — | PLANNED (host, devices, vault, recovery) |
| A4-T44, A4-T45 | — | PLANNED (D05-X) |
| A4-T46 | — | PLANNED (D1) |
| A4-T47 | — | PLANNED (no Python verifier) |
| A4-T48 | 82, 85, 86, 87, 88, 90 | VERIFIED — A4-V1 verifier scope |
| A4-T49 | — | PLANNED (amended runbook) |
| A4-T50 | — | PLANNED (host, devices) |
| A4-T51 | 02, 12, 13, 18, 83 | PARTIAL — A4-V1: ECDSA software stand-in, type pinning, `ecdsa-sk` anchor rules (mock); physical `ecdsa-sk` PLANNED |
| A4-T52 | 12, 81, 82, 84, 86 | VERIFIED — A4-V1 verifier scope |
| A4-T53 | 57, 58, 59 | VERIFIED — A4-V1 verifier scope |
| A4-T54 | 55 | PARTIAL — A4-V1: a `none` reference STOPs; stopping an open run and the host part PLANNED |
| A4-T55 | — | PLANNED (V12 not implemented) |
| A4-T56 | 76, 77, 78 | VERIFIED — A4-V1 verifier scope |
| A4-T57 | 15, 16, 17, 18, 21 | VERIFIED — A4-V1 verifier scope |
| A4-T58 | 25, 26, 87 | VERIFIED — A4-V1 verifier scope |

**Totals:** 32 VERIFIED — A4-V1 verifier scope; 5 PARTIAL — A4-V1; 21 PLANNED; 58 in all.

## 10. Synthetic-only limitations

- **No hardware.** No physical security key was used. `sk-*` behaviour is simulated: synthetic public keys, plus a mock runner that returns the success line OpenSSH is **expected** to print for security keys (`ED25519-SK`, `ECDSA-SK`). That form is unverified until HE-5.
- **Software stand-ins.** The real-OpenSSH tests use software keys under `TestOnly`. They show the SSHSIG mechanics, not user presence or user verification (HE-3, HE-6).
- **No production authority.** No production authority kind exists, so production can only end `NOT_AUTHORIZED`.
- **Not exercised:** custody, read-back and receipts (V12); the Personal Vault; the recovery medium; host ACLs and ancestor reparse points; PARADOX; MP1 to MP8, MR1 to MR8 and every runbook template; D1 and the E1 start.
- **Engineering machine only.** The results come from the engineering machine, not PARADOX.

## 11. Implementation choices not decided by the owner

These are the narrowest safe choices where the package left a detail open. **None is an owner decision.**

| # | Choice | Why |
| --- | --- | --- |
| IC-1 | `key-states.txt` lines are `<fingerprint> ACTIVE`, `<fingerprint> REVOKED` or `<fingerprint> RETIRED <n>`, under the canonical byte rules, with one line per trusted key | The package names the states but not the line form |
| IC-2 | A current-approval reference must be signed by an `ACTIVE` key | The `RETIRED after sequence n` rule counts record sequences, not reference sequences |
| IC-3 | `manifest-directory` is compared with the candidate as an exact, case-sensitive string | Stricter than the runbook's case-insensitive path comparison; a mismatch STOPs |
| IC-4 | Production authority kinds: none; `TestOnly` accepts only `TEST-MOCK` | The independent authority's production form is not yet designed |
| IC-5 | A supplied `ProcessRunner` caps the outcome below `VERIFIED` | No test seam can produce an authorization |
| IC-6 | `ssh-keygen` must print exactly one success line and nothing on stderr | Fail closed on any unexpected form |
| IC-7 | `ssh-keygen` timeout: 60 seconds | Bounded; a timeout is `VERIFIER_PROCESS_FAILED` |
| IC-8 | The console input encoding is switched to preamble-free UTF-8 during `Process.Start` only. A non-UTF-8 encoding that carries a preamble is refused | Section 6, binary-safe stdin |
| IC-9 | A record and its signature are presented both as the approval and within the chain, and must be byte-identical in both | Makes local substitution of either detectable |
| IC-10 | `s1-capture-path` must equal `<s1-run-id>/s1-capture/candidate-manifest.json` exactly | Package section 5.3, field 17 |
| IC-11 | Size bounds: records and references 8 KiB (package section 5.2); signatures 4 KiB (EB5); anchor files 64 KiB; the manifest 1 MiB (T1's `MAX_MANIFEST_BYTES`) | Bounded reads |

## 12. Future integration responsibilities

None of these is authorized by A4-V1.

| # | Responsibility | Where |
| --- | --- | --- |
| FI-1 | **Establish the production authorities.** Design, review and approve how the trust-anchor and current-reference values reach a run with independent authentication (A4-P11). Then add that kind, and its validation, to `$script:ProductionAuthorityKinds`. Until then, production stays `NOT_AUTHORIZED` | Owner decision; a reviewed slice |
| FI-2 | Integrate `Assert-NsSignedA4` into `Assert-NsA4Inputs`, `Start-NsRun -RequiresA4`, `Assert-NsApprovedManifest`, MP1, MP2, MP4, MP7 and MR1, MR2, MR4 (package section 9.4). The verifier is pasted, or loaded, by the run library without change | Runbook amendment slice |
| FI-3 | Supply `WorkRoot` inside the run's evidence folder; write `a4-verified.txt` once from `Inventory`; pass it as `PriorInventory` on every later use; derive `HighWater` from closed runs | Run library |
| FI-4 | Add the ACL entry-set and ancestor reparse checks of the runtime directory (`Assert-NsApprovedAcl`, `Assert-NsNoReparsePath`) | Run library; C1-4 |
| FI-5 | Implement V12 (receipt and read-back evidence) and the reference chain | A later verifier slice |
| FI-6 | Host evidence HE-1 to HE-10, including the real security-key success line (HE-5), with TEST devices only | C1-10 host preparation |
| FI-7 | The D1 verifier and the Python parity vectors (A4-T46, A4-T47) | D1 |
| FI-8 | Rerun the 90 earlier template mock cases after integration (A4-T33, A4-T34) | Runbook amendment slice |

*Update, 2026-12-13 (A4-V2B-2; section 14):* FI-2 and FI-3 are done in the runbook templates, fail-closed. FI-4 is met by the existing `Assert-NsNoReparsePath` checks; the runtime directory's ACL entry set stays with C1-4. FI-8: the 90 historical cases were never retained and were not rerun; code identity is checked instead (RB-27). FI-1, FI-5, FI-6 and FI-7 remain.

## 13. A4-V2B-1: epoch-aware revocation and recovery

*Added 2026-12-13.* This section records the synthetic implementation of the owner-approved P4-1 rules ([register section 43](../product/Equity-Intraday-V1-EI7-Decision-Register.md#43-p4-1-approved-epoch-aware-a4-key-revocation-and-recovery-2026-12-13); evidence in [register section 44](../product/Equity-Intraday-V1-EI7-Decision-Register.md#44-a4-v2b-1-synthetic-implementation-of-p4-1-epoch-aware-revocation-and-recovery-2026-12-13)).
- **Rules approved; contract proposed.** The eight rules are approved. The contract extensions below, and IC-12 to IC-22, are **PROPOSED**: part of A4-P4's remaining decisions.
- **Contained in TEST-ONLY.** Every security-relevant open choice is contained in the `TestOnly` policy. Production still ends at most **NOT_AUTHORIZED**.

### 13.1 Rule-to-code mapping

| Rule | Code |
| --- | --- |
| 1. Retirement | `Get-NsA4RecordAudit`: `RETIRED b` makes records with sequence ≤ `b` AUDITABLE and refuses later ones (`KEY_STATE_REFUSED`, V6). V8: a pre-boundary approval may stay current within its epoch |
| 2. Prospective revocation | `REVOKED b`: records with sequence < `b` are AUDITABLE; at or after `b`, `KEY_STATE_REFUSED`. V8: an approval signed by a revoked key is never current (`APPROVAL_NOT_CURRENT`) |
| 3. Compromise | `COMPROMISED b` or `COMPROMISED none`: records at or after `b` (or all of them) are QUARANTINED. V8: any compromised key in the current epoch gives `AUTHORITY_QUARANTINED`, and so does a quarantined approval. Recovery needs a new epoch (IC-16) |
| 4. Loss of all authority | `Read-NsA4TrustStateV2`: an epoch with cause `LOSS` requires that the previous epoch has no `ACTIVE` key |
| 5. History is not authorization | `RecordAudit` reports `crypto-VALID`, `audit-AUDITABLE` or `audit-QUARANTINED`, and `current-YES` or `current-NO`, separately. V8: the current approval must lie in the current epoch |
| 6. Authenticated boundaries | Every boundary is a record **sequence** in the authority-authenticated key states (TA2). No timestamp is read for authorization (A4V2B-N06) |
| 7. Anti-rollback | V13: the reference sequence, epoch and authority revision, and optionally the key-states SHA-256 at the same revision, must not fall. Format 2 requires an epoch-aware high-water. The preflight takes it only from the authority |
| 8. No self-authorization | V7: an EPOCH-TRANSITION is accepted only at the sequence, and with the SHA-256, that the authenticated key states name. Keys enter only through the anchor (TA7). Epoch first-sequences and revisions must strictly increase |

### 13.2 Versioned contract (PROPOSED)

**Key-states format 2.** Selected by its first line; version-1 files keep their exact meaning.

```text
northstar-a4-key-states 2
authority-revision <r>
current-epoch <E>
epoch <e> first-sequence <s> previous <e-1|none> opened-by <sha256|none> cause <GENESIS|ROTATION|REVOCATION|COMPROMISE|LOSS> revision <r_e>
key <fingerprint> epoch <e> <ACTIVE | RETIRED <b> | REVOKED <b> | COMPROMISED <b|none>>
```

**Rules:**
- **Epochs.** Epochs are 1 to `E`, consecutive. Epoch 1 is `GENESIS` at sequence 1, with no previous epoch and no `opened-by`. Each later epoch names its predecessor and its transition record's SHA-256, and strictly increases both `first-sequence` and `revision`, each ≤ `authority-revision`. `current-epoch` is the last epoch.
- **Keys.** Every anchor key has exactly one line, in a known epoch. Boundaries are decimal with no leading zero, and are not before the key's epoch.
- **Causes.** `COMPROMISE`, `REVOCATION` and `LOSS` each require a matching key state in the previous epoch.
- **Trusted values.** `New-NsA4TrustAnchor -ExpectedTrustEpoch -ExpectedAuthorityRevision` must equal the file; both are required for format 2. With version-1 key states, an expected epoch other than 1 is refused.

**Record format 2.** It carries only `EPOCH-TRANSITION`. A version-1 record is never reinterpreted, and a format-2 `APPROVAL` is refused.

| # | Field | Value |
| --- | --- | --- |
| 0 | Format line | `northstar-a4-record 2` |
| 1 | `record-type` | `EPOCH-TRANSITION` |
| 2 | `transition-id` | `a4e-<YYYYMMDD>-<NNN>` |
| 3 | `sequence` | The new epoch's `first-sequence`; continuous with the chain |
| 4 | `previous-record-sha256` | The previous epoch's last record (the epoch linkage) |
| 5 | `status` | `OPENED` |
| 6 | `trust-epoch` | The new epoch, ≥ 2 |
| 7 | `previous-epoch` | `trust-epoch` − 1 |
| 8 | `transition-cause` | As the epoch line |
| 9 | `authority-revision` | As the epoch line |
| 10 | `approver-principal` | `northstar-owner` |
| 11 | `approved-utc` | Not used for authorization |
| 12 | `signing-key-fingerprint` | An `ACTIVE` key of the new epoch: proof of possession only, not authorization |

**High-water.** `New-NsA4HighWater -TrustEpoch -AuthorityRevision [-KeyStatesSha256]`, alongside the reference sequence and SHA-256.

**Preflight authority fields:** `TrustEpoch`; `EpochTransitionEvidence` (`none` only in epoch 1); `HighWaterTrustEpoch`, `HighWaterAuthorityRevision` and `HighWaterKeyStatesSha256` (required unless `HighWaterNoPriorRun`).

### 13.3 Key lifecycle semantics

| State | Historical audit | Current authorization | Reference signing |
| --- | --- | --- | --- |
| `ACTIVE` | AUDITABLE | Yes, in its own epoch, if that epoch is current | Yes, in the current epoch |
| `RETIRED b` | Sequence ≤ `b` AUDITABLE; later records STOP | A pre-boundary approval may stay current within the current epoch | No |
| `REVOKED b` | Sequence < `b` AUDITABLE; at or after `b`, STOP | Never | No |
| `COMPROMISED b` / `none` | Sequence < `b` AUDITABLE; at or after `b`, or all records, QUARANTINED | Never; the whole epoch is quarantined while current | No |
| Version-1 `REVOKED` | No authenticated boundary: every record STOPs (unchanged) | Never | No |

**Separate determinations.** Cryptographic validity (V3, V5), historical audit status (V6) and current authorization (V8, V9) are separate. A later `ACTIVE` key never legitimizes a quarantined approval: re-approval is a new record.

### 13.4 Compromise and recovery

**Quarantine.** A compromise in the current epoch STOPs every current authorization (`AUTHORITY_QUARANTINED`).

**Recovery:**
1. The authority publishes (here: TEST-MOCK) format-2 key states with a new epoch (`cause COMPROMISE` or `LOSS`), new key identities, the transition record's SHA-256 and an advanced revision.
2. A new-epoch key signs the EPOCH-TRANSITION.
3. The candidate is re-approved in the new epoch.

The earlier chain stays immutable and auditable, including its quarantined records. An epoch-1 approval is never current in epoch 2.

**Refused** (shown by tests):
- an epoch declared without the authority;
- a transition the key states do not name;
- a transition signed by an earlier-epoch, unlisted or tampered key;
- version-1 states carrying a transition;
- a mismatched trusted epoch;
- a missing transition record;
- a transition whose fields disagree with the epoch line;
- a sequence or revision that does not advance.

The independent authority is simulated. No production recovery issuer exists.

### 13.5 New result codes and fields

**Codes:**
- `KEY_EPOCH_MISMATCH` (V6): a record, or the reference, signed by a key of another epoch;
- `AUTHORITY_QUARANTINED` (V8);
- `EPOCH_TRANSITION_INVALID` and `EPOCH_TRANSITION_UNAUTHORIZED` (V7).

**Fields:** `TrustStateVersion`, `TrustEpoch`, `AuthorityRevision` and `RecordAudit`, one line per record:

```text
record-<seq> <id> <type> epoch-<e> key-<state> crypto-VALID audit-<AUDITABLE|QUARANTINED> current-<YES|NO>
```

The `current-` part is added only when the outcome is not REFUSED.

### 13.6 Results

Engineering machine, 2026-12-13: Windows PowerShell 5.1.26100.10229 and OpenSSH_for_Windows_9.5p2. This is **not** PARADOX evidence.

| Run | Result |
| --- | --- |
| A. Child process; console input UTF-8 **with** BOM | **150 total, 150 PASS, 0 FAIL, 0 NOT RUN**; exit 0 |
| B. In process; console input without BOM | **150 total, 150 PASS, 0 FAIL, 0 NOT RUN**; exit 0 |
| C. `ssh-keygen` unavailable | 150 total, **17 PASS, 0 FAIL, 133 NOT RUN**; exit 2, a limitation, not a full run. The 17: the 14 A4-V1 mock and static cases, A4V2A-29, A4V2A-30 and A4V2B-N14 |

**Composition.** 90 A4-V1 and 30 A4-V2A cases are preserved, with IDs unchanged; 4 are revised (section 13.7); 30 A4-V2B-1 cases are added.

**Side effects:** no test directory was left, the user TEMP was unchanged, `~/.ssh` was absent before and after, and the `ssh-agent` service was unchanged.

**Mutation check.** Scratch copies of the module, each disabling one control, were run against the guarding cases. Every mutation was caught:

| Mutation | Caught by |
| --- | --- |
| The epoch check of the current approval | ER-11 |
| Current-epoch quarantine | ER-06 |
| The transition `opened-by` binding | ER-08 |
| The high-water epoch comparison | ER-09; isolated after the first check missed it |
| The high-water revision comparison | ER-09 |
| Restoring a blanket refusal for format-2 `REVOKED` | ER-04 |

### 13.7 Existing tests revised or reviewed

| Test | Change |
| --- | --- |
| A4V1-22, A4V2A-20 | **Revised name and assertion.** Version-1 `REVOKED` has no authenticated boundary, so the record is refused; A4V1-22 now also asserts the stated reason. The expectation (`KEY_STATE_REFUSED`, V6) is unchanged |
| A4V2A-18, A4V2A-28 | **Revised fixture.** The authority's high-water now carries `HighWaterTrustEpoch`, `HighWaterAuthorityRevision` and `HighWaterKeyStatesSha256` (rule 7). Without them the preflight fails closed with `AUTHORITY_INVALID`, which is shown separately by A4V2B-N04. The expectation (`ROLLBACK_DETECTED`) is unchanged |
| A4V1-04, A4V1-16, A4V1-17, A4V1-23, A4V1-24, A4V1-60, A4V1-61, A4V1-62, A4V2A-12 | **Reviewed, unchanged.** Version-1 key states and high-water keep their exact meaning; the format-2 equivalents are new cases |

**New cases:**

| Case | Behaviour |
| --- | --- |
| ER-01 | Active key, format 2 |
| ER-02 | Retired history is auditable |
| ER-03 | A retired key cannot sign a new approval |
| ER-04 | Revoked history is auditable |
| ER-05 | A revoked key cannot authorize at or after its boundary, nor keep an earlier approval current |
| ER-06 | Compromise quarantine |
| ER-07 | Recovery epoch, for all four causes, also through the test-only preflight |
| ER-08 | Seven self-authorization variants refused |
| ER-09 | Six reset and rollback variants refused |
| ER-10 | High-water continuity, also through the preflight |
| ER-11 | Old approval replay refused |
| N01 to N19 | Unknown states; ambiguous boundaries; malformed or duplicate epochs; untrusted recovery evidence; key-epoch mismatch; timestamp independence; transition field mismatch; a missing transition; reference-signer rules; format-version strictness; a transition presented as the approval; a quarantined approval named current; LOSS and COMPROMISE preconditions; production `NOT_AUTHORIZED` (OpenSSH-independent); production preflight; a later epoch claimed by version-1 states; an unknown key epoch; repeat consistency |

### 13.8 Coverage changes (package section 11)

| Scenario | Requirement | Owning tests | Status | Evidence scope; remaining limitation |
| --- | --- | --- | --- | --- |
| A4-T15 | Rollback refused | + ER-09, ER-10 | VERIFIED (unchanged) | Synthetic; the protected high-water is caller- or authority-supplied |
| A4-T16 | Chain integrity | + ER-09, N03 | VERIFIED (unchanged) | Synthetic |
| A4-T23 | A revoked key cannot authorize | A4V1-22, A4V2A-20, ER-04, ER-05, N06 | VERIFIED (unchanged; semantics now P4-1) | Synthetic; boundaries come from the simulated authority |
| A4-T24 | Retired-key boundary | A4V1-23, A4V1-24, ER-02, ER-03, N09 | VERIFIED (unchanged) | Synthetic |
| A4-T25 | Rotation | A4V1-04, ER-07 (ROTATION), ER-11 | PARTIAL (unchanged) | Host evidence PLANNED |
| A4-T26 | Revocation end to end | ER-04, ER-05, ER-07 (REVOCATION) | **PLANNED → PARTIAL** | Synthetic logic only; TEST device and host PLANNED |
| A4-T41 | Lost primary key | ER-04, ER-07 (LOSS) | **PLANNED → PARTIAL** | Synthetic logic only; hardware and host PLANNED |
| A4-T59 to A4-T64 | P4-1 rules (new) | ER-01 to ER-11, N01 to N19 | **VERIFIED — A4-V2B-1 verifier scope** | Synthetic, TEST-ONLY authority; **not operational recovery evidence** |

### 13.9 Implementation choices (PROPOSED; part of A4-P4)

| # | Choice |
| --- | --- |
| IC-12 | The key-states format 2 grammar of section 13.2, carried in the authority-authenticated key-states file |
| IC-13 | A key belongs to exactly one epoch; recovery enrolls new key identities |
| IC-14 | Epochs are record-sequence ranges. Sequences continue across epochs and are never reset. An epoch starts at its EPOCH-TRANSITION |
| IC-15 | The boundary semantics of section 13.3, including "a revoked key's approval is never current" and "a retired key's pre-boundary approval may stay current within its epoch" |
| IC-16 | Recovery from compromise always opens a new epoch; there is no intra-epoch compromise recovery |
| IC-17 | The current approval must lie in the current epoch, so every epoch change, ROTATION included, requires re-approval |
| IC-18 | The transition is signed by an `ACTIVE` new-epoch key as proof of possession; authorization comes only from the authenticated key states. The cause preconditions are those of section 13.2 |
| IC-19 | Version-1 `REVOKED` is kept as an unbounded refusal |
| IC-20 | The epoch-aware high-water of section 13.2 is required with format 2 and in the preflight authority |
| IC-21 | A reference must be signed by an `ACTIVE` key of the current epoch |
| IC-22 | Quarantined records stay in the chain, and their supersede and revoke effects still apply (fail-closed) |

### 13.10 Limitations

- **Simulated authority.** The independent authority is simulated (TEST-MOCK). No production authority (A4-P11) or recovery issuer exists, and production is NOT_AUTHORIZED.
- **No hardware.** No physical security key was used, and security-key behaviour is mocked as before.
- **Not exercised:** custody (V12), the Vault, host ACLs, PARADOX, MP and MR integration, and D1.
- **The proposed contract** (IC-12 to IC-22) is not owner-approved. *2026-12-13:* IC-16 and IC-17 are now **OWNER APPROVED** ([register section 45](../product/Equity-Intraday-V1-EI7-Decision-Register.md#45-ic-16-and-ic-17-approved-a4-v2b-2-fail-closed-runbook-integration-2026-12-13)); IC-12 to IC-15 and IC-18 to IC-22 stay PROPOSED.

## 14. A4-V2B-2: fail-closed runbook integration

*Added 2026-12-13* ([register section 45](../product/Equity-Intraday-V1-EI7-Decision-Register.md#45-ic-16-and-ic-17-approved-a4-v2b-2-fail-closed-runbook-integration-2026-12-13)). This section records how the merged verifier and preflight are wired into the D05 runbook's approval boundary.
- **Fail-closed.** Every A4 procedure now asks the **production** preflight, which STOPs while its resolver is UNAVAILABLE. No production authority is made available here.
- **Unchanged.** `NorthstarA4Verifier.psm1` and `NorthstarA4Preflight.psm1` are unchanged, byte for byte. The changes are in the runbook templates and the test suite.

### 14.1 Decisions still needed (Phase 4)

Nothing in this table is approved unless the "Approved rule" column says so. **Recommended** means proposed for the owner's decision, not approved. "Blocks" means "blocks a production VERIFIED".

| # | Item | Approved rule | Existing behaviour | Recommended V1 decision | Evidence required | Remaining owner approval | Blocks |
| --- | --- | --- | --- | --- | --- | --- | --- |
| D-1 | A4-P4 baseline: record schemas, EB1 to EB7, TA2 to TA7, V1 to V11, V13, V14 | Design direction approved (register section 41.2); the contract is not | Implemented as the A4-V1 contract (A4-V2A note, section 1) | Accept as the V1 baseline, as proposed in A4-V2A note section 2 | 150 synthetic cases; this slice's 27 integration cases | A4-P4 | **Yes** |
| D-2 | IC-1 to IC-11 | None | Implemented (A4-V2A note, section 3) | Accept as reconciled. Re-check IC-6, the single success line, against HE-5 | HE-5 with a TEST security key | A4-P4 | **Yes** (IC-6 needs HE-5) |
| D-3 | IC-12 to IC-15 and IC-18 to IC-22 (the format-2 contract) | P4-1's eight rules (register section 43) | Implemented (section 13) | Accept as proposed in section 13.9 | Sections 13.6 and 13.8 | A4-P4 | **Yes** |
| D-4 | IC-16: compromise recovery opens a new epoch | **OWNER APPROVED 2026-12-13** (register section 45) | Implemented: `AUTHORITY_QUARANTINED` while a compromised key's epoch is current | — (decided) | ER-06, ER-07 | None | No |
| D-5 | IC-17: every epoch change requires re-approval | **OWNER APPROVED 2026-12-13** (register section 45) | Implemented: the current approval must lie in the current epoch (`APPROVAL_NOT_CURRENT`) | — (decided) | ER-07, ER-11 | None | No |
| D-6 | A4-P11: the production authority | None. Production stays NOT_AUTHORIZED (register sections 42 and 44) | `Resolve-NsA4ProductionAuthority` returns UNAVAILABLE; `$script:ProductionAuthorityKinds` is empty | An owner-signed authority statement, PA-1 to PA-6 of the A4-V2A note section 5, through the interface of section 14.4 | Host protection evidence (A4-V2A note, section 5, items 1 to 6) | A4-P11 | **Yes** |
| D-7 | Trust-anchor provisioning and replacement | Independent enrollment (package 6.7); protected anchors TA1 to TA8 (package 6.8) | Anchor values (lines, SHA-256, epoch, revision) come only from the authority. The runtime `allowed_signers` must equal them (RB-17) | Provision through the signed authority statement. Replacing it only by a new statement with a higher `authority-revision`, published off-host; never by editing the runtime copy | HE-1 to HE-6; A4-T50; a replaced anchor refused on PARADOX | A4-P11; A4-P12 (hardware) | **Yes** |
| D-8 | Current-reference authentication | A separate current-approval reference (package 5.6) | The reference is signed (`northstar-a4-current@1`) and must equal the authority's sequence and SHA-256 (V8) | The authority statement carries the expected sequence and SHA-256 (PA-2); typed values are never an authority | A4-T53 on PARADOX with TEST statements | A4-P11 | **Yes** |
| D-9 | High-water protection | P4-1 rule 7: anti-rollback survives every epoch | Epoch-aware high-water taken only from the authority (V13); `AUTHORITY_INVALID` when missing (RB-16) | A store on PARADOX writable only by a separate owner account (PA-3). The deployment account can read it | Host protection items 1 to 3 | A4-P11; the account model (C1-4) | **Yes** |
| D-10 | Epoch and key-state publication | P4-1 rules 4, 6 and 8: no self-authorized epoch | Format-2 key states must equal the authority's lines and epoch (RB-12, ER-08) | Publish the key states and epoch in the signed authority statement; a new epoch only with an owner-signed transition and a new revision | ER-07, ER-08 on PARADOX with TEST keys | A4-P4 (format); A4-P11 (channel) | **Yes** |
| D-11 | Revocation and recovery operations | P4-1 rules 1 to 8; IC-16 and IC-17 | Synthetic only (section 13) | RT-1 delayed revocation (register section 41.2, decision 7); the revocation procedure of package 6.5 | A4-T26, A4-T41 host parts; TEST devices | A4-P12 (hardware), host preparation | **Yes** (for recovery; not for a first approval) |
| D-12 | Custody and freshness (V12) | Custody read-back separate from authenticity (package 7.5) | **Not implemented**; nothing in V1 to V14 reads a receipt | Implement V12 as specified in section 14.6 before any production enablement (P4-2) | A4-T27, A4-T38, A4-T55 | A4-P4 (P4-2) | **Yes** |

### 14.2 Entry points integrated (runbook section 27.3)

| Function | Role |
| --- | --- |
| `Import-NsA4Preflight` | Once per procedure script: resolve `$A4ModuleRoot`; refuse reparse components; require each module's SHA-256 to equal the A1 value (upper case); import the preflight module, which loads the verifier |
| `Get-NsA4RuntimeFile` | A plain file name inside `$A4RuntimeDir` (A1) |
| `Get-NsA4Request` | Builds an **untrusted** request: the candidate's own identities read from the candidate file; the runtime copies; `WorkRoot` = the run's evidence folder; and `PriorInventory` from `a4-verified.txt`, when present |
| `Assert-NsA4Gate` | Calls **only** `Assert-NsA4Preflight -Request`. Then it requires a production VERIFIED result: outcome `VERIFIED`, `MayProceed`, not `TestOnly`, class `INDEPENDENTLY-AUTHENTICATED`, and an authorized inner `VERIFIED`. It requires that result to be for this candidate's manifest and database, and to agree with the settings cross-check values. Only then does it write evidence |
| `Start-NsRun -RequiresA4` | *T32 correction (section 14.9):* as step `h0-a4`, **before the open-run check, the Docker listing and the run folder**: `Assert-NsA4Inputs -ValidateOnly`, then the gate (`-PreRun`) on `$AcceptedCandidatePath` where the script defines it (MP, MR), else on `$Manifest`. After the run folder exists, it records the A4 inputs and that verification's `a4-verified.txt` |
| `Get-NsA4PreRunWorkRoot` | *T32 correction:* the verifier's transient work directory for the run-start verification: the A1 `$A4PreRunWorkRoot`, which must exist, be empty and reparse-free, and lie outside every Equity root and A4 input directory |
| `Assert-NsApprovedManifestFile` | *T32 correction:* the file checks of `Assert-NsApprovedManifest`, unchanged and separated, so that a missing or different manifest can be told from an A4 refusal before the run folder exists |
| `Assert-NsApprovedManifest` | Its existing checks, unchanged, then the gate for this use. The use label is the current step |
| `Assert-NsMountPolicy` | For a bind of the approved manifest: `Assert-NsApprovedManifest` before the helper is created |

### 14.3 Manifest-use call sites inspected

| Site | Procedure | Path through the gate | Change |
| --- | --- | --- | --- |
| MP1, MP2, MP4 | `od7-mp` | Run-start gate on the accepted S1 capture | Comment; MP1 now ends in the gate |
| MP5 | `od7-mp` | After the run-start gate | None |
| MP6 | `od7-mp` | `Assert-NsApprovedManifest` → gate (`use mp6`) | None (through the library) |
| MP7 | `od7-mp` | V12 (receipt) not implemented: no gate change | Table note |
| MP8, SL1 | SL fragment | `Assert-NsApprovedManifest` → gate | None |
| SL4, SL7 | SL fragment (helpers) | `Invoke-NsHelper` → `Assert-NsMountPolicy` → gate | None |
| B1, B2, B4, B5 | B fragment | B1 `Assert-NsApprovedManifest`; B2, B4 and B5 through the helper mount policy | None |
| R6 | Restore fragment | `Assert-NsApprovedManifest` → gate | **Added.** R5 and R6 required the manifest's identity, but the fragment had no call |
| R7, R12 | Restore fragment (helpers) | Helper mount policy → gate | None |
| MR1, MR4 | `od7-mr` | Run-start gate on the accepted capture | Comment |
| MR2 | `od7-mr` | The original placement must hold `a4-verified.txt`, and its inventory must equal this run's | **Added** |
| MR6, MR7 | `od7-mr` | `Assert-NsApprovedManifest` and the mount policy → gate | None |
| Drill 0 (D0-1, D0-4) | `od7-drill0` | Run start; then `Assert-NsApprovedManifest` → gate | None (block byte-identical) |
| Drills 1 to 3 | `od7-drill` | Run start; then `Assert-NsApprovedManifest` → gate | None (block byte-identical) |
| P1, S1, NV, quarantine, host preparation, OD-9 archive, recovery | — | Not A4 procedures: no gate | None |

No check was removed or duplicated. The OD-7 controls are unchanged; 14 of the 19 PowerShell blocks are byte-identical to `3e0b5b4` (RB-27).

### 14.4 Production interface (for A4-P11)

`Resolve-NsA4ProductionAuthority -Request` stays **UNAVAILABLE**. A future, reviewed implementation must:
1. **Return the 24 fields** of `$script:AuthorityFields`, class `INDEPENDENTLY-AUTHENTICATED`, status `RESOLVED`;
2. **Read only** owner-authenticated sources: the signed authority statement (PA-1) and the protected high-water (PA-3);
3. **Never read** the request, the settings, environment variables, the candidate or the runtime copy as a source of trust;
4. **Have an approved kind** added to `$script:ProductionAuthorityKinds`, with its own validation.

No change to the runbook gate is needed when that happens: the gate already accepts only that result.

### 14.5 Evidence: `a4-verified.txt`

| Property | Rule |
| --- | --- |
| When written | Only after a production VERIFIED result for this candidate. **Never on NOT_AUTHORIZED**, on any STOP, or for a failed use (RB-01, RB-19). *T32 correction:* the run-start verification runs before the run folder exists; its result is recorded as the run's `a4-verified.txt` once the folder exists, with the line `phase pre-run: verified before the run folder existed and before any Docker call` |
| Content | Facts: run, use, candidate run, approval, epoch, revision, reference, manifest and database SHA-256, module SHA-256s, outcome, UTC time, provenance, and the verifier inventory |
| Later uses | `a4-use-<n>.txt`, without the inventory |
| Never | A trust anchor; a replacement for re-verification; an input to the authority. It is passed back only as `PriorInventory`, so a changed file is refused (V14) |

### 14.6 V12 custody: remaining work

V12 is **not implemented**, and A4-V2B-2 does not need it: production STOPs earlier, at P2 (`PRODUCTION_AUTHORITY_UNAVAILABLE`), with a typed failure. MP7 keeps its OD-7 text, and nothing A4-gated runs.

**Before production enablement (P4-2):**
1. Parse and verify the signed receipt (`northstar-a4-receipt@1`).
2. Require the read-back hashes to equal `bundle-sha256`, with `readback-source CLOUD-WEB`.
3. Require the bundle summary to equal the chain head and the reference.
4. Add a `RECEIPT_INVALID` code at V12, and the cases for A4-T27, A4-T38 and A4-T55.

### 14.7 Test harness and results

**Harness.** The 29 `A4V2B2-RB-*` cases read the runbook's own PowerShell blocks. They compose settings, futures, the run library and the procedure body with:
- disposable fixtures;
- a Docker mock that refuses everything except `container ls` and `volume ls`;
- mocks of ACL preparation and the Futures snapshot.

Each composed script runs in a fresh Windows PowerShell 5.1 process. Cases needing a VERIFIED result use a **HARNESS-ONLY double** of `Assert-NsA4Preflight`. That double exists only in the composed test scripts and runs the real verifier through the test-only preflight; production cannot produce VERIFIED.

**Results.** Engineering machine, 2026-12-13: Windows PowerShell 5.1.26100.10229 and OpenSSH_for_Windows_9.5p2. This is **not** PARADOX evidence.

| Run | Result |
| --- | --- |
| A. Child process; console input UTF-8 **with** BOM | **179 total, 179 PASS, 0 FAIL, 0 NOT RUN**; exit 0 |
| B. Console input **without** BOM | **179 total, 179 PASS, 0 FAIL, 0 NOT RUN**; exit 0 |
| C. `ssh-keygen` unavailable | 179 total, **18 PASS, 0 FAIL, 161 NOT RUN**; exit 2, a limitation, not a full run. The 18: the 17 of section 13.6 and RB-27 (static). Every other RB case needs OpenSSH |

- **Composition.** The 150 earlier cases are preserved, with identifiers and expectations unchanged; 29 `A4V2B2-RB-*` cases are added (RB-28 and RB-29 with the T32 correction).
- **Side effects:** no test directory was left, the user TEMP was unchanged, `~/.ssh` was unchanged, and the `ssh-agent` service stayed Stopped and Disabled.

**Mutation check.** Scratch edits of the runbook gate, each disabling one control, were run against the guarding cases. The runbook was restored byte-identical. Every mutation was caught:

| Mutation | Caught by |
| --- | --- |
| No gate in `Assert-NsApprovedManifest` | RB-18, RB-19 |
| No gate at manifest mounts | RB-18, RB-19 |
| No run-start gate | RB-01, RB-02, RB-08 |
| Authority class not checked | RB-15 |
| Outer outcome, `MayProceed`, `TestOnly`, inner outcome or inner `Authorized` not checked (five mutations) | RB-04 (isolating double modes; added after the first check showed the outer-outcome mutation was masked by the other conditions) |
| *T32:* the run-start gate moved back after the run folder (the pre-correction order) | RB-01, RB-20, RB-28 |
| *T32:* no manifest-failure deferral (a missing manifest refused before the run folder) | RB-05, RB-21, RB-29 |
| *T32:* a non-empty pre-run work root not refused | RB-26 |

**Historical harness.** The 90 template mock cases of register section 37.9 were never retained in a repository. They were **not rerun**, so A4-T33 stays PLANNED. RB-27 checks code identity instead.

### 14.8 Coverage changes (package section 11)

| Scenario | Owning tests | Status | Remaining limitation |
| --- | --- | --- | --- |
| A4-T30 | + RB-18 | PARTIAL (unchanged) | D1 restart PLANNED |
| A4-T31 | RB-01, RB-18 | **PLANNED → PARTIAL** | The MP flow passes only under the harness double; the production authority is PLANNED |
| A4-T32 | RB-02, RB-05, RB-20, RB-21, RB-28, RB-29 | **PLANNED → PARTIAL** | *T32 correction (section 14.9):* an MR with an invalid record now STOPs before any run folder or Docker call (RB-28), and route 18 with a verified record re-places identical bytes (RB-29). The verified route-18 path runs only under the harness double, the same limitation that keeps A4-T31 PARTIAL; the production authority is PLANNED |
| A4-T33 | — | PLANNED (unchanged) | The historical 90 cases were not retained |
| A4-T34 | RB-02, RB-27 | **PLANNED → VERIFIED — A4-V2B-2 static template scope** | Host execution PLANNED |
| A4-T49 | RB-27 | **PLANNED → VERIFIED — A4-V2B-2 static template scope** | — |
| A4-T65 to A4-T69 | RB-01 to RB-29 | **VERIFIED — A4-V2B-2 integration scope** (new) | Synthetic; harness double; no host |

### 14.9 T32 correction: authorization before the run folder

*Added 2026-12-13.* Before this correction, an A4 procedure created its run folder, wrote `run-state.txt` and the volume baseline, and listed Docker containers and volumes before the run-start gate refused it. A4-T32 requires an invalid record to STOP **before any run folder or Docker call**.

**Dependency analysis.**

| Gate dependency | On the run folder? | Resolution |
| --- | --- | --- |
| The request's identities, runtime copies and settings | No | Unchanged |
| `WorkRoot`: the verifier makes one private subfolder there and removes it | Yes (it was `$Ev`) | A new A1 setting, `$A4PreRunWorkRoot`: an existing, empty, reparse-free directory outside every Equity root and A4 input directory. The user temporary directory was rejected: it is often an 8.3 short path, which the reparse gate refuses |
| `PriorInventory` | No: a new run has none | None at run start |
| `a4-inputs.txt` and `a4-verified.txt` | Yes: written into `$Ev` | The inputs are validated before the folder (`-ValidateOnly`) and recorded after it. The run-start verification's own result is recorded after it, marked `phase pre-run` |
| Routes 18 and 19: MR2 needs a **closed failure run** recording the manifest failure | Yes | A missing or different approved manifest is a **manifest failure**, not an authorization result. It is detected first (`Assert-NsApprovedManifestFile`), and then STOPped and recorded inside the new run at `h0-a4`, before FS1, with its route-18/19 message. This also repairs the first A4-V2B-2 version, where the run-start gate reported a missing manifest as an "A4 candidate manifest" failure |

**New `Start-NsRun -RequiresA4` order:**
1. `Initialize-NsRunRoot`: session, RUN_ID, Docker CLI presence (not a Docker call), evidence root. Unchanged.
2. **`h0-a4`:**
   - validate the A4 inputs;
   - for procedures that use the approved manifest, run its file checks;
   - run the gate (`-PreRun`). A refusal STOPs here: console only, with no run folder, no Docker call and no evidence.
3. The open-run check, the run-labelled container listing, the run folder, `run-state.txt` and the volume baseline. Unchanged.
4. Record `a4-inputs.txt` and `a4-verified.txt`. If the manifest checks failed in step 2, run `Assert-NsApprovedManifest` instead, which STOPs and is recorded.
5. FS1.

**Classifications:**
- **Run-start A4 refusal.** Now the H-0 class "STOP before the run folder", like a malformed RUN_ID or an open run. Nothing exists to recover, and the recovery script reports that the run folder does not exist (RB-21).
- **Unchanged:** a refusal at any later manifest use (`failure-<n>.txt`, post-run RECOVERED); a manifest failure; procedures without `-RequiresA4`.
- **Re-verification.** Before every approved-manifest use, A4 is still re-verified against the run-start inventory (V14).

**Security.**
- **Modules:** the A4 modules are unchanged.
- **Gate:** it still calls only `Assert-NsA4Preflight` with the same result checks, and the production resolver stays UNAVAILABLE.
- **Deferral cannot authorize:** the manifest-failure path never skips the gate. It only moves an already-failing manifest check into the run, and the in-run check runs the gate if the file checks pass.
- **Work root:** the pre-run work root is not a trust input.

**Tests.** RB-01 to RB-04, RB-06, RB-08 to RB-17, RB-23, RB-25 and RB-26 now assert:
- no new run or evidence folder;
- no Docker call;
- an empty pre-run work root;
- no files for the refused run.

Changed or added cases:

| Case | Asserts |
| --- | --- |
| RB-05, RB-07 | The route-18/19 manifest failures are still recorded in a run |
| RB-20 | Snapshots the whole fixture, which must be unchanged, with zero Docker calls |
| RB-21 | The recovery classifications |
| RB-24 | Non-A4 behaviour, including its H-0 Docker listing |
| RB-26 | The pre-run work root's placeholder, overlap and non-empty STOPs |
| RB-28 (new) | An MR with an invalid record, in a real route-18 setting: refused before any run folder or Docker call; fixture unchanged; deterministic exit code and STOP line |
| RB-29 (new) | MR route 18 with a verified record (harness double) re-places identical read-only bytes, re-verifies at MR6 and MR7, and the resumed procedure then passes as a new run |

**A4-T32 status: PARTIAL (unchanged).**
- **Demonstrated:** its ordering requirement, and route 18 with a verified record.
- **Why it stays PARTIAL:** the verified path runs only under the harness double, because production cannot return VERIFIED. That is the limitation that keeps A4-T31 PARTIAL.

**Host prerequisite.** `$A4PreRunWorkRoot` is a new, mandatory A1 host directory. Its requirements are recorded in runbook section 27.13; its PARADOX path, owner and access control are **PENDING**. HP1 to HP8 do not create it. The run library does not yet check its access-control entry set: that is an open item, caught today only by host-preparation evidence.

## 15. A4-V3A: owner-signed authority statement and trust verification

*Added 2026-12-20* ([register section 46](../product/Equity-Intraday-V1-EI7-Decision-Register.md#46-a4-p4-and-a4-p11-design-directions-conditionally-approved-a4-v3a-signed-authority-verification-2026-12-20)). This section records the synthetic implementation of the owner's conditional A4-P11 design direction.

| Label | Status |
| --- | --- |
| A4-P4 and A4-P11 | **DESIGN DIRECTION APPROVED** (2026-12-20, conditional) |
| The authority-statement verifier | **SYNTHETIC IMPLEMENTATION VERIFIED**: synthetic statements and TEST-ONLY trust inputs only |
| Production authority | **NOT ESTABLISHED**. No production trust anchor, current-evidence source or high-water store exists |
| Host evidence | **PENDING** |
| Execution | **NOT AUTHORIZED** |

**What changed.**
- **Added:** one module, `NorthstarA4Authority.psm1`, and 45 cases (`A4V3A-01` to `A4V3A-45`).
- **Unchanged, byte for byte:** `NorthstarA4Verifier.psm1` (SHA-256 `a133c8ad…aa95b13`), `NorthstarA4Preflight.psm1` (`9bf4f6e3…c999f38d`) and the runbook. A4V3A-41 checks both module hashes against the merged base, `9298227`.
- **Reuse.** The new module calls the verifier's byte-exact helpers unchanged, in the verifier's own module scope:
  - one-read input bytes; the canonical line rules;
  - SSHSIG armour; key-blob fingerprints;
  - held per-run copies;
  - the BOM-safe `ssh-keygen` call and its output checks.

  No canonicalization or SSHSIG logic is duplicated.

### 15.1 Contract reconciliation

"Pending" means not owner-approved. Nothing here approves a pending item.

| Decision | Existing behaviour | Proposed baseline | Owner approval | A4-V3A consequence | Blocking uncertainty |
| --- | --- | --- | --- | --- | --- |
| A4-P4 V1 baseline: schemas, EB1–EB7, TA2–TA7, V1–V11, V13, V14 | The merged A4-V1 contract | That contract, as the V1 baseline | **Direction approved 2026-12-20**, subject to IC-by-IC reconciliation | No signed-record format changes. The statement is a new, separately versioned object | IC-1 to IC-15 and IC-18 to IC-22 are still pending |
| P4-1 epoch-aware revocation and recovery | Implemented (A4-V2B-1) | — | **APPROVED 2026-12-13** | Preserved. Authority keys use the same lifecycle, counted in statement revisions (AS-4) | None |
| P4-2 V12 custody and the reference chain | Not implemented | Section 14.6 | Pending | None. The interface is recorded in section 15.7 | **Yes**: blocks production |
| IC-1, IC-2, IC-3, IC-9, IC-10, IC-19 | Implemented | Accept (A4-V2A note, section 3; section 13.9) | Pending | Unchanged | None (format only, or stricter) |
| IC-4 no production authority kind | `$script:ProductionAuthorityKinds` is empty | Accept until A4-P11 | Pending | Preserved. The new module also has no production class or source (`$script:ProductionClasses` and `$script:ProductionSources` are empty) | Needs production trust-anchor bootstrap and host custody |
| IC-5, IC-7, IC-8, IC-11 (seam cap, timeout, preamble-free stdin, bounds) | Implemented | Accept | Pending | Reused unchanged for statements. One choice is added: a chain of at most 256 statements | None |
| IC-6 one success line, empty stderr | Implemented | Accept provisionally | Pending | Reused unchanged | **Yes**: HE-5, the real security-key output |
| IC-12 key-states format 2 | Implemented (PROPOSED) | Accept | Pending | **A statement binds only format-2 key states** (AS-2). Version-1 states are refused (`BINDING_MISMATCH`) | **Yes**: changes authority semantics. This stays TEST-ONLY until IC-12 and AS-2 are approved |
| IC-13, IC-14, IC-15, IC-21, IC-22 | Implemented (PROPOSED) | Accept | Pending | Analogues for authority keys and revisions: AS-4, AS-5 and AS-6 | **Yes**, as for IC-12 |
| IC-16 compromise recovery opens a new epoch | Implemented | — | **APPROVED 2026-12-13** | Preserved. A compromised authority key in the anchor epoch quarantines every statement (`AUTHORITY_QUARANTINED`). Recovery is only through a new anchor epoch | None |
| IC-17 every epoch change needs re-approval | Implemented (V8) | — | **APPROVED 2026-12-13** | Enforced twice: statement chain (`REAPPROVAL_REQUIRED`) and V8 (`APPROVAL_NOT_CURRENT`), A4V3A-30 | None |
| IC-18 transition proof of possession; cause preconditions | Implemented (PROPOSED) | Accept | Pending | Unchanged for records. The authority anchor has **no** cause preconditions | **Yes**: the authority-epoch causes are open (AS-6) |
| IC-20 epoch-aware high-water | Implemented (PROPOSED) | Accept | Pending | Extended: statement revision and SHA-256, anchor revision and SHA-256 | **Yes**: the protected store (PA-3) does not exist |
| A4-P11 production authority | Resolver UNAVAILABLE | PA-1 to PA-6 (A4-V2A note, section 5) | **Direction approved 2026-12-20**, conditional | PA-1, PA-2 and PA-4 implemented synthetically. PA-3 is modelled as a TEST-ONLY input. PA-5 and PA-6 are unchanged | **Yes**: section 15.8 |

### 15.2 Authority statement contract (PROPOSED: AS-1)

**Form:**
- the file `<statement-id>.a4s.txt`, with a detached SSHSIG `<file>.sig`;
- namespace **`northstar-a4-authority@1`**, never valid in the record, current or receipt namespace;
- principal `northstar-owner`.

**Canonical rules.** Those of package section 5.2, enforced by the verifier's own helpers:
- ASCII 0x20 to 0x7E and LF only: no BOM, CR or tab;
- a final LF, and no empty line;
- `<key> <value>`, with exactly one space;
- at most 8 KiB;
- no missing, extra, repeated or reordered field;
- no default for any field. Any deviation is refused, never normalized.

The format line is `northstar-a4-authority 1`. Then, in order:

| # | Field | Value | Reuses |
| --- | --- | --- | --- |
| 1 | `statement-id` | `a4s-<YYYYMMDD>-<NNN>` | — |
| 2 | `authority-revision` | Integer ≥ 1; exactly one more than the previous statement | The key-states format-2 `authority-revision` and the preflight `AuthorityRevision` (AS-2) |
| 3 | `previous-statement-sha256` | The exact SHA-256 of the previous statement; `none` exactly at revision 1 | — |
| 4 | `status` | `AUTHORIZED` or `WITHDRAWN`, explicit | — |
| 5–8 | `target`, `environment`, `scope`, `approver-principal` | The same fixed literals as `APPROVAL` | Record schema |
| 9 | `signing-key-fingerprint` | The authority key; it must equal the key `ssh-keygen` reports | Record schema |
| 10 | `issued-utc` | Validated, **never compared**: no time establishes freshness | Record schema |
| 11 | `decision-reference` | The owner approval identity | Preflight `DecisionReference` |
| 12 | `a1-reference` | The exact A1 | `APPROVAL` field 15 |
| 13, 14 | `trust-epoch`; `epoch-transition-record-sha256` | The record trust epoch; its EPOCH-TRANSITION SHA-256, or `none` exactly in epoch 1 | Key-states format 2; preflight `EpochTransitionEvidence` |
| 15, 16 | `allowed-signers-sha256`; `key-states-sha256` | The permitted record signer keys and states | TA2; preflight fields |
| 17, 18 | `current-reference-sequence`; `current-reference-sha256` | The current reference | Package section 5.6; V8 |
| 19, 20 | `current-approval-id`; `current-record-sha256` | The current approval; `none` only with `WITHDRAWN` | Reference fields 5 and 6 |
| 21 | `s1-run-id` | The applicable candidate's RUN_ID | `APPROVAL` field 16 |
| 22, 23 | `manifest-sha256`; `database-sha256` | The manifest and database identity | `APPROVAL` fields 24 and 27 |
| 24, 25 | `verifier-module-sha256`; `preflight-module-sha256` | The required verification provenance: the loaded modules must have these hashes | Runbook A1 module hashes (lower case here, EB7) |

**Cross-field rules:**
- `previous-statement-sha256` is `none` exactly at revision 1;
- `epoch-transition-record-sha256` is `none` exactly in epoch 1;
- `current-approval-id` and `current-record-sha256` are both `none` or both set;
- `AUTHORIZED` requires an approval, and `WITHDRAWN` requires `none`.

A4V3A-41 checks that every overlapping field uses the verifier's exact pattern or literal.

### 15.3 Trust-anchor model

**The anchor is a separate typed input,** `Northstar.A4.AuthorityTrustAnchor`. A statement never names, adds or re-states an authority key. The per-run `allowed_signers` given to `ssh-keygen` is built **from the anchor's own lines**, not from any file.

| Element | Rule |
| --- | --- |
| Signer lines | Exactly `northstar-owner namespaces="northstar-a4-authority@1" <type> <blob>`. Another principal or namespace, or any option (`cert-authority`, `valid-before`), is refused. So are a duplicate key, more than 16 keys, and a blob whose embedded type differs |
| Key states (AS-4) | `key <fp> epoch <e> type <type> <ACTIVE \| RETIRED <r> \| REVOKED <r> \| COMPROMISED <r\|none>>`. Boundaries are statement revisions. The type is pinned per key, so an algorithm substitution is refused. Unknown states, unbounded or leading-zero boundaries, and missing or extra states are refused |
| Types | Under the TestOnly policy, the verifier's security-key and software test types. Under the production policy, the two security-key types only. `ssh-rsa` is never accepted |
| Revision, epoch | `AnchorRevision` (authenticated, monotonic); `TrustEpoch`; `EpochOpenedAtRevision`; `EpochTransitionRecordSha256`. Epoch 1 opens at revision 1 with `none` |
| Identity | The SHA-256 of the anchor's canonical serialization (`northstar-a4-authority-anchor 1`), reported and compared with the high-water |
| Provenance | `Class`, `Source` and `Evidence`. The sources `CANDIDATE`, `AUTHORITY-STATEMENT`, `EXECUTOR-SETTINGS`, `WRITABLE-FILE`, `GIT-CHECKOUT` and `ONEDRIVE-SYNC` are always refused. The TestOnly policy accepts only class `TEST-ONLY-SIMULATED` from `TEST-FIXTURE`. The production policy refuses every test-only input (`TEST_ONLY_TRUST_REFUSED`), and no production class or source exists |

**Constructors.** Only TEST-ONLY constructors exist: `New-NsA4TestOnlyAuthorityTrustAnchor`, `-CurrentEvidence` and `-HighWater`. No production trust-anchor bootstrap is implemented.

### 15.4 Authentication and freshness

`Invoke-NsA4AuthorityStatementVerification -Request -StatementPaths -StatementSignaturePaths -TrustAnchor -CurrentEvidence -HighWater [-PriorInventory] [-Policy Production|TestOnly] [-ProcessRunner]`:
- it returns a typed `Northstar.A4.AuthorityStatementResult` and never throws;
- `Authorized` is always `$false`;
- the default policy is `Production`.

| Step | Checks |
| --- | --- |
| AS1 | Inputs present and typed; the request; statement and signature pairs (≤ 256); `ssh-keygen` at the absolute path; the work root |
| AS2 | The trust anchor (section 15.3) |
| AS3 | The current evidence and the high-water: provenance and form. Trust-anchor continuity: anchor epoch and revision not below the high-water; the same revision with a different SHA-256 is a substitution; a recovery epoch cannot open at or below a recorded revision; the evidence not below the high-water |
| AS4 | One read of every input; the canonical form and schema of every statement; signature armour |
| AS5 | The signer must be an anchor key (`SIGNER_UNTRUSTED`), checked before `ssh-keygen`. Then `ssh-keygen -Y verify -f <anchor copy> -I northstar-owner -n northstar-a4-authority@1 -s <copy>`, with the exact bytes on the base stream. Then the verifier's fingerprint, principal, type and single-line checks |
| AS6 | Quarantine if the anchor epoch holds a compromised key. Per statement: its epoch is not above the anchor epoch, and it matches the anchor's opening revision and transition; the key's epoch equals the statement's; the revision boundaries hold. The current statement must be signed by an `ACTIVE` key |
| AS7 | Consecutive revisions, exact SHA-256 links, epochs advancing by at most one with a new transition, re-approval on an epoch change (IC-17) |
| AS8 | **Freshness.** Against the high-water: no lower revision or epoch; the chain reaches back to it; the statement at its revision has its SHA-256. Against the current evidence: exactly its revision and SHA-256. Older is a replay, newer is premature, and the same revision with a different SHA-256 is a conflict |
| AS9 | `WITHDRAWN` authorizes nothing. Binding to the request: A1, RUN_ID and database SHA-256. The record `allowed_signers`, key states, reference and presented approval must have the bound SHA-256 values. The key states must be format 2 at the same revision, epoch and transition. The loaded verifier and preflight modules must match |
| AS10 | The inventory; `PriorInventory` equality (RT-1, each use); the held copies |
| GATE | TestOnly: `AUTHORITY_VERIFIED_TEST_ONLY`, with the 24 preflight values and a proposed high-water, which is **never written**. Production: `AUTHORITY_UNAVAILABLE` / `PRODUCTION_AUTHORITY_UNAVAILABLE` |

**Outcomes:**

| Outcome | Codes |
| --- | --- |
| `AUTHORITY_UNAVAILABLE` | `PRODUCTION_AUTHORITY_UNAVAILABLE`, `TRUST_ANCHOR_MISSING`, `CURRENT_EVIDENCE_MISSING`, `HIGH_WATER_MISSING`, `INPUT_MISSING`, `TOOL_UNAVAILABLE`, `VERIFIER_PROCESS_FAILED` |
| `AUTHORITY_UNTRUSTED` | `TRUST_ANCHOR_UNTRUSTED`, `TEST_ONLY_TRUST_REFUSED`, `TRUST_ANCHOR_INVALID`, `TRUST_ANCHOR_SUBSTITUTED`, `EVIDENCE_UNTRUSTED`, `KEY_TYPE_NOT_PERMITTED`, `SIGNER_UNTRUSTED`, `SIGNER_MISMATCH`, `KEY_TYPE_MISMATCH`, `KEY_STATE_REFUSED`, `KEY_EPOCH_MISMATCH`, `AUTHORITY_QUARANTINED`, `EPOCH_UNAUTHORIZED` |
| `AUTHORITY_STALE` | `AUTHORITY_STALE`, `ROLLBACK_DETECTED` |
| `AUTHORITY_INVALID` | Every other code, including any unknown one: `ENCODING_INVALID`, `SCHEMA_INVALID`, `SIGNATURE_INVALID`, `VERIFIER_OUTPUT_UNEXPECTED`, `CHAIN_INVALID`, `BINDING_MISMATCH`, `PROVENANCE_MISMATCH`, `AUTHORITY_WITHDRAWN`, `REAPPROVAL_REQUIRED`, `REQUEST_INVALID`, `INPUT_INVALID`, `SUBSTITUTION_DETECTED`, `INTERNAL_ERROR` |

### 15.5 Epoch and recovery compatibility

- **P4-1 rules 1 to 8** apply to authority keys, counted in statement revisions:
  - retirement and prospective revocation keep earlier statements auditable (A4V3A-24, A4V3A-44);
  - compromise quarantines the anchor epoch (A4V3A-25);
  - historical statements stay in the chain, reported as `audit-AUDITABLE` or `audit-QUARANTINED` and `head-YES` or `head-NO`. History is never current authorization.
- **No self-authorized epoch:**
  - only the anchor opens an epoch, at its `EpochOpenedAtRevision` and with its transition SHA-256;
  - a statement declaring another epoch is `EPOCH_UNAUTHORIZED`;
  - an old-epoch key signing in the new epoch is `KEY_EPOCH_MISMATCH` (A4V3A-28).
- **Owner-controlled recovery (TEST-ONLY), A4V3A-29.** A new anchor revision and epoch, and a new authority key. The record world recovers too (`Get-RecoverySpec`), and the composed preflight passes. Recovery never resets the revision or the high-water (A4V3A-27):
  - no anchor rollback;
  - no reopening of recorded revisions;
  - no unauthenticated source or class.
- **IC-16 and IC-17** are preserved (section 15.1). The statements are also checked against the unchanged epoch-aware verifier, through `Invoke-NsA4TestOnlyAuthorityPreflight` (A4V3A-03, -15, -16, -29, -30).

### 15.6 Resolver integration and production boundary

- **The composition.** `Invoke-NsA4TestOnlyAuthorityPreflight` maps a verified statement to exactly the 24 `$script:AuthorityFields` (section 14.4).
  - **Mapping.** The signer and key-state lines are the bytes whose SHA-256 the statement binds. The high-water fields come only from the high-water input.
  - **Destination.** The values go to the unchanged `Invoke-NsA4TestOnlyPreflight` as a TEST-ONLY-SIMULATED authority.
  - **Limits.** Its best outcome is `VERIFIED_TEST_ONLY`, with `MayProceed = $false`. It has no policy parameter.
- **Unchanged.** `Resolve-NsA4ProductionAuthority` stays UNAVAILABLE, and `Invoke-NsA4Preflight` and `Assert-NsA4Preflight` stay NOT_AUTHORIZED / STOP. The runbook gate is unchanged too.
- **Not wired in.** Neither the preflight module nor the runbook refers to the new module (A4V3A-41). With the new module next to the reviewed modules, an A4 procedure still STOPs `PRODUCTION_AUTHORITY_UNAVAILABLE` before any run folder or Docker call (A4V3A-45).
- **No bypass.** The module has no environment-variable, argument, file or hook bypass, and reads no environment variable (A4V3A-41).

### 15.7 V12 and custody: required interface

A signed statement **establishes no custody**. V12 stays unimplemented (P4-2). A future slice must:
1. add `authority-statement-sha256` and `authority-revision` to the signed custody receipt (`northstar-a4-receipt@1`);
2. require the receipt to name the verified head statement, and its bundle to contain the statement chain from the high-water;
3. keep the Personal Vault read-back (`readback-source CLOUD-WEB`) and the independent recovery medium as separate prerequisites. A statement never stands in for them.

No OneDrive record was read, written or uploaded. No cloud credential or token is in any module.

### 15.8 Results

Engineering machine, 2026-12-20: Windows PowerShell 5.1.26100.10229 and OpenSSH_for_Windows_9.5p2. This is **not** PARADOX evidence.

| Run | Result |
| --- | --- |
| A. Child process; console input UTF-8 **with** BOM | **224 total, 224 PASS, 0 FAIL, 0 NOT RUN**; exit 0 |
| B. Console input **without** BOM | **224 total, 224 PASS, 0 FAIL, 0 NOT RUN**; exit 0 |
| C. `ssh-keygen` unavailable | 224 total, **27 PASS, 0 FAIL, 197 NOT RUN**; exit 2: a limitation, not a full run. The 27: the 18 of section 14.7, and A4V3A-27, -31, -32, -33, -35, -36, -37, -41 and -43 (mock, synthetic-key and static) |

- **Composition.** The 179 earlier cases are preserved, with identifiers, expectations and fixtures unchanged. 45 `A4V3A-*` cases are added.
  - **How the 179 count.** 178 are declared through `Invoke-Case`. The 179th is the cleanup result `A4V1-90`, which the harness's `finally` block records directly, after every case has run.
  - **How the 224 count.** 178 + 45 `Invoke-Case` cases, plus `A4V1-90`.
- **Side effects.** No test directory was left. `~/.ssh` was absent before and after, and the `ssh-agent` service stayed Stopped and Disabled.

**Mutation check.** Scratch copies of the new module, each disabling one control, were run against the guarding cases. The repository was not written. All 22 mutations were caught.
- **First pass.** The first pass missed three of them: the replay revision, the revoked boundary and the ACTIVE-head check. In each, a second control returned the same code and step.
- **Isolation.** A4V3A-17, -21, -24 and -44 now assert the specific refusal, with isolating fixtures, and the three are caught. Defence in depth stays: each control is now also shown alone.

| Control disabled | Caught by |
| --- | --- |
| Signer is an anchor key; signer `ACTIVE`; key epoch | A4V3A-08; A4V3A-44; A4V3A-28 |
| Current evidence revision; current evidence SHA-256 | A4V3A-17, -21; A4V3A-18 |
| High-water revision; high-water statement conflict | A4V3A-21; A4V3A-18 |
| Anchor substitution; recovery reopening revisions | A4V3A-26; A4V3A-27 |
| Epoch not authenticated by the anchor; re-approval (IC-17) | A4V3A-28; A4V3A-30 |
| Statement hash link | A4V3A-20 |
| TestOnly class and source; forbidden sources; test-only refusal in production | A4V3A-27, -31; A4V3A-27; A4V3A-31, -42 |
| Revoked boundary; compromise quarantine; type pinning | A4V3A-24; A4V3A-25; A4V3A-36 |
| A1 binding; key-states binding; verifier module provenance | A4V3A-13; A4V3A-39; A4V3A-39 |
| Success outside the TestOnly gate | A4V3A-41 |

**Remaining production prerequisites.** None is met by this slice:
1. A production trust-anchor source and its host custody: who publishes the anchor, where, and how PARADOX reads it without trusting a writable file, a Git checkout or OneDrive.
2. A production current-evidence source, and the protected high-water store of PA-3, with the account-model evidence of the A4-V2A note, section 5, items 1 to 3.
3. Owner decisions:
   - IC-12 to IC-15 and IC-18 to IC-22;
   - AS-1 to AS-12 (section 15.10);
   - P4-2.
4. HE-1 to HE-6 with a TEST security key, including the real success line (IC-6).
5. Procurement and enrollment (A4-P12), and the decision whether the authority keys are the record-signing keys (AS-12).
6. V12 (section 15.7).
7. A reviewed slice that enables a production class and source, and the resolver.

### 15.9 Coverage changes (package section 11)

Nine scenarios are added, A4-T70 to A4-T78, each **VERIFIED — A4-V3A verifier scope**:
- synthetic statements and TEST-ONLY trust anchors, evidence and high-waters only;
- **not** production authority, host, hardware or custody evidence.

No existing status changes.

| Scenario | Owning tests |
| --- | --- |
| A4-T70 Valid statement against an independent trust anchor | 01, 02 |
| A4-T71 Authenticity and exact bytes | 04, 05, 06, 07, 09, 10, 11, 12, 33, 43 |
| A4-T72 Trust-anchor independence and form | 05, 06, 07, 08, 26, 27, 35, 36, 37 |
| A4-T73 Freshness: current evidence, high-water, replay, conflict, timestamps | 02, 17, 18, 21, 22, 23, 34, 37, 40 |
| A4-T74 Statement chain integrity | 02, 19, 20 |
| A4-T75 Bindings and explicit status | 13, 14, 15, 16, 38, 39 |
| A4-T76 Authority key lifecycle, epochs and recovery | 23, 24, 25, 26, 27, 28, 29, 30, 44 |
| A4-T77 Production fail-closed; no test-only leak | 31, 32, 41, 42, 45 |
| A4-T78 Composition with the unchanged epoch-aware verifier | 03, 15, 16, 29, 30 |

### 15.10 Implementation choices (PROPOSED; part of A4-P4 and A4-P11)

| # | Choice |
| --- | --- |
| AS-1 | The statement contract of section 15.2 |
| AS-2 | `authority-revision` is one identity: the statement's, the key-states format-2 value and the preflight `AuthorityRevision`. A statement therefore binds format-2 key states only |
| AS-3 | A separate authority anchor whose lines carry only `northstar-a4-authority@1`. The record anchor's TA4 line is unchanged |
| AS-4 | Authority key states by statement revision, each with a pinned type and an epoch |
| AS-5 | The chain starts at revision 1, or at or below the high-water revision; it is gapless and linked, with at most 256 statements |
| AS-6 | An authority epoch opens only by the anchor, at its revision and with its transition SHA-256. It has no cause preconditions (open) |
| AS-7 | Freshness: exactly the current evidence's revision and SHA-256, never below the high-water. No time is compared |
| AS-8 | `WITHDRAWN` as an explicit, current status that authorizes nothing |
| AS-9 | The record signer and key-state lines are taken from the bytes whose SHA-256 the signed statement binds |
| AS-10 | The verification provenance is the verifier and preflight module SHA-256 values |
| AS-11 | The outcome classes of section 15.4 |
| AS-12 | **OPEN.** Whether the authority keys are the record-signing hardware keys. The tests use separate TEST-ONLY authority keys |
