# Equity Intraday V1 — EI7E-D05 A4-P11 Single-Account Production Authority: Decision Package

## Status

| Item | Status |
| --- | --- |
| **Status** | **PROPOSED — OWNER DECISION PENDING.** A decision package only. Nothing in it is approved, provisioned, implemented or executed |
| Source decision | The single-account V1 host model, `PARADOX\dhrub` ([register section 48](Equity-Intraday-V1-EI7-Decision-Register.md#48-single-account-v1-host-model-on-paradox-two-account-direction-superseded-for-v1-2026-12-23)), which blocks the rollback-resistant high-water (48D-1) and the production trust anchor (48D-2) until a new owner decision |
| Record | [Register section 49](Equity-Intraday-V1-EI7-Decision-Register.md#49-a4-p11-single-account-production-authority-decision-package-proposed-2026-12-23) |
| Candidate evaluated | **Private GitHub authority publication**: owner-signed A4 authority objects, published by the owner in a private repository and retrieved read-only by PARADOX |
| Verdict | **Conditionally viable.** It closes 48D-1 and 48D-2 **against any party that controls only one of** (a) `dhrub`'s session on PARADOX and (b) the publication channel. Two conditions apply: no GitHub write credential is reachable from `dhrub`'s session (section 2.4), and the trust anchor is signed (section 2.3). It **does not** protect against a full compromise of `dhrub` (section 8) |
| Repositories, tokens, keys | **None provisioned.** No repository, path, deploy key, token or signing key is created by this document |
| PowerShell code | **Unchanged.** `NorthstarA4Verifier.psm1` (`a133c8ad…aa95b13`), `NorthstarA4Preflight.psm1` (`9bf4f6e3…c999f38d`) and `NorthstarA4Authority.psm1` (`8fe5bef9…e525a0`) |
| Production authority | **NOT ESTABLISHED.** `Resolve-NsA4ProductionAuthority` stays **UNAVAILABLE** |
| Criterion 6 | **NOT MET** |
| D05-R | **DRAFT — NOT AUTHORIZED FOR EXECUTION** |
| D05-X; D1; V1 | **NOT AUTHORIZED** |
| EI7E-D05 | **NOT SATISFIED** |

**Contents:**
1. [Scope, sources and code facts](#1-scope-sources-and-code-facts)
2. [Proposed source of trust](#2-proposed-source-of-trust)
3. [Publication and verification flow](#3-publication-and-verification-flow)
4. [High-water, rollback and recovery rules](#4-high-water-rollback-and-recovery-rules)
5. [Owner signing and recovery](#5-owner-signing-and-recovery)
6. [Existing module compatibility](#6-existing-module-compatibility)
7. [Minimal production resolver boundary](#7-minimal-production-resolver-boundary)
8. [Threat model and security limitations](#8-threat-model-and-security-limitations)
9. [Owner decisions required](#9-owner-decisions-required)
10. [Acceptance tests and STOP conditions](#10-acceptance-tests-and-stop-conditions)
11. [Shortest path to the D05-R executable review](#11-shortest-path-to-the-d05-r-executable-review)
12. [Validation of this package](#12-validation-of-this-package)

## 1. Scope, sources and code facts

**Scope.** One proposal for the A4-P11 production authority channel, its high-water, and the smallest production integration, compatible with the single-account model. It is not a redesign: the A4-V1, A4-V2A, A4-V2B and A4-V3A contracts are kept, and changed only where section 2.3 shows them insufficient.

**Sources read** (northstar-docs `b7d5bbe`, `develop`):

| Source | Used for |
| --- | --- |
| Register sections 33, 35, 36, 38 to 48 | OD-7, OD-9, OD-4; criteria; C1-5; RT-1 (section 41.2, decisions 5 and 7); P4-1 (section 43.2); IC-16, IC-17 (section 45); A4-P4 and A4-P11 (section 46); the single-account decision (section 48) |
| [C1-5 package](Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md), sections 4, 5.6, 6, 9.5 | Threats T-4 and TA8; the current-approval reference; K5; RT-1 as originally defined |
| [A4-V2A note](../operations/Equity-Intraday-V1-EI7E-D05-A4-V2A-Trust-Authority-and-Test-Only-Preflight.md), section 5 | The channel table; PA-1 to PA-6; host evidence items 1 to 6 |
| [Verifier record](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md), sections 13 to 15 | Epoch recovery; runbook integration; the authority statement contract, AS-1 to AS-12 |
| [Runbook](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md), sections 27.3 (H-0) and 27.13; failure row 33 | Where the A4 gate runs: H-0 of every A4 procedure, and every manifest use |
| The three modules (hashes above) | The actual interfaces, below |

**Code facts.** These were read from the modules, not from design records:

| # | Fact |
| --- | --- |
| F-1 | `Invoke-NsA4AuthorityStatementVerification` takes `-Request`, `-StatementPaths`, `-StatementSignaturePaths`, `-TrustAnchor`, `-CurrentEvidence`, `-HighWater`, `-PriorInventory`, `-Policy` and `-ProcessRunner`. It returns a typed result, never throws, and always sets `Authorized = $false`. Under `Production` it ends at `GATE` with `PRODUCTION_AUTHORITY_UNAVAILABLE` even when every check passes, and it clears `Values` |
| F-2 | The anchor, the current evidence and the high-water are typed objects carrying `Class`, `Source` and `Evidence`. `$script:ProductionClasses` and `$script:ProductionSources` are **empty**. `CANDIDATE`, `AUTHORITY-STATEMENT`, `EXECUTOR-SETTINGS`, `WRITABLE-FILE`, `GIT-CHECKOUT` and `ONEDRIVE-SYNC` are always refused |
| F-3 | **The authority trust anchor is unsigned.** Its identity is the SHA-256 of its canonical serialization (`northstar-a4-authority-anchor 1`). Its authenticity rests only on its provenance class. It has no link to its previous revision |
| F-4 | A statement has 25 fields, including `authority-revision`, `previous-statement-sha256`, `status` (`AUTHORIZED` or `WITHDRAWN`), `trust-epoch`, `epoch-transition-record-sha256`, and bindings to `a1-reference`, `s1-run-id`, `manifest-sha256`, `database-sha256`, the record `allowed_signers` and key states, the current reference, the current approval, and the verifier and preflight module SHA-256 values. It does **not** bind the authority module's own SHA-256 |
| F-5 | `issued-utc` is checked for form only. **No time is ever compared**; freshness comes only from the current evidence and the high-water |
| F-6 | Rollback checks that exist (AS3, AS8): the anchor epoch or revision below the high-water is `ROLLBACK_DETECTED`. The same anchor revision with another SHA-256 is `TRUST_ANCHOR_SUBSTITUTED`. A recovery epoch opening at or below the high-water revision is `ROLLBACK_DETECTED`, and so is evidence below the high-water. A head below the high-water, or in a lower epoch, is `ROLLBACK_DETECTED`. A chain that conflicts with the recorded high-water statement is `AUTHORITY_STALE`. A head older, newer or different from the current evidence is `AUTHORITY_STALE` |
| F-7 | The verifier proposes a high-water (`ProposedHighWater`: 8 fields) and **never writes it**. No code writes any high-water |
| F-8 | `Invoke-NsA4Preflight -Request` takes only the request, calls `Resolve-NsA4ProductionAuthority`, which reads nothing and returns `UNAVAILABLE`, and always ends `NOT_AUTHORIZED`. `Assert-NsA4Preflight` always throws `STOP` |
| F-9 | The preflight core accepts only `KeyPolicy 'TestOnly'` and hard-codes the verifier authority kind `TEST-MOCK`. The verifier's `$script:ProductionAuthorityKinds` is empty. A production path therefore needs changes in **all three** modules, not only a resolver body |
| F-10 | The preflight request carries the A4-V1 record paths, but no authority statement paths. The authority module imports the verifier and preflight modules; the preflight module does not import the authority module |
| F-11 | Within a run, `PriorInventory` equality (the authority module's AS10, and the verifier's own inventory check of the A4-V1 inputs) refuses any input that changed since an earlier use (`SUBSTITUTION_DETECTED`) |

## 2. Proposed source of trust

### 2.1 The five kinds of state

| # | Kind | What it is | Where | Who may change it | Trusted because |
| --- | --- | --- | --- | --- | --- |
| A | **Current signed authority** | The head `northstar-a4-authority 1` statement and its SSHSIG (`northstar-a4-authority@1`) | The authority path on GitHub (section 2.2) | Only the owner, with a hardware key, PIN and touch | Its signature, verified against the anchor's lines only |
| B | **Authenticated current-reference state** | The head's `authority-revision` and SHA-256, and the anchor head's revision and SHA-256, **as read at one commit** of the authority ref | GitHub, retrieved read-only at the run's first A4 check | Only a holder of a GitHub write credential to that repository | Repository access control, read over an authenticated transport. **Not a signature** (section 3.3) |
| C | **Monotonic high-water** | The highest accepted (revision, SHA-256, epoch, anchor revision, anchor SHA-256, reference sequence and SHA-256, key-states SHA-256): the 8 `ProposedHighWater` fields | **Not one store.** It is enforced as B must not fall below D. Its authoritative floor is the owner's published record (A and E) | Advances only to a verified head; never lowered | A rollback must defeat both B and D (section 4) |
| D | **Local cached observation** | The last accepted high-water, plus the bootstrap pin (section 4.1) | PARADOX, under `dhrub` | Any process running as `dhrub` | **Not trusted alone.** It only detects a regression of B. Lowering or deleting it never authorizes anything (section 4.3) |
| E | **Independent recovery evidence** | Each published revision and SHA-256 in a Register section (publish-before-advance), and the signed chain and anchors on the offline encrypted recovery medium (A4-P8) | Off PARADOX | The owner | Owner-held, not reachable from the runtime when detached |

### 2.2 The GitHub candidate

| Element | Proposal |
| --- | --- |
| Repository | **G1, recommended: reuse `Northstar-Dhruba/northstar-docs`**, a private repository (to be confirmed by the owner). Register publication, reviewed PRs and owner merges already happen there. **G2, the alternative:** a dedicated private authority repository with no other content (section 2.4) |
| Exact path | `authority/a4/equity-d05-sealed-synthetic/`. It holds `anchors/anchor-<NNNNNN>.txt` with its `.sig`, `statements/statement-<NNNNNN>.a4s.txt` with its `.sig`, and `HEAD`, a plain file naming the head statement and anchor revisions and SHA-256 values. `HEAD` is a convenience: the verifier recomputes and compares, and never trusts it alone |
| Ref | One fixed ref, recorded in the reviewed resolver code, never in settings. For G1 the Register publication branch, `refs/heads/develop` (the default branch, `main`, is not where Register sections are merged) |
| Not published there | The A4-V1 approval records, receipts and references stay in custody (the Personal Vault) and the PARADOX runtime copy. The statement binds their SHA-256 values (F-4), so publishing them is not needed |
| Not authority | **Git commits, commit signatures, tags, branch protection and repository rulesets.** They are hygiene only. Authorization is the SSHSIG statement. History is not cryptographically immutable: an administrator can rewrite or delete it |
| Existing format | **Reused unchanged** for statements: the 25-field contract, SSHSIG, the canonical rules and the chain links (AS-1, AS-5, AS-7). Only the anchor needs a change (section 2.3) |

### 2.3 The one demonstrated insufficiency: the anchor is unsigned

**Why the existing anchor fails over GitHub.** F-3: an anchor revision is accepted on its provenance class alone. Suppose a holder of a GitHub write credential publishes anchor revision N+1 adding their own key. AS3 checks only that the revision is not below the high-water, and AS5 then verifies statements against that key. Every statement could then be forged **without the owner's hardware key**. Provenance cannot authenticate content when the transport is not the owner.

**The minimal extension** (PROPOSED; part of the A4-P4 IC reconciliation and an AS-3 amendment):
- **A detached SSHSIG over each anchor revision**, in a new namespace, `northstar-a4-anchor@1`, using the existing canonical rules and the verifier's existing `ssh-keygen` call.
- **Anchor format 2**: the format-1 lines plus one field, `previous-anchor-sha256` (`none` at revision 1), so that anchors form a linked chain as statements already do.
- **Who signs:**
  - **revision 1:** one of its own keys, as proof of possession. It is then pinned at bootstrap (section 4.1);
  - **a revision in the same epoch** (rotation, retirement, revocation): an `ACTIVE` key of the previous anchor revision;
  - **a revision opening a new epoch** (IC-16): never its own new keys (P4-1, rule 8). The choice is decision AD-7.
- **Not added:** any new record type, service, database or timestamp comparison.

### 2.4 The credential rule, the precise blocker and one alternative

**CR, the credential rule.** From `dhrub`'s session on PARADOX, **no credential may be able to write the authority repository**. That excludes:
- a Git Credential Manager token;
- a classic token, or a fine-grained token with contents write;
- an SSH key registered to the owner account;
- `gh` authentication;
- a signed-in github.com browser session.

PARADOX holds one **read-only** retrieval credential for that repository: a read-only deploy key, or a fine-grained token with contents read only on that repository (decision AD-3).

**Current state: UNKNOWN.**
- PARADOX holds an Indian source checkout ([Futures runbook](../operations/Indian-Futures-Deployment-Runbook.md), current status). How it was cloned, and with which credential, is not recorded.
- The register section 48 credential inventory (48C-2) has not been collected.
- A write-capable owner credential in `dhrub`'s profile is **plausible, and must be assumed until host evidence shows otherwise**.

**The precise blocker.** If any credential able to write the authority repository is reachable from `dhrub`'s session, then one compromise of `dhrub` controls both B and D. It can then roll back or withhold the current authority, or substitute the bootstrap anchor, undetectably at runtime. The GitHub candidate then **cannot meet** 48D-1 or 48D-2.

**Remedy, preferred.** Make CR true:
- remove every write-capable GitHub credential from `dhrub`'s session;
- give PARADOX read-only credentials only, for Futures as well, if it still needs repository access;
- publish only from another device.

This is shown by GA-30 and GA-31.

**One minimal alternative,** if the owner needs write-capable GitHub access on PARADOX: **G2 under a separate publication identity**. That is a dedicated private authority repository that the everyday owner credential on PARADOX cannot write, whose write credential is never on PARADOX. Whether a separate GitHub account is permitted for this under GitHub's terms, or another arrangement achieves the same separation, must be confirmed before selection. Nothing else in the design changes.

## 3. Publication and verification flow

### 3.1 Owner publication (an owner act; never automated)

1. **Prepare** the exact statement bytes, the next revision, linked by `previous-statement-sha256`, and, if keys change, the next anchor revision.
2. **Review and sign.** Review the exact canonical text, and sign with the hardware key: device present, PIN and touch (section 5).
3. **Verify independently.** On the publication device, which is not PARADOX:
   - verify each signature with `ssh-keygen -Y verify` against the published anchor;
   - re-read the exact text that will be published.
4. **Publish before advance.** One reviewed PR adds the files under the authority path, plus a Register section naming each new revision and SHA-256. The owner merges it.
5. **Record E.** Copy the published chain to the offline recovery medium (A4-P8) when its method is decided. Until then this step is **PENDING**, and so is recovery.

### 3.2 Runtime verification on PARADOX (per run; read-only)

1. **At H-0 of an A4 procedure,** before the run folder and any Docker call, the resolver retrieves, read-only:
   - the ref's commit;
   - `HEAD`;
   - every anchor revision from D's anchor revision to the head;
   - every statement from D's high-water revision to the head (AS-5).

   Each is written as a held, read-only copy under the work root, **never into a Git working tree** (`GIT-CHECKOUT` stays forbidden).
2. **Anchor chain.** It verifies the anchor chain: signatures, links, signer states and epochs (section 2.3). Revision 1 must equal the bootstrap pin in D.
3. **Typed inputs.** It builds the three typed inputs with a new production class and source, for example `GITHUB-PUBLISHED` and `GITHUB-READONLY-RETRIEVAL`. Their `Evidence` names the repository, ref, commit and retrieval time:
   - **the anchor:** the verified anchor head;
   - **the current evidence:** the remote head's revision and SHA-256 (B);
   - **the high-water:** D (C, as enforced).
4. **Verification.** It calls `Invoke-NsA4AuthorityStatementVerification` under `Production`, unchanged except for the production class and the anchor-signature step (section 6).
5. **On success,** it passes the 24 values to the production preflight (P1 to P5). It advances D to `ProposedHighWater` only after the preflight's own success: monotonic, never lowered (decision AD-8).
6. **Later uses in the same run** (every manifest use, RT-1) re-verify the run's held copies locally, with `PriorInventory` equality (F-11). They do **not** retrieve again.

**RT-1 relationship.** RT-1's signed local verification before every manifest use, and its accepted delayed revocation within an open run (section 41.2, decisions 5 and 7), are **preserved**. Two things change, and the change is presented as a separate decision, **AD-4**, not applied silently:
- **how currency enters a run:** an automated, read-only retrieval at the run's first A4 check, instead of owner-typed values (C1-5 package, section 9.5), which A4-V2A classes `UNAUTHENTICATED`;
- **a new credential on PARADOX:** one read-only credential, where RT-1 originally had none.

**Outage.** If retrieval fails, times out, or the credential is expired or revoked, the resolver returns `UNAVAILABLE` (`CURRENT_EVIDENCE_MISSING`), and the A4 procedure STOPs at H-0. **No cached or offline fallback is proposed or authorized.** An open run is unaffected, under RT-1. A grace policy would be a separate owner decision, and **none is proposed**.

### 3.3 GitHub-specific risks

| Risk | Effect | Control |
| --- | --- | --- |
| Force-push or history rewrite to an older head | B regresses | B below D: `ROLLBACK_DETECTED` (F-6). Undetected only if D is also lowered, which needs a `dhrub` compromise as well (section 8, R-2) |
| A different statement at an already-accepted revision (a fork) | B conflicts with D | `AUTHORITY_STALE` (F-6). It needs an owner signature, so it is treated as possible key misuse: an incident |
| An anchor revision adding a key | Forgery, unless signed | Anchor signature (section 2.3). Without it, the candidate is not acceptable |
| Branch protection, rulesets or signed commits disabled | None on authenticity | Not relied on (section 2.2) |
| Deletion of the repository or path | B unavailable | STOP (`CURRENT_EVIDENCE_MISSING`); recovery from E |
| The read-only credential leaks | Confidentiality of the repository's content (all of `northstar-docs` under G1) | No integrity effect. The owner rotates it from another device. Accepting G1's wider read scope is decision AD-1 |
| Credential expiry | STOP at H-0 | Rotation before expiry is an owner task. Expiry never falls back |
| A transport compromise between PARADOX and GitHub | B substituted | Needs control of PARADOX's network trust or host. A full `dhrub` compromise is section 8, R-1 |

## 4. High-water, rollback and recovery rules

### 4.1 States

| State | Meaning | A4 procedures |
| --- | --- | --- |
| HS-0 Unbootstrapped | No pin and no observation | STOP (`PRODUCTION_AUTHORITY_UNAVAILABLE` or `HIGH_WATER_MISSING`) |
| HS-1 Bootstrapped | The pin is recorded: the repository, ref and path; anchor revision 1's SHA-256; the recovery-root fingerprint, if AD-7 (b). No accepted head | One first verification with `-NoPriorRun` (the chain starts at revision 1) |
| HS-2 Accepted (r, e, a) | D holds the last accepted high-water | Verification against D and B |
| HS-W Withdrawn | The head is `WITHDRAWN` | STOP (`AUTHORITY_WITHDRAWN`) until a later `AUTHORIZED` revision |
| HS-Q Quarantined | The anchor epoch holds a `COMPROMISED` key | STOP (`AUTHORITY_QUARANTINED`) until a recovery epoch |
| HS-X Incident | Rollback, conflict, substitution or drift detected | STOP. Only owner recovery (section 4.4) leaves it |

### 4.2 Transitions

| # | Event | Guard (every condition required) | Result |
| --- | --- | --- | --- |
| T1 | **Bootstrap** (owner-attended, on PARADOX, keys present) | Device-derived public keys equal the TA1 Register publication, read on an independent device. The remote anchor revision 1 equals the published SHA-256 and verifies with its own key | HS-0 → HS-1; the pin written to D and published in the Register (E) |
| T2 | **First accepted head** | HS-1. The chain from revision 1 verifies (AS2 to AS10). The head equals B | HS-1 → HS-2. D written once, after preflight success |
| T3 | **Advance** | HS-2. B's head revision ≥ D's. The chain from D's revision links by exact SHA-256 (AS7), and the statement at D's revision equals D's SHA-256 (AS8). The anchor chain is signed and linked from D's anchor revision | D advances to the new head; equality leaves D unchanged |
| T4 | **Epoch transition (rotation)** | A new anchor revision with `trust-epoch` e+1, signed as section 2.3, opening above D's revision (AS3). The new epoch's statement re-approves (IC-17, `REAPPROVAL_REQUIRED` otherwise) | D records the new epoch and anchor |
| T5 | **Recovery epoch** (compromise; IC-16) | As T4, signed under AD-7. It never opens at or below D's revision (P4-1, rule 7) | HS-Q → HS-2 in the new epoch |
| T6 | **Retirement, revocation** | A new anchor revision with `RETIRED r` or `REVOKED r`, signed by an `ACTIVE` key | Later statements by that key: `KEY_STATE_REFUSED` |
| T7 | **Compromise** | An anchor revision marks a key `COMPROMISED` | HS-Q |
| T8 | **Withdrawal** | A signed `WITHDRAWN` statement at the next revision | HS-W; D advances to it |
| T9 | **Local cache drift** | D unreadable, malformed or missing | HS-X (`HIGH_WATER_MISSING`, `INPUT_INVALID`). **Never** treated as HS-1: no automatic `-NoPriorRun` |
| T10 | **Restart** | Nothing is cached across runs except D. Every run re-retrieves and re-verifies | Unchanged state |
| T11 | **Remote unavailable** | Retrieval fails | STOP (`CURRENT_EVIDENCE_MISSING`); state unchanged |
| T12 | **Remote older than accepted** | B's head below D's revision, epoch or anchor revision | HS-X (`ROLLBACK_DETECTED`) |
| T13 | **Remote conflicts with local** | B's statement or anchor at D's revision differs from D's SHA-256 | HS-X (`AUTHORITY_STALE` or `TRUST_ANCHOR_SUBSTITUTED`) |

### 4.3 What D can and cannot do

**Rule.** D is an observation, never an authority.
- **Lowering D** (by a script or an attacker) does not lower currency. B still comes fresh from GitHub, and a statement below B is `AUTHORITY_STALE`.
- **Raising or forging D** only causes STOPs (T12): a denial, never an authorization.
- **Deleting D** STOPs (T9).
- **What D adds:** detection of a GitHub-side regression (T12, T13) by a party who does not also control `dhrub`.

### 4.4 Recovery from HS-X or a lost D (owner only; separate authorization)

1. **Investigate.** A conflict at an accepted revision (T13) is treated as possible key misuse (P4-1, rule 3).
2. **Re-establish D** from E only: the highest revision published in the Register, cross-checked against the offline medium. Never re-establish it from the GitHub head alone, or below E.
3. **Re-bootstrap if needed.** If E and GitHub disagree, or E is lost, re-bootstrap (T1) into a new epoch (IC-16). Its first revision lies above every published revision.

## 5. Owner signing and recovery

| Topic | Rule |
| --- | --- |
| Signing direction | Hardware-backed SSHSIG, `ed25519-sk` preferred with a validated `ecdsa-sk` fallback, two independently enrolled keys (section 41.2, decisions 1 to 3). The A4-V3A contract is kept. **No key is purchased, enrolled or verified** (A4-P12 NOT AUTHORIZED) |
| Presence, PIN, touch | Every statement or anchor signature needs the device, its PIN and a touch (K5) |
| Exact-byte review | The owner reviews the exact canonical text before touching, and re-verifies the published bytes on the publication device (section 3.1, step 3). **A compromised session can show one text and sign another**; the independent re-verification is what catches it before publication |
| Physical handling | Keys are **disconnected from PARADOX** except during an owner-initiated signing session (AD-11). The owner touches a key only during such a session |
| Scheduler | Never has signing access, a PIN, or a connected key. It holds verification-only authority (section 48.4) |
| Test keys first | HE-1 to HE-6 and GA-32 to GA-36 run with **TEST** keys and a disposable TEST repository before any production enrollment |
| Retirement, revocation | Anchor key states, published as signed anchor revisions (T6). Statements stay auditable (P4-1, rules 1 and 2) |
| Compromise | Quarantine (T7), then a recovery epoch (T5) with re-approval (IC-16, IC-17) |
| Distinct bootstrap authority | A new epoch never authorizes itself (P4-1, rule 8). AD-7 chooses among: (a) a surviving uncompromised key of the prior epoch; (b) a distinct offline recovery-root key in namespace `northstar-a4-recovery@1`, used only for epoch transitions and pinned at bootstrap; (c) an owner-attended re-bootstrap (T1). **Recommended: (b)**, because (a) fails on loss of all keys (rule 4), and (c) rests only on the two-party property. (b) needs a third device, so it depends on A4-P12 |
| Offline encrypted recovery | A4-P8: direction approved, method **OPEN**. It holds E |
| Personal Vault | Custody only, unchanged (section 40). The receipt binding of verifier record section 15.7 (V12) stays a separate prerequisite. **The vault is not the currency channel** (`ONEDRIVE-SYNC` is forbidden; OD-9 covers evidence archives only, section 39.5) |

**Not claimed.** A compromised `dhrub` session with a key connected **can** obtain a signature. It can do so whenever the owner touches the key, believing they are signing something else. Signing isolation reduces this risk; it does not remove it.

## 6. Existing module compatibility

| Element | Reused as is | Needs a reviewed change |
| --- | --- | --- |
| Statement contract, canonical rules, SSHSIG verification, chain links, epoch and key-state rules, rollback and staleness checks (F-4 to F-6) | **Yes** | — |
| Typed anchor, evidence and high-water objects | Yes, shape | A production class and source, and a constructor that only the resolver can call (F-2) |
| Anchor authentication | — | The anchor signature, format 2 and its chain check (section 2.3); a new refusal code, `TRUST_ANCHOR_UNAUTHENTICATED`, mapped to `AUTHORITY_UNTRUSTED`. An unmapped code already fails closed as `AUTHORITY_INVALID` |
| Production gate (`GATE` clears `Values`) | — | Enabled only for the production class |
| Preflight core (`KeyPolicy 'TestOnly'`, `TEST-MOCK`) and the verifier's empty production authority kinds (F-9) | — | A production key policy and authority kind |
| `Resolve-NsA4ProductionAuthority` | Signature `(-Request)` kept | Its body: section 7 |
| Module provenance | Verifier and preflight SHA-256 bound (F-4) | The authority module and the retrieval code. AD-9 proposes **transitive binding**: the preflight module pins their SHA-256 as constants, so the statement's existing `preflight-module-sha256` covers them, with no statement format change. The import direction (F-10) must be resolved in the slice |
| High-water writer | — | D's monotonic writer (F-7; AD-8) |
| Runbook gate (`Assert-NsA4Preflight` at H-0 and every manifest use) | **Yes** | Settings for the read-only credential's location only; the credential is not a trust input |

## 7. Minimal production resolver boundary

The smallest integration, after the owner decisions of section 9. **Not implemented here.**

| # | Boundary |
| --- | --- |
| MB-1 | **One resolver, no framework.** `Resolve-NsA4ProductionAuthority -Request` stays the only production entry. No new service, database, daemon, scheduler or network listener |
| MB-2 | **Inputs.** The repository, ref, path and bootstrap pin come from D and from constants in the hash-bound code. They never come from the request, settings, environment variables or arguments. The request supplies the A4-V1 runtime-copy paths, as today |
| MB-3 | **Retrieval.** Read-only. One commit per run, all objects read at that commit, held copies under the work root, a bounded size and time. No Git working tree. Any retrieval failure is `CURRENT_EVIDENCE_MISSING` |
| MB-4 | **Authentication of the received bytes.** Anchors: signature and link (section 2.3). Statements: the unchanged AS4 to AS9. The pin: anchor revision 1. B is accepted only as currency, never as authenticity |
| MB-5 | **The high-water.** D supplies `-HighWater`; B supplies `-CurrentEvidence`; T9 to T13 apply. D is advanced only after preflight success, and never lowered |
| MB-6 | **Module integrity.** The loaded verifier, preflight, authority and retrieval code match the bound values (AD-9) |
| MB-7 | **Fail closed.** Every refusal is a typed code of F-6 or section 6. `Invoke-NsA4Preflight` returns `VERIFIED` and `MayProceed` only on a complete production success. Every other path stays `NOT_AUTHORIZED` or `STOP` before the run folder and any Docker call |
| MB-8 | **No test bypass.** `TEST-ONLY-SIMULATED` and `TEST-FIXTURE` inputs stay refused under `Production` (`TEST_ONLY_TRUST_REFUSED`). There is no environment, argument or file switch |

## 8. Threat model and security limitations

**Stated plainly:**
- **No local boundary.** The single-account architecture **cannot** provide an independent local Windows permission boundary against `dhrub`.
- **No guarantee after full compromise.** **No verifier implementation can guarantee enforcement after a complete administrator compromise of the same host**: such an attacker can replace the verifier, the resolver, the run library and D, or skip them.

| Threat | Candidate effect | Residual |
| --- | --- | --- |
| Accidental file modification | **Mitigated.** Signatures, bound SHA-256 values, D compared with B, exact inventories | None beyond STOP (availability) |
| Stale approvals | **Mitigated.** The remote head as currency (AS8), statement bindings to RUN_ID, A1 and database (AS9) | Delayed revocation within an open run (RT-1, accepted, section 41.2 decision 7) |
| Unauthorized unsigned authority changes | **Mitigated for statements** (signatures). **For anchors only with section 2.3**; without it, **not mitigated** | — |
| Replay of older signed authority | **Mitigated** against one party (B, or D, alone) | **R-2:** a party controlling both B and D |
| Runtime scripts modifying local evidence | **Mitigated** for D, the runtime copy and held copies: B decides currency, and bindings decide content | A script that alters the verifier code is R-1 |
| Compromised PARADOX administrator (`dhrub`) | **Not mitigated at runtime.** New statements still need the hardware key and a touch, but the attacker can bypass verification | **R-1**; detectable afterwards only by an owner audit against E |
| Compromised publishing credential (off PARADOX) | Forgery prevented (signatures, with section 2.3). Rollback detected (D). Bootstrap substitution detected after T1 (the pin) | Withholding or deletion: STOP (availability) |
| Host or network outage | **Fail closed:** STOP at H-0 | Availability (R-4) |
| Recovery-record loss | Loss of D: STOP, then recovery from E. Loss of E: the Register remains. Loss of both with GitHub: re-bootstrap into a new epoch | Recovery depends on A4-P8, which is **OPEN** |

**Owner risk decisions needed** (none is accepted here):

| # | Risk | Decision |
| --- | --- | --- |
| R-1 | Full compromise of `dhrub` defeats every on-host control | Accept for V1 synthetic scope, or require another host or device |
| R-2 | A party controlling both `dhrub` and the publication credential can roll back or withhold undetected at runtime. CR makes this two separate compromises; without CR it is one (section 2.4) | Accept, with CR shown, or not |
| R-3 | Touch confusion: a compromised session obtains a signature while the owner believes they are signing something else | Accept, with AD-10 and AD-11, or not |
| R-4 | GitHub availability at each run's start: outage STOPs, with no fallback | Accept |
| R-5 | Under G1, PARADOX can read all of `northstar-docs` | Accept, or choose G2 |

## 9. Owner decisions required

All are **PROPOSED — OWNER DECISION PENDING**. None is recorded as approved.

| # | Decision | Proposal |
| --- | --- | --- |
| AD-1 | The A4-P11 currency channel: GitHub authority publication; G1 or G2 | G1, `northstar-docs`, if CR is shown; otherwise G2 under a separate publication identity |
| AD-2 | The exact repository, path and ref | Section 2.2 |
| AD-3 | CR, and the read-only credential type: a read-only deploy key or a fine-grained read-only token; its rotation and expiry | CR mandatory. The credential type is the owner's choice |
| AD-4 | **RT-1 currency acquisition:** automated read-only retrieval at each run's first A4 check, instead of owner-typed values; one read-only credential on PARADOX | Separate decision. RT-1's per-use local verification and delayed revocation are unchanged |
| AD-5 | Outage behaviour | STOP; no offline fallback. Any grace policy is **not proposed** |
| AD-6 | A signed anchor chain: namespace `northstar-a4-anchor@1`, anchor format 2 with `previous-anchor-sha256` | Required for the candidate (section 2.3). Amends AS-3 |
| AD-7 | New-epoch authorization: (a), (b) or (c) of section 5 | (b), with (c) only if no third device |
| AD-8 | D: its location, and its advancement by the resolver after preflight success, monotonic. This replaces host-preparation package TC-5's owner-only advance | As proposed; D is an observation, not an authority |
| AD-9 | Module binding: transitive, through the preflight module, or a new statement field | Transitive |
| AD-10 | The signing device and exact-byte review: sign on PARADOX or on another device; independent re-verification before publication | Re-verification on the publication device, mandatory |
| AD-11 | Hardware key handling: disconnected except in owner signing sessions | As proposed |
| AD-12 | AS-12: whether the authority keys are the record-signing keys | Open; no change proposed |
| AD-13 | Risk decisions R-1 to R-5 | Owner's; none proposed as accepted |

**Unchanged and still pending:** IC-1 to IC-15, IC-18 to IC-22, P4-2, AS-1 to AS-12 (AS-3 amended by AD-6 if approved), A4-P3, A4-P5, A4-P7, the A4-P8 method, A4-P12, V12.

## 10. Acceptance tests and STOP conditions

All are **PLANNED — NOT EXECUTED**.
- **GA-01 to GA-22:** synthetic, on the engineering machine, with the `ProcessRunner` seam and a mocked retrieval.
- **GA-30 to GA-36:** on PARADOX, under a separate host-preparation authorization, with TEST keys and a **disposable TEST repository**.

| ID | Scenario | Expected |
| --- | --- | --- |
| GA-01 | Retrieval fails, times out, or the credential is expired | `CURRENT_EVIDENCE_MISSING`; STOP before the run folder and any Docker call |
| GA-02 | B's head below D | `ROLLBACK_DETECTED` |
| GA-03 | B's statement at D's revision differs from D | `AUTHORITY_STALE` |
| GA-04 | The offered head older than B (replay) | `AUTHORITY_STALE` |
| GA-05 | The offered head newer than B | `AUTHORITY_STALE` |
| GA-06 | B's anchor revision below D | `ROLLBACK_DETECTED` |
| GA-07 | An anchor revision unsigned, or badly signed | `TRUST_ANCHOR_UNAUTHENTICATED` |
| GA-08 | An anchor revision signed by a non-`ACTIVE`, other-epoch or unlisted key | Refused (`AUTHORITY_UNTRUSTED` class) |
| GA-09 | Remote anchor revision 1 differs from the pin | `TRUST_ANCHOR_SUBSTITUTED` |
| GA-10 | A new epoch signed only by its own new keys | Refused (P4-1, rule 8) |
| GA-11 | A recovery epoch opening at or below D's revision | `ROLLBACK_DETECTED` |
| GA-12 | A compromised key in the current epoch | `AUTHORITY_QUARANTINED` |
| GA-13 | An epoch change carrying the previous approval | `REAPPROVAL_REQUIRED` |
| GA-14 | A `WITHDRAWN` head | `AUTHORITY_WITHDRAWN` |
| GA-15 | D missing, or malformed | `HIGH_WATER_MISSING` or `INPUT_INVALID`; never `-NoPriorRun` |
| GA-16 | D lowered, remote intact | Verified at B's head; D re-advanced; no older statement accepted |
| GA-17 | Evidence from another repository, ref or path; from a local Git checkout; from OneDrive | `EVIDENCE_UNTRUSTED` |
| GA-18 | TEST-ONLY inputs under `Production` | `TEST_ONLY_TRUST_REFUSED` |
| GA-19 | An altered authority module or retrieval code | `PROVENANCE_MISMATCH` |
| GA-20 | An input changes between uses within a run; B advances mid-run | `SUBSTITUTION_DETECTED`; the open run keeps its start values (RT-1) |
| GA-21 | A request, settings, environment or argument value offered as a trust input | Never read as one (inventory unchanged) |
| GA-22 | The resolver's D writer, offered a lower high-water | Never lowers D; writes only after preflight success |
| GA-30 | **Credential inventory** of `dhrub`'s session: Git Credential Manager, `git config`, SSH keys and agent, `gh`, browser sessions; plus the owner's GitHub token, key and session lists, read on another device | No credential able to write the authority repository (CR) |
| GA-31 | The PARADOX read-only credential attempts a push to the disposable TEST repository | Refused by GitHub |
| GA-32 | HE-1 to HE-6 with a TEST key (C1-5 package, section 6.2) | As specified there |
| GA-33 | End to end on the TEST repository: publish, retrieve, verify; then force-push an older head | At best `AUTHORITY_VERIFIED_TEST_ONLY` with `MayProceed $false` (the slice provides a TEST-ONLY variant of the retrieval class); then `ROLLBACK_DETECTED` |
| GA-34 | Network disconnected at H-0 | STOP; no fallback |
| GA-35 | A restart of PARADOX | D persists; every run re-retrieves; STOP behaviour unchanged |
| GA-36 | Runtime verification with the hardware key disconnected | Verification needs no key; no signing occurs |

**STOP conditions** (any one):
- any GA result other than expected;
- GA-30 finds a write-capable credential: a **BLOCKER** for the GitHub candidate (section 2.4);
- any production class, source or key policy enabled before AD-1 to AD-13 are decided and the implementation slice is reviewed;
- any test or host step that would sign with a production key, publish to the production path, write production D, or change a Futures resource.

## 11. Shortest path to the D05-R executable review

**Critical path.** Each step needs the one before it:
1. **Decisions AD-1 to AD-13**, including R-1 to R-5. This is the new owner decision that register section 48.8, step 1, requires for 48D-1 and 48D-2.
2. **The remaining A4 decisions:** IC-1 to IC-15, IC-18 to IC-22, P4-2, AS-1 to AS-12 (with AD-6), A4-P5, A4-P7, the A4-P8 method, and A4-P12 for TEST keys.
3. **The production-resolver implementation slice already required** (register section 48.8, step 3), bounded by section 7. It covers:
   - the anchor signature;
   - the production class;
   - retrieval;
   - D's writer;
   - the provenance binding;
   - GA-01 to GA-22.
4. **The revised single-account host-preparation phase** (register 48C-6), with GA-30 to GA-36, under its own authorization.
5. **Criterion 6, Stage 6A, verified** (section 39.8).
6. **The owner's D05-R executable approval.**

**In parallel:** C1-4, C1-7, C1-8 and C1-9 (C1-6 optional).

## 12. Validation of this package

| Check | Result |
| --- | --- |
| Merged source | Code facts F-1 to F-11 read from the modules at the hashes above. No interface is assumed from a design record |
| P4-1, IC-16, IC-17 | Preserved: T4 to T7, AD-7, GA-10 to GA-13 |
| RT-1 | Preserved. The change in how currency enters a run is a separate decision (AD-4). No live per-use requirement and no offline fallback |
| Signing format | Statements unchanged. The one change, the anchor signature (AD-6), is shown necessary (section 2.3) |
| GitHub assumptions | Commits, signed commits and rulesets are not authority; history is not treated as immutable; credential state UNKNOWN (section 2.4) |
| Authorization | Nothing approved or provisioned. Every AD is PROPOSED; every GA is PLANNED |

## Related documents

- [EI-7 Decision Register](Equity-Intraday-V1-EI7-Decision-Register.md): sections 39 to 49
- [C1-5 Signed A4 Custody Implementation and Acceptance Package](Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md)
- [A4-V2A Trust Authority and Test-Only Preflight](../operations/Equity-Intraday-V1-EI7E-D05-A4-V2A-Trust-Authority-and-Test-Only-Preflight.md): section 5
- [A4-V1 Signed Approval Verifier](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md): sections 13 to 15
- [EI7E-D05 Sealed Synthetic Database Operational Runbook](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md): sections 27.3 and 27.13
- [EI7E-D05 PARADOX Two-Account Host Preparation](../operations/Equity-Intraday-V1-EI7E-D05-PARADOX-Two-Account-Host-Preparation.md): sections 7 and 12
