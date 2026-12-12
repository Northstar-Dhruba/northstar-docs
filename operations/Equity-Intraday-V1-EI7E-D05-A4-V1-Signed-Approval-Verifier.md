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
- **The proposed contract** (IC-12 to IC-22) is not owner-approved.
