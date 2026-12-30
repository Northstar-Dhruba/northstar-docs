# Equity Intraday V1 EI-7 Decision Register

## Status

**Owner decision record. Decisions approved 2026-11-15; record prepared 2026-11-16 (EI-7B Docs PR-0). Scope: the architectural directions for EI-7, the private, read-only API and Web recommendation-inspection experience for synthetic-only NSE Equity Intraday V1.**

- The product owner **approved** the twelve architectural directions R-1 to R-12 on **2026-11-15** ([section 4](#4-approved-decisions)).
- They are directions, not contracts. The exact Application types and signatures, endpoint paths, response fields, HTTP statuses, error payloads, the discovery limit and the Web route patterns are **PROPOSED — PENDING OWNER APPROVAL** as EI7-CF1 to EI7-CF7 ([section 8](#8-contract-finalization-decisions-pending)). Their detail is in the [EI-7 Private API and Web Design](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md).
- **No EI-7 implementation is authorized.** The engineering slices EI-7C to EI-7H each need a separate owner authorization ([section 9](#9-implementation-authorization-register)).
- The 24 acceptance scenarios EI7-N01 to EI7-N24 are **PLANNED — NOT TESTED** ([section 10](#10-acceptance-scenario-register)).
- Nothing here authorizes real or provider market data, ACTUAL issuance, new issuance or trading authority, broker integration, orders or fills, an operator CLI, a scheduler, a Caddy, bind or deployment change, a database migration or file move, or any EI-8 metric.
- The [Equity Intraday V1 Product Specification](Equity-Intraday-V1-Product-Specification.md) remains a draft wherever no owner decision approves it. Its section 11 screens stay proposals. [ADR-017](../adr/ADR-017-Repository-Layering-and-Futures-Recommendation-Domain-Boundary.md) stays Proposed.
- This record has not been through Architecture Review or Engineering Review.

> **Note, 2026-11-21 (EI-7B Docs PR-1).** The bullets above record the state on 2026-11-16 and are not rewritten. Since then the owner has approved **EI7-CF1, EI7-CF2 and EI7-CF4 on 2026-11-20**, and the refinements **EI7-P1 to EI7-P8**, the evidence-class decision **EI7-EC1** and the final confirmations **EI7-FC1 to EI7-FC6 on 2026-11-21**. The governing contracts are in [section 13](#13-approved-contracts-ei7-cf1-ei7-cf2-and-ei7-cf4-2026-11-20-and-2026-11-21), which prevails over the proposal text of section 8 and of the design wherever they differ. EI7-CF3, EI7-CF5, EI7-CF6 and EI7-CF7 stay **PROPOSED — PENDING OWNER APPROVAL**. **No EI-7 implementation is authorized**, and EI7-N01 to EI7-N24 stay **PLANNED — NOT TESTED**.

> **Note, 2026-11-28 (EI-7E governance documentation PR).** The bullets and the note above are not rewritten. Since 2026-11-21: EI-7C and EI-7D were separately authorized by the owner on 2026-11-21 and merged (northstar-application #100, `16bb21a`, 2026-11-21; northstar-infrastructure #70, `caa2c46`, 2026-11-28). On **2026-11-28** the owner approved **EI7-CF3** (private access), **EI7-CF5** (Equity runtime and database), **EI7-SI1** (storage-engine integrity classification) and **EI7-SI2** (integrity-check coverage), recorded in [section 14](#14-approved-contracts-ei7-cf3-ei7-cf5-ei7-si1-and-ei7-si2-2026-11-28). These are contract approvals only. **SI-A, SI-B, EI-7E, EI-7F, EI-7G and EI-7H stay NOT AUTHORIZED**, as does any deployment change. EI7-CF6 and EI7-CF7 stay **PROPOSED — PENDING OWNER APPROVAL**. EI7-N01 to EI7-N24 stay **PLANNED — NOT TESTED**.

> **Note, 2026-11-28 (EI-7E technical-closure governance documentation).** The bullets and notes above are not rewritten. Since the note above: SI-A and SI-B were separately authorized by the owner and merged (northstar-application #101, `090bb54`; northstar-infrastructure #71, `f65e66a`; both 2026-11-28). After the EI-7E read-only technical-closure audit, the owner approved the technical-closure decisions **EI7E-D01 to EI7E-D07B** (labelled D-01 to D-07, with D-07A and D-07B, in the owner's instruction) on **2026-11-28**, recorded in [section 15](#15-ei-7e-technical-closure-decisions-d-01-to-d-07-2026-11-28). They are governance contracts only. **The EI-7E slices P1, P2, E1, D1 and V1 stay NOT AUTHORIZED**, as do EI-7F, EI-7G, EI-7H and any deployment change, and operational Equity exposure is prohibited until EI7E-D05 is satisfied. EI7-N01 to EI7-N24 stay **PLANNED — NOT TESTED**.

> **Note, 2026-11-29 (EI-7F F0 CF6 governance closure).** The bullets and notes above are not rewritten. Since the note above, the EI-7E slices G (northstar-docs #74, `05ed8b8`), P1 (northstar-application #102, `1d17499`), P2 (northstar-infrastructure #72, `8c3090c`), E1 (northstar-api #45, `5dcfe63`) and D1-A (northstar-api #46, `fa02976`) were each separately authorized by the owner and merged. D1-A stages an inactive gateway configuration and is not the D1 deployment activation. On **2026-11-29** the owner approved **EI7-CF6**, as amended by **EI7-CF6-1 to EI7-CF6-12**, and the EI-7F planning decisions **EI7F-D13 to EI7F-D15**, recorded in [section 16](#16-approved-ei7-cf6-and-ei-7f-decisions-2026-11-29). These are governance decisions only. **The EI-7F slices F1 to F4, T1, EI-7G, EI-7H, the D1 activation and V1 stay NOT AUTHORIZED.** EI7-CF7 stays **PROPOSED — PENDING OWNER APPROVAL**; operational Equity exposure stays prohibited until EI7E-D05 is satisfied; EI7-N01 to EI7-N24 stay **PLANNED — NOT TESTED**.

> **Note, 2026-11-29 (EI-7G G0 CF7 governance closure).** The bullets and notes above are not rewritten. Since the note above, F0 (northstar-docs #75, `b742d6f`), EI-7F F1 (northstar-web #10, `a68b9fc`), EI-7F F2 to F4 (northstar-web #11, `d9773b3`) and T1 (northstar-api #47, `a86dd23`) were each separately authorized by the owner and merged. On **2026-11-29** the owner approved **EI7-CF7**, as amended by **EI7-CF7-1 to EI7-CF7-10** (labelled CF7-Q1 to CF7-Q10), with two refinements: only `journey build` is authorized, and the operator builds one coherent synthetic modeled-issuance journey, recorded in [section 17](#17-approved-ei7-cf7-synthetic-operator-decisions-2026-11-29). These are governance decisions only. **EI-7G G1 and G2, EI-7H H1 and H2, the D1 activation and V1 stay NOT AUTHORIZED**, CF7 grants no operational provisioning authority, operational Equity exposure stays prohibited until EI7E-D05 is satisfied, and EI7-N01 to EI7-N24 stay **PLANNED — NOT TESTED**.

> **Note, 2026-11-30 (EI-7H H2 acceptance record).** The bullets and notes above are not rewritten.
>
> - **Merged since the note above,** each separately authorized by the owner: EI-7G G0 (northstar-docs #76, `94e9884`), EI-7G G1 (northstar-infrastructure #73, `e9b8f28`), EI-7G G2 (northstar-api #48, `dcb07a0`), WEB-H1-01 (northstar-web #12, `1800537`) and EI-7H H1 (northstar-api #49, `a15a631`).
> - **Owner decision.** On **2026-11-30** the owner decided **EI7H-D01**, deferring screen-reader verification for the present private V1 acceptance.
> - **Acceptance record.** EI-7H H2 records the local integrated acceptance in the [EI-7H Local Integrated Engineering Acceptance Record](Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md). Its verdict is **PASS WITH DOCUMENTED LIMITATIONS — CONDITIONAL**: gate **EI7H-CI** is open, because the northstar-web CI is not independently verified.
> - **Scenarios.** EI7-N01 to EI7-N24 are now evidenced: **15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL**.
> - **Not closed or authorized.** EI-7H is **not formally closed**. EI7E-D05, the D1 activation and V1 stay **NOT AUTHORIZED**, and operational Equity exposure stays prohibited.
>
> See [section 18](#18-ei-7h-local-integrated-acceptance-and-owner-decision-ei7h-d01-2026-11-30).

> **Note, 2026-11-30 (EI-7H formal closure).** The bullets and notes above are not rewritten.
>
> - **H2 merged.** EI-7H H2 was merged as northstar-docs #77 (`81a4eff`).
> - **CI evidence.** The owner supplied the Linux CI evidence for northstar-web #10, #11 and #12 and for northstar-api #48 and #49.
> - **Gate EI7H-CI: PARTIALLY SATISFIED.** Design section 17's per-PR sibling-checkout provenance stays open for ten other backend implementation PRs, as an outstanding governance exception requiring owner authorization.
> - **Owner decision.** On **2026-11-30** the owner approved **EI7H-FINAL-ACCEPTANCE**: **PASS WITH DOCUMENTED LIMITATIONS**, with the intent to close EI-7H. Formal closure is **PENDING** that authorization; the approval is not presumed to waive the requirement.
> - **Unchanged.** The scenario classification (15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL), EI7H-D01 and every accepted limitation.
> - **Not authorized.** EI7E-D05, the D1 activation and V1 stay **NOT AUTHORIZED**, and operational Equity exposure stays prohibited.
>
> See [section 19](#19-ei-7h-formal-closure-ei7h-final-acceptance-2026-11-30).

> **Note, 2026-11-30 (EI7H-D02; EI-7H closed).** The note above records the state before this decision and is not rewritten.
>
> - **EI7H-D02.** The owner approved **EI7H-D02**, a one-time historical backend CI provenance exception for ten merged backend PRs ([section 19.5](#195-ei7h-d02-historical-backend-ci-provenance-exception)).
> - **Gate.** Gate EI7H-CI is **SATISFIED WITH APPROVED PROVENANCE EXCEPTION (EI7H-D02)**.
> - **Closure.** EI7H-FINAL-ACCEPTANCE takes effect: **EI-7H LOCAL ENGINEERING ACCEPTANCE — CLOSED: PASS WITH DOCUMENTED LIMITATIONS** ([section 19.6](#196-final-status)).
> - **Unchanged.** The scenario classification and every limitation.
> - **Not authorized.** EI7E-D05, the D1 activation and V1.

> **Note, 2026-11-30 (EI7E-D05-G sealed synthetic database governance).** The bullets and notes above are not rewritten.
>
> - **Decisions.** On **2026-11-30** the owner approved the sealed synthetic demonstration database model and the decisions **EI7E-D05A to EI7E-D05F**, under EI7E-D05 ([section 20](#20-ei7e-d05-sealed-synthetic-database-decisions-d05a-to-d05f-2026-11-30)).
> - **Provisioning.** EI7E-D05B is approved **in principle only**; its narrow amendment of EI7-CF7-2 stays **inoperative** until its conditions are met.
> - **Not satisfied.** These are governance decisions only. **EI7E-D05 is not satisfied**; nothing is implemented, verified, provisioned or executed.
> - **Not authorized.** D05-V, D05-T, D05-R, D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**, and operational Equity exposure stays prohibited.

> **Note, 2026-12-01 (EI7E-D05-R runbook draft).** The bullets and notes above are not rewritten.
>
> - **Recorded.** The completed D05-V feasibility review, the owner decisions **Z1 to Z4** (approved 2026-11-30; Z3 in principle) and **Z5** (deferred), the D05-T1 verifier, and the D05-R documentation authorization of 2026-12-01 ([section 21](#21-ei7e-d05-progress-record-d05-v-z1-to-z5-d05-t1-and-d05-r-2026-12-01)).
> - **D05-R.** The [operational runbook](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md) is **DRAFTED — NOT AUTHORIZED FOR EXECUTION**.
> - **Not satisfied.** **EI7E-D05 is not satisfied.** D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; D05-T2 awaits an owner decision; operational Equity exposure stays prohibited.

> **Note, 2026-12-01 (EI7E-D05-T1-C merge and CI closeout).** The bullets and notes above are not rewritten.
>
> - **Merged.** D05-R was merged as a draft (northstar-docs #80, `ec9d091`). D05-T1 was merged as northstar-api #50, merge commit `3399233`, on 2026-11-30 at 21:34 UTC, with a tree identical to the reviewed `3b4b202`. This supersedes the "not merged" observation of section 21.4, which was made before the merge.
> - **CI.** Its pull-request and post-merge Linux CI runs concluded **success**, with successful Ruff, format and test steps. Log-level provenance stays outstanding ([section 22](#22-ei7e-d05-t1-c-merge-and-ci-evidence-closeout-2026-12-01)).
> - **Unchanged.** **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-T2 awaits an owner decision; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**.

> **Note, 2026-12-02 (EI7E-D05-T2-C filesystem reliability evidence closeout).** The bullets and notes above are not rewritten.
>
> - **D05-T2.** The owner authorized D05-T2 on **2026-12-01** as a test-only northstar-infrastructure slice. It was merged as northstar-infrastructure #74, merge commit `0998d42`, on 2026-12-02 at 15:58 UTC, with a tree identical to the reviewed `a1f9f24`. This supersedes "D05-T2 awaits an owner decision" in the two notes above.
> - **CI.** Its pull-request and post-merge Linux CI runs concluded **success**. The owner confirmed the job-log content; this record did not read the logs itself ([section 23](#23-ei7e-d05-t2-c-filesystem-reliability-evidence-closeout-2026-12-02)).
> - **Closed.** D05-T2 is **CLOSED** as an engineering slice, and the engineering coverage of V-8 is resolved.
> - **Unchanged.** **EI7E-D05 is not satisfied**; D05-12 is not VERIFIED; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**.

> **Note, 2026-12-04 (EI7E-D05-H2-X Option B evidence and Z5 host-access risk acceptance).** The bullets and notes above are not rewritten.
>
> - **Evidence.** Focused, operator-executed H2-I2 and H2-B smoke tests on the deployment host PARADOX passed for Option B, the Docker named volume, with the dedicated Equity image `sha256:9328a76a…7246a25`. They were not the complete 101-container H2-X procedure, and no archived evidence was independently reviewed ([section 24](#24-ei7e-d05-h2-x-option-b-storage-evidence-and-z5-host-access-risk-acceptance-2026-12-04)).
> - **Owner decision.** On **2026-12-04** the owner **accepted** the residual risk that Docker Desktop administrators and users with Docker daemon access can mount or modify named-volume contents, for PARADOX as a private, single-operator deployment with Option B preferred. This is risk acceptance, not authorization to provision.
> - **Unchanged.** **Z5 stays DEFERRED**: its formal selection is pending ([section 24.6](#246-z5-and-what-remains)). **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**.

> **Note, 2026-12-04 (Z5 final storage decision).** The bullets and notes above are not rewritten; this note supersedes "Z5 stays DEFERRED" in the note above.
>
> - **Decisions.** On **2026-12-04** the owner approved **Decision 1, the H2-X evidence scope**, accepting the focused H2-B v2 to v8 evidence in place of the 101-container H2-X procedure, and **Decision 2, Z5**, selecting **Option B, the Docker named volume**, on PARADOX ([section 25](#25-z5-final-storage-decision-h2-x-evidence-scope-and-option-b-selection-2026-12-04)).
> - **Evidence class unchanged.** The H2-B results stay operator-reported. The full procedure was not executed, and no archived evidence was independently verified.
> - **OD-1** of the runbook is **resolved** by the Z5 selection.
> - **Unchanged.** **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; no operational Equity database may be created.

> **Note, 2026-12-05 (D05-X named-volume backup and restore policies).** The bullets and notes above are not rewritten.
>
> - **Decisions.** On **2026-12-05** the owner approved four policies for the Option B named volume ([section 26](#26-d05-x-named-volume-backup-and-restore-policies-od-2-od-3-od-5-and-backup-destination-2026-12-05)):
>   - **OD-5:** restore switch-over;
>   - the **backup destination**;
>   - **OD-2:** sealing;
>   - **OD-3:** database ownership.
> - **Policy level only.** No backup path, volume name, command sequence or volume switch-over is approved. OD-7 stays open.
> - **D05-10 dependency.** The D05-10 restart depends on the D1 pre-serve gate, which is neither implemented nor authorized. This sequencing conflict is recorded as **unresolved**.
> - **Unchanged.** **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; no operational Equity database may be created.

> **Note, 2026-12-05 (staged D05-10 restore acceptance).** The bullets and notes above are not rewritten; this note supersedes "recorded as **unresolved**" in the note above.
>
> - **Decision.** The owner approved splitting **D05-10** into two stages, without removing any requirement ([section 27](#27-staged-d05-10-restore-acceptance-and-d1-sequencing-2026-12-05)):
>   - **Stage A, restore integrity**, owed by **D05-X**;
>   - **Stage B, restore serving acceptance**, owed by **D1**.
> - **Acceptance.** D05-10 is fully accepted **only** when both stages pass. T1 verification alone is insufficient.
> - **D1 entry.** As it applies to D1's entry, design section 25.10 item 1 is satisfied once every other EI7E-D05 obligation, including D05-10 Stage A, is met. Stage B is carried into D1 as a D1 acceptance obligation. **EI7E-D05 is fully satisfied only after Stage B passes.**
> - **Unchanged.** **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; no operational Equity database may be created.

> **Note, 2026-12-05 (OD-7 host-specific procedure preparation).** The bullets and notes above are not rewritten.
>
> - **Backup location selected.** The owner selected `C:\Local Disk(E)\Codes\Northstar-Equity-Backups` on PARADOX, prepared with a restricted NTFS access control. It is a **local** backup and restore-drill destination, **not** an independent disaster-recovery copy ([section 28](#28-od-7-host-specific-procedure-preparation-backup-location-and-uid-access-evidence-2026-12-05)).
> - **UID access evidence.** An operator-reported test showed UID 10001 writing and reading through that folder's bind mount, with the access control unchanged and no Docker volume created. It is **not** a validation of the backup procedure.
> - **Templates.** Host-specific command templates for named-volume initialization, sealing, D05-09 backup, D05-10 Stage A restore and D05-11 rejection drills are prepared in the runbook. Every one is **TEMPLATE — NOT EXECUTED**, not reviewed and not validated on PARADOX. **OD-7 stays OPEN.**
> - **Unchanged.** **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; no operational Equity database may be created.

> **Note, 2026-12-05 (OD-7 PV evidence reconciliation).** The bullets and notes above are not rewritten.
>
> - **PV-6 result.** An operator-reported run verified a copied, disposable synthetic database with T1 `verify --full` through a **read-only** Windows bind mount of the backup location: **VERIFIED** ([section 29](#29-od-7-pv-1-to-pv-10-evidence-reconciliation-and-pv-6-read-only-bind-result-2026-12-05)). Plain `verify` was not run. It does **not** show that the D05-09 backup procedure has run.
> - **Reconciliation.** PV-1 to PV-10 are reconciled against existing evidence: none is fully demonstrated as worded; PV-6 is demonstrated for `verify --full`; PV-2, PV-3 and PV-6 are partial; the rest are not tested.
> - **Unchanged.** **OD-7 stays OPEN**; **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; no operational Equity database may be created.

> **Note, 2026-12-05 (OD-7 focused and host-only PV results).** The bullets and notes above are not rewritten.
>
> - **Results.** Two further operator-reported runs passed: a focused disposable-volume run for PV-1 to PV-5, PV-7 and PV-8, and a host-only run, without Docker or a database, for PV-9 and PV-10 ([section 30](#30-od-7-focused-and-host-only-pv-validation-results-2026-12-05)). PV-6 stays **PARTIAL**: plain `verify` was not run.
> - **Limits.** Neither run executed D05-09, D05-10 or D05-11, or showed T1 rejecting a drill copy. No manifest was approved, and OD-4 and OD-9 are not decided.
> - **Unchanged.** **OD-7 stays OPEN**; **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; no operational Equity database may be created.

> **Note, 2026-12-05 (OD-7 owner decision and closure readiness).** The bullets and notes above are not rewritten.
>
> - **Prepared, not decided.** A decision matrix for runbook section 27.11, recommendations for OD-4 (manifest storage and authenticity) and OD-9 (evidence retention), a PV-6 disposition, a review of the section 27 templates and an OD-7 closure matrix ([section 31](#31-od-7-owner-decision-and-closure-readiness-reconciliation-2026-12-05)). **No owner decision is recorded**; every recommendation is **PROPOSED**.
> - **Closure.** OD-7 is **not ready for closure**. Its genuine blockers are: unwritten S1 and P1 host templates and Futures snapshot commands; template defects found in review; and the owner's template review and PV acceptance.
> - **Unchanged.** **OD-7 stays OPEN**; **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; no operational Equity database may be created.

> **Note, 2026-12-05 to 2026-12-06 (OD-7 host template completion, review and remediation).** The bullets and notes above are not rewritten.
>
> - **Written.** The missing host templates are now in the runbook, all **TEMPLATE — NOT EXECUTED** and not reviewed by the owner ([section 32](#32-od-7-host-template-completion-2026-12-05)):
>   - a run library with an executable pre-start safety gate, and post-STOP and recovery handling;
>   - P1 provisioning and S1 byte-exact manifest capture;
>   - approved manifest placement, which stays **BLOCKED** by OD-4;
>   - the Futures snapshot, **blocked** until the owner decides its scope and the `.env` handling;
>   - failed-volume quarantine;
>   - drill 0 (the PV-6 checkpoint) and drills 1 to 3.
> - **Reviewed and remediated.** An independent safety review found three BLOCKERS (fail-open errors, undefined A4 inputs, an unenforced pre-start gate) and one MAJOR (no post-STOP handling). All four are resolved in the templates. The evidence is 68 mock-tested scenarios in Windows PowerShell 5.1, with no Docker; **nothing is host-verified**.
> - **Closure.** The template blockers of section 31.8 are cleared. The owner's template review and PV acceptance remain, so **OD-7 stays OPEN**. PV-6 stays **PARTIAL**.
> - **Unchanged.** **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; no operational Equity database may be created.

> **Note, 2026-12-06 (OD-7 owner acceptance).** The bullets and notes above are not rewritten.
>
> - **Decisions.** The owner approved a limited OD-7 acceptance package ([section 33](#33-od-7-owner-acceptance-documentation-level-closure-with-limitations-2026-12-06)):
>   - the P1 to S3 host command templates, accepted as **documentation-ready only**;
>   - PV-1 to PV-5 and PV-7 to PV-10, accepted **only within** their focused disposable or host-only test scopes;
>   - PV-6 kept **PARTIAL**, with a mandatory positive plain `verify` (drill 0) at the first authorized drill, and a STOP on failure;
>   - no Docker or PARADOX runtime acceptance inferred.
> - **OD-7: CLOSED WITH DOCUMENTED LIMITATIONS**, at documentation level only. It authorizes nothing. Runbook section 10.1 prerequisite 3, the runtime refusal of writes by E1, is carried as a mandatory, STOP-gated obligation of D05-X and D1.
> - **Unchanged.** OD-4, OD-9, the volume naming policy, retention and the host-specific first-use decisions stay **OPEN**. **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; D05-01 to D05-18 stay **PLANNED**; no operational Equity database may be created.

> **Note, 2026-12-06 (OD-4 and OD-9 policy approval).** The bullets and notes above are not rewritten.
>
> - **Decisions.** The owner approved the OD-4 and OD-9 **policies** ([section 34](#34-od-4-and-od-9-policy-approval-2026-12-06)). Both are **POLICY APPROVED, HOST DETAILS PENDING**; neither is operationally closed.
>   - **OD-4:** a dedicated, protected manifest directory; the independently approved A4 SHA-256 as the trust anchor, verified before every authorized use; no unapproved replacement; no signing service for V1.
>   - **OD-9:** protected per-run A1 to A7 evidence directories with SHA-256 inventories; one verified, encrypted off-host copy; retention for the lifetime of the image, its backups and successors, plus 12 months; no automatic deletion of unresolved evidence.
> - **Pending.** The manifest path, the anchor location and the actual A4 hashes, plus the evidence root, the off-host destination, the transfer method and the access controls.
> - **Unchanged.** OD-7 stays **CLOSED WITH DOCUMENTED LIMITATIONS**; PV-6 stays **PARTIAL**; **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; D05-01 to D05-18 stay **PLANNED**.

> **Note, 2026-12-06 (OD-9 off-host destination, conditional).** The bullets and notes above are not rewritten. This note supersedes "the off-host destination" in the "Pending" bullet of the note above, for the choice of service only.
>
> - **Decision.** The owner approved **personal Microsoft OneDrive** as the **conditional** off-host destination for **encrypted A1 to A7 evidence archives only** ([section 35](#35-od-9-off-host-destination-conditional-onedrive-selection-2026-12-06)).
> - **Conditions.** Operational acceptance needs all seven conditions of [section 35.4](#354-conditions-for-operational-acceptance); **none is met**:
>   - the exact archive destination;
>   - an evidence-size and capacity assessment;
>   - client-side encryption and recovery-key custody;
>   - unique, versioned archives without routine overwrite;
>   - retention meeting the approved OD-9 policy;
>   - verified archive integrity and restoration;
>   - restricted access controls.
> - **Synchronization is not retention.** OneDrive synchronization or recycle-bin recovery alone does not prove long-term backup retention.
> - **Out of scope.** Database backups.
> - **Unchanged.** OD-4 stays **POLICY APPROVED, HOST DETAILS PENDING**. OD-9 stays **POLICY APPROVED, HOST DETAILS PENDING**, with its off-host destination now conditionally selected; it is **not operationally closed**. OD-7 stays **CLOSED WITH DOCUMENTED LIMITATIONS**; PV-6 stays **PARTIAL**; **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; D05-01 to D05-18 stay **PLANNED**.

> **Note, 2026-12-06 (OD-4 and OD-9 conditional host-path selection).** The bullets and notes above are not rewritten. This note supersedes the OD-4 and OD-9 statuses of the two notes above.
>
> - **Decisions.** The owner approved **conditional** host-path selections ([section 36](#36-od-4-and-od-9-conditional-host-path-selection-2026-12-06)):
>   - **OD-4 manifest folder:** `C:\ProgramData\Northstar-Equity\approved-manifest`;
>   - **OD-9 local evidence root:** `C:\Northstar-Equity-Evidence`;
>   - **OD-9 off-host archives:** the folder `Northstar-Equity-OD9-Archives` under the configured personal OneDrive root on PARADOX. This is a folder name, not an absolute path;
>   - **A4 trust anchor:** the authoritative A4 SHA-256 values come from a separately owner-controlled approval record, protected independently of PARADOX's manifest placement. A local `a4-anchor` directory may hold a protected runtime copy, but never becomes the source of truth.
> - **Selection, not verification.** Each path is an **APPROVED CONDITIONAL PATH SELECTION**. None is an **OPERATIONALLY VERIFIED HOST CONFIGURATION**:
>   - the directories do not exist;
>   - the Futures locations are not authoritatively confirmed;
>   - isolation, reparse and overlap checks, and the ACLs, are not verified;
>   - the A4 hashes do not exist;
>   - the OneDrive conditions of section 35.4 are unverified;
>   - BitLocker protection is **UNKNOWN** ([section 36.4](#364-mandatory-conditions)).
> - **Status.** **OD-4:** POLICY APPROVED; CONDITIONAL PATH SELECTED; OPERATIONAL VERIFICATION PENDING. **OD-9:** POLICY APPROVED; CONDITIONAL LOCAL AND OFF-HOST PATHS SELECTED; OPERATIONAL VERIFICATION PENDING. Neither is operationally closed.
> - **Unchanged.** OD-7 stays **CLOSED WITH DOCUMENTED LIMITATIONS**; PV-6 stays **PARTIAL**; **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; D05-01 to D05-18 stay **PLANNED**.

> **Note, 2026-12-07 (D05-R executable-review preparation, D05-R-P1).** The bullets and notes above are not rewritten.
>
> - **Prepared, not decided.** Section 37 prepares the owner's executable review of D05-R ([section 37](#37-d05-r-executable-review-preparation-d05-r-p1-2026-12-07)):
>   - a reparse-safe path gate and exact ACL checks;
>   - the A1 and A4 record fields;
>   - a host-directory preparation template and an OD-9 archive template;
>   - an assessment of runbook section 24's ten criteria;
>   - a consolidated decision package.
> - **Templates.** All template changes are **TEMPLATE — NOT EXECUTED**, mock-tested only (90 of 90), **not owner-reviewed** and **not host-verified**. Failure routes 18 and 19 now have a documented mechanism (runbook section 27.5.4), not owner-accepted.
> - **Not ready.** Criterion 6 is **NOT MET**, with a staged resolution **PROPOSED**; criteria 2, 5, 7, 8, 9 and 10 are **PARTIAL**. No owner decision is recorded, and nothing is authorized.
> - **Unchanged.** OD-4 and OD-9 stay **POLICY APPROVED; CONDITIONAL PATH(S) SELECTED; OPERATIONAL VERIFICATION PENDING**. OD-7 stays **CLOSED WITH DOCUMENTED LIMITATIONS** and is not reopened. PV-6 stays **PARTIAL**; **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; D05-01 to D05-18 stay **PLANNED**.

> **Note, 2026-12-09 (criterion 2: historical CI logs recovered).** The bullets and notes above are not rewritten.
>
> - **Recovered.** The owner downloaded the historical job logs of T1's two CI runs, 46502587945 and 46518108250. Their reconciliation is recorded in [section 37.4](#374-criterion-2-recovered-historical-ci-evidence-2026-12-09).
> - **Directly verified:** the tested API commits; the three dependency checkout SHAs; the Linux runner; the Ruff and format results; both pytest summaries (1,506 passed, 140 skipped); the verifier module's progress; a file-level skip inventory.
> - **Corroborated:** `f03`, `f05`, `r03` and `r06` pass, through module-level progress.
> - **Not established:** the identity and reason of each of the 140 skips; the internal branch `r03` took.
> - **Status.** Criterion 2 stays **PARTIAL**: whether the file-level skip inventory satisfies "the skip list" is the **owner's determination**. No owner decision is recorded; every other status is unchanged.

> **Note, 2026-12-09 (D05-R owner criteria determinations).** The bullets and notes above are not rewritten.
>
> - **Decisions.** The owner made determinations on runbook section 24, criteria 2 and 4 to 10 ([section 38](#38-d05-r-owner-criteria-determinations-2026-12-09)):
>   - **criterion 2:** approved, with a documented limitation;
>   - **criterion 4:** approved;
>   - **criteria 5 and 6:** staged interpretations approved;
>   - **criterion 7:** approved at documentation level;
>   - **criterion 8:** a staged mandatory-gate approach approved, with an explicit P0 mapping for E9, E16 and E17;
>   - **criterion 9:** approved at design level;
>   - **criterion 10:** documentation readiness approved.
> - **Still pending.** Criterion 6's preparation controls are pending verification, and **D05-R executable approval is PENDING**.
> - **Unchanged.** No host preparation, D05-X, D1 or V1 is authorized. OD-7 stays **CLOSED WITH DOCUMENTED LIMITATIONS**. OD-4 and OD-9 keep their conditional paths, with operational verification pending. PV-6 stays **PARTIAL**; **EI7E-D05 is not satisfied**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**.

> **Note, 2026-12-12 (C1-5 A4 custody model revision).** The bullets and notes above are not rewritten.
>
> - **Superseded.** The earlier custody **location** of the authoritative A4 record, the development machine, is superseded. PARADOX is the operational machine ([section 39](#39-c1-5-a4-custody-model-revision-for-paradox-operations-2026-12-12)).
> - **Preserved.** The independent-approval **security requirement** stands. The authoritative A4 record must be owner-controlled and independently protected **off-host**. A PARADOX runtime copy is never authoritative, and deployment scripts must not be able to write the record.
> - **Not authorized.** OneDrive is **not** authorized for A4 custody; the OD-9 approval stays limited to encrypted A1 to A7 archives.
> - **Still pending.** C1-5 stays **OPEN**: every location, access model and procedure is **PENDING** ([section 39.7](#397-remaining-c1-5-requirements)). Criterion 6's staged interpretation stays approved, but its preparation controls are **not yet satisfied**; it is **not met**.
> - **Unchanged.** OD-7 stays **CLOSED WITH DOCUMENTED LIMITATIONS**. OD-4 and OD-9 keep their conditional paths, with operational verification pending. D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; **EI7E-D05 is not satisfied**.

> **Note, 2026-12-12, later (C1-5 custody destination and signed approval).** The bullets and notes above are not rewritten.
>
> - **Approved, conditionally.** The owner's personal OneDrive **Personal Vault** on PARADOX is the conditionally selected off-host destination for the authoritative A4 record ([section 40](#40-c1-5-a4-custody-destination-conditional-personal-vault-selection-and-signed-approval-requirement-2026-12-12)). A4 approvals must be **signed** and owner-controlled, and independently protected recovery is mandatory.
> - **Not approved.** The signing algorithm and tooling, key custody and recovery, the verifier architecture, the record format and retention procedure, the local runtime location, and any execution. They are recommended in the [C1-5 Signed A4 Custody Implementation and Acceptance Package](Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md), which is **PROPOSED**.
> - **Not sufficient.** The Personal Vault alone does not satisfy C1-5. The OD-9 archive scope is unchanged.
> - **Unchanged.** C1-5 stays **OPEN**. Criterion 6 is **not met**. OD-7 stays **CLOSED WITH DOCUMENTED LIMITATIONS**; OD-4 and OD-9 stay conditional; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; **EI7E-D05 is not satisfied**.

> **Note, 2026-12-12, later still (C1-5 design direction; A4-V1 mock verifier).** The bullets and notes above are not rewritten.
>
> - **Design direction approved** ([section 41](#41-c1-5-design-direction-approval-and-a4-v1-mock-verifier-slice-2026-12-12)):
>   - hardware-backed SSHSIG, `ed25519-sk` preferred, with a validated `ecdsa-sk` fallback;
>   - two independently enrolled hardware keys;
>   - owner-controlled Personal Vault custody (still conditional);
>   - RT-1 verification before every authorized manifest use, with an independently authenticated current-approval reference;
>   - separate encrypted offline recovery;
>   - mock verification before host acceptance.
>
>   RT-1's delayed revocation is **explicitly accepted**.
> - **Still open.** The detailed A4-P decisions other than A4-P6 stay open. Procurement, enrollment, real signing and every PARADOX operation are **not authorized**.
> - **A4-V1.** An isolated, synthetic-only verifier and its mock tests were built in northstar-docs ([A4-V1 verifier](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md)): 90 of 90 tests pass on the engineering machine. In production mode it ends at most **NOT_AUTHORIZED**. It is not integrated into any runbook template.
> - **Unchanged.** C1-5: design direction **APPROVED**, implementation acceptance **PENDING**. Criterion 6 is **NOT MET**. OD-7 stays **CLOSED WITH DOCUMENTED LIMITATIONS**; OD-4 and OD-9 stay conditional; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**; **EI7E-D05 is not satisfied**.

> **Note, 2026-12-13 (A4-V2A trust authority and test-only preflight).** The bullets and notes above are not rewritten.
>
> - **Built.** An authority-resolver boundary and a test-only preflight were added beside the unchanged A4-V1 verifier ([section 42](#42-a4-v2a-trust-authority-boundary-and-test-only-preflight-2026-12-13)): 120 of 120 synthetic tests pass. Production preflight always returns **NOT_AUTHORIZED**.
> - **Proposed, not decided.** The A4-P4 V1 baseline and the A4-P11 production boundary. One contract conflict, key-revocation recovery, needs an owner decision.
> - **Unchanged.** Every status listed in the note above.

> **Note, 2026-12-13, later (P4-1 approved).** The bullets and notes above are not rewritten.
>
> - **Approved.** P4-1, epoch-aware A4 key revocation and recovery, under eight rules ([section 43](#43-p4-1-approved-epoch-aware-a4-key-revocation-and-recovery-2026-12-13)).
> - **Still pending.** The rest of A4-P4, and A4-P11.
> - **Not yet implemented.** The verifier keeps its strict fail-closed behaviour until replacement code is tested.
> - **Unchanged.** Criterion 6 is **NOT MET**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**.

> **Note, 2026-12-13, later still (A4-V2B-1: P4-1 implemented synthetically).** The bullets and notes above are not rewritten.
>
> - **Implemented, synthetically.** P4-1's eight rules are implemented and tested synthetically in the A4 verifier and preflight ([section 44](#44-a4-v2b-1-synthetic-implementation-of-p4-1-epoch-aware-revocation-and-recovery-2026-12-13)): 150 of 150 synthetic tests pass.
> - **Still pending.** The contract extensions are **PROPOSED**, part of A4-P4's remaining decisions; A4-P11 is **PENDING**.
> - **Unchanged.** Production trust is not established; physical hardware is not verified; criterion 6 is **NOT MET**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, D1 and V1 stay **NOT AUTHORIZED**; **EI7E-D05 is not satisfied**.

> **Note, 2026-12-13, latest (IC-16 and IC-17 approved; A4-V2B-2 runbook integration).** The bullets and notes above are not rewritten.
>
> - **Approved.** IC-16 (compromise recovery opens a new epoch) and IC-17 (every epoch change requires re-approval), on 2026-12-13 ([section 45](#45-ic-16-and-ic-17-approved-a4-v2b-2-fail-closed-runbook-integration-2026-12-13)).
> - **Integrated, fail-closed.** The D05 runbook now asks the production A4 preflight at run start and before every manifest use, and every A4 procedure STOPs while the production authority is unavailable, before any run folder or Docker call: 179 of 179 synthetic tests pass.
> - **Still pending.** The rest of A4-P4; A4-P11; C1-5 implementation acceptance.
> - **Unchanged.** Every other status in the note above.

> **Note, 2026-12-20 (A4-P4 and A4-P11 design directions; A4-V3A).** The bullets and notes above are not rewritten.
>
> - **Approved, conditionally.** The design directions of A4-P4 (the merged versioned contract as the proposed V1 baseline, subject to IC-by-IC reconciliation) and A4-P11 (an independently authenticated, owner-signed authority statement), on 2026-12-20 ([section 46](#46-a4-p4-and-a4-p11-design-directions-conditionally-approved-a4-v3a-signed-authority-verification-2026-12-20)).
> - **Implemented, synthetically.** The authority statement is verified against a TEST-ONLY trust anchor in a new, separate module: 224 of 224 synthetic tests pass. The verifier, the preflight and the runbook are unchanged.
> - **Not established.** Production authority; every A4 procedure still STOPs. Host evidence is **PENDING**; execution is **NOT AUTHORIZED**.
> - **Still pending.** IC-1 to IC-15 and IC-18 to IC-22; P4-2; the A4-V3A implementation choices AS-1 to AS-12; C1-5 implementation acceptance.

> **Note, 2026-12-22 (PARADOX two-account direction; host-preparation package).** The bullets and notes above are not rewritten.
>
> - **Approved, conditionally.** A two-account architectural direction for PARADOX: `PARADOX\dhrub` as the owner account, and a proposed standard `PARADOX\northstar-runner` deployment account, on 2026-12-22 ([section 47](#47-paradox-two-account-architecture-conditionally-approved-host-preparation-package-2026-12-22)).
> - **Not created or authorized.** The runner account does not exist. No account, credential, Docker, task, directory, ACL, trust-anchor or production-authority change is authorized; H1 to H6 are **NOT AUTHORIZED**.
> - **Approved later the same day, as methodology only.** H2 tests a separate runner-owned Docker environment sequentially. `dhrub`'s Docker Desktop is stopped only inside a separately authorized maintenance window, and `dhrub`'s installation is preserved. Concurrency is not required. No stop, installation or H1 or H2 execution is authorized.
> - **Proposed.** A host-preparation package: paths and entry sets, Docker compatibility (unverified), trust-anchor and high-water protection, and 41 planned acceptance checks.
> - **Unchanged.** Criterion 6 is **NOT MET**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, D1 and V1 stay **NOT AUTHORIZED**; **EI7E-D05 is not satisfied**.

> **Note, 2026-12-23 (single-account V1 host model).** The bullets and notes above are not rewritten.
>
> - **Approved.** Northstar V1 on PARADOX runs under one Windows account, `PARADOX\dhrub`, with its existing Docker Desktop. `PARADOX\northstar-runner` is not created, and no second Docker Desktop is installed ([section 48](#48-single-account-v1-host-model-on-paradox-two-account-direction-superseded-for-v1-2026-12-23)).
> - **Superseded for V1.** The two-account direction and the sequential H2 methodology of section 47, preserved as history. The package's H1 and H2 procedures are **SUPERSEDED — NOT APPLICABLE**; none of their checks was executed or passed.
> - **Not relaxed.** The single account removes the owner-versus-runtime Windows boundary. NTFS ACLs are not treated as one. The rollback-resistant high-water and the production trust anchor are **BLOCKED** until a new owner decision.
> - **Futures Docker.** No longer a mandatory preservation constraint; **no destructive operation is authorized**. A scheduler is intended later; none is selected.
> - **Unchanged.** Criterion 6 is **NOT MET**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, D1 and V1 stay **NOT AUTHORIZED**; **EI7E-D05 is not satisfied**; production authority is **NOT ESTABLISHED**.

> **Note, 2026-12-23 (A4-P11 single-account production authority package).** The bullets and notes above are not rewritten.
>
> - **Proposed, not decided.** A decision package for the A4-P11 production authority under the single-account model: private GitHub authority publication, a signed trust-anchor chain, and high-water and recovery rules ([section 49](#49-a4-p11-single-account-production-authority-decision-package-proposed-2026-12-23)). Every item is **PROPOSED — OWNER DECISION PENDING**.
> - **Not provisioned or changed.** No repository, path, credential or key; no PowerShell code. The GitHub credential inventory on PARADOX is **UNKNOWN**, and is a blocker until shown.
> - **Unchanged.** RT-1, P4-1, IC-16 and IC-17. Criterion 6 is **NOT MET**; D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**; D05-X, D1 and V1 stay **NOT AUTHORIZED**; **EI7E-D05 is not satisfied**; production authority is **NOT ESTABLISHED**.

**Source of the decisions.** The owner's EI-7B instruction of 2026-11-15, which reproduces the approved directions. The owner's working document, `Northstar_EI7B_Governance_Decision_Register_OWNER_APPROVED_2026-11-15.md`, was not available in this repository or on the engineering machine when this record was prepared. The decisions below are recorded from the instruction text; nothing is added to them.

## 1. Purpose and identifiers

This register is the authoritative record of the owner's EI-7 decisions. It changes no earlier register: the EI-3, EI-4 and EI-5 registers keep their decisions, and the EI-6A, EI-6B and EI-6C acceptances are unchanged.

| Identifier | Meaning |
| --- | --- |
| R-1 to R-12 | The approved EI-7 architectural directions of section 4. Outside this register they are cited as **EI-7 R-1** to **EI-7 R-12**, so that they are not confused with the EI-4C contract points R-1 and R-2 settled by [ADR-025](../adr/ADR-025-Equity-Intraday-V1-Versioned-Evaluation-and-History-Compatibility.md) |
| EI7-CF1 to EI7-CF7 | Contract-finalization decisions, pending (section 8). EI7-CF1, EI7-CF2 and EI7-CF4 approved 2026-11-20 (section 13) |
| EI7-P1 to EI7-P8 | Owner-approved refinements of EI7-CF1, EI7-CF2 and EI7-CF4, 2026-11-21 ([section 13.5](#135-refinements-ei7-p1-to-ei7-p8)). Cited with the `EI7-` prefix so that they are not confused with EI6C-P1 to EI6C-P12 |
| EI7-EC1 | Owner-approved SYNTHETIC evidence-class enforcement, 2026-11-21 ([section 13.6](#136-ei7-ec1-synthetic-evidence-class-enforcement)) |
| EI7-FC1 to EI7-FC6 | The owner's six final confirmations of 2026-11-21, labelled C1 to C6 in the owner's instruction ([section 13.12](#1312-final-owner-confirmations-ei7-fc1-to-ei7-fc6-2026-11-21)). Cited with the `EI7-FC` prefix so that they are not confused with the EI-6B carried-forward limitations C1 to C10 or the EI-5 conflicts C-1 and C-2 |
| EI7-N01 to EI7-N24 | Planned acceptance scenarios (section 10; design section 16) |
| EI-7C to EI-7H | Proposed engineering slices (design section 18) |
| EI7-CF3-A to EI7-CF3-H; EI7-CF5-A to EI7-CF5-H | The parts of the approved EI7-CF3 and EI7-CF5 contracts, 2026-11-28 ([sections 14.2](#142-ei7-cf3-approved-private-access-contract) and [14.3](#143-ei7-cf5-approved-equity-runtime-and-database-contract)); labelled CF3-A to CF3-H and CF5-A to CF5-H in the owner's instruction |
| EI7-SI1, EI7-SI2 | The owner's storage-integrity decisions of 2026-11-28, labelled SI-1 and SI-2 in the owner's instruction ([sections 14.4](#144-ei7-si1-approved-storage-engine-integrity-classification) and [14.5](#145-ei7-si2-approved-integrity-check-coverage)). Cited with the `EI7-` prefix, as EI7-P and EI7-FC are |
| SI-A, SI-B | The two implementation slices of EI7-SI1: SI-A in northstar-application, SI-B in northstar-infrastructure ([section 14.6](#146-implementation-order-and-gates)). Each needs a separate owner authorization |
| EI7E-D01 to EI7E-D07B | The owner's EI-7E technical-closure decisions of 2026-11-28, labelled D-01 to D-07 (with D-07A and D-07B) in the owner's instruction ([section 15](#15-ei-7e-technical-closure-decisions-d-01-to-d-07-2026-11-28)). Cited with the `EI7E-` prefix so that they are not confused with other `D` identifiers |
| EI-7E G, P1, P2, E1, D1, V1 | The EI-7E slices that follow from EI7E-D01 to EI7E-D07B: governance documentation, the Application probe port, the Infrastructure probe adapter, the dedicated API, the India deployment change and deployment verification ([section 15.9](#159-dependency-and-authorization-gates)). Each needs a separate authorization. Cited with the `EI-7E` slice name so that P1 is not confused with EI7-P1 |

| Status | Meaning |
| --- | --- |
| **APPROVED — 2026-11-15** | An owner-approved architectural direction |
| **APPROVED — 2026-11-20** | An owner-approved technical contract (EI7-CF1, EI7-CF2, EI7-CF4) |
| **APPROVED — 2026-11-21** | An owner-approved refinement or final confirmation of an approved contract (EI7-P1 to EI7-P8, EI7-EC1, EI7-FC1 to EI7-FC4, EI7-FC6) |
| **ACCEPTED — 2026-11-21** | The owner's acceptance of a stated fact about this record's sources (EI7-FC5) |
| **APPROVED — 2026-11-28** | An owner-approved technical contract (EI7-CF3, EI7-CF5, EI7-SI1, EI7-SI2) |
| **APPROVED — 2026-11-28** (technical closure) | An owner-approved EI-7E technical-closure decision (EI7E-D01 to EI7E-D07B; section 15). A governance contract only; it authorizes no implementation or deployment |
| **TECHNICAL CLOSURE** | An implementation detail the 2026-11-28 approvals leave to the named slice, which must settle it within the approved contract without a new architectural choice ([section 14.7](#147-technical-closure-items)) |
| **PENDING TECHNICAL DETAIL** | A detail the approvals explicitly left open, to be settled before the named slice ([section 13.10](#1310-pending-technical-details-and-outstanding-decisions)) |
| **ACCEPTED** (earlier) | An earlier owner decision or accepted milestone, unchanged by EI-7 |
| **PROPOSED — PENDING OWNER APPROVAL** | An engineering recommendation for a technical contract |
| **OPEN** | An unresolved point with no recommendation yet |
| **PLANNED — NOT TESTED** | An acceptance scenario with no evidence |
| **NOT AUTHORIZED** | An implementation or capability nobody may build or enable yet |

> **Note, 2026-11-29.** Identifiers and a status added by the EI-7F F0 CF6 governance closure ([section 16](#16-approved-ei7-cf6-and-ei-7f-decisions-2026-11-29)). The tables above are unchanged.

| Identifier | Meaning |
| --- | --- |
| EI7-CF6-1 to EI7-CF6-12 | The parts of the approved EI7-CF6 contract, 2026-11-29 (sections 16.2 to 16.13); labelled CF6-1 to CF6-12 in the owner's instruction |
| EI7F-D13 to EI7F-D15 | The owner's EI-7F planning decisions of 2026-11-29 (sections 16.14 to 16.16); labelled D-13 to D-15 in the owner's instruction. Cited with the `EI7F-` prefix so that they are not confused with EI7E-D01 to EI7E-D07B or other `D` identifiers |
| EI-7F F0 to F4; T1 | The EI-7F slices of [section 16.18](#1618-ei-7f-implementation-sequence-and-authorization-gates): governance closure, transport foundation, shell and sessions, recommendation detail, research, and the tests-only persisted `REJECTED` fixture. Always cited with "EI-7F" (or as T1), so that F1 to F4 are not confused with the EI-6C follow-ups F1 to F10 |

| Status | Meaning |
| --- | --- |
| **APPROVED — 2026-11-29** | An owner-approved EI-7F governance decision (EI7-CF6 as amended by EI7-CF6-1 to EI7-CF6-12; EI7F-D13 to EI7F-D15). It authorizes no implementation or deployment |

> **Note, 2026-11-29.** Identifiers and a status added by the EI-7G G0 CF7 governance closure ([section 17](#17-approved-ei7-cf7-synthetic-operator-decisions-2026-11-29)). The tables above are unchanged.

| Identifier | Meaning |
| --- | --- |
| EI7-CF7-1 to EI7-CF7-10 | The parts of the approved EI7-CF7 contract, 2026-11-29 (sections 17.2 to 17.11); labelled CF7-Q1 to CF7-Q10 in the owner's instruction |
| EI-7G G0, G1, G2; EI-7H H1, H2 | The slices of [section 17.12](#1712-implementation-sequence-and-authorization-gates): CF7 governance closure, the synthetic listing-eligibility source, the synthetic journey operator, local integrated acceptance, and the acceptance record and handoff. Always cited with their milestone prefix, so that EI-7G G0 to G2 are not confused with the EI-7E slice G |

| Status | Meaning |
| --- | --- |
| **APPROVED — 2026-11-29** (CF7) | An owner-approved EI-7G governance decision (EI7-CF7 as amended by EI7-CF7-1 to EI7-CF7-10). It authorizes no implementation, provisioning or deployment |

## 2. Objective and V1 boundaries

**Objective, as stated by the owner (EI-7A instruction, 2026-11-15).** A complete synthetic Equity Intraday V1 product experience in which the single owner can discover research results for an eligible instrument; understand why a candidate was or was not produced; inspect an authoritative recorded recommendation with its entry, stop, target, risk and validity; see its issuance identity and provenance; follow its lifecycle; inspect its final or unresolved outcome; review its evidence; tell synthetic modeled outcomes apart from actual trades; and repeat the same demonstration after a restart without inventing or duplicating history.

**V1 boundaries, as approved:**

| Boundary | Source |
| --- | --- |
| Private, read-only API and Web; no HTTP-triggered generation, issuance, declaration or monitoring | R-1 |
| SYNTHETIC evidence only, with explicit refusal of any other class | R-10; EI0-D14 (synthetic model) |
| MODELED issuance only; LONG only; issued recommendations are non-actionable | EI5-D1; EI0-D3; ADR-024 |
| Single host; one authoritative Equity SQLite file, separate from Futures | R-7; ADR-024 section 14 |
| Private by deployment, not by in-app authentication | R-5; ADR-022 DQ9 |
| Modeled outcomes only; no EI-8 metrics | R-9 |

EI-8 historical evaluation follows EI-7 and is not part of it.

## 3. EI-7A reconnaissance findings

The EI-7A read-only reconnaissance (2026-11-15) read every repository at these commits, all on `develop` with clean working trees: northstar-core `29bd34a`, northstar-application `617b538`, northstar-infrastructure `9d9c960`, northstar-api `7ad37f5`, northstar-web `5aeb94c`, northstar-docs `ac3a804`. The same commits were confirmed again on 2026-11-16 before this record was written.

| # | Finding | Evidence |
| --- | --- | --- |
| A-1 | No EI-7 specification, design, ADR or decision existed. EI-7 was defined only as "Private read-only API and web" in the draft specification | Specification section 12.1; EI-5 Decision Register section 23.6 |
| A-2 | One recommendation can be read correctly: `EquityRecommendationLifecycleReader.load_lifecycle(issuance_id)` returns the re-derived issuance and its verified, Core-replayed lifecycle from one SQLite read transaction | `ports/equity_recommendation_lifecycle_reader.py:22`; `SQLiteEquityRecommendationLifecycleStore.load_lifecycle` |
| A-3 | Discovery is narrow: no list-all, no pagination, no query by strategy or date range. The only multi-issuance read is `session_view` / `session_view_at` per exchange and date, which shows an issuance only once a later completeness declaration covers it | `ports/equity_recommendation_issuance.py:239-262`; Infrastructure `test_ms32_the_three_scope_modes_against_the_persisted_authority` |
| A-4 | No composition root composes any equity use case outside tests. Infrastructure architecture tests forbid constructing the issuance and lifecycle adapters inside Infrastructure | `test_sqlite_equity_recommendation_issuance.py:1302`; `test_sqlite_equity_recommendation_lifecycle.py:1686`; ADR-023 line 48 |
| A-5 | The issuance and lifecycle adapters open `mode=rw` and run their schema initializer, `CREATE … IF NOT EXISTS` and a commit, on every call, reads included. Only the EI-6C catalog is read-only by construction | `sqlite_equity_recommendation_issuance.py:376-396`; `sqlite_equity_recommendation_lifecycle.py:297-318` |
| A-6 | The API has five endpoints, none for equity, and no in-app authentication. It binds `0.0.0.0:8000`, leaves the interactive API docs on, and writes the Futures schema at startup. Futures privacy is enforced by Caddy basic auth, a loopback port, an SSH tunnel and an exact-path GET allow-list | `northstar_api/__init__.py:12`; `runtime.py:264-287`; Futures deployment runbook sections 1 and 8 |
| A-7 | The Web has no router, no equity recommendation screen and no synthetic or MODELED label. Its Futures loading, card and test patterns are reusable | `src/App.tsx:697-743`; `src/futures/` |
| A-8 | A synthetic journey cannot run outside tests: `EquitySyntheticListingEligibilitySource` has no non-test implementation, and every write step needs an explicit caller that does not exist | Application `ports/equity_recommendation_references.py:509`; test doubles only |
| A-9 | The accepted production references cannot carry real data: the NSE session catalog ends at 2026-10-19 and the production listing-applicability source always answers UNKNOWN | `nse_accepted_equity_session_evidence.py:488-490`; `nse_equity_research_window_reference.py:133-146` |
| A-10 | No stored time of recording exists for lifecycle events, and monitoring runs are not stored (EI6C-P12) | `sqlite_equity_recommendation_lifecycle_schema.py`; EI-5 Decision Register section 22.5 |

## 4. Approved decisions

| ID | Decision | Status |
| --- | --- | --- |
| R-1 | EI-7 scope: private, read-only inspection | **APPROVED — 2026-11-15** |
| R-2 | Application-owned query architecture | **APPROVED — 2026-11-15** |
| R-3 | Bounded recommendation discovery | **APPROVED — 2026-11-15** |
| R-4 | Strict SQLite read-only boundary | **APPROVED — 2026-11-15** |
| R-5 | Private access boundary | **APPROVED — 2026-11-15** |
| R-6 | Verified recommendation details | **APPROVED — 2026-11-15** |
| R-7 | Equity and Futures database separation | **APPROVED — 2026-11-15** |
| R-8 | Web deep linking | **APPROVED — 2026-11-15** |
| R-9 | Modeled outcome display | **APPROVED — 2026-11-15** |
| R-10 | Evidence class | **APPROVED — 2026-11-15** |
| R-11 | Time representation | **APPROVED — 2026-11-15** |
| R-12 | Research visibility | **APPROVED — 2026-11-15** |

### 4.1 R-1: EI-7 scope

**APPROVED — 2026-11-15.**

- **Approved:** a private, read-only API and Web recommendation-inspection experience. No HTTP request generates, issues, declares or monitors anything. A synthetic operator CLI is governed separately.
- **Not authorized:** the operator CLI's implementation; any scheduler; any new issuance or trading authority.
- **Options considered:** (a) read-only API and Web only; (b) the same plus the synthetic journey CLI in one milestone.
- **Rationale:** EI-6C may write lifecycle events through the EI-6B recorder, so it is not a query; keeping every write behind a separately governed, explicitly invoked operation keeps HTTP free of write authority.
- **Accepted tradeoff:** until the operator CLI is separately authorized, a demonstration database can be produced only by test code (EI7-N22 is conditional).

### 4.2 R-2: Application-owned query architecture

**APPROVED — 2026-11-15.**

- **Approved:** immutable, Application-owned read and query view models; thin API controllers; the existing authoritative reader ports; no direct Infrastructure manipulation in HTTP controllers; no writer, recorder, issuer, monitor or clock dependency in any read use case.
- **Still open:** exact types, signatures and response contracts (EI7-CF2, EI7-CF4).
- **Options considered:** (A) thin API handlers calling the ports directly; (B) Application-owned query use cases with thin handlers.
- **Rationale:** option B keeps the joining of issuance, generation record and lifecycle, the outcome-class mapping and the error classification in the Application, next to the domain; it is testable without HTTP; and it matches the draft specification's integration pattern, "an API read model over persisted state".
- **Accepted tradeoff:** more Application code before the first endpoint.

### 4.3 R-3: Recommendation discovery

**APPROVED — 2026-11-15.**

- **Approved:** the existing declaration-aware session view; an additional, bounded read of recorded issuances for one exchange and one trading date; the declaration and completeness semantics kept; no global list-all and no unrestricted date-range browsing.
- **Still open:** the numeric result limit; the deterministic ordering; overflow handling; the continuation or pagination policy; the watermark semantics; how complete and incomplete sessions are labelled (EI7-CF1).
- **Constraint:** the EI-6C catalog limit of 300 snapshots is not automatically reused as the issuance-discovery limit.
- **Options considered:** (a) declared session view only; (b) (a) plus a bounded per-session recorded read; (c) a paginated date-range read.
- **Rationale:** the declared view alone hides every new issuance until a later declaration covers it; a bounded per-session read uses the existing `equity_recommendation_issuances_by_session (exchange_code, trading_date)` index and is not a list-all.
- **Accepted tradeoff:** browsing across dates is not possible; a session must be chosen. EI6C-P7's "no new EI-6A list-all interface" stays in force for EI-6C monitoring discovery; the bounded read is a separately governed read surface, not given to the monitor.

### 4.4 R-4: Strict SQLite read-only boundary

**APPROVED — 2026-11-15.**

- **Approved:** additive read-only reader paths; `mode=ro` and `PRAGMA query_only = ON` where compatible with the existing adapters; no schema DDL or initialization during equity GET processing; the existing EI-6A and EI-6B write authorities unchanged.
- **Not authorized by this record:** the implementation.
- **Options considered:** (a) accept the existing read-write readers; (b) add read-only readers.
- **Rationale:** the existing readers execute DDL and commit on every call (finding A-5), so a GET is not read-only by construction. The EI-6C catalog is the accepted precedent for `mode=ro` with confirmed `query_only`.
- **Accepted tradeoff:** a `mode=ro` reader cannot recover a hot rollback journal (EI-6C L8); it reports unavailability until a read-write connection does.

### 4.5 R-5: Private access boundary

**APPROVED — 2026-11-15.**

- **Approved architectural direction:** Caddy basic authentication; a loopback or internal network restriction; an SSH tunnel; a restricted endpoint allow-list; a safe API bind configuration; publicly accessible interactive API documentation disabled; no new in-app token system for synthetic personal-use V1.
- **Recorded explicitly:** **deployment privacy is a condition, not intrinsic application authentication.** The API is private only when deployed behind this boundary; the single intended user does not make it private (ADR-022 DQ9 records the absence of an identity layer as a limitation, not a protection).
- **Not authorized by this record:** any Caddy change, runtime bind change or deployment action.
- **Still open:** the exact environment and route-enforcement contracts (EI7-CF3).
- **Options considered:** (a) reuse the Futures deployment boundary; (b) add an in-app token.
- **Rationale:** (a) is the boundary already used, documented and pinned by a test for Futures (`test_india8e_indian_deployment.py:440`).
- **Accepted tradeoff:** an API process run outside that boundary is unprotected; deployment must be refused unless the CF3 conditions hold.

> **Note, 2026-11-28.** The CF3 conditions are approved: [section 14.2](#142-ei7-cf3-approved-private-access-contract). This direction is unchanged; no Caddy, bind or deployment change is authorized by that approval.

### 4.6 R-6: Verified recommendation details

**APPROVED — 2026-11-15.**

- **Approved:** begin with `load_lifecycle(issuance_id)` for the authoritative issuance and lifecycle; decode the stored generation facts; match the exact authoritative generation identity; validate the lineage and the relevant version identities; do not replay the complete generation on every GET; refuse corrupt or inconsistent required evidence.
- **Still open:** which fields are required and which optional; the exact error classification (EI7-CF4).
- **Options considered:** (a) decode the stored generation record; (b) replay the full generation (`VerifyStoredEquityRecommendationGenerationUseCase`) on every read.
- **Rationale:** the stored records are insert-only and trigger-protected, and the issued recommendation is already re-derived from the stored disposition on every load; full replay needs eight dependencies per request.
- **Accepted tradeoff:** a GET proves lineage and integrity of the stored facts, not a fresh re-evaluation of the generation.

### 4.7 R-7: Equity and Futures database separation

**APPROVED — 2026-11-15.**

- **Approved:** separate SQLite database files for Equity and Futures; one authoritative Equity database file for the Equity lifecycle; the approved single-host scope preserved; no cross-database transaction authority.
- **Not authorized:** any database migration, file move or deployment change.
- **ADR compatibility:** recorded as a dated clarification of [ADR-024, section 14](../adr/ADR-024-Equity-Intraday-V1-Recommendation-Issuance-and-Lifecycle-Architecture.md#14-trust-model), not a substantive amendment (section 6.1).
- **Options considered:** (a) share the Futures file; (b) a separate Equity file.
- **Rationale:** the Futures API runtime initializes the Futures schema in its file at startup, and every Equity single-file rule lists Equity objects only.
- **Accepted tradeoff:** two files to back up; no query or transaction may span them.

### 4.8 R-8: Web deep linking

**APPROVED — 2026-11-15.**

- **Approved:** the smallest suitable routing mechanism; stable session and recommendation URLs; refresh and browser-navigation support; the existing hash routing preferred only if technically sufficient; no unnecessary frontend rewrite.
- **Still open:** the exact route patterns (EI7-CF6).

### 4.9 R-9: Modeled outcome display

**APPROVED — 2026-11-15.**

- **Approved for display:** synthetic recommendation levels; validity; modeled lifecycle events and outcomes; sizing and cost estimates where authoritatively supported; evidence deficiencies and unresolved information.
- **Not authorized:** executed fills; realized profit or loss; win-rate reporting; strategy performance; slippage-adjusted returns; EI-8 historical evaluation metrics.
- **Constraint:** `ACTIVE` (and `ENTRY_ACTIVATED`) must not be presented as a broker execution.

### 4.10 R-10: Evidence class

**APPROVED — 2026-11-15.**

- **Approved:** SYNTHETIC evidence only; explicit server-side refusal of unsupported evidence classes; no silent conversion of production evidence into synthetic evidence.
- **Still open:** the exact HTTP error contract (EI7-CF2).

### 4.11 R-11: Time representation

**APPROVED — 2026-11-15.**

- **Approved:** API timestamps in canonical UTC; primary UI display in IST; an accessible UTC reference.
- **Distinguished instants:**

| Instant | Meaning | Source |
| --- | --- | --- |
| Session time | The NSE session and research-window boundaries, interpreted in IST | Session and research-window references |
| Evidence `as_of` | The knowledge instant of an EI-2B snapshot | `EquityCandleEvidenceSnapshot.as_of` |
| Snapshot `issued_at` | **Caller-declared**; not proof of when the snapshot was created (EI-6C L1) | `EquityCandleEvidenceSnapshot.issued_at` |
| Recommendation `issued_at` | **Modeled**: the decision instant plus the timing policy's modeled issuance latency | `EquityRecommendationTiming.issued_at`; `EquityIssuedRecommendation.issued_at` |
| Lifecycle `evaluated_at` | **Modeled**: the evaluated snapshot's `as_of` | `EquityLifecycleEvent.evaluated_at` |

- **Constraint:** no actual event-recording timestamp and no monitoring-run timestamp may be shown or fabricated; neither exists (finding A-10).

### 4.12 R-12: Research visibility

**APPROVED — 2026-11-15.**

- **Approved:** only persisted research and generation evidence is presented; missing history means UNKNOWN; the distinctions among research candidate, `NO_SIGNAL`, `REJECTED`, `PROPOSED`, `NOT_ELIGIBLE`, `UNRESOLVED`, issued and lifecycle status are preserved.
- **Constraint:** refused or duplicate research history is never invented. Whether to persist refused or duplicate research outcomes stays a separate open EI-3 decision ([EI-3 Decision Register, section 11.2](Equity-Intraday-V1-EI3-Decision-Register.md#112-decisions-still-pending): "not decided here").

## 5. Compatibility with EI-3 to EI-6

| Earlier authority | EI-7 effect |
| --- | --- |
| EI3-D3, EI3-D7 (research outcome vocabulary and labels) | Preserved by R-12: `LONG_CANDIDATE` is a research result, not a recommendation |
| EI4-D9-A, EI4-D9-H (dispositions; missing history is unknown) | Preserved by R-12: `PROPOSED` is never shown as issued |
| EI4-D11 (verified recording boundary) | Read composition must not construct the generation store for writing (section 6.2) |
| EI5-D1 to EI5-D8; ADR-024 | Unchanged. Issued recommendations stay non-actionable and MODELED-only |
| EI-6A issuance authority | Unchanged and not revoked. R-3's bounded read is additive and read-only |
| EI-6B lifecycle authority | Unchanged. All lifecycle writes stay with the EI-6B recorder |
| EI-6C, EI6C-P1 to EI6C-P12, limit 300 | Unchanged. Monitoring is never invoked from HTTP; its policy, limit and no-checkpoint rule are untouched; monitoring runs stay non-durable |
| EI6C-FINAL-ACCEPTANCE | Unchanged; it did not authorize EI-7, and this record authorizes no EI-7 implementation |
| EI4-C4 | **PENDING**, unchanged |
| EI-6A declared-session history (`equity_issuance_session_view`; `EquitySessionRecommendationHistory`) | Unchanged, including its ascending `(issued_at, recommendation_key)` order (EI7-P1, 2026-11-21; section 13) |
| EI-4C versioned evaluation ([ADR-025](../adr/ADR-025-Equity-Intraday-V1-Versioned-Evaluation-and-History-Compatibility.md)) | Unchanged: the closed evaluator table and the evaluator-`/2`-only issuance rule are preserved by EI7-CF4 (section 13.4) |
| EI3-D13 research rehydration (`rehydrate_equity_intraday_research_timeline`) | Decision semantics unchanged. EI7-P4 (2026-11-21) permits, within a separately authorized EI-7C only, a narrow reader-only Protocol adjustment of its snapshot dependency (section 13.5) |

## 6. Governance clarifications

### 6.1 ADR-024 single-file wording and R-7

ADR-024 section 14 says "one host and one SQLite file", and section 13 places issuance and lifecycle tables in "the same SQLite database authority" as the EI-4D records. Every document that states the single-file rule lists only Equity objects:

- ADR-021: EI-2B evidence and EI-3C timelines "in one SQLite file"; a separate file for generation records rejected;
- ADR-022: the policy catalog "in the same SQLite database file as the EI-2B evidence, the EI-3C timelines and the EI-4D dispositions and attempts";
- the EI-6A storage design: "the same SQLite file as the EI-2B evidence, the EI-3C timelines and the EI-4D generation records".

None places Futures or Options tables in that file, and the Futures API runtime initializes only Futures schemas in its own file (`runtime.py:264-287`). The single-file rule therefore means one authoritative **Equity** file, not one file for the whole platform. A dated clarification recording this and R-7 is added to [ADR-024, section 14](../adr/ADR-024-Equity-Intraday-V1-Recommendation-Issuance-and-Lifecycle-Architecture.md#14-trust-model). No issuance, lifecycle, schema or trust-model contract changes, and no new ADR is needed. Its remaining contract points are EI7-CF5.

### 6.2 EI4-D11 composition roots and read-only consumers

The EI4-D11 design requires future composition roots (API, CLI, background) to "construct the recorder and pass the adapter only to it", and forbids constructing `SQLiteEquityRecommendationGenerationStore` "for writing" except for that purpose; it also requires least privilege for read-only consumers. An EI-7 read composition is compatible only if it never holds the write-capable generation store: it reads generation records through `EquityRecommendationGenerationRecordReader`, served by a read-only path (R-4), and northstar-api adds the architecture scan that EI4-D11 requires of the first repository with such wiring.

### 6.3 EI-5 Decision Register section 23.6

Its row "EI-7; EI-8 — NOT AUTHORIZED" is not rewritten. A dated note there points to this register: EI-7's architectural directions are approved here; EI-7 implementation remains not authorized; EI-8 is unchanged.

### 6.4 Product specification

Dated notes in the status section and in section 11 point here. The draft text, including the six proposed dashboard screens and the Performance screen, is not rewritten and is not promoted by EI-7.

### 6.5 ADR-017

It stays **Proposed**; no repository evidence shows a later approval. The layering EI-7 relies on (Web → API → Application → Core, the API as composition root) is recorded here by R-2 for EI-7 only.

## 7. Inherited limitations

EI-7 resolves none of these by presenting them. Each stays in force:

- EI-6C L1 to L13 and the scenario limitations MS-02, MS-20, MS-21 and MS-36 ([EI-6C acceptance record, section 11](Equity-Intraday-V1-EI6C-Lifecycle-Monitoring-and-Snapshot-Selection-Engineering-Acceptance-Record.md#11-limitations));
- EI-6B E1 to E9 and the carried-forward C1 to C10 ([EI-6B acceptance record, section 16](Equity-Intraday-V1-EI6B-Durable-Recommendation-Lifecycle-Persistence-Engineering-Acceptance-Record.md#16-limitations-and-verification-gaps));
- the EI-6C follow-ups F1 to F10, **NOT AUTHORIZED**;
- EI4-C4, **PENDING**;
- synthetic-only evidence and MODELED-only issuance;
- no persistence of monitoring runs or of the monitoring instant (EI6C-P12);
- no single atomic view across separate read connections (EI-6C L7);
- incomplete declared-session discovery (EI6C-P7; EI-6C L10);
- single-host SQLite (EI-6C L9);
- existing reliability and performance limits: every issuance read checks the whole ledger; a quiet monitoring rerun takes about 128 s at the limit of 300 (EI-6C L4); readers delay writers' commits under the rollback journal;
- no authoritative listing universe or synthetic listing-eligibility source outside tests (findings A-8 and A-9).

> **Note, 2026-11-21.** The approved contracts add accepted limitations of their own; they are listed in [section 13.9](#139-accepted-limitations). Every limitation above stays in force.

> **Note, 2026-11-28.** EI7-CF3, EI7-CF5, EI7-SI1 and EI7-SI2 add the accepted limitations of [section 14.8](#148-accepted-limitations). Every limitation above and in section 13.9 stays in force.

## 8. Contract-finalization decisions (pending)

R-1 to R-12 are approved at the architectural level. The contracts below are engineering recommendations for the owner's decision. **None is approved by this record.**

> **Note, 2026-11-21 (EI-7B Docs PR-1).** This section records the proposals as prepared on 2026-11-16 and is not rewritten. The owner approved **EI7-CF1, EI7-CF2 and EI7-CF4 on 2026-11-20**, refined by EI7-P1 to EI7-P8 and EI7-EC1 on 2026-11-21. Their governing text is [section 13](#13-approved-contracts-ei7-cf1-ei7-cf2-and-ei7-cf4-2026-11-20-and-2026-11-21); the proposal text superseded there is listed in [section 13.7](#137-superseded-proposal-text). EI7-CF3, EI7-CF5, EI7-CF6 and EI7-CF7 below stay **PROPOSED — PENDING OWNER APPROVAL**.

| ID | Contract | Status |
| --- | --- | --- |
| EI7-CF1 | Session discovery contract | **PROPOSED — PENDING OWNER APPROVAL** (as prepared). **APPROVED — 2026-11-20**; [section 13.2](#132-ei7-cf1-approved-session-discovery-contract) |
| EI7-CF2 | API contract freeze | **PROPOSED — PENDING OWNER APPROVAL** (as prepared). **APPROVED — 2026-11-20**; [section 13.3](#133-ei7-cf2-approved-private-read-api-contract) |
| EI7-CF3 | Private access enforcement | **PROPOSED — PENDING OWNER APPROVAL** (as prepared). **APPROVED — 2026-11-28**; [section 14.2](#142-ei7-cf3-approved-private-access-contract) |
| EI7-CF4 | Integrity and lineage | **PROPOSED — PENDING OWNER APPROVAL** (as prepared). **APPROVED — 2026-11-20**; [section 13.4](#134-ei7-cf4-approved-integrity-lineage-and-research-status-contract) |
| EI7-CF5 | Database and ADR clarification | **PROPOSED — PENDING OWNER APPROVAL** (the ADR-024 clarification itself is recorded; section 6.1) (as prepared). **APPROVED — 2026-11-28**; [section 14.3](#143-ei7-cf5-approved-equity-runtime-and-database-contract) |
| EI7-CF6 | Web navigation and response presentation | **PROPOSED — PENDING OWNER APPROVAL** (as prepared). **APPROVED — 2026-11-29**, as amended by EI7-CF6-1 to EI7-CF6-12; [section 16](#16-approved-ei7-cf6-and-ei-7f-decisions-2026-11-29) |
| EI7-CF7 | Synthetic operator dependency | **PROPOSED — PENDING OWNER APPROVAL**; implementation **NOT AUTHORIZED** (as prepared). **APPROVED — 2026-11-29**, as amended by EI7-CF7-1 to EI7-CF7-10; [section 17](#17-approved-ei7-cf7-synthetic-operator-decisions-2026-11-29); implementation still **NOT AUTHORIZED** (EI-7G G1, G2) |

### 8.1 EI7-CF1: session discovery contract

- **Approved direction:** R-3.
- **Options for the limit:**
  - (a) reuse 300: rejected without independent justification; it bounds snapshots per issuance per monitoring run, a different resource;
  - (b) 50 per session;
  - (c) 10, exactly the proposed universe;
  - (d) unbounded: excluded by R-3.
- **Recommended contract:**
  - **Scope:** one exchange (NSE in V1) and one trading date per request; no strategy filter in V1.
  - **Limit:** at most **50** issuances per response, for both the declared and the recorded view.
  - **Sort key:** `(issued_at, issuance_id)` ascending, the order of the existing session-view rule (`equity_issuance_session_view`); `recording_sequence` is returned but is not the sort key.
  - **Overflow:** a typed refusal, `DISCOVERY_LIMIT_EXCEEDED`; never truncation and never a partial list.
  - **Pagination:** none in V1; one bounded page.
  - **Watermark:** every response returns the authority's `recording_watermark`. An optional `watermark` parameter reproduces an earlier view: the declared view through `session_view_at`; the recorded view as the issuances with `recording_sequence <= watermark`, with the declaration state at that watermark. A watermark beyond the authority's position is refused (`WATERMARK_AHEAD`).
  - **Declaration visibility:** a session-level `declaration` (`NONE`, or `DECLARED` with `complete_through`); in the recorded view, a per-item `covered_by_declaration` flag (`issued_at <= complete_through`). A session is never labelled "complete"; only "declared complete through" a stated instant.
  - **Lifecycle state per item:** included, read per item through `load_lifecycle`; a failure for one item is reported on that item, as EI-6C isolates issuances, while a failure of the issuance authority fails the whole response.
- **Rationale for 50:** an issuance is unique per strategy, listing and trading date (EI-6A), so a session holds at most strategies × listings issuances. V1 has one approved research strategy (EI3-D4) and a proposed universe of no more than 10 stocks (EI0-D5, PROPOSED). Fifty leaves five times that headroom without pagination, while capping the per-request cost of whole-ledger checks and per-item lifecycle reads. If EI0-D5 is approved with a larger universe, the limit must be revisited by a dated decision.
- **Compatibility impact:** an additive read port and adapter (EI-7C, EI-7D); no change to `EquityRecommendationIssuanceReader`, the EI-6A schema or EI-6C.
- **Acceptance tests:** EI7-N07, N15, N16, N17, N21.
- **Open questions:** the number; whether overflow maps to HTTP 422 or another status; whether a strategy filter is needed once a second strategy exists.
- **Status:** **PROPOSED — PENDING OWNER APPROVAL.**

> **Note, 2026-11-21.** **APPROVED — 2026-11-20**, refined 2026-11-21; the governing contract is [section 13.2](#132-ei7-cf1-approved-session-discovery-contract). Superseded or settled here: the recorded view is ordered by ascending `recording_sequence`, while the declared view keeps the `(issued_at, issuance_id)` order stated above (EI7-P1); the limit is 50 (approved); overflow is HTTP 409 (EI7-P2); every response states the recording position and the selected watermark, undeclared sessions included (section 13.2). The strategy-filter question stays open for a future strategy.

### 8.2 EI7-CF2: API contract freeze

- **Approved direction:** R-1, R-2, R-9, R-10, R-11.
- **Options:**
  - endpoint set: all eight inventoried endpoints, or a minimal essential set with optional ones deferred;
  - error envelope: FastAPI's default `{"detail": …}`, or a typed envelope for equity routes;
  - versioning: a path version (`/equity/v1/…`), or an unversioned path with a contract identifier in every response.
- **Recommended contract:**
  - **Essential:** `GET /equity/health`; `GET /equity/sessions/{exchange}/{date}/recommendations`; `GET /equity/sessions/{exchange}/{date}/recorded-issuances`; `GET /equity/recommendations/{issuance_id}`, with the complete lifecycle timeline embedded; `GET /equity/research/{strategy}/{exchange}/{symbol}/{date}`.
  - **Optional or deferred:** `GET /equity/recommendations/lookup` (covered by the recorded view); `GET /equity/recommendations/{issuance_id}/lifecycle` (duplicates the detail's timeline); `GET /equity/snapshots/{snapshot_id}` (an optional evidence-inspection surface).
  - **Serializers:** API-owned response models mapped from the Application views; no Core or Application type is serialized directly; every response carries `contract: "northstar.equity-api/1"` and fixed labels (`evidence_class: "SYNTHETIC"`, `issuance_kind: "MODELED"` where an issuance is present, `actionable: false`).
  - **Error envelope:** `{"error": {"code", "message", "retryable", "scope"}}` on equity routes only; Futures routes unchanged; no traceback, SQLite text, file path or input echo.
  - **HTTP status mapping:** in [design section 12](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#12-errors).
  - **Precision and nulls:** prices, quantities and amounts as exact decimal strings; instants as canonical UTC `PointInTime` text; identities and enum names verbatim; `null` only for "not applicable" or "not stored", and an explicit status object, never `null`, for unknown or unavailable.
  - **Request validation:** exchange limited to NSE; ISO dates; symbols through Core `Symbol`; strategies through `StrategyIdentity`; issuance identities through `is_equity_recommendation_issuance_identity`; snapshot identities by their `ecs1-sha256:` form; watermarks as non-negative integers; a failure is a typed `UNSUPPORTED_SCOPE`.
  - **Versioning:** unversioned `/equity/` paths with the response `contract` identifier; any breaking change needs a new identifier and an owner decision.
- **Rationale:** the smallest set that supports the owner's journey and the negative research cases; error fidelity without leaking internals.
- **Compatibility impact:** API only; the Futures and legacy routes are unchanged.
- **Acceptance tests:** EI7-N05, N10 to N15, N17, N23, N24.
- **Open questions:** whether the optional endpoints ship in V1; the overflow and refusal statuses; the contract identifier's exact text.
- **Status:** **PROPOSED — PENDING OWNER APPROVAL.**

> **Note, 2026-11-21.** **APPROVED — 2026-11-20**, refined 2026-11-21; the governing contract is [section 13.3](#133-ei7-cf2-approved-private-read-api-contract). Superseded or settled here: the identifier is `contract_id: "northstar.equity-private-read/1"`, not `contract: "northstar.equity-api/1"` (EI7-P8); every integer, not only prices, quantities and amounts, is a canonical decimal string, and the Equity read contract has no JSON numbers; overflow, watermark-ahead and evidence-class refusals are HTTP 409 (EI7-P2, EI7-P7, EI7-EC1); the three optional endpoints stay deferred.

### 8.3 EI7-CF3: private access enforcement

- **Approved direction:** R-5.
- **Options:** the equity API in the existing FastAPI application with a separate router and runtime, or a separate process; the Equity file mounted read-only into the API container, or not.
- **Recommended contract:**
  - **Development bind:** `127.0.0.1` by default and configurable; never `0.0.0.0` by default outside a container (today `0.0.0.0:8000` is hard-coded).
  - **Topology:** browser → SSH tunnel → host loopback port → Caddy with basic authentication → API on an internal network with no published port → the Equity SQLite file, opened read-only.
  - **Authentication boundary:** Caddy basic authentication (bcrypt hash) on every equity path; no in-app token.
  - **Allow-list:** GET and HEAD only; one anchored pattern per equity route template, with restricted segment character classes; every other path or method returns 404; no catch-all prefix proxy for equity paths.
  - **Documentation routes:** `/docs`, `/redoc` and `/openapi.json` unreachable through Caddy and disabled in the equity deployment profile; the OpenAPI document is still produced in tests for the allow-list check.
  - **Security tests:** the allow-list matches the OpenAPI path templates exactly; unauthenticated requests are refused; non-GET methods are refused; documentation routes are unreachable; no equity route writes.
  - **Deployment is prohibited while:** basic authentication is absent; the API port is reachable beyond loopback or the internal network; documentation routes are reachable; any non-GET equity route exists; non-SYNTHETIC evidence could be displayed; the allow-list test fails; Futures or provider secrets reach the equity API; or the read-only checks of R-4 fail.
- **Rationale:** reuses the Futures boundary already documented and tested; adds the conditions that make "private by deployment" checkable.
- **Compatibility impact:** API and deployment files only, in a separately authorized slice. The CME stack, which proxies `/api/*` in full, must not expose equity routes unless they are allow-listed.
- **Acceptance tests:** EI7-N17, N18.
- **Open questions:** same process or separate process; read-only file mount; whether the CME stack serves equity at all.
- **Status:** **PROPOSED — PENDING OWNER APPROVAL.** No configuration change is authorized.

> **Note, 2026-11-28.** **APPROVED — 2026-11-28**; the governing contract is [section 14.2](#142-ei7-cf3-approved-private-access-contract). Superseded or settled here: HEAD is permitted only where EI-7E explicitly supports it and verifies it as non-mutating, otherwise it is denied (EI7-CF3-D); the documentation routes must be disabled or unreachable at the application boundary, not only at Caddy (EI7-CF3-E); the route encoding of `StrategyIdentity` is canonical base64url of its UTF-8 text in one segment (EI7-CF3-F). "Never `0.0.0.0` by default outside a container" stands; how the loopback-only model applies to the container topology is a technical closure item of EI-7E (section 14.7). The open questions on a separate process, a read-only file mount and the CME stack are EI-7E closure items, bounded by EI7-CF3-B and the stop conditions of section 14.6. Still **NOT AUTHORIZED**: any configuration or deployment change.

### 8.4 EI7-CF4: integrity and lineage

- **Approved direction:** R-6, R-12.
- **Recommended contract:**
  - **Required invariants of a recommendation detail:**
    1. `load_lifecycle(issuance_id)` returns a verified lifecycle;
    2. the disposition for the issuance's `generation_key` exists and is `PROPOSED`;
    3. its stored proposal and assessment decode, and their fingerprints equal the issuance's `proposal_fingerprint` and `assessment_fingerprint`;
    4. `equity_issued_recommendation(disposition)` reproduces the issued recommendation exactly, identity included;
    5. the disposition's policy-set version and fingerprint, research reference, strategy, listing, trading date and decision instant agree with the decoded proposal and the issuance.
  - **Corruption refusal:** any failure of 1 to 5 fails the whole response closed: `PERSISTED_AUTHORITY_INVALID`, or `LIFECYCLE_HISTORY_INVALID` for lifecycle history. No partial success that looks authoritative.
  - **Optional-field degradation:** supporting panels (the research origin matched by `candidate_entry_fingerprint`, the evidence snapshot summaries) report `available`, `unavailable` or `invalid` with a typed reason; they never fabricate data, and their failure does not hide the verified recommendation.
  - **Generation status without an issuance (EI7-N03):** derived only from stored records: the stored `CANDIDATE` timeline entry, the published policy set and `equity_recommendation_generation_key`, then `load_disposition`. This needs the policy-set version as an input; without it, or without a stored disposition, the status is UNKNOWN. Generation attempts without a disposition (`NO_CANDIDATE`, `DEPENDENCY_UNAVAILABLE`, `RESEARCH_INTEGRITY_FAILURE`) have no discovery read and are shown as UNKNOWN.
  - **Read consistency:** the issuance and lifecycle come from one read transaction; the disposition comes from a separate connection over insert-only rows, and the lineage check fails closed on any mismatch.
  - **Cross-connection limits:** no atomic view across endpoints or connections is claimed (EI7-N21).
- **Rationale:** proves lineage cheaply, with no generation replay, and keeps corruption distinct from absence.
- **Compatibility impact:** reads only; existing decoding functions reused; no contract change.
- **Acceptance tests:** EI7-N03, N04, N10, N11, N21, N24.
- **Open questions:** whether the policy-set version for N03 is a request parameter or configuration; whether a corrupt research origin should fail the detail rather than its panel.
- **Status:** **PROPOSED — PENDING OWNER APPROVAL.**

> **Note, 2026-11-21.** **APPROVED — 2026-11-20**, refined 2026-11-21; the governing contract is [section 13.4](#134-ei7-cf4-approved-integrity-lineage-and-research-status-contract). Superseded or settled here: generation status without an issuance is not derived from a policy-set version in EI-7C, neither by request parameter nor by configuration; it is `NOT_QUERYABLE`, distinct from UNKNOWN (EI7-P3). A corrupt primary research timeline fails the whole research response; in a recommendation detail, optional research context degrades to a panel only while the required lineage stays authoritative (EI7-P5). A non-SYNTHETIC snapshot refuses the affected response with HTTP 409 and is never reported as a panel (EI7-EC1).

### 8.5 EI7-CF5: database and ADR clarification

- **Approved direction:** R-7.
- **Recorded now:** the dated clarification of ADR-024 section 14 (section 6.1), which changes no contract.
- **Recommended contract for the remaining points:**
  - **Configuration:** a separate Equity database setting, distinct from `NORTHSTAR_DATABASE`; the name, for example `NORTHSTAR_EQUITY_DATABASE`, is a proposal.
  - **Futures startup:** the Futures `initialize_database` is never called on the Equity file, and no equity code is called on the Futures file.
  - **Equity readers:** never create, initialize or migrate the file; a missing file or missing tables are a typed unavailability.
  - **Writers:** only the separately authorized operator path (EI7-CF7) writes the Equity file.
  - **Backups:** cover both files; no cross-file consistency is claimed.
- **Rationale:** the separation is approved; these points make it enforceable.
- **Compatibility impact:** none on existing contracts; no Equity database is deployed today, so nothing moves.
- **Acceptance tests:** EI7-N17.
- **Open questions:** the setting name; file location conventions; whether the API container mounts the file read-only.
- **Status:** **PROPOSED — PENDING OWNER APPROVAL** for the remaining points.

> **Note, 2026-11-28.** **APPROVED — 2026-11-28**; the governing contract is [section 14.3](#143-ei7-cf5-approved-equity-runtime-and-database-contract). Superseded or settled here: the proposed setting name is `NORTHSTAR_EQUITY_SQLITE_PATH`, replacing the example `NORTHSTAR_EQUITY_DATABASE` (EI7-CF5-B); an unconfigured runtime answers `EQUITY_NOT_CONFIGURED`, HTTP 503, not retryable (EI7-CF5-D; EI7-FC4); the initial operating model is the rollback journal, and WAL-mode files are refused (EI7-CF5-F). "Only the separately authorized operator path (EI7-CF7) writes the Equity file" stands. File location conventions and a read-only file mount are EI-7E closure items (section 14.7).

### 8.6 EI7-CF6: Web navigation and response presentation

- **Approved direction:** R-8, R-9, R-11, R-12.
- **Options:** extend the existing hash routing, or add a router library.
- **Recommended contract:**
  - **Deep links,** extending the hash routing, which is sufficient:
    - `#/equity` — session chooser;
    - `#/equity/sessions/NSE/{date}` — session recommendations, declared and recorded;
    - `#/equity/recommendations/{issuance_id}` — detail, with the identity URI-encoded;
    - `#/equity/research/{strategy}/NSE/{symbol}/{date}` — research.
    `#futures` stays unchanged. Refresh and back and forward work through the existing `hashchange` handling.
  - **Session selection:** no implicit "today" date; the owner chooses a date, and the last choice may be remembered in browser storage as a convenience.
  - **Detail layout:** header with listing, date, strategy, SYNTHETIC and MODELED badges and the current state; then panels for levels and validity, synthetic sizing and costs, provenance, rationale, lifecycle timeline and evidence.
  - **Timeline:** an ordered list by event sequence, each event showing the transition, its modeled time, the cited snapshot, the evidence interval, deficiencies, intrabar ordering and materiality; open states say that no later event is recorded and that monitoring runs are not recorded.
  - **Labels:** a persistent banner, "Synthetic evidence · MODELED issuance · Not a trade, order or fill"; "Entry activated (modeled)", never "executed" or "filled".
  - **Time:** IST visibly first; UTC visible as secondary text, not in a tooltip only; `<time datetime>` in UTC.
  - **Error and empty states:** a typed message per error code; "Not declared" and "Unknown" never shown as zero.
- **Rationale:** smallest change that gives stable URLs; reuses the Futures loading, card and test patterns.
- **Compatibility impact:** Web only. The legacy "Equity" asset-analysis view is a current-state analysis surface, not a recommendation surface (specification section 3.3), and should be labelled so.
- **Acceptance tests:** EI7-N06, N08, N09, N19, N23, N24.
- **Open questions:** whether the legacy view stays the default; the banner's exact wording.
- **Status:** **PROPOSED — PENDING OWNER APPROVAL.**

> **Note, 2026-11-29.** **APPROVED — 2026-11-29**, as amended by EI7-CF6-1 to EI7-CF6-12; the governing text is [section 16](#16-approved-ei7-cf6-and-ei-7f-decisions-2026-11-29), with the mechanics in [design section 26](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#26-ei-7f-approved-web-navigation-and-presentation-design-2026-11-29). Settled or amended here:
> - the hash routing is extended and no router library is added (EI7-CF6-1);
> - the issuance identity is carried literally in its exact source text, not URI-encoded, and the session route may carry `?watermark=W` (EI7-CF6-2);
> - the research `{strategy}` segment is the EI7E-D07A unpadded base64url segment (EI7-CF6-2);
> - the legacy view stays the default, labelled **Asset analysis (legacy)**, beside a new **Equity Intraday** entry (EI7-CF6-3);
> - the banner wording is approved as written, and forbidden-word checks are context-aware (EI7-CF6-8).
>
> The remaining items above stand as approved. Still **NOT AUTHORIZED**: any Web implementation (EI-7F F1 to F4).

### 8.7 EI7-CF7: synthetic operator dependency

- **Approved direction:** R-1 (a synthetic operator CLI, governed separately).
- **Options:**
  - (a) an explicit operator CLI in northstar-api;
  - (b) test-only demonstration;
  - (c) a fixture-seeding script.
- **Recommended contract for a future governance decision:**
  - **Delivery:** an explicit CLI in northstar-api, following the existing CLI conventions (operations lock, redaction, exit codes).
  - **Behaviour:** builds the fixed synthetic journey over the one Equity file: ingestion, snapshots, research timeline, policy publication, declarations before generation and after issuance, generation recording, MODELED issuance, and monitoring of an explicit issuance at an explicit instant.
  - **Idempotency:** a rerun after restart is EQUIVALENT or produces no new events.
  - **Never:** an HTTP trigger, a scheduler or a clock read.
  - **Wiring:** writers composed only as EI4-D11 requires.
  - **Inputs:** a non-test synthetic listing-eligibility source in Infrastructure, and composition of the existing synthetic session and applicability references.
- **Rationale:** the only path to a repeatable demonstration database outside tests, without hidden autonomous behaviour.
- **Compatibility impact:** a write composition root, which needs its own architecture scans; EI-6C rules unchanged.
- **Acceptance tests:** EI7-N22 (conditional), N20.
- **Open questions:** the command set; the fixture world; where the eligibility source lives.
- **Status:** **PROPOSED — PENDING OWNER APPROVAL.** Implementation **NOT AUTHORIZED**.

> **Note, 2026-11-29.** **APPROVED — 2026-11-29**, as amended by EI7-CF7-1 to EI7-CF7-10; the governing text is [section 17](#17-approved-ei7-cf7-synthetic-operator-decisions-2026-11-29), with the mechanics in [design section 27](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#27-ei-7g-approved-synthetic-operator-design-2026-11-29). Option (a) is approved and narrowed:
> - one command only, `northstar-equity-operator journey build --database PATH`; no `journey status` (EI7-CF7-3);
> - one coherent, deterministic synthetic modeled-issuance journey, not a composite of every acceptance scenario (EI7-CF7-4);
> - explicit, absolute, isolated development targets only; deployment use needs a separate EI7E-D05 authorization (EI7-CF7-2);
> - the eligibility source lives in northstar-infrastructure (EI7-CF7-5).
>
> Options (b) and (c) are not adopted; test-built disposable databases stay permitted under EI7F-D13 (EI7-CF7-7). The behaviour, idempotency, "never" rules and EI4-D11 wiring above stand. Still **NOT AUTHORIZED**: the implementation (EI-7G G1 and G2, each separately authorized).

## 9. Implementation authorization register

| Item | Repository | Status |
| --- | --- | --- |
| EI-7B Docs PR-0 (this register, the design and the dated notes) | northstar-docs | **AUTHORIZED, 2026-11-15** (documentation only); uncommitted for owner review |
| EI-7C Application read and query contracts | northstar-application | **NOT AUTHORIZED** |
| EI-7D Infrastructure read-only adapters | northstar-infrastructure | **NOT AUTHORIZED** |
| EI-7E Private equity API | northstar-api | **NOT AUTHORIZED** |
| EI-7F Equity Web experience | northstar-web | **NOT AUTHORIZED** |
| EI-7G Explicit synthetic journey operator, and the synthetic listing-eligibility source | northstar-api; northstar-infrastructure | **NOT AUTHORIZED** |
| EI-7H End-to-end synthetic acceptance | All | **NOT AUTHORIZED** |
| Caddy, bind or deployment change | northstar-api (`deploy/`) | **NOT AUTHORIZED** |
| Equity database creation, migration or file move | — | **NOT AUTHORIZED** |
| Scheduler or automated monitoring | — | **NOT AUTHORIZED** |
| Real or provider data; ACTUAL issuance; broker integration; orders or fills | — | **NOT AUTHORIZED** |
| EI-8 metrics; EI-8 restatement | — | **NOT AUTHORIZED** |
| EI-6C follow-ups F1 to F10 | — | **NOT AUTHORIZED** |

> **Note, 2026-11-21.** Rows added by EI-7B Docs PR-1. The rows above are unchanged: the approval of EI7-CF1, EI7-CF2 and EI7-CF4 satisfies a contract dependency of EI-7C, EI-7D and EI-7E but authorizes none of them.

| Item | Repository | Status |
| --- | --- | --- |
| EI-7B Docs PR-1 (record of EI7-CF1, EI7-CF2, EI7-CF4, EI7-P1 to EI7-P8 and EI7-EC1) | northstar-docs | **AUTHORIZED, 2026-11-21** (documentation only); uncommitted for owner review |
| EI7-P4 reader-only Protocol adjustment of the EI-3C research rehydration dependency | northstar-application | **NOT AUTHORIZED** by EI-7B Docs PR-1; eligible for implementation within a separately owner-authorized EI-7C Application slice (EI7-FC6) |
| Policy-set-based generation lookup or any generation-status search by candidate, policy set, strategy or date | — | **NOT AUTHORIZED**; deferred by EI7-P3 to separate governance |
| `EquitySyntheticPolicyCatalogReader` or any catalog read in an EI-7 read path | northstar-application; northstar-infrastructure | **NOT AUTHORIZED**; deferred with the lookup above |
| Giving the recorded-session discovery port to EI-6C monitoring | — | **NOT AUTHORIZED** (EI6C-P7 unchanged) |
| Synthetic operator CLI | northstar-api | **NOT AUTHORIZED** (EI7-CF7 pending; EI-7G row above) |

> **Note, 2026-11-28.** Rows added by the EI-7E governance documentation PR. The rows above are not rewritten; where they say EI-7C or EI-7D is not authorized, the rows below record the later state.

| Item | Repository | Status |
| --- | --- | --- |
| EI-7C Application read and query contracts | northstar-application | Authorized by the owner on **2026-11-21**; merged as #100 (`16bb21a`, 2026-11-21). No engineering acceptance record is in this repository; its tests are in the merged suite |
| EI-7D Infrastructure read-only adapters | northstar-infrastructure | Authorized by the owner on **2026-11-21**; merged as #70 (`caa2c46`, 2026-11-28). No engineering acceptance record is in this repository; its tests are in the merged suite |
| EI-7E governance documentation PR (this record of EI7-CF3, EI7-CF5, EI7-SI1 and EI7-SI2) | northstar-docs | **AUTHORIZED, 2026-11-28** (documentation only); uncommitted for owner review |
| SI-A Application storage-integrity compatibility | northstar-application | **NOT AUTHORIZED** |
| SI-B Infrastructure storage-integrity compatibility | northstar-infrastructure | **NOT AUTHORIZED** |
| EI-7E Private equity API | northstar-api | **NOT AUTHORIZED**; its contract dependencies EI7-CF3 and EI7-CF5 are approved; it also waits for SI-A and SI-B (section 14.6) |
| EI-7F Equity Web experience | northstar-web | **NOT AUTHORIZED**; EI7-CF6 pending |
| Caddy, bind, CORS, documentation-route, compose or other deployment change | northstar-api | **NOT AUTHORIZED** (approved contracts only) |
| Automated, background, scheduled or startup integrity checking or repair | — | **NOT AUTHORIZED**; separate governance required (EI7-SI2) |

> **Note, 2026-11-28 (EI-7E technical-closure governance documentation).** Rows added after the EI-7E technical-closure decisions. The rows above are not rewritten; where they say SI-A or SI-B is not authorized, the rows below record the later state. The full dependency table is [section 15.9](#159-dependency-and-authorization-gates).

| Item | Repository | Status |
| --- | --- | --- |
| SI-A Application storage-integrity compatibility | northstar-application | Separately authorized by the owner; merged as #101 (`090bb54`, 2026-11-28). No acceptance record is in this repository |
| SI-B Infrastructure storage-integrity compatibility | northstar-infrastructure | Separately authorized by the owner; merged as #71 (`f65e66a`, 2026-11-28). No acceptance record is in this repository |
| EI-7E G: technical-closure governance documentation (record of EI7E-D01 to EI7E-D07B) | northstar-docs | **AUTHORIZED, 2026-11-28** (documentation only); uncommitted for owner review |
| EI-7E P1: Application read-only dependency-probe port | northstar-application | **NOT AUTHORIZED**; separate owner authorization required |
| EI-7E P2: Infrastructure read-only SQLite dependency probe | northstar-infrastructure | **NOT AUTHORIZED**; separate owner authorization required |
| EI-7E E1: dedicated private Equity API application | northstar-api | **NOT AUTHORIZED**; separate owner authorization required; after G, P1 and P2 are merged |
| EI-7E D1: India private gateway deployment change | northstar-api (`deploy/india/`) | **NOT AUTHORIZED**; separate deployment authorization required |
| EI-7E V1: deployment verification | Deployment machine | **NOT AUTHORIZED**; separate owner authorization required |
| Equity database provisioning, population, recovery or repair | — | **NOT AUTHORIZED**; operational exposure prohibited until EI7E-D05 is satisfied |

> **Note, 2026-11-29 (EI-7F F0 CF6 governance closure).** Rows added under EI7F-D15. The rows above were accurate when written and are not rewritten; where they say G is uncommitted, P1, P2 or E1 is not authorized, or EI-7F waits for a pending EI7-CF6, the rows below record the later state. The merge facts are verified in [section 16.16](#1616-ei7f-d15-merged-milestone-status-reconciliation); the EI-7F gates are [section 16.18](#1618-ei-7f-implementation-sequence-and-authorization-gates).

| Item | Repository | Status |
| --- | --- | --- |
| EI-7E G: technical-closure governance documentation | northstar-docs | Merged as #74 (`05ed8b8`, 2026-11-28) |
| EI-7E P1: Application read-only dependency-probe port | northstar-application | Separately authorized by the owner; merged as #102 (`1d17499`, 2026-11-28). No acceptance record is in this repository |
| EI-7E P2: Infrastructure read-only SQLite dependency probe | northstar-infrastructure | Separately authorized by the owner; merged as #72 (`8c3090c`, 2026-11-28). No acceptance record is in this repository |
| EI-7E E1: dedicated private Equity API application | northstar-api | Separately authorized by the owner; merged as #45 (`5dcfe63`, 2026-11-29). No acceptance record is in this repository |
| EI-7E D1-A: inactive India Equity gateway configuration | northstar-api (`deploy/india/`) | Separately authorized by the owner; merged as #46 (`fa02976`, 2026-11-29). Staged and inactive: the active India Compose file and Caddyfile are unchanged. It is **not** the D1 deployment activation |
| EI-7E D1 deployment activation | northstar-api (`deploy/india/`); deployment machine | **NOT AUTHORIZED**; separate deployment authorization required; EI7E-D05 unsatisfied |
| EI-7E V1: deployment verification | Deployment machine | **NOT AUTHORIZED** |
| EI-7F F0: CF6 governance closure (this record of EI7-CF6-1 to EI7-CF6-12 and EI7F-D13 to EI7F-D15) | northstar-docs | **AUTHORIZED, 2026-11-29** (documentation only); uncommitted for owner review |
| EI-7F F1 to F4: Equity Web experience | northstar-web | **NOT AUTHORIZED**; EI7-CF6 approved; each slice needs a separate owner authorization after F0 is merged |
| EI-7F T1: persisted `REJECTED` evidence (tests only) | To be set by its authorization | **NOT AUTHORIZED** (EI7F-D14) |
| A development seeding script or browsable demonstration database | — | **NOT AUTHORIZED**; deferred to EI7-CF7 governance (EI7F-D13) |
| EI-7G operator CLI; EI-7H end-to-end acceptance | northstar-api; all | **NOT AUTHORIZED**; EI7-CF7 pending |

> **Note, 2026-11-29 (EI-7G G0 CF7 governance closure).** Rows added under EI7-CF7-10. The rows above were accurate when written and are not rewritten; where they say F0 is uncommitted, EI-7F F1 to F4 or T1 is not authorized, or EI-7G waits for a pending EI7-CF7, the rows below record the later state. The merge facts are verified in [section 17.11](#1711-ei7-cf7-10-status-reconciliation); the gates are [section 17.12](#1712-implementation-sequence-and-authorization-gates).

| Item | Repository | Status |
| --- | --- | --- |
| EI-7F F0: CF6 governance closure | northstar-docs | Merged as #75 (`b742d6f`, 2026-11-29) |
| EI-7F F1: Web transport foundation | northstar-web | Separately authorized by the owner; merged as #10 (`a68b9fc`, 2026-11-29). No acceptance record is in this repository |
| EI-7F F2 to F4: Equity Web inspection | northstar-web | Separately authorized by the owner (combined into one PR); merged as #11 (`d9773b3`, 2026-11-29). No acceptance record is in this repository |
| T1: persisted REJECTED research evidence (tests only) | northstar-api | Separately authorized by the owner; merged as #47 (`a86dd23`, 2026-11-29). Backend layer evidence; no acceptance record |
| EI-7G G0: CF7 governance closure (this record of EI7-CF7-1 to EI7-CF7-10) | northstar-docs | **AUTHORIZED, 2026-11-29** (documentation only); uncommitted for owner review |
| EI-7G G1: synthetic listing-eligibility source | northstar-infrastructure | **NOT AUTHORIZED**; separate owner authorization required after EI-7G G0 is merged |
| EI-7G G2: synthetic journey operator (`journey build`) | northstar-api | **NOT AUTHORIZED**; after EI-7G G1 is merged; separate owner authorization required |
| EI-7H H1 and H2: local integrated acceptance; acceptance record | northstar-api; northstar-docs | **NOT AUTHORIZED**; after EI-7G G2 |
| Operator use on a deployment or operational database | — | **NOT AUTHORIZED**; separate EI7E-D05 authorization required (EI7-CF7-2) |

> **Note, 2026-11-30 (EI-7H H2).** Rows added after the EI-7H H1 merge. The rows above were accurate when written and are not rewritten. Where they say EI-7G G0 is uncommitted, or EI-7G G1, G2 or EI-7H is not authorized, the rows below record the later state. The merge facts are verified in [section 18.3](#183-status-reconciliation).

| Item | Repository | Status |
| --- | --- | --- |
| EI-7G G0: CF7 governance closure | northstar-docs | Merged as #76 (`94e9884`, 2026-11-29) |
| EI-7G G1: synthetic listing-eligibility source | northstar-infrastructure | Separately authorized by the owner; merged as #73 (`e9b8f28`, 2026-11-29) |
| EI-7G G2: synthetic journey operator (`journey build`), with the POSIX permission-refusal fix | northstar-api | Separately authorized by the owner; merged as #48 (`dcb07a0`, 2026-11-30) |
| WEB-H1-01: narrow-viewport overflow fix | northstar-web | Separately authorized by the owner; merged as #12 (`1800537`, 2026-11-30) |
| EI-7H H1: local integrated acceptance harness | northstar-api | Separately authorized by the owner; merged as #49 (`a15a631`, 2026-11-30) |
| EI-7H H2: acceptance record (this record's section 18 and the [EI-7H acceptance record](Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md)) | northstar-docs | **AUTHORIZED, 2026-11-30** (documentation only); uncommitted for owner review |
| Accessibility repairs A11Y-01 to A11Y-04 | northstar-web | **NOT AUTHORIZED** |
| EI7E-D05; EI-7E D1 activation; EI-7E V1 | Deployment machine; northstar-api `deploy/india/` | **NOT AUTHORIZED** |

> **Note, 2026-11-30 (EI-7H formal closure).** Rows added after the H2 merge. The rows above are not rewritten; where they say EI-7H H2 is uncommitted, the rows below record the later state.

| Item | Repository | Status |
| --- | --- | --- |
| EI-7H H2: acceptance record | northstar-docs | Merged as #77 (`81a4eff`, 2026-11-30) |
| EI-7H CI reconciliation and closure decision (section 19; acceptance record section 26) | northstar-docs | **AUTHORIZED, 2026-11-30** (documentation only); uncommitted for owner review |
| Design section 17 sibling-provenance exception for ten backend PRs (section 19.2) | — | **OPEN; owner authorization required** (evidence or a dated decision; proposed EI7H-D02, not approved) |
| The same exception, after the owner's decision | — | **APPROVED as EI7H-D02, 2026-11-30** (section 19.5): one-time and historical; not a waiver for future PRs |

> **Note, 2026-11-30 (EI7E-D05-G).** Rows added for the EI7E-D05 sealed synthetic database decisions. The rows above are not rewritten; where they say Equity database provisioning, recovery or operator use on an operational database is not authorized, that stays true. The gates are [section 20.9](#209-slices-and-authorization-gates).

| Item | Repository | Status |
| --- | --- | --- |
| D05-G: EI7E-D05A to D05F governance (section 20; design section 29; acceptance plan) | northstar-docs | **AUTHORIZED, 2026-11-30** (documentation only); uncommitted for owner review |
| D05-V: verification feasibility and tooling contract | Read-only review first | **NOT AUTHORIZED** |
| D05-T: focused implementation or tests for D05-V gaps | To be set by its authorization | **NOT AUTHORIZED** |
| D05-R: operational runbook | northstar-docs | **NOT AUTHORIZED** |
| D05-X: operational provisioning, sealing, backup and restore on the deployment machine | Deployment machine | **NOT AUTHORIZED** |
| Operator provisioning under the EI7-CF7-2 amendment (section 20.4) | — | **INOPERATIVE**; ordinary operator use stays restricted to disposable development targets |
| Accessibility repairs A11Y-01 to A11Y-04 | northstar-web | **NOT AUTHORIZED** (unchanged) |
| EI7E-D05; EI-7E D1 activation; EI-7E V1 | Deployment machine; northstar-api `deploy/india/` | **NOT AUTHORIZED** (unchanged) |

## 10. Acceptance scenario register

The 24 scenarios EI7-N01 to EI7-N24, their expected behaviours, verification layers and owning slices are defined in [design section 16](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#16-acceptance-scenarios).

| Count | Value |
| --- | --- |
| Scenarios | 24 (EI7-N01 to EI7-N24) |
| PLANNED — NOT TESTED | 24 |
| Conditional | EI7-N22, on separate authorization of the operator path (EI7-CF7) |
| Evidence recorded | None |

> **Note, 2026-11-21.** The scenarios were reconciled with the approved contracts in [design section 23.8](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#238-acceptance-reconciliation). No scenario was added or removed; the revised expected behaviours of EI7-N03, N04, N07, N10, N11, N14, N15 and N16 and the required coverage items are recorded there. All 24 stay **PLANNED — NOT TESTED**.

> **Note, 2026-11-28.** The scenarios were reconciled again with EI7-CF3, EI7-CF5, EI7-SI1 and EI7-SI2 in [design section 24.14](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2414-acceptance-reconciliation), which names the slice that must evidence each item (SI-A, SI-B, EI-7E, EI-7F or EI-7H). No scenario is added, removed or renumbered. The merged EI-7C and EI-7D suites contain layer-level tests, but no acceptance record of either slice exists here, so all 24 stay **PLANNED — NOT TESTED**.

> **Note, 2026-11-28 (EI-7E technical-closure governance documentation).** A third reconciliation, for EI7E-D01 to EI7E-D07B, is in [design section 25.12](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2512-acceptance-and-negative-test-matrix). It separates the existing Application and Infrastructure layer evidence (EI-7C, EI-7D, SI-A, SI-B) from the evidence still owed by P1 and P2, E1, D1 and V1, and EI-7F and EI-7H. No scenario is added, removed or renumbered; all 24 stay **PLANNED — NOT TESTED**.

> **Note, 2026-11-29 (EI-7F F0 CF6 governance closure).** A fourth reconciliation, recording the EI7-CF6 presentation obligations and the evidence owed by EI-7F F1 to F4, T1, EI-7H, D1 and V1, is in [design section 26.15](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2615-acceptance-reconciliation). The merged P1, P2 and E1 suites add layer evidence; no acceptance record exists, so all 24 stay **PLANNED — NOT TESTED**.

> **Note, 2026-11-29 (EI-7G G0 CF7 governance closure).** A fifth reconciliation, for EI7-CF7-1 to EI7-CF7-10, is in [design section 27.11](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2711-acceptance-reconciliation). EI7-N22 now has a defined path through EI-7G G1 and G2 and stays conditional until EI-7G is implemented and accepted. The T1 and EI-7F suites add layer evidence only; all 24 stay **PLANNED — NOT TESTED**.

> **Note, 2026-11-30 (EI-7H H2).** The table and notes above are not rewritten. EI-7H H1 executed the scenarios over real processes and a real browser. The [EI-7H acceptance record, section 16](Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md#16-acceptance-matrix-ei7-n01-to-ei7-n24) is the authoritative evidence matrix.
>
> | Status | Count | Scenarios |
> | --- | --- | --- |
> | VERIFIED | 15 | N01, N02, N04, N05, N06, N07, N09, N10, N14, N15, N16, N21, N22, N23, N24 |
> | VERIFIED WITH LIMITATION | 5 | N11, N12, N13, N17, N20 |
> | PARTIAL | 4 | N03, N08, N18 (deployment-deferred part), N19 (owner-accepted limitation, EI7H-D01) |
> | FAIL, NOT TESTED or BLOCKED | 0 | — |
>
> - **Conditionality.** EI7-N22 is evidenced for its local scope (EI7-CF7-8) and is no longer conditional.
> - **Wording.** No scenario's wording is changed, and none is added, removed or renumbered.
> - **Closure.** Formal EI-7H closure stays pending gate EI7H-CI ([section 18.4](#184-acceptance-outcome-and-gate-ei7h-ci)).

> **Note, 2026-11-30 (EI-7H formal closure).** The classification above is unchanged by EI7H-FINAL-ACCEPTANCE. N03, N08, N18 and N19 stay **PARTIAL**, as accepted limitations. Formal closure is pending the design section 17 provenance exception ([section 19](#19-ei-7h-formal-closure-ei7h-final-acceptance-2026-11-30)).

> **Note, 2026-11-30 (EI7H-D02).** The exception was approved as EI7H-D02, and EI-7H is **CLOSED: PASS WITH DOCUMENTED LIMITATIONS** ([section 19.6](#196-final-status)). The classification above is unchanged: 15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL.

## 11. Decision-change and supersession rules

- An approved decision changes only through a later dated owner decision recorded in this register. The superseded text stays, marked by a dated note; it is never rewritten.
- A contract-finalization approval is recorded as a new dated section naming the exact approved contract. The design's proposed text is then marked by a dated note.
- Engineering evidence and acceptance records never change a decision's status.
- Earlier owner decisions (EI-3 to EI-6, EI4-D11, ADR-022 to ADR-025) prevail over anything here unless an owner decision expressly supersedes them. No R-n relaxes EI6C-P1 to EI6C-P12, EI4-D11, EI5-D1 or the EI-6A and EI-6B authorities.
- Python names in the design are proposals; an implementation PR may rename one by stating the reason, but may not change its semantics.

## 12. Related documents

- [EI-7 Private API and Web Design v1.0](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md)
- [EI-7H Local Integrated Engineering Acceptance Record](Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md) (added 2026-11-30)
- [EI7E-D05 Sealed Synthetic Database Acceptance Plan](Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md) (added 2026-11-30)
- [Indian Futures: Windows SQLite Backup and Isolated Restore Drill](../operations/Indian-Futures-Windows-SQLite-Backup-and-Restore-Drill.md) (a Futures precedent; not an Equity procedure)
- [Equity Intraday V1 Product Specification](Equity-Intraday-V1-Product-Specification.md), sections 3.3, 6.4, 11 and 12.1
- [EI-5 Decision Register](Equity-Intraday-V1-EI5-Decision-Register.md), sections 22 and 23
- [EI-6C Lifecycle Monitoring and Snapshot Selection Engineering Acceptance Record](Equity-Intraday-V1-EI6C-Lifecycle-Monitoring-and-Snapshot-Selection-Engineering-Acceptance-Record.md)
- [EI-6B Durable Recommendation Lifecycle Persistence Engineering Acceptance Record](Equity-Intraday-V1-EI6B-Durable-Recommendation-Lifecycle-Persistence-Engineering-Acceptance-Record.md)
- [EI-6A Durable Issuance Authority Engineering Acceptance Record](Equity-Intraday-V1-EI6A-Durable-Issuance-Authority-Engineering-Acceptance-Record.md)
- [EI-3 Decision Register](Equity-Intraday-V1-EI3-Decision-Register.md)
- [EI-4 Decision Register](Equity-Intraday-V1-EI4-Decision-Register.md)
- [ADR-024: Equity Intraday V1 Recommendation Issuance and Lifecycle Architecture](../adr/ADR-024-Equity-Intraday-V1-Recommendation-Issuance-and-Lifecycle-Architecture.md)
- [ADR-022: Equity Intraday V1 Immutable Synthetic Policy-Version Identity Enforcement](../adr/ADR-022-Equity-Intraday-V1-Immutable-Synthetic-Policy-Version-Identity-Enforcement.md)
- [ADR-023: Equity Intraday V1 Mandatory Operational Generation-Write Boundary Enforcement](../adr/ADR-023-Equity-Intraday-V1-Mandatory-Operational-Generation-Write-Boundary-Enforcement.md)
- [EI4-D11 Operational Generation Write Boundary Enforcement Design](../architecture/Equity-Intraday-V1-EI4-D11-Operational-Generation-Write-Boundary-Enforcement-Design.md)
- [Indian Futures Deployment Runbook](../operations/Indian-Futures-Deployment-Runbook.md), sections 1 and 8

## 13. Approved contracts EI7-CF1, EI7-CF2 and EI7-CF4 (2026-11-20 and 2026-11-21)

This section records owner approvals given after sections 1 to 12 were written. Sections 1 to 12 are not rewritten; dated notes there point here. Where the proposal text of section 8 or of the [design](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md) differs from this section, **this section governs**. Python names and response field names remain proposals (section 11); the semantics below are binding. **Nothing here is implemented, and nothing here authorizes an implementation.**

### 13.1 Approval record

| Date | Decision | Status |
| --- | --- | --- |
| 2026-11-15 | R-1 to R-12 (section 4) | **APPROVED — 2026-11-15**, unchanged |
| 2026-11-20 | EI7-CF1, EI7-CF2 and EI7-CF4, approved as recommended, preserving the explicitly pending technical details | **APPROVED — 2026-11-20** |
| 2026-11-21 | EI7-P1 to EI7-P8, as refined by the owner | **APPROVED — 2026-11-21** |
| 2026-11-21 | EI7-EC1, SYNTHETIC evidence-class enforcement | **APPROVED — 2026-11-21** |
| 2026-11-21 | EI7-FC1 to EI7-FC6, the owner's final confirmations (section 13.12) | **APPROVED — 2026-11-21** (EI7-FC5 **ACCEPTED — 2026-11-21**) |
| — | EI7-CF3, EI7-CF5, EI7-CF6 and EI7-CF7 | **PROPOSED — PENDING OWNER APPROVAL** |

- **Sources** (as accepted by the owner under EI7-FC5): the owner's explicit EI-7B decisions of 2026-11-20 (the CF1, CF2 and CF4 final contract feasibility audit instruction) and of 2026-11-21 (the EI-7B Docs PR-1 instruction and its finalization instruction); the source-feasibility audit; the merged EI-7B governance (this register and the design as merged at `d9bc867`); and the current source contracts verified at the commits of section 3. The owner-approved CF contract package is not present in the six local repositories. It was not opened, read or committed in preparing this record, and nothing here is attributed to its text. Its absence does not revoke the owner's decisions, which are recorded from the instruction text.
- **Engineering evidence.** The EI-7B CF1, CF2 and CF4 read-only feasibility audit (2026-11-20) read all six repositories at the code commits of section 3, with northstar-docs at `d9bc867`. It found the contracts implementable without a schema change, a new Core model, a new write authority or any weakening of EI-6A verification, given the additive read-only ports of section 13.8. It ran no tests; its findings rest on source inspection only. Two of its recommendations were not adopted: the identifier `northstar.equity-api/1` (EI7-P8) and a panel-level evidence-class refusal (EI7-EC1).
- **Mechanics.** The read sequence, presentation derivation, wire examples, use-case inventory and acceptance reconciliation are in [design section 23](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#23-approved-contract-reconciliation-2026-11-21).

> **Note, 2026-11-28.** The last row of the table above records the state on 2026-11-21. EI7-CF3 and EI7-CF5 were approved on 2026-11-28 ([section 14.1](#141-approval-record)); EI7-CF6 and EI7-CF7 stay pending.

> **Note, 2026-11-29.** EI7-CF6 was approved on 2026-11-29, as amended by EI7-CF6-1 to EI7-CF6-12 ([section 16.1](#161-approval-record-and-scope)). EI7-CF7 stays pending.

> **Note, 2026-11-29 (EI-7G G0).** EI7-CF7 was approved on 2026-11-29, as amended by EI7-CF7-1 to EI7-CF7-10 ([section 17.1](#171-approval-record-and-scope)).

### 13.2 EI7-CF1: approved session discovery contract

**APPROVED — 2026-11-20**; refined by EI7-P1, EI7-P2, EI7-P6 and EI7-P7 on 2026-11-21.

1. **Scope.** One exchange (NSE in V1) and one trading date per request. No strategy filter, no global list-all, no date-range or cross-session discovery, no pagination and no continuation.
2. **Bound.** At most **50** recorded issuances for the session at the selected watermark. The bound is fixed for `northstar.equity-private-read/1`; changing it needs a dated owner decision, and it must be revisited if EI0-D5 is approved with a larger universe. It restricts the new EI-7 presentation and query layer only, never the historical issuance authority: EI-6A records any number of issuances, and its `session_view` behaviour and canonical order are unchanged (EI7-FC1).
3. **Complete or refused.** A successful response holds the complete, fully verified set. Otherwise **both** new EI-7 session projections, recorded and declared, refuse with HTTP 409 `DISCOVERY_LIMIT_EXCEEDED`: no partial authoritative list and no silent truncation (EI7-P2; EI7-FC1). An overflow refusal is **not a corruption verdict**: it says nothing about the integrity of the session's records. The refusal states the limit. It need not state a total count, and states one only where the count is established authoritatively.
4. **Two presentations, one read.** Both presentations are derived from one bounded, verified read of the session at one recording watermark W, and each keeps its own order (EI7-P1):
   - **recorded view** (new): every recorded issuance of the session with `recording_sequence <= W`, in ascending `recording_sequence`;
   - **declared view** (existing EI-6A semantics): exactly the issuances that the existing rule `equity_issuance_session_view` admits at W (`recording_sequence <= W` and `issued_at <= complete_through(W)`), in that rule's existing order, ascending `(issued_at, recommendation_key)`. An EI-6A record's recommendation key is its `issuance_id`, so this is the `(issued_at, issuance_id)` order of section 8.1.

   The two orders can differ: two issuances at one instant are ordered by identity, not by sequence (Infrastructure fixture `test_hw03_s_a_view_keeps_its_content_after_later_recording`).
5. **Watermark.** Every response states the authority's recording position N at the read and the selected recording watermark W (N when none is requested). An optional `watermark` request value must satisfy W ≤ N; otherwise HTTP 409 `WATERMARK_AHEAD`. A syntactically valid non-negative decimal above 2^63−1 is ahead of the authority by definition and is refused with 409 `WATERMARK_AHEAD` before it is bound into SQLite (EI7-P7). Malformed, signed or non-canonical values are request-validation failures, HTTP 422 `UNSUPPORTED_SCOPE`.
6. **Declaration at the same watermark.** The declaration state is evaluated at W by the existing EI-6A rule `equity_declared_complete_through`: `NONE`, or `DECLARED` with `complete_through`. An undeclared session is a successful response with `declaration: NONE` and N and W stated. It is not an error, not "no recommendations" and not complete. Recorded-view items carry `covered_by_declaration` (`issued_at <= complete_through(W)`). A session is only ever "declared complete through" a stated instant.
7. **Discovery content and lifecycle per item** (list and detail consistency, 2026-11-21). The authoritative content of a discovery response is the issuance identities and the session recording facts at W: position, watermark, declaration state, recording sequences and coverage. The full lifecycle belongs to the verified recommendation detail. An item may carry an optional lifecycle summary, read by an **independent** `load_lifecycle` call per item, after the session read. Those summaries are not pinned to W, are not atomic with the session read or with one another, and must never be presented as one globally consistent lifecycle observation. Each summary carries its own status; a failed summary is shown as that item's `invalid` or `unavailable` status, never omitted, defaulted or disguised as a successful observation. An issuance-authority failure fails the whole response. The EI-6A and EI-6B transaction semantics are unchanged.
8. **Verification and precedence (EI7-P6).** In order: (1) the whole-ledger check; (2) the recording position and the applicable watermark; (3) the declaration state; (4) the session's bounded recorded count at W; (5) above 50, the typed overflow refusal, before any per-issuance re-derivation; (6) otherwise every listed issuance re-derived and verified exactly as EI-6A verifies it today. A LEDGER failure always takes precedence over overflow. A successful response is never unverified.
9. **EI-6A unchanged.** `EquityRecommendationIssuanceReader`, `session_view`, `session_view_at`, `EquitySessionRecommendationHistory` and their ordering invariants do not change. Today `session_view` returns `None`, with no watermark, for an undeclared session; the new read contract corrects that presentation gap without changing the EI-6A authority.
10. **EI-6C unchanged.** The monitor is never given the discovery port; EI6C-P7 still governs monitoring discovery.

### 13.3 EI7-CF2: approved private read API contract

**APPROVED — 2026-11-20**; refined by EI7-P2, EI7-P7, EI7-P8 and EI7-EC1 on 2026-11-21.

1. **Five essential GET route families:**
   - `GET /equity/health`;
   - `GET /equity/sessions/{exchange}/{date}/recommendations` (declared view);
   - `GET /equity/sessions/{exchange}/{date}/recorded-issuances` (recorded view);
   - `GET /equity/recommendations/{issuance_id}` (verified detail, including the complete authoritative lifecycle timeline);
   - `GET /equity/research/{strategy}/{exchange}/{symbol}/{date}`.

   **Deferred**, each needing a later dated decision: the lookup endpoint, a separate lifecycle endpoint and a generic snapshot endpoint.
2. **Ownership.** Immutable, Application-owned query views. The Application classifies every domain error. API response models are mapped from the views. Equity route modules import no Infrastructure type and catch no Infrastructure error.
3. **Contract identifier.** `contract_id: "northstar.equity-private-read/1"` at the **top level** of every equity success and error envelope, in every example and every contract test (EI7-P8; EI7-FC4). No other identifier is used.
4. **Wire rules.**
   - Every integer and decimal value is a string. No JSON number appears anywhere in the Equity V1 read contract.
   - Integer strings are canonical non-negative base 10: `0`, or a non-zero digit followed by digits, with no sign, leading zero, exponent or separator. This covers recording positions, watermarks, recording sequences, lifecycle positions and event sequences, timeline sequences, quantities and counts. None may lose precision in JavaScript, whose exact range ends at 2^53−1 (9007199254740991), below the SQLite INTEGER maximum of 2^63−1.
   - Decimals (prices, amounts, multipliers) are the exact canonical decimal text of the domain value, never a binary float.
   - Instants are canonical UTC `PointInTime` text; dates are ISO `YYYY-MM-DD`; identifiers and enumeration names are opaque, verbatim strings.
   - Unknown, unavailable, not declared and not queryable are explicit, typed states, never `null`, zero or an empty list. `null` means only "not applicable" or "not stored".
   - No rationale prose is invented from structured data. No `recorded_at`, `last_monitored_at`, fill, execution price or performance figure is present or fabricated.
   - Fixed labels: `evidence_class: "SYNTHETIC"`; `issuance_kind: "MODELED"` and `actionable: false` wherever an issuance is present.
5. **Error envelope.** On equity routes only: `{"contract_id": "northstar.equity-private-read/1", "error": {"code", "message", "retryable", "scope"}}`. No traceback, SQLite text, file path, configuration value or raw request input is returned. Equity request validation must not use a handler that echoes input. Futures and legacy routes are unchanged.
6. **Non-mutating.** GET and HEAD only. No DDL or schema initialization during a request or at equity startup. No generation, issuance, declaration, monitoring, scheduling or clock read. No broker execution and no performance claim.
7. **Route encoding.** `StrategyIdentity` is opaque text and may contain characters, such as `/`, that do not survive as one path segment. The route encoding is a pending technical detail to verify before EI-7E (section 13.10). This record imposes no new, incompatible restriction on strategy identities.

**Status mapping:**

| Code | HTTP | Retryable | Meaning |
| --- | --- | --- | --- |
| `ISSUANCE_NOT_FOUND` | 404 | No | The authority holds no issuance with the requested identity |
| `WATERMARK_AHEAD` | 409 | No | The requested watermark is above the recording position, including any value above 2^63−1 (EI7-P7) |
| `DISCOVERY_LIMIT_EXCEEDED` | 409 | No | More than 50 recorded issuances at the watermark (EI7-P2) |
| `EVIDENCE_CLASS_UNSUPPORTED` | 409 | No | A retrieved snapshot's class is not SYNTHETIC (EI7-EC1) |
| `UNSUPPORTED_SCOPE` | 422 | No | A malformed or unsupported request: exchange, date, symbol, strategy, identity or watermark syntax |
| `PERSISTED_AUTHORITY_INVALID` | 500 | No | A corrupt ledger, declaration or issuance; a failed lineage comparison; a missing or non-`PROPOSED` disposition for an issuance; an unverifiable primary research timeline |
| `LIFECYCLE_HISTORY_INVALID` | 500 | No | Corrupt lifecycle history: fails a detail response; an item status in the lists |
| `DEPENDENCY_UNAVAILABLE` | 503 | Yes | A required reader is unavailable, including missing tables or an unrecoverable hot journal under `mode=ro` |
| `EQUITY_NOT_CONFIGURED` | 503 | No | The Equity read runtime is not configured, when applicable; the exact trigger depends on EI7-CF5 |

- Further source-supported distinctions may be kept where needed, such as the panel statuses of section 13.6.
- **Not errors:** a session with `declaration: NONE` (HTTP 200); a generation status of `NOT_QUERYABLE`, which is never an issuance failure; an UNKNOWN research timeline.

> **Note, 2026-11-28.** Item 7 and the `EQUITY_NOT_CONFIGURED` row are settled at the contract level by [section 14](#14-approved-contracts-ei7-cf3-ei7-cf5-ei7-si1-and-ei7-si2-2026-11-28): the route encoding is canonical base64url of the identity's UTF-8 text, with no new restriction on identities (EI7-CF3-F); `EQUITY_NOT_CONFIGURED` is triggered by an absent Equity database setting (EI7-CF5-D). `PERSISTED_AUTHORITY_INVALID` also covers a permanent SQLite storage-integrity failure (`SQLITE_CORRUPT`, `SQLITE_NOTADB`) through the Application-owned contract of EI7-SI1; no code, status or retryability in the table changes, and no code is added. The five route families and the HEAD rule are refined by EI7-CF3-D: HEAD only where explicitly supported and verified as non-mutating.

> **Note, 2026-11-29.** Item 4's fixed label `evidence_class: "SYNTHETIC"` applies to the session, detail and research bodies. The health success body is exactly `contract_id` and `status: "READABLE"` (EI7E-D02), and the error envelope carries `contract_id` and `error` only ([section 16.17](#1617-governance-clarifications-a-to-c), Clarification A). No code, status or retryability changes.

### 13.4 EI7-CF4: approved integrity, lineage and research-status contract

**APPROVED — 2026-11-20**; refined by EI7-P3, EI7-P5 and EI7-EC1 on 2026-11-21.

**Source-verified facts (feasibility audit, 2026-11-20):**

- The supported generation evaluators are a closed table, `northstar.equity-recommendation-evaluator/1` and `/2` ([ADR-025](../adr/ADR-025-Equity-Intraday-V1-Versioned-Evaluation-and-History-Compatibility.md)). Issuance accepts only `/2`, enforced by a database trigger and by issuance re-derivation on every read. Nothing is migrated; the frozen EI-4C compatibility rules are preserved.
- The generation key is `eirk1`. It binds the strategy, research configuration version, listing, trading date, candidate entry fingerprint, policy-set version and `eirs1` policy-set fingerprint; the evaluator version is not part of it. The issuance identity is `eiris1`, binding the generation key, the proposal fingerprint and MODELED.
- The issued recommendation is reconstructed canonically by `equity_issued_recommendation(disposition)`.
- `load_lifecycle` already checks the whole ledger, re-derives the issuance from its stored disposition and replays the lifecycle in one read transaction, but does not return the disposition. A separate exact-key `load_disposition(issuance.generation_key)` supplies the structured sizing, version and research-reference facts.

**Recommendation detail: required comparisons.** Each must hold, or the whole detail fails with `PERSISTED_AUTHORITY_INVALID` (`LIFECYCLE_HISTORY_INVALID` for lifecycle history):

| # | Comparison |
| --- | --- |
| 1 | The issuance's generation key equals the exact-key disposition's key; the disposition exists and is `PROPOSED` |
| 2 | Strategy |
| 3 | Listing |
| 4 | Trading date |
| 5 | Policy-set version and `eirs1` fingerprint, and the component, timing, listing-eligibility, universe and research-configuration versions |
| 6 | Research candidate reference: decision instant, research decision fingerprint, candidate entry fingerprint, evidence snapshot |
| 7 | Levels and modeled timing |
| 8 | Sizing and risk definition |
| 9 | Evaluator compatibility: the disposition's evaluator is `/2` |
| 10 | `equity_issued_recommendation(disposition)` equals the recorded issued recommendation, identity included |

- **No re-evaluation.** A GET proves the lineage and integrity of stored facts. It does not re-evaluate market history or replay the generation (R-6).
- **Consistency.** The issuance and lifecycle come from one read transaction. The disposition comes from a separate connection over insert-only rows, guarded by comparisons 1 to 10. No cross-connection atomicity is claimed.
- **Exact identity only.** No latest or current policy-set version is inferred, configured or guessed. There is no broad generation-status search.
- **Provenance limits**, stated in the source-of-truth rules and in every presentation of these facts:
  - the historical publication of the policy set before generation cannot be established from persisted facts, because publication history is not stored; the detail shows the bound policy identity, never a publication time;
  - the authenticity of the research candidate against its timeline is established only by the accepted EI-3 rehydration verification (EI3-D13). Without it, the detail shows the frozen candidate reference bound by `eirk1`, labelled as such.

**Research view (EI7-P3, EI7-P5):**

- The persisted research timeline is loaded and verified by EI3-D13 rehydration. If it cannot be verified or rehydrated, the whole research response fails with a typed integrity error; it is never downgraded to UNKNOWN.
- Rehydration uses the stored, authoritative configuration document, never a current configuration or a client-supplied value. A missing or inconsistent required configuration fails the whole research response with a typed integrity error (EI7-FC3).
- Every snapshot retrieved for the research response is gated on its evidence class **before** any research outcome is presented. A non-SYNTHETIC snapshot refuses the whole response with HTTP 409 `EVIDENCE_CLASS_UNSUPPORTED`. The existing evaluator's reconstruction of such a snapshot as a `REJECTED` decision is never presented as an ordinary research outcome, and no evidence payload is exposed (EI7-FC3).
- Research outcomes and reasons are shown distinctly, as stored; persisted `NO_SIGNAL` and `REJECTED` outcomes show their authoritative reasons (EI7-FC2).
- When the authority records an issuance for the strategy, listing and date, its exact generation key is used. The disposition must exist, be `PROPOSED` and cite the timeline's candidate entry; otherwise the response fails with `PERSISTED_AUTHORITY_INVALID`.
- Otherwise the generation status is `NOT_QUERYABLE`, with a typed reason. No policy-set version is accepted as a request parameter or taken from configuration, and no disposition or attempt is scanned.
- `NOT_ELIGIBLE` and `UNRESOLVED` are never inferred. They may be shown only when their exact dispositions are authoritatively discoverable; in the EI-7C scope no authorized exact lookup reaches them, so they are not shown (EI7-FC2).
- The absence of generation attempts is never inferred: `NOT_QUERYABLE` says that no lookup was possible, not that nothing was attempted (EI7-FC2).
- The statuses UNKNOWN, `NOT_QUERYABLE`, `PROPOSED`, `NOT_ELIGIBLE`, `UNRESOLVED` and `ISSUED` stay distinct in types, responses and labels.

**UNKNOWN and NOT_QUERYABLE are distinct:**

| State | Meaning |
| --- | --- |
| UNKNOWN | An authorized exact lookup was performed and the authoritative source holds no record; for example, no persisted research timeline for the strategy, listing and date |
| `NOT_QUERYABLE` | The exact identity an authorized lookup needs is not available within the approved scope, so no lookup was performed; the response states why. Not an error and not an issuance failure |

An exact-key lookup that finds nothing means UNKNOWN only where that exact lookup is authorized and available. For an issued recommendation, a missing required disposition is a persisted-authority integrity failure, never UNKNOWN.

### 13.5 Refinements EI7-P1 to EI7-P8

**APPROVED — 2026-11-21.**

| ID | Decision | Supersedes or settles |
| --- | --- | --- |
| EI7-P1 | Recorded view in ascending `recording_sequence`. Declared view in the existing EI-6A order, ascending `(issued_at, recommendation_key)`, the key being the `issuance_id`; the EI-6A history invariants are unchanged. Both may be derived from one verified recording watermark; each keeps its order. Acceptance tests must prove the distinction | The section 8.1 sort key, for the recorded view |
| EI7-P2 | Overflow is HTTP 409 `DISCOVERY_LIMIT_EXCEEDED`: no partial list, no silent truncation; an exact total need not be exposed if it cannot be established authoritatively. The limit of 50 is fixed for this contract version | The section 8.1 open status question; design section 12, "422 (open)" |
| EI7-P3 | Policy-set-based generation lookup is deferred. The EI-7C research view supports a verified persisted timeline, the exact issuance-linked generation identity when an authoritative issuance exists, `NOT_QUERYABLE` otherwise, and distinct research outcomes and reasons. No policy-set request parameter; no scan of dispositions or attempts; no guessed current or latest version. Broader generation discovery needs separate governance | Section 8.4, generation status without an issuance, and its open question |
| EI7-P4 | A narrowly scoped, reader-only Protocol for the snapshot dependency of the existing research rehydration, exposing only the read it needs. No fake `issue()` or other write method to satisfy an existing ABC; no change to the write-side contract or to research decision semantics. Whether the existing runtime `isinstance` validation can safely accept the structural Protocol, preserving every writer-capable implementation, is verified within a separately authorized EI-7C, which alone may make the limited change to EI-3C Application code | New |
| EI7-P5 | A primary research timeline that cannot be verified or rehydrated fails the whole research response with a typed integrity error. In a recommendation detail, optional research context may show an `invalid` or `unavailable` panel only while the required issuance, lifecycle and generation lineage stays authoritative; evidence required for identity or lineage fails the whole detail. No invented provenance; required corruption is never UNKNOWN | The section 8.4 open question on research-origin corruption |
| EI7-P6 | Discovery precedence: ledger; position and watermark; declaration state; bounded count; overflow before per-issuance re-derivation; otherwise complete verification. A LEDGER failure precedes overflow. Accepted limitation: overflow may be returned before an individual row's corruption is discovered; a success is never unverified; EI-6A verification of successful reads is not weakened | New |
| EI7-P7 | A syntactically valid non-negative decimal watermark above 2^63−1 is ahead of the recorded authority: HTTP 409 `WATERMARK_AHEAD`, refused before SQLite binding, so no Python `OverflowError` escapes. Malformed, signed, non-canonical or unsupported syntax receives the request-validation error, HTTP 422 | Section 8.2, "watermarks as non-negative integers" (refined) |
| EI7-P8 | The contract identifier is exactly `northstar.equity-private-read/1`, used consistently in response and error contracts, examples and contract tests | Section 8.2, `contract: "northstar.equity-api/1"`, and the feasibility audit's identical suggestion |

### 13.6 EI7-EC1: SYNTHETIC evidence-class enforcement

**APPROVED — 2026-11-21.** A refinement of R-10, enforced server-side:

| Condition | Result |
| --- | --- |
| A cited optional snapshot cannot be found | An explicit `unavailable` evidence panel (`EVIDENCE_NOT_FOUND`), only while every mandatory issuance, lifecycle and generation fact is verified |
| A cited ancillary snapshot is corrupt, and the corruption does not compromise required identity, lineage or domain authority | An explicit `invalid` evidence panel; its content withheld |
| Corrupt evidence compromises required provenance | The whole response fails (`PERSISTED_AUTHORITY_INVALID`) |
| A snapshot is retrieved and its class is not SYNTHETIC | The affected response is refused with HTTP 409 `EVIDENCE_CLASS_UNSUPPORTED`. Its contents are not exposed, its class is never converted to SYNTHETIC, and it is never presented as a missing optional snapshot |

- An evidence-class refusal stays distinguishable from persisted-authority corruption (500) and from a missing snapshot (panel).
- It is an evidence policy, not an access decision. The user-authentication boundary is EI7-CF3 and is unaffected.

### 13.7 Superseded proposal text

The text below stays in place, marked by dated notes, and no longer governs.

| Location | Superseded text | Governing text |
| --- | --- | --- |
| Section 8.1, sort key | `(issued_at, issuance_id)` for both views; `recording_sequence` not the sort key | EI7-P1: the recorded view by `recording_sequence`; the declared view unchanged |
| Section 8.1, open questions | The limit; the overflow status | 50; HTTP 409 (EI7-P2) |
| Section 8.2, serializers | `contract: "northstar.equity-api/1"` | `contract_id: "northstar.equity-private-read/1"` (EI7-P8) |
| Section 8.2, precision | Exact decimal strings for prices, quantities and amounts | Every integer and decimal a string; no JSON numbers (section 13.3) |
| Section 8.2, request validation | Watermarks as non-negative integers | Canonical decimal strings; above 2^63−1 is 409 (EI7-P7) |
| Section 8.4, generation status without an issuance | Derived from a policy-set version; otherwise UNKNOWN | `NOT_QUERYABLE` unless an issuance-linked key exists (EI7-P3) |
| Section 8.4, optional-field degradation | Research-origin and snapshot panels report `invalid` or `unavailable` for any failure | EI7-P5 and EI7-EC1: an unverifiable primary timeline fails the research response; a non-SYNTHETIC snapshot refuses the response with 409 |
| Design sections 6.1, 9, 11, 12, 16, 18, 19 and 20 | The corresponding proposals | [Design section 23](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#23-approved-contract-reconciliation-2026-11-21), through dated notes in each |

### 13.8 Approved EI-7C scope and read-only ports

**Minimal EI-7C scope (still NOT AUTHORIZED):** the Application views and query use cases behind the five route families; the recorded-session read port; the verified detail with the comparisons of section 13.4; the research view of EI7-P3; typed errors; test doubles; architecture tests.

| Port (Application) | Kind | Purpose |
| --- | --- | --- |
| `EquityRecordedSessionIssuanceReader` | New, read-only | The bounded recorded-session read of section 13.2 |
| `EquityIntradayResearchTimelineReader` | New, read-only | Load a stored research timeline; the existing timeline store also appends |
| `EquityCandleEvidenceSnapshotReader` | New, read-only | Get a snapshot; the existing snapshot store also issues (EI7-P4) |
| `EquityRecommendationLifecycleReader` | Existing, reused | The verified issuance and lifecycle |
| `EquityRecommendationIssuanceReader` | Existing, reused | `load_issuance`; `load_session_issuance` |
| `EquityRecommendationGenerationRecordReader` | Existing, reused | Exact-key `load_disposition` |
| `EquitySyntheticPolicyCatalogReader` | **Deferred** (EI7-P3) | Only for a future, separately governed policy-set-based lookup |

- Port names are proposals (section 11). The new ports are separate from the existing ones, so no existing implementation or test double must change.
- **EI7-P4 authorization rule (EI7-FC6):** "The narrow P4 compatibility change is eligible for implementation within a separately owner-authorized EI-7C Application slice. It is not authorized by EI-7B Docs PR-1."
- **EI-7D (still NOT AUTHORIZED)** supplies the read-only Infrastructure adapters: `mode=ro`; `PRAGMA query_only = ON`, confirmed; no DDL and no schema creation on any read; reuse of the existing verified decoders; typed unavailability and integrity failures; real-SQLite equivalence and restart tests. No write-capable reader adapter is introduced; the existing adapters stay the write authorities.

> **Note, 2026-11-28.** "Still NOT AUTHORIZED" above records the state on 2026-11-21. EI-7C and EI-7D were authorized on 2026-11-21 and merged (section 9, rows of 2026-11-28). EI7-SI1 adds one Application-owned error contract to this scope, delivered by SI-A and applied to the EI-7D adapters by SI-B, each separately authorized ([section 14.4](#144-ei7-si1-approved-storage-engine-integrity-classification)).

### 13.9 Accepted limitations

In addition to section 7, which stays in force:

- an over-limit session may be refused for overflow before a corrupt individual issuance row is discovered (EI7-P6); a success is never unverified;
- because both presentations come from one bounded read, a session with more than 50 recorded issuances at W is refused in the declared view too, even if fewer are declared (approved, EI7-FC1); such a session can be inspected only issuance by issuance through the detail read;
- every discovery and detail read checks the whole ledger, so its cost grows with the ledger; optional per-item lifecycle summaries are up to 50 further independent reads, not atomic with the session read or with one another (section 13.2, item 7);
- full unissued-generation history is not observable in EI-7C: `NOT_ELIGIBLE` and `UNRESOLVED` dispositions of unissued candidates, and every generation attempt, stay invisible (EI7-FC2);
- the stored research configuration has no fingerprint of its own; its identity is verified through its canonical document, its strategy and version columns, the timeline identity document and the re-derived decision and entry fingerprints (EI7-FC3);
- the disposition is read on a separate connection; no cross-connection atomicity;
- the historical publication of a policy set cannot be established from persisted facts;
- research-candidate authenticity requires EI3-D13 rehydration;
- generation outcomes other than an issued `PROPOSED` disposition, and attempts without a disposition, are not discoverable in EI-7C;
- lifecycles have no watermark; `position` lets a client detect change;
- a `mode=ro` reader cannot recover a hot rollback journal (EI-6C L8);
- no time of recording and no monitoring time exist, so none is shown.

> **Note, 2026-11-28.** Further limitations accepted with EI7-CF3, EI7-CF5, EI7-SI1 and EI7-SI2 are in [section 14.8](#148-accepted-limitations).

### 13.10 Pending technical details and outstanding decisions

| Item | Status | Needed before |
| --- | --- | --- |
| Route encoding of `StrategyIdentity` as a path segment | PENDING TECHNICAL DETAIL | EI-7E |
| Whether the runtime check in `rehydrate_equity_intraday_research_timeline` (today `isinstance` against `EquityCandleEvidenceSnapshotStore`) can accept the reader-only Protocol, with its compatibility tests (EI7-P4) | Direction **APPROVED — 2026-11-21** (EI7-FC6); the code-level verification stays a PENDING TECHNICAL DETAIL of the authorized slice | EI-7C research use case |
| The research configuration identity that rehydration requires | **SETTLED — 2026-11-21** (EI7-FC3): the stored authoritative configuration document, verified; never a current or client-supplied configuration | — |
| An explicit evidence-class check of the snapshots read for the research response | **SETTLED — 2026-11-21** (EI7-FC3): class gating before any outcome presentation; 409 on non-SYNTHETIC | — |
| `contract_id` placement; `recording_position` and `recording_watermark` names and meaning; `EQUITY_NOT_CONFIGURED` retryability | **SETTLED — 2026-11-21** (EI7-FC4) | — |
| The typed reasons of `NOT_QUERYABLE`; panel and item status names; the remaining response field names | PENDING TECHNICAL DETAIL (semantics approved) | EI-7C contract tests |
| The trigger of `EQUITY_NOT_CONFIGURED` | Depends on EI7-CF5 | EI-7E |
| A strategy filter once a second strategy exists; the limit if EI0-D5 approves a larger universe | **OPEN** | A future dated decision |
| Policy-set-based generation lookup | Deferred by EI7-P3; separate governance | — |
| EI7-CF3 private access enforcement; EI7-CF5 database runtime configuration and startup isolation | **PROPOSED — PENDING OWNER APPROVAL** | EI-7E |
| EI7-CF6 Web navigation and presentation | **PROPOSED — PENDING OWNER APPROVAL** | EI-7F |
| EI7-CF7 synthetic operator workflow | **PROPOSED — PENDING OWNER APPROVAL**; operator CLI **NOT AUTHORIZED** | EI-7G; EI7-N22 |
| EI4-C4 | **PENDING** | — |

> **Note, 2026-11-28.** The table above is not rewritten. Three of its rows are settled at the contract level on 2026-11-28: the route encoding of `StrategyIdentity` (direction **APPROVED — 2026-11-28**, EI7-CF3-F; its padding, length and response-echo details are technical closure items); the trigger of `EQUITY_NOT_CONFIGURED` (**SETTLED — 2026-11-28**, EI7-CF5-D: the Equity database setting is absent); and EI7-CF3 and EI7-CF5 (**APPROVED — 2026-11-28**). The remaining implementation details are listed in [section 14.7](#147-technical-closure-items). The EI7-CF6, EI7-CF7, strategy-filter, policy-set lookup and EI4-C4 rows are unchanged.

> **Note, 2026-11-28 (EI-7E technical-closure governance documentation).** The route-encoding details left open in the note above (padding, length and response echo) are settled by EI7E-D07A: unpadded base64url, no Application-defined maximum length (transport limits only), and responses carry the decoded canonical identity ([section 15.8](#158-ei7e-d07a-and-ei7e-d07b-strategy-encoding-and-unexpected-failures)).

> **Note, 2026-11-29.** The EI7-CF6 row above is settled: **APPROVED — 2026-11-29**, as amended by EI7-CF6-1 to EI7-CF6-12 ([section 16](#16-approved-ei7-cf6-and-ei-7f-decisions-2026-11-29)). The EI7-CF7, strategy-filter, policy-set lookup and EI4-C4 rows are unchanged.

> **Note, 2026-11-29 (EI-7G G0).** The EI7-CF7 row above is settled: **APPROVED — 2026-11-29**, as amended by EI7-CF7-1 to EI7-CF7-10 ([section 17](#17-approved-ei7-cf7-synthetic-operator-decisions-2026-11-29)); the operator CLI stays **NOT AUTHORIZED** until EI-7G G2 is separately authorized. The strategy-filter, policy-set lookup and EI4-C4 rows are unchanged.

### 13.11 Status

| Item | Status |
| --- | --- |
| R-1 to R-12 | **APPROVED — 2026-11-15** |
| EI7-CF1, EI7-CF2, EI7-CF4 | **APPROVED — 2026-11-20** |
| EI7-P1 to EI7-P8; EI7-EC1 | **APPROVED — 2026-11-21** |
| EI7-FC1 to EI7-FC6 | **APPROVED — 2026-11-21** (EI7-FC5 accepted) |
| EI7-P4 code change | Eligible within a separately owner-authorized EI-7C; **NOT AUTHORIZED** by EI-7B Docs PR-1 |
| EI7-CF3, EI7-CF5, EI7-CF6, EI7-CF7 | **PROPOSED — PENDING OWNER APPROVAL** |
| EI-7C to EI-7H | **NOT AUTHORIZED** |
| EI7-N01 to EI7-N24 | **PLANNED — NOT TESTED** (24) |
| EI-6B E1 to E9; EI-6C L1 to L13 | In force |
| EI-6C follow-ups F1 to F10 | **NOT AUTHORIZED** |
| EI4-C4 | **PENDING** |
| Unchanged boundaries | Single host; synthetic-only evidence; MODELED-only issuance; no cross-connection atomicity; no durable monitoring-run provenance; no broker execution, orders or fills; no real or provider market-data activation; no scheduler; no deployment change; no EI-8 performance claim |

> **Note, 2026-11-28.** The table above records the state on 2026-11-21. The current status is in [section 14.9](#149-status).

### 13.12 Final owner confirmations EI7-FC1 to EI7-FC6 (2026-11-21)

The owner confirmed six points on **2026-11-21**, labelled C1 to C6 in the instruction. They are recorded here and applied in sections 13.1 to 13.11 and in [design sections 23.2 to 23.10](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2310-final-owner-confirmations-ei7-fc1-to-ei7-fc6). They change no R-1 to R-12, EI7-CF1, EI7-CF2, EI7-CF4, EI7-P1 to EI7-P8 or EI7-EC1 approval; they settle details those approvals left open.

| ID | Owner confirmation | Status | Applied in |
| --- | --- | --- | --- |
| EI7-FC1 | **Discovery overflow scope.** At most 50 recorded issuances per session. Above 50, **both** new EI-7 session projections refuse with HTTP 409 `DISCOVERY_LIMIT_EXCEEDED`; no partial authoritative list. The 50-record restriction applies to the new EI-7 presentation and query layer, not to the historical issuance authority. EI-6A `session_view` behaviour and canonical order are unchanged. An overflow refusal is not a corruption verdict | **APPROVED — 2026-11-21** | Sections 13.2 and 13.9; design 23.2 |
| EI7-FC2 | **Unissued generation visibility.** Persisted `NO_SIGNAL` and `REJECTED` research outcomes show their authoritative reasons. An unissued research candidate without exact generation identity is `NOT_QUERYABLE`. The absence of generation attempts is never inferred. `NOT_ELIGIBLE` and `UNRESOLVED` are shown only when their exact dispositions are authoritatively discoverable. EI-7C adds no policy-set-based generation search, no global disposition browsing and no attempt search. UNKNOWN, `NOT_QUERYABLE`, `PROPOSED`, `NOT_ELIGIBLE`, `UNRESOLVED` and `ISSUED` stay distinct. **Limitation, stated plainly: full unissued-generation history is not observable in EI-7C** | **APPROVED — 2026-11-21** | Sections 13.4 and 13.9; design 23.5 |
| EI7-FC3 | **Research configuration identity and SYNTHETIC evidence.** Persisted research is rehydrated with the stored authoritative configuration document. Its identity, fingerprints and applicable historical relationships are verified. A current configuration or client-supplied guess is never substituted. Missing or inconsistent required configuration is a typed whole-response research integrity failure. A retrieved non-SYNTHETIC snapshot is refused explicitly with HTTP 409 `EVIDENCE_CLASS_UNSUPPORTED`; the existing evaluator's reconstruction of unsupported evidence as an ordinary `REJECTED` outcome is never displayed; evidence payloads are not leaked or reclassified as SYNTHETIC. Optional evidence-panel degradation stays permitted only while required provenance is intact. Future tests must prove class gating before outcome presentation | **APPROVED — 2026-11-21** | Sections 13.4, 13.9 and 13.10; design 23.5 and 23.8 |
| EI7-FC4 | **Contract conventions.** `EQUITY_NOT_CONFIGURED` is HTTP 503 with `retryable: false`. `contract_id` is at the top level of success and error envelopes. The identifier is exactly `northstar.equity-private-read/1`. `recording_position` is the observed authoritative ledger position N. `recording_watermark` is the requested or selected replay boundary W. Both are canonical exact decimal strings on the JSON wire; the no-JSON-numbers rule stands | **APPROVED — 2026-11-21** | Sections 13.2, 13.3 and 13.10; design 23.1 and 23.3 |
| EI7-FC5 | **Source-document provenance.** The owner-approved CF contract package is not present in the six local repositories. This record cites the explicit owner decisions of 2026-11-20 and 2026-11-21, the source-feasibility audit, the merged EI-7B governance and the verified current source contracts. It does not claim that the package was opened, read or committed | **ACCEPTED — 2026-11-21** | Section 13.1 |
| EI7-FC6 | **P4 Protocol authorization.** A reader-only Protocol may be introduced for research rehydration. Existing valid writer-capable stores stay compatible. A fake `issue()` is forbidden. `runtime_checkable` Protocol validation alone does not prove runtime behaviour. Future EI-7C tests cover compliant and non-compliant implementations, structural acceptance and preserved rehydration semantics. Exact rule: "The narrow P4 compatibility change is eligible for implementation within a separately owner-authorized EI-7C Application slice. It is not authorized by EI-7B Docs PR-1." | **APPROVED — 2026-11-21** | Sections 9, 13.8 and 13.11; design 18 (note) and 23.6 |

**Source facts behind EI7-FC3** (verified read-only at the commits of section 3):

- the timeline row binds `strategy` and `configuration_version` to its canonical `configuration_document`, and its identity document embeds the same configuration (Infrastructure `sqlite_equity_intraday_research_timeline_schema.py`, lines 69 to 81);
- the stored configuration has **no fingerprint of its own**. "Fingerprint" verification therefore means the decision and entry fingerprints that EI3-D13 rehydration re-derives, together with the exact canonical-document comparison that `rehydrate_equity_intraday_research_timeline` already performs (it raises `EquityIntradayResearchTimelineConfigurationConflictError` on a mismatch);
- for an issued recommendation, the applicable historical relationship is the research configuration version bound into `eirk1` and the configuration in the disposition's decoded inputs, which must equal the stored timeline's;
- the existing evaluator turns a non-SYNTHETIC snapshot into a `REJECTED` decision with reason `EVIDENCE_NOT_SYNTHETIC` (Application `evaluate_equity_intraday_research.py`, line 649), so the evidence-class gate must run before any re-derived outcome is used or presented.

**List and detail consistency** (verified 2026-11-21 against section 13.2 and design sections 11.3, 13 and 23.2): no EI-7 text promises an atomic lifecycle snapshot across the listed issuances. Discovery is authoritative for issuance identity and session recording facts at W. The full lifecycle belongs to the verified detail, whose issuance and lifecycle come from one read transaction. Optional per-item summaries are independent reads, not atomic with W or with one another, and each failure is an explicit item status.

## 14. Approved contracts EI7-CF3, EI7-CF5, EI7-SI1 and EI7-SI2 (2026-11-28)

This section records owner approvals given after section 13 was written. Sections 1 to 13 are not rewritten; dated notes there point here. Where earlier proposal text in this register or in the [design](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md) differs from this section, **this section governs**. Nothing in section 13 is changed: R-1 to R-12, EI7-CF1, EI7-CF2, EI7-CF4, EI7-P1 to EI7-P8, EI7-EC1 and EI7-FC1 to EI7-FC6 stand as approved. The engineering mechanics are in [design section 24](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#24-approved-private-access-runtime-and-storage-integrity-design-2026-11-28). **These are contract approvals. Nothing here is implemented, and nothing here authorizes an implementation or a deployment change.**

### 14.1 Approval record

| Date | Decision | Status |
| --- | --- | --- |
| 2026-11-15 | R-1 to R-12 | **APPROVED — 2026-11-15**, unchanged |
| 2026-11-20 | EI7-CF1, EI7-CF2, EI7-CF4 | **APPROVED — 2026-11-20**, unchanged |
| 2026-11-21 | EI7-P1 to EI7-P8; EI7-EC1; EI7-FC1 to EI7-FC6 | **APPROVED — 2026-11-21** (EI7-FC5 **ACCEPTED — 2026-11-21**), unchanged |
| 2026-11-28 | EI7-CF3, private access and deployment security | **APPROVED — 2026-11-28** |
| 2026-11-28 | EI7-CF5, separate Equity database configuration and strictly read-only runtime | **APPROVED — 2026-11-28** |
| 2026-11-28 | EI7-SI1, a dedicated permanent storage-integrity error contract | **APPROVED — 2026-11-28** |
| 2026-11-28 | EI7-SI2, accepted integrity-check coverage without whole-file verification on ordinary GET requests | **APPROVED — 2026-11-28** |
| — | EI7-CF6, EI7-CF7 | **PROPOSED — PENDING OWNER APPROVAL**, unchanged |

- **Source.** The owner's EI-7E governance instruction of 2026-11-28, which states the four decisions. No separate owner working document was read; nothing is attributed to one. The decisions are recorded from the instruction text; the source facts cited below were verified read-only on 2026-11-28 at northstar-core `29bd34a`, northstar-application `16bb21a`, northstar-infrastructure `caa2c46`, northstar-api `7ad37f5`, northstar-web `5aeb94c` and northstar-docs `1e8138c`.
- **Engineering evidence behind EI7-SI1 and EI7-SI2.** The EI-7D final pre-PR audit (2026-11-23), whose read-only adapters are merged at `caa2c46`, found that every SQLite engine failure, `SQLITE_CORRUPT` and `SQLITE_NOTADB` included, reaches EI-7C as the reader family's unavailability error and so as retryable `DEPENDENCY_UNAVAILABLE`; that the accepted issuance and lifecycle integrity errors accept only their record categories (ISSUANCE, DECLARATION, LEDGER; EVENT, HISTORY, WINDOW); that the EI-7C snapshot integrity error asserts that a stored snapshot exists; and that corruption on a page no query touches is not detected. The audit stopped short of an Application change. These are findings of that audit, not acceptance evidence.
- **Not authorized:** SI-A, SI-B, EI-7E, EI-7F, EI-7G, EI-7H; any Caddy, bind, CORS, documentation-route, compose or other deployment change; broker or market-data integration; database creation, migration or file moves.

> **Note, 2026-11-29.** The EI7-CF6 row of the table above records the state on 2026-11-28. EI7-CF6 was approved on 2026-11-29 ([section 16.1](#161-approval-record-and-scope)); EI7-CF7 stays pending.

> **Note, 2026-11-29 (EI-7G G0).** The EI7-CF7 row of the table above records the state on 2026-11-28. EI7-CF7 was approved on 2026-11-29 ([section 17.1](#171-approval-record-and-scope)).

### 14.2 EI7-CF3: approved private access contract

**APPROVED — 2026-11-28.** Refines R-5; supersedes the proposal of [section 8.3](#83-ei7-cf3-private-access-enforcement) where they differ.

- **Previously open.** The exact environment and route-enforcement contracts (section 8.3): bind, topology, allow-list, documentation routes, same or separate process, read-only file mount, and whether the CME stack serves Equity.
- **Approved decision:**

| Part | Decision |
| --- | --- |
| EI7-CF3-A Topology | Owner browser → SSH tunnel → Caddy private gateway → Northstar API on loopback → Application read queries → Infrastructure read-only SQLite adapters. The deployment must prevent any access that bypasses this gateway. Caddy basic authentication is the private authentication mechanism. No in-application bearer-token architecture is approved, and no general public or subscriber service is authorized |
| EI7-CF3-B Network binding | A loopback-only private exposure model. The recommended backend listener is `127.0.0.1`. Existing Futures binding, port and composition are not silently changed, and are verified before EI-7E implementation. A shared listener or application composition that would expose Equity routes without the gateway fails the private-access acceptance requirements. External direct reachability of the backend is a deployment blocker |
| EI7-CF3-C Authentication | Caddy basic authentication protects every private route. Credentials are never committed, logged or returned in a response body. Access uses the approved SSH-tunnel model; basic authentication over unprotected public HTTP is not acceptable |
| EI7-CF3-D Default-deny routes | Only the five approved Equity GET route families of [section 13.3](#133-ei7-cf2-approved-private-read-api-contract) are exposed, with their approved query parameters, including the `watermark` semantics of section 13.2. No snapshot, separate lifecycle, generic browse or write route. HEAD is permitted only where explicitly supported and verified as non-mutating; otherwise it is denied. Every other method and path is denied by default, without a permissive wildcard that could expose future routes |
| EI7-CF3-E API documentation | `/docs`, `/redoc` and `/openapi.json` are disabled or unreachable **at the application boundary**; hiding them at the gateway alone is insufficient. Their actual behaviour is verified in EI-7E |
| EI7-CF3-F Strategy identity encoding | A valid `StrategyIdentity` may contain `/` and is not restricted further. The route segment is the canonical base64url encoding of the identity's UTF-8 text, one segment, with a canonical round trip and validation through the existing `StrategyIdentity` only; there is no second identity authority. Invalid encodings are request-validation failures |
| EI7-CF3-G Same-origin access | The initial browser experience uses the authenticated same-origin gateway. No wildcard CORS. The browser never needs the backend's internal listener |
| EI7-CF3-H Security verification | The negative tests of [design section 24.13](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2413-security-and-failure-tests) are required; they stay planned until executed in the implementing slice |

- **Rationale.** Reuses the private boundary already deployed for the Indian Futures stack (Caddy basic authentication, host-loopback publication, SSH tunnel, exact-path GET allow-list; `deploy/india/Caddyfile`, `deploy/india/compose.yaml`), and makes "private by deployment" checkable at both the gateway and the application.
- **Non-goals.** No in-app authentication, user accounts, tokens or roles; no public or multi-user service; no new route family; no write route; no change to Futures routes; no deployment change by this record.
- **Known limitations.** Privacy is a deployment condition, not intrinsic authentication (R-5): an API process run outside the boundary is unprotected. Source facts verified on 2026-11-28 that EI-7E must resolve, not assume: the API entry point hard-codes `0.0.0.0:8000` (`northstar_api/__init__.py`), which in the Indian stack listens only inside a container with no published port, behind Caddy published on host loopback; the CME stack's Caddy publishes ports 80 and 443 and proxies every `/api/*` path (`deploy/Caddyfile`), so Equity routes added to the shared application would be reachable there without a default-deny allow-list; FastAPI's documentation routes are on today (`northstar_api/app.py`).
- **Implementation dependency.** EI-7E, after SI-A and SI-B are merged (section 14.6); any deployment change needs its own authorization.
- **Required acceptance evidence.** EI7-N18 and the EI7-CF3 items of [design section 24.14](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2414-acceptance-reconciliation), executed in EI-7E (application boundary) and evidenced against the deployed topology before exposure.

> **Note, 2026-11-28 (EI-7E technical-closure governance documentation).** EI7-CF3 stands unchanged. Its closure items are settled at the governance level by [section 15](#15-ei-7e-technical-closure-decisions-d-01-to-d-07-2026-11-28):
> - the CME exposure is resolved at the architecture-decision level by EI7E-D01: a dedicated Equity application in a separate process, absent from the shared application that the CME stack serves. Nothing is deployed;
> - the container application of the loopback model is the approved direction EI7E-D03, subject to deployment verification;
> - documentation routes are disabled in the dedicated Equity application only, so Futures is unchanged (EI7E-D01);
> - the strategy encoding details are EI7E-D07A.
>
> GET only in V1: HEAD is not enabled without a separate, verified approval.

### 14.3 EI7-CF5: approved Equity runtime and database contract

**APPROVED — 2026-11-28.** Refines R-4 and R-7; supersedes the proposal of [section 8.5](#85-ei7-cf5-database-and-adr-clarification) where they differ.

- **Previously open.** The setting name, file location conventions, a read-only file mount, startup isolation and the trigger of `EQUITY_NOT_CONFIGURED` (sections 8.5 and 13.10).
- **Approved decision:**

| Part | Decision |
| --- | --- |
| EI7-CF5-A Separate database authority | Equity uses an explicitly configured SQLite file distinct from the Futures file. No implicit fallback to the Futures database, no combined Equity and Futures schema or migration, no global database discovery |
| EI7-CF5-B Explicit configuration | A dedicated Equity SQLite path setting. Proposed name `NORTHSTAR_EQUITY_SQLITE_PATH`. Verified 2026-11-28: no Equity setting exists; Futures-specific settings use the `NORTHSTAR_FUTURES_` prefix; the Futures file is `NORTHSTAR_DATABASE`, parsed as a path (`northstar_api/settings.py`); no variable of that name exists, so it conflicts with no setting. It replaces the example `NORTHSTAR_EQUITY_DATABASE` of section 8.5. EI-7E confirms the spelling as a technical closure item |
| EI7-CF5-C Startup behaviour | Constructing the Equity read-only adapters opens no database, creates no file, initializes no schema, applies no migration, issues no recommendation, records no lifecycle event, triggers no monitoring, writes no evidence and attempts no journal recovery. An unconfigured Equity runtime never falls back to a writable database |
| EI7-CF5-D Unconfigured runtime | Equity requests are refused with `EQUITY_NOT_CONFIGURED`, HTTP 503, `retryable: false` (EI7-FC4), never answered as an empty but healthy database. The top-level identifier stays `contract_id: "northstar.equity-private-read/1"` |
| EI7-CF5-E Health | `GET /equity/health` is a narrowly scoped, non-mutating dependency probe. It distinguishes configured and safely readable; not configured; dependency unavailable; and integrity failure where detectable. A successful health response never claims that every page is valid, every recommendation verified, every lifecycle audited, the Equity universe complete, or broker or market data available. It is never a writer-driven schema initialization and carries no unrelated application metric. Body fields not already specified are part of the EI-7E wire-contract closure, within the approved error envelope |
| EI7-CF5-F Journal mode | The initial verified operating model is SQLite's rollback journal. WAL-mode databases are refused by the EI-7D readers. Residual limitation: the WAL header check runs before SQLite opens the file, so a concurrent mode transition between the two is not eliminated by the check alone. Deployment validation and journal-mode operating controls are required before API exposure. No claim of unconditional filesystem non-mutation across unsupported modes. `immutable=1`, automatic recovery and any read-write fallback are not authorized |
| EI7-CF5-G Hot journal | A hot rollback journal that needs recovery is a typed dependency unavailability. The read-only runtime never repairs or recovers it by a write; recovery stays outside the GET path, in an appropriately authorized existing write workflow |
| EI7-CF5-H Futures compatibility | Existing Futures behaviour is retained. The Futures runtime initializes its own schema at startup (`build_database_runtime`, `northstar_api/runtime.py`), so the API **process** is not described as write-free; the newly exposed **Equity read stack** stays read-only |

- **Rationale.** Makes R-7's separation enforceable at configuration time, keeps the R-4 read-only boundary true from construction to response, and records the EI-7D operating model (rollback journal; WAL refused; hot journal unavailable) as the governing one.
- **Non-goals.** No Equity database creation, migration or file move; no WAL support; no recovery in a read path; no change to the Futures settings or to the Futures schema initialization.
- **Known limitations.** The header-check-to-open race (EI7-CF5-F); a hot journal makes reads unavailable until a writer recovers it (EI-6C L8); readers delay writers' commits under the rollback journal; two files to back up, with no cross-file consistency.
- **Implementation dependency.** EI-7E, after SI-A and SI-B; deployment journal-mode controls before exposure.
- **Required acceptance evidence.** EI7-N12, N17 and N20 items of [design section 24.14](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2414-acceptance-reconciliation): unconfigured, missing-file, missing-table, hot-journal and WAL cases; no write at construction, startup or request; Futures regression unchanged.

> **Note, 2026-11-28 (EI-7E technical-closure governance documentation).** EI7-CF5 stands unchanged. The closure items on its setting (spelling `NORTHSTAR_EQUITY_SQLITE_PATH` confirmed; a whitespace-only value means not configured) and on a read-only mount are settled by EI7E-D04. The health probe's location, read and body are settled by EI7E-D02. Operational exposure is prohibited until an Equity database is provisioned and its provisioning and recovery are authorized and verified (EI7E-D05). See [section 15](#15-ei-7e-technical-closure-decisions-d-01-to-d-07-2026-11-28).

### 14.4 EI7-SI1: approved storage-engine integrity classification

**APPROVED — 2026-11-28.** Closes the question exposed by the EI-7D audit (section 14.1).

- **Previously open.** The merged EI-7D read-only adapters map SQLite engine-level corruption through the reader-family unavailability errors, so `SQLITE_CORRUPT` and `SQLITE_NOTADB` can reach EI-7C as retryable `DEPENDENCY_UNAVAILABLE`. The existing issuance and lifecycle integrity categories describe decoded-authority failures, not database-engine failures, and must not be overloaded.
- **Approved decision.**
  - A dedicated, **Application-owned**, typed permanent storage-integrity contract represents a permanent failure of the storage read boundary. Tentative name `EquityReadStorageIntegrityError`; the name and module are finalized in SI-A under existing naming conventions.
  - It never requires pretending that a specific issuance, lifecycle or snapshot exists when SQLite cannot establish that fact.
  - EI-7C maps it to the existing code `PERSISTED_AUTHORITY_INVALID`: HTTP 500, not retryable, a safe fixed public message, no raw SQLite text, no database path and no stored payload. HTTP serialization stays with EI-7E. **No new public error code is introduced.**
  - Classification:

| SQLite condition | Classification |
| --- | --- |
| `SQLITE_CORRUPT` | Permanent storage-integrity error |
| `SQLITE_NOTADB` | Permanent unusable-storage error: the configured storage target is unusable without intervention. It may indicate a misconfigured path rather than literal corruption; the classification does not diagnose the cause |
| `SQLITE_BUSY` | Dependency unavailable |
| `SQLITE_LOCKED` | Dependency unavailable |
| `SQLITE_CANTOPEN` | Dependency unavailable |
| `SQLITE_READONLY_ROLLBACK` (hot journal) | Dependency unavailable |
| Missing required tables | Dependency unavailable, under the approved initial contract |

  - SI-B detects these by SQLite result codes, including extended codes, never by matching human-readable messages, and keeps the original exception safely for internal diagnosis.
  - Implementation order: **SI-A** (Application compatibility: the typed contract and EI-7C handling, no Infrastructure change), then **SI-B** (Infrastructure compatibility: the EI-7D read-only adapters raise the contract, no Application change). Each needs a separate owner authorization.
  - The existing EI-6A, EI-6B, EI-4D and older write-side adapters keep their behaviour unless separately authorized. No existing authority error enumeration is modified to fit the new error.
- **Rationale.** Keeps permanent corruption from being presented as a retryable outage, without misusing record-level categories or asserting facts SQLite cannot establish, and reuses the approved public vocabulary.
- **Non-goals.** No new public code; no change to the EI-6A or EI-6B error categories; no change to writer adapters; no repair; no full-file check (EI7-SI2).
- **Known limitations.** `SQLITE_NOTADB` cannot distinguish a misconfigured path from damaged storage. Detection covers only what each operation reads (EI7-SI2). Until SI-A and SI-B are merged, the EI-7D behaviour recorded in section 14.1 stays in force and EI-7E is not ready (section 14.6).
- **Implementation dependency.** SI-A, then SI-B, then EI-7E.
- **Required acceptance evidence (planned, not verified by this record).** `SQLITE_CORRUPT`; `SQLITE_NOTADB`; busy and locked failures; a missing file and missing tables; propagation through the session, detail and research queries and the optional lifecycle summaries; no raw internal message leakage; correct retryable semantics; writer-side backward compatibility; the read-only adapters' non-mutation preserved ([design section 24.10](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2410-storage-engine-error-compatibility-contract)).

### 14.5 EI7-SI2: approved integrity-check coverage

**APPROVED — 2026-11-28.**

- **Previously open.** Whether ordinary GET requests must prove the integrity of the whole database file.
- **Approved decision.**
  - The read-only adapters verify the authoritative data each operation accesses, under its existing accepted contract. They do not promise to detect corruption on pages no query accesses.
  - The EI-7D whole-ledger issuance verification stays required and is not weakened (EI7-P6).
  - No full `PRAGMA integrity_check` on every GET. No background integrity automation, automatic repair service, monitoring scheduler, periodic maintenance job or implicit startup repair. Any future offline or periodic integrity inspection needs separate governance.
  - **Communication rule.** A successfully verified query result, a healthy read dependency and a database-wide integrity certification are different claims and are never conflated in health responses, logs or user-interface language.
- **Rationale.** Per-request whole-file checks would make every GET cost proportional to the file and add no authority the verified decoders do not already provide for the data presented.
- **Non-goals.** Integrity certification; scheduled checks; repair.
- **Known limitations.** Corruption outside the pages a request reads stays undetected by that request, and a healthy probe says nothing about it.
- **Implementation dependency.** None of its own; it constrains SI-B, EI-7E (health) and EI-7F (language).
- **Required acceptance evidence.** The health and wording items of [design section 24.14](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2414-acceptance-reconciliation); the existing whole-ledger tests stay green.

### 14.6 Implementation order and gates

| Stage | Slice | Repository | Precondition | Status |
| --- | --- | --- | --- | --- |
| 1 | EI-7E governance documentation PR (this record) | northstar-docs | Owner review | **AUTHORIZED, 2026-11-28** (documentation only) |
| 2 | SI-A Application compatibility: the typed permanent storage-integrity contract and EI-7C handling; no Infrastructure change | northstar-application | Stage 1 merged; separate owner authorization | **NOT AUTHORIZED** |
| 3 | SI-B Infrastructure compatibility: the EI-7D read-only adapters classify SQLite engine failures with the SI-A contract; no Application change | northstar-infrastructure | SI-A merged; separate owner authorization | **NOT AUTHORIZED** |
| 4 | EI-7E private API: the five GET families and the EI7-CF3 and EI7-CF5 runtime and security contracts | northstar-api | SI-A and SI-B merged and their compatibility verified; separate owner authorization | **NOT AUTHORIZED** |
| 5 | EI-7F Web | northstar-web | EI7-CF6 approved; separate owner authorization | **NOT AUTHORIZED** |
| 6 | EI-7G operator CLI; EI-7H end-to-end acceptance | northstar-api; all | Separate governance (EI7-CF7) and authorization | **NOT AUTHORIZED**; EI-7H **not accepted** |

**EI-7E stop conditions.** EI-7E stops and reports, rather than deciding, if: a route or composition would expose Equity routes outside the approved gateway, including through the CME stack's `/api/*` proxy; the backend would be reachable directly from outside the host; documentation routes cannot be disabled at the application boundary without an unreviewed Futures-visible change; the health probe would need a write, a schema initialization, a route family beyond the five, or an Application port beyond SI-A; the Equity setting would fall back to the Futures file; `StrategyIdentity` encoding would need a restriction on valid identities; SI-A or SI-B is not merged; or any GET path would reach a writer.

> **Note, 2026-11-28 (EI-7E technical-closure governance documentation).** The table and stop conditions above are not rewritten. SI-A and SI-B are merged. EI7E-D02 approves the Application probe port that the condition "an Application port beyond SI-A" refers to. That port is delivered by P1 and P2 before E1, so it is no longer a reason to stop; a probe that needs anything beyond EI7E-D02 still is. Every other stop condition stands. The current gates are [section 15.9](#159-dependency-and-authorization-gates): G, then P1, P2, E1, D1 and V1, each separately authorized.

> **Note, 2026-11-29 (EI-7F F0 CF6 governance closure).** Stage 5's precondition "EI7-CF6 approved" is met: EI7-CF6 was approved on 2026-11-29 ([section 16](#16-approved-ei7-cf6-and-ei-7f-decisions-2026-11-29)). EI-7F is delivered as F0 to F4, and F1 to F4 each still need a separate owner authorization ([section 16.18](#1618-ei-7f-implementation-sequence-and-authorization-gates)). Stage 6 is unchanged: EI7-CF7 stays pending.

> **Note, 2026-11-29 (EI-7G G0 CF7 governance closure).** Stage 6's governance precondition "Separate governance (EI7-CF7)" is met: EI7-CF7 was approved on 2026-11-29 ([section 17](#17-approved-ei7-cf7-synthetic-operator-decisions-2026-11-29)). EI-7G is delivered as EI-7G G0 to G2 and EI-7H as EI-7H H1 and H2, each still needing a separate owner authorization ([section 17.12](#1712-implementation-sequence-and-authorization-gates)). EI-7H is not accepted.

### 14.7 Technical closure items

Implementation details the approvals leave to the named slice. Each is settled within the approved contract, stated in that slice's PR, and needs an owner decision only if it cannot be.

| Item | Bound | Slice |
| --- | --- | --- |
| Final name and module of the storage-integrity error, and its relation to the reader-family errors, such that no unavailability handler can receive it first and present it as retryable | EI7-SI1 | SI-A |
| Presentation of a storage-integrity failure met in an optional read (an evidence panel, a per-item lifecycle summary): whole-response `PERSISTED_AUTHORITY_INVALID` or the panel's or item's `invalid` status; never `unavailable`, never retryable, never silent | EI7-SI1; EI7-EC1; section 13.2 item 7 | SI-A |
| Mapping of EI-7D's pre-open refusals that carry no SQLite code (an unreadable or unresolvable path; a WAL-mode file): today dependency unavailability, kept unless the owner decides otherwise | EI7-SI1; EI7-CF5-F | SI-B |
| Exact spelling of the Equity setting (`NORTHSTAR_EQUITY_SQLITE_PATH` proposed); treatment of a set but empty value; file location conventions; whether the API container mounts the Equity file read-only | EI7-CF5-A to EI7-CF5-D | EI-7E |
| Health probe: its location given that Equity route modules import no Infrastructure type (section 13.3 item 2), the exact read it performs, and its body fields | EI7-CF5-E; EI7-SI2 | EI-7E |
| How the loopback-only model applies to the container topology, where the API listens on the compose network behind Caddy, and the default bind of the non-container entry point, without silently changing Futures behaviour | EI7-CF3-B; EI7-CF5-H | EI-7E |
| Whether disabling the documentation routes applies to the whole process (a Futures-visible change, to be explicit and tested) or only to an Equity-only application | EI7-CF3-E | EI-7E |
| Whether HEAD is supported on the five families, and its non-mutation proof | EI7-CF3-D | EI-7E |
| Treatment of unknown query parameters on the five families | EI7-CF3-D | EI-7E |
| Base64url padding (with or without `=`), maximum segment length, and whether responses echo the decoded identity, the encoded segment or both | EI7-CF3-F | EI-7E |
| How the CME stack is kept from reaching Equity routes (a separately authorized deployment change, or a composition in which they are absent) | EI7-CF3-A; EI7-CF3-B | EI-7E |
| Deployment journal-mode validation and operating controls | EI7-CF5-F | EI-7E deployment |

> **Note, 2026-11-28 (EI-7E technical-closure governance documentation).** The table above is not rewritten. State of each item:

| Item | State |
| --- | --- |
| Storage-integrity error name, module and relations; optional reads | Settled in SI-A as merged: `EquityReadStorageIntegrityError` in `northstar_application.ports`; a failure in an optional read refuses the whole response |
| Pre-open refusals without a SQLite code | Settled in SI-B as merged: kept as dependency unavailability |
| Setting spelling, empty value, read-only mount | **EI7E-D04**; the file location is settled in D1 |
| Health probe location, read and body | **EI7E-D02**: resolved at the governance level, not implemented (P1, P2, E1) |
| Loopback model in the container topology | **EI7E-D03** (direction, subject to deployment verification). The default bind of the dedicated entry point outside a container stays an E1 item under EI7-CF3-B |
| Documentation routes process-wide or Equity-only | **EI7E-D01**: Equity-only; Futures unchanged |
| HEAD | Not supported in V1; GET only. HEAD is not enabled without a separate, verified approval |
| Unknown query parameters | Still an E1 closure item, within EI7-CF3-D, with no new public code |
| Base64url padding, length, echo | **EI7E-D07A** |
| CME kept from Equity routes | **EI7E-D01**: resolved at the architecture-decision level; nothing deployed |
| Journal-mode validation and controls | Still a D1 and V1 obligation; the read-only mount (EI7E-D04) and the database prerequisite (EI7E-D05) apply |

### 14.8 Accepted limitations

In addition to sections 7 and 13.9, which stay in force:

- privacy depends on deployment: an API process outside the approved boundary is unprotected (R-5; EI7-CF3);
- the WAL header check and the SQLite open are two steps; a concurrent mode transition between them is not eliminated by the check alone (EI7-CF5-F);
- a hot rollback journal makes every Equity read unavailable until an authorized write workflow recovers it (EI7-CF5-G; EI-6C L8);
- the API process as a whole may write the Futures file at startup; only the Equity read stack is read-only (EI7-CF5-H);
- `SQLITE_NOTADB` is reported as unusable storage, whatever its cause (EI7-SI1);
- corruption on pages that no request reads is not detected, and a healthy dependency probe is not an integrity certification (EI7-SI2);
- until SI-A and SI-B are merged, SQLite engine corruption reaches EI-7C as retryable unavailability, as merged in EI-7D (section 14.1).

> **Note, 2026-11-28 (EI-7E technical-closure governance documentation).** The last limitation above no longer applies to the merged code: SI-A and SI-B are merged, so `SQLITE_CORRUPT` and `SQLITE_NOTADB` reach EI-7C as the permanent storage-integrity contract. The others stay in force. Further limitations and deployment blockers are in [section 15.10](#1510-source-facts-residual-limitations-and-deployment-blockers).

### 14.9 Status

| Item | Status |
| --- | --- |
| R-1 to R-12 | **APPROVED — 2026-11-15** |
| EI7-CF1, EI7-CF2, EI7-CF4 | **APPROVED — 2026-11-20** |
| EI7-P1 to EI7-P8; EI7-EC1; EI7-FC1 to EI7-FC6 | **APPROVED — 2026-11-21** (EI7-FC5 accepted) |
| EI7-CF3, EI7-CF5, EI7-SI1, EI7-SI2 | **APPROVED — 2026-11-28** |
| EI7-CF6, EI7-CF7 | **PROPOSED — PENDING OWNER APPROVAL** |
| EI-7C | Authorized 2026-11-21; merged (#100, `16bb21a`); no acceptance record here |
| EI-7D | Authorized 2026-11-21; merged (#70, `caa2c46`); no acceptance record here |
| SI-A, SI-B, EI-7E, EI-7F, EI-7G, EI-7H | **NOT AUTHORIZED** |
| EI7-N01 to EI7-N24 | **PLANNED — NOT TESTED** (24) |
| Technical closure items | Section 14.7, each with its slice |
| EI-6B E1 to E9; EI-6C L1 to L13 | In force |
| EI-6C follow-ups F1 to F10 | **NOT AUTHORIZED** |
| EI4-C4 | **PENDING** |
| Unchanged boundaries | Single host; synthetic-only evidence; MODELED-only issuance; no cross-connection atomicity; no durable monitoring-run provenance; no broker execution, orders or fills; no real or provider market-data activation; no scheduler; no deployment change; no EI-8 performance claim |

> **Note, 2026-11-28 (EI-7E technical-closure governance documentation).** The table above records the state when section 14 was written. SI-A and SI-B have since been authorized and merged, and the technical-closure decisions EI7E-D01 to EI7E-D07B are approved. The current status is in [section 15.12](#1512-status-and-implementation-handoff).

## 15. EI-7E technical closure decisions D-01 to D-07 (2026-11-28)

This section records owner approvals given after section 14 was written, following the EI-7E read-only technical-closure audit. Sections 1 to 14 are not rewritten; dated notes there point here. Where earlier text in this register or in the [design](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md) differs from this section, **this section governs**. The decisions **supplement** EI7-CF3, EI7-CF5, EI7-SI1 and EI7-SI2 and every approval of section 13; they replace none of them. The engineering mechanics are in [design section 25](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#25-ei-7e-approved-technical-closure-architecture-2026-11-28). **These are governance contracts only. Nothing here is implemented, and nothing here authorizes the P1, P2, E1, D1 or V1 slices, any deployment change or any EI-7 acceptance.**

### 15.1 Approval record and scope

| Item | Value |
| --- | --- |
| Decision package | EI-7E Technical Closure — D-01 through D-07 |
| Approval date | 2026-11-28 |
| Status | **APPROVED — 2026-11-28** |
| Scope | Governance contracts only |

| ID | Owner label | Decision | Status |
| --- | --- | --- | --- |
| EI7E-D01 | D-01 | Dedicated Equity API application in a separate process ([section 15.2](#152-ei7e-d01-dedicated-equity-api-application)) | **APPROVED — 2026-11-28** |
| EI7E-D02 | D-02 | Application-owned read-only health probe, implemented by an Infrastructure adapter ([section 15.3](#153-ei7e-d02-application-owned-read-only-health-probe)) | **APPROVED — 2026-11-28** |
| EI7E-D03 | D-03 | India private networking direction: the Equity process shares the India Caddy network namespace and binds loopback ([section 15.4](#154-ei7e-d03-india-private-networking)) | **APPROVED — 2026-11-28**, subject to deployment verification |
| EI7E-D04 | D-04 | Dedicated, read-only Equity database ([section 15.5](#155-ei7e-d04-equity-database-isolation)) | **APPROVED — 2026-11-28** |
| EI7E-D05 | D-05 | No operational exposure before an Equity database is provisioned and its provisioning and recovery are authorized and verified ([section 15.6](#156-ei7e-d05-deployable-equity-database-prerequisite)) | **APPROVED — 2026-11-28** |
| EI7E-D06 | D-06 | V1 session lists omit per-item lifecycle summaries ([section 15.7](#157-ei7e-d06-v1-session-lists-without-lifecycle-summaries)) | **APPROVED — 2026-11-28** |
| EI7E-D07A | D-07A | Canonical strategy identity encoding and transport limits ([section 15.8](#158-ei7e-d07a-and-ei7e-d07b-strategy-encoding-and-unexpected-failures)) | **APPROVED — 2026-11-28** |
| EI7E-D07B | D-07B | Unexpected HTTP failure handling ([section 15.8](#158-ei7e-d07a-and-ei7e-d07b-strategy-encoding-and-unexpected-failures)) | **APPROVED — 2026-11-28** |

- **Identifiers.** The owner's instruction labels the decisions D-01 to D-07, with the refinements D-07A and D-07B. They are cited here as **EI7E-D01** to **EI7E-D07B**, as EI7-SI1 is cited for SI-1, so that they are not confused with other `D` identifiers in the Northstar documents (for example EI4-D11, EI5-D1 or the product specification's D1). The engineering slices that follow from them keep the owner's names and are cited as **EI-7E G, P1, P2, E1, D1 and V1** ([section 15.9](#159-dependency-and-authorization-gates)).
- **Source.** The owner's EI-7E technical-closure governance instruction of 2026-11-28, given after the owner reviewed the EI-7E read-only technical-closure audit and its D-07A and D-07B refinements. The decisions are recorded from that instruction; nothing is added to them.
- **Engineering evidence.** The EI-7E read-only technical-closure audit (2026-11-28) inspected all six repositories at northstar-core `29bd34a`, northstar-application `090bb54`, northstar-infrastructure `f65e66a`, northstar-api `7ad37f5`, northstar-web `5aeb94c` and northstar-docs `0d6fe0b`, all on `develop` with clean trees. It changed nothing and ran no Northstar test suite. Besides source inspection, it confirmed the HTTP framework behaviour of the locked FastAPI 0.141.1 and Starlette 1.6.0 with an in-process probe of a throwaway application, run outside every repository. Its findings are engineering evidence, not acceptance evidence ([section 15.10](#1510-source-facts-residual-limitations-and-deployment-blockers)).
- **Not authorized by this record:** the implementation of P1, P2 or E1; the D1 deployment change; the V1 deployment verification; any Caddy, compose, bind, CORS, documentation-route, volume, network or other deployment change; Equity database provisioning, population, copying, recovery or repair; any Equity writer; EI-7F, EI-7G or EI-7H; and any EI-7 acceptance.

### 15.2 EI7E-D01: dedicated Equity API application

**APPROVED — 2026-11-28.** Settles the EI-7E closure items "how the CME stack is kept from reaching Equity routes" and "whether disabling the documentation routes applies to the whole process or only to an Equity-only application" (section 14.7) in favour of a composition in which the Equity routes are absent from the existing application.

- **Decision.** The private Equity API is implemented as a **dedicated FastAPI application running in a separate process**:
  - its own application factory and entry point;
  - no Equity route registered on, and no Equity application mounted into, the existing Futures application; no Equity path in the existing `create_app().openapi()`;
  - no Equity import and no Equity startup side effect in the existing CME and Futures application composition;
  - its own runtime configuration and its own read-only Equity dependencies;
  - no reuse of the Futures database initialization, and no inherited Futures startup write;
  - no Equity issuer, recorder, writer, monitor or scheduler.
- **Source-derived rationale** (northstar-api `7ad37f5`; [section 15.10](#1510-source-facts-residual-limitations-and-deployment-blockers)): the CME Caddyfile proxies every `/api/*` request to the existing API; the CME and Indian stacks build their API images from the same recipe; the shared Futures application serves the FastAPI documentation routes; its startup initializes the Futures schema. Equity routes added to that application could therefore be reached through the CME stack. A dedicated composition keeps them absent from the CME application by construction.
- **Futures compatibility.** Unchanged: the Futures `create_app`, its lifespan and startup schema initialization, the existing Futures and legacy routes, CME routing, the Futures settings, CORS, OpenAPI and documentation routes, and the existing `northstar-api` entry point.
- **Boundary.** EI7E-D01 is an architecture decision only. The dedicated application is introduced by a separately authorized E1 PR. No deployment is authorized.

### 15.3 EI7E-D02: Application-owned read-only health probe

**APPROVED — 2026-11-28.** Settles the EI-7E closure item "health probe: its location, the exact read it performs, and its body fields" (section 14.7). It approves the Application port for which the stop condition of section 14.6 ("an Application port beyond SI-A") would otherwise have required EI-7E to stop.

- **Decision.** `GET /equity/health` uses an **Application-owned, read-only dependency-probe port**, implemented by an **Infrastructure SQLite adapter** and consumed by the dedicated Equity runtime:

| Slice | Repository | Delivers |
| --- | --- | --- |
| P1 | northstar-application | The read-only health or dependency-probe contract and its typed outcomes |
| P2 | northstar-infrastructure | Its implementation through the existing EI-7D strictly read-only SQLite transaction machinery |
| E1 | northstar-api | The probe consumed through the dedicated Equity runtime |

- Each slice needs its own owner authorization and its own PR ([section 15.9](#159-dependency-and-authorization-gates)).
- **The probe may:** open the configured database through the existing strictly read-only mechanism; confirm its read-only guarantees, including `query_only`; check that the required Equity schema tables exist; and return a narrowly defined readable, unavailable or integrity outcome. Its operations are bounded and non-mutating.
- **The probe must not:** create a database; initialize a schema; run a migration; scan recommendation history; enumerate issuances; recover a journal; repair storage; generate or issue recommendations; monitor; run a database-wide `PRAGMA integrity_check`; or claim comprehensive database integrity.
- **HTTP contract.** Failure responses use the approved error envelope with fixed messages (section 13.3):

| Outcome | HTTP | Body |
| --- | --- | --- |
| Readable | 200 | `{"contract_id": "northstar.equity-private-read/1", "status": "READABLE"}` |
| Not configured | 503 | Error envelope, `EQUITY_NOT_CONFIGURED`, `retryable: false` |
| Dependency unavailable | 503 | Error envelope, `DEPENDENCY_UNAVAILABLE`, `retryable: true` |
| Permanent storage-integrity failure | 500 | Error envelope, `PERSISTED_AUTHORITY_INVALID`, `retryable: false` |

- **What READABLE does not mean:** database-wide integrity; complete historical coverage; fully verified issuance history; market-data availability; broker connectivity; real execution; trading performance; or operational readiness (EI7-SI2).
- **Restriction.** The API never executes SQLite SQL and never imports internal Infrastructure connection helpers to implement health. No arbitrary snapshot or issuance lookup substitutes for the approved probe.
- **Stop rule.** If P1 or P2 cannot meet this behaviour, the slice stops and a new owner decision is sought.

### 15.4 EI7E-D03: India private networking

**APPROVED — 2026-11-28** as the India deployment architecture direction, **subject to deployment verification**. Settles, for the dedicated Equity process, the EI-7E closure item "how the loopback-only model applies to the container topology" (section 14.7).

- **Intended topology:**
  - a dedicated Equity API process;
  - it shares the network namespace of the India Caddy container (the equivalent of `network_mode: "service:india-web"`, provided the deployment source and Compose behaviour support it) and binds `127.0.0.1` on a dedicated, non-conflicting port;
  - Caddy is the intended HTTP ingress; the host publishes no Equity backend port;
  - India Caddy stays reachable only through the approved host-loopback SSH-tunnel arrangement;
  - Caddy basic authentication protects the approved Equity requests, under an anchored GET allow-list with default deny.
- **The port number is not fixed here.** It is settled by the separately authorized D1 deployment slice, after verification.
- **Distinction.** A container-local `0.0.0.0` listener is not public host exposure, but it does **not** satisfy the approved loopback direction for the dedicated Equity process.
- **Futures unchanged.** The existing Futures listener (`northstar-api` on `0.0.0.0:8000` inside `india-api`) is not changed by EI7E-D03.
- **Deployment acceptance required before operational exposure** (D1 and V1, separately authorized):
  1. Caddy reaches Equity;
  2. Equity binds only to the loopback interface of the shared namespace;
  3. `india-operations` cannot reach Equity directly;
  4. no other non-gateway container can bypass the access boundary;
  5. no Equity port is published on the host;
  6. unauthenticated access is denied;
  7. unapproved paths and methods are denied;
  8. SSH-tunnel access works as intended;
  9. Equity restart and service lifecycle behaviour are acceptable;
  10. the existing Futures services stay functional.

### 15.5 EI7E-D04: Equity database isolation

**APPROVED — 2026-11-28.** Settles the EI-7E closure items on the setting's spelling, a set but empty value and a read-only mount (section 14.7), within EI7-CF5-A to EI7-CF5-D.

- **Setting.** `NORTHSTAR_EQUITY_SQLITE_PATH` (spelling confirmed). No fallback to `NORTHSTAR_DATABASE`. A missing or whitespace-only value means **not configured** (`EQUITY_NOT_CONFIGURED`). A configured but unavailable database is never presented as an empty, valid database.
- **Deployment requirements:** dedicated Equity storage; a read-only mount in the Equity runtime; no Futures database volume mounted in the Equity container; no dependency on the Futures database configuration; no writable fallback; no Equity schema creation or migration on API startup; no startup monitoring, issuance or generation. Reads use the EI-7D strictly read-only SQLite access.
- **Path safety, as E1 acceptance obligations** (not implemented):
  - validate the configuration without opening a writable database;
  - handle missing and empty values, relative paths, equivalent spellings, symbolic links and accidental aliasing with the Futures database;
  - refuse an ambiguous relative path rather than discover a database from an arbitrary working directory;
  - when both database settings are present, prevent an evident resolved-path or same-file collision without changing either database.
- The deployment container should not be given the Futures path or volume at all.

### 15.6 EI7E-D05: deployable Equity database prerequisite

**APPROVED — 2026-11-28.**

- **Decision.** The operational Equity API is not exposed until an appropriate Equity database exists and its **provisioning and recovery** are authorized and verified.
- **Known limitation.** The audit found no separately provisioned operational Equity database. Existing synthetic persistence tests and disposable fixtures are not an approved deployment database.
- **Permitted before deployment**, each once separately authorized: P1 and P2 implementation and tests; E1 code-only implementation; disposable synthetic SQLite fixtures for integration testing; Application and Infrastructure regression tests; non-deployed security and serialization tests.
- **Not permitted without separate authorization:** operational Equity exposure; production database provisioning; copying existing databases into an operational Equity volume; an unapproved Equity writer; unapproved recovery or repair; treating test fixtures as operational authority; claiming operational readiness from code tests alone.
- **Provisioning ownership** is not assigned to EI-7G automatically; EI-7G stays separately governed (EI7-CF7). Ownership, procedures, journal recovery, source authority and acceptance evidence are settled by a later explicit authorization. A D1 deployment PR must not provision or populate an Equity database.

> **Note, 2026-11-30 (EI7E-D05-G).** EI7E-D05 stands unchanged and stays **not satisfied**. The owner has since decided its model, provisioning approach, identity and permission principles, verification and sealing requirements, backup and restore policy, and journal and recovery ownership as **EI7E-D05A to EI7E-D05F** ([section 20](#20-ei7e-d05-sealed-synthetic-database-decisions-d05a-to-d05f-2026-11-30)). Their implementation, verification and execution need further separate authorizations.

### 15.7 EI7E-D06: V1 session lists without lifecycle summaries

**APPROVED — 2026-11-28.** Settles, for the V1 HTTP projections, the optional per-item lifecycle summary of section 13.2, item 7.

- **Decision.** The V1 HTTP projections of the declared session recommendations and of the recorded session issuances **omit per-item lifecycle summaries**.
- **Preserved:** every approved issuance and discovery identity field; declaration semantics; the N and W distinction; both approved orders; the limit of 50; watermark behaviour.
- **Required:** no per-item lifecycle read is made to build a session list, and no new list-level lifecycle status is introduced. The recommendation detail keeps the approved full lifecycle projection.
- **Unchanged:** the Application lifecycle-summary capability (`GetEquityLifecycleSummaryUseCase`, EI-7C) stays available where authorized; it is not deleted or modified.
- **Rationale.** No additional per-item reads, no summary-missing ambiguity and no additional list-level dependency failures in the first private release. No rule is invented for a listed issuance whose summary would be missing, because V1 lists do not request summaries.
- This is a V1 HTTP presentation choice. It changes no persisted issuance or lifecycle authority.

### 15.8 EI7E-D07A and EI7E-D07B: strategy encoding and unexpected failures

**EI7E-D07A — canonical strategy identity encoding. APPROVED — 2026-11-28.** Settles the EI-7E closure item on base64url padding, maximum segment length and response echo (sections 13.10 and 14.7), within EI7-CF3-F.

- **Encoding.** The `{strategy}` segment is the **unpadded** RFC 4648 section 5 base64url encoding of the canonical `StrategyIdentity` UTF-8 bytes, using only `A`–`Z`, `a`–`z`, `0`–`9`, `_` and `-`, with no `=` padding.
- **Decoding**, in order:
  1. reject characters outside the alphabet;
  2. reject padding;
  3. decode with strict base64url validation;
  4. re-encode to the canonical unpadded form;
  5. require the re-encoded form to equal the original segment, so non-canonical trailing bits are refused;
  6. decode UTF-8 strictly;
  7. construct the Core `StrategyIdentity`;
  8. require its canonical text to equal the decoded text exactly;
  9. reject empty and non-canonical identities;
  10. on any failure, answer HTTP 422 `UNSUPPORTED_SCOPE` without echoing the rejected input.

  No permissive decoder is used.
- **Response.** The response carries the decoded canonical identity supplied by the authoritative Application view, never the encoded segment in its place.
- **Length.** No new Application-defined maximum identity length; Core imposes none. HTTP servers, gateways and request-line buffers impose transport limits; these are **transport limitations, not domain-identity restrictions**. The audit observed an h11 request-head limit of about 16 KiB in the inspected environment; that is implementation-specific evidence to be verified, not a universal or permanent API guarantee. A valid identity is never silently truncated. No Core identity change is authorized.
- **Required future tests:** identities containing `/`; Unicode; `+`, `=` and `%`; empty segments; padding; invalid UTF-8; non-canonical trailing bits; non-canonical whitespace; encoded separators; percent-encoding interactions; safe response echo.

**EI7E-D07B — unexpected HTTP failures. APPROVED — 2026-11-28.**

- **Contracted errors.** Every recognized Equity domain, configuration, validation and dependency failure uses the approved error envelope, `{"contract_id": "northstar.equity-private-read/1", "error": {"code", "message", "retryable", "scope"}}`, with a fixed, safe, API-owned message. The approved mapping of section 13.3 and EI7-CF5-D is unchanged:
  - `ISSUANCE_NOT_FOUND`: 404;
  - `WATERMARK_AHEAD`, `DISCOVERY_LIMIT_EXCEEDED`, `EVIDENCE_CLASS_UNSUPPORTED`: 409;
  - `UNSUPPORTED_SCOPE`: 422;
  - `PERSISTED_AUTHORITY_INVALID`, `LIFECYCLE_HISTORY_INVALID`: 500;
  - `DEPENDENCY_UNAVAILABLE`: 503, retryable;
  - `EQUITY_NOT_CONFIGURED`: 503, not retryable.

  **No public error code is added.**
- **Unexpected, unclassified failures** return HTTP 500 with a fixed generic response: no traceback, SQL, file path, configuration or credential; no request input; no chained exception cause. A programming error is never labelled `PERSISTED_AUTHORITY_INVALID` without evidence of a persisted-authority failure. The generic response is an explicit **non-contract fallback**, not a member of the approved domain-error vocabulary. Its exact safe representation is fixed in E1, keeping that distinction. This refines section 13.3, item 5, for failures outside the vocabulary only.
- **Framework errors.** Unknown paths and unsupported methods may keep their safely handled framework 404 and 405 responses and are never mapped to a business-domain error. `debug` is disabled on the dedicated Equity application.
- **E1 obligation.** E1 tests the fallback and shows that internal diagnostics never reach a public response. No logging change is authorized by this record.

### 15.9 Dependency and authorization gates

| Slice | Repository | Proposed branch | Proposed commit | Depends on | Scope | Authorization |
| --- | --- | --- | --- | --- | --- | --- |
| G | northstar-docs | `docs/ei7e-technical-closure-decisions` | — | — | This record of EI7E-D01 to EI7E-D07B (register section 15; design section 25) | **AUTHORIZED, 2026-11-28** (documentation only); **READY FOR OWNER REVIEW**, uncommitted; not merged |
| P1 | northstar-application | `feature/ei7e-p1-equity-read-probe-port` | `feat(equity): add read-only dependency probe port` | G merged | The Application-owned read-only probe port and its typed contract (EI7E-D02) | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized; not implemented |
| P2 | northstar-infrastructure | `feature/ei7e-p2-sqlite-read-probe` | `feat(equity): add read-only SQLite dependency probe` | P1 merged | The strictly read-only SQLite probe implementing the P1 port | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized; not implemented |
| E1 | northstar-api | `feature/ei7e-private-equity-api` | `feat(api): add private read-only Equity API application` | G, P1 and P2 merged | The dedicated Equity application, runtime, setting, serializers, codecs, handlers, the five GET families and their tests. No change to the existing Futures application, to CME or to any deployment file; no new write authority | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized; not implemented |
| D1 | northstar-api (`deploy/india/` only) | `feature/ei7e-india-equity-gateway` | `feat(deploy): expose private Equity API through the India gateway` | E1 merged; the approved deployment prerequisites | India-only service composition, networking, read-only mount and gateway rules (EI7E-D03, EI7E-D04). CME unchanged. No database provisioning (EI7E-D05) | **SEPARATE DEPLOYMENT AUTHORIZATION REQUIRED**; not authorized |
| V1 | Authorized deployment machine | — | — | D1; the EI7E-D05 prerequisites | Deployment verification of section 15.4 and of [design section 25.12](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2512-acceptance-and-negative-test-matrix) | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized |

- Order: **G → P1 → P2 → E1 → D1 → V1**. CI checks out sibling repositories at `develop`, so each slice merges only after the slices it depends on.
- No operational exposure until security, connectivity, database provenance and the read-only controls are verified (EI7E-D05).
- EI-7F (EI7-CF6 pending), EI-7G (EI7-CF7 pending) and EI-7H stay separately governed and **NOT AUTHORIZED**.

> **Note, 2026-11-29 (EI-7F F0 CF6 governance closure).** The table above was accurate when written and is not rewritten. Later state, verified in [section 16.16](#1616-ei7f-d15-merged-milestone-status-reconciliation):
> - G was merged as northstar-docs #74 (`05ed8b8`); P1 as northstar-application #102 (`1d17499`); P2 as northstar-infrastructure #72 (`8c3090c`); E1 as northstar-api #45 (`5dcfe63`). Each was separately authorized.
> - D1 has so far been delivered only as **D1-A**, a separately authorized configuration-preparation slice: northstar-api #46 (`fa02976`; feature commit `9e9db5e`, `feat(deploy): stage inactive private Equity gateway configuration`), on the branch `feature/ei7e-d1a-india-equity-gateway-config`. It stages an inactive opt-in overlay and Caddyfile and changes no active deployment file. **The D1 activation and V1 stay NOT AUTHORIZED.**
> - EI7-CF6 is approved (section 16); EI-7F F1 to F4 each still need a separate authorization. EI-7G (EI7-CF7 pending) and EI-7H stay **NOT AUTHORIZED**.

>
> **Note, 2026-11-29 (EI-7G G0).** EI-7F F1 to F4 have since been merged, and EI7-CF7 is approved ([section 17](#17-approved-ei7-cf7-synthetic-operator-decisions-2026-11-29)). EI-7G and EI-7H continue as the separately authorized slices of section 17.12. The D1 activation and V1 stay **NOT AUTHORIZED**.

### 15.10 Source facts, residual limitations and deployment blockers

**Verified source facts** (EI-7E audit; northstar-api `7ad37f5` unless stated). They are source facts, not deployment evidence:

| # | Fact | Source |
| --- | --- | --- |
| 1 | The CME Caddy publishes ports 80 and 443 and forwards every `/api/*` path and method to the shared API | `deploy/Caddyfile`; `deploy/compose.yaml` |
| 2 | The existing Futures FastAPI application serves `/docs`, `/redoc` and `/openapi.json` | `northstar_api/app.py` |
| 3 | The Futures startup initializes the Futures schema | `northstar_api/runtime.py` (`build_database_runtime`) |
| 4 | The India Caddy is published only on host loopback, `127.0.0.1:${NORTHSTAR_INDIA_WEB_PORT:-8081}` | `deploy/india/compose.yaml` |
| 5 | `india-api`, `india-operations` and `india-web` share the India project's default network, so `india-operations` can reach the Futures API without Caddy | `deploy/india/compose.yaml` (no `networks` key) |
| 6 | The India gateway has no recorded deployment acceptance: the `northstar-web:india` image, Caddy validation, and the `india-api` and `india-web` startup and health check are "Not recorded" | [Indian Futures Deployment Runbook, section 2](../operations/Indian-Futures-Deployment-Runbook.md#deployment-machine-validation-status) |
| 7 | No separate operational Equity database is provisioned, and no Equity writer is authorized (EI7-CF7 pending; EI-7G not authorized) | All six repositories |
| 8 | A hot rollback journal is refused as dependency unavailability and cannot be repaired by the read-only API | northstar-infrastructure `f65e66a`, `sqlite_equity_read_only.py` |
| 9 | The WAL header check and the SQLite open are two steps (EI7-CF5-F) | Same |
| 10 | Behaviour that deployment tests must verify. FastAPI GET routes answer HEAD with 405. Trailing-slash redirects, on by default, build their location from the `Host` header, which behind the gateway's prefix stripping leaves the `/api` path space. The default validation handler echoes input. Unknown query parameters are ignored, and a repeated parameter keeps its last value. uvicorn decodes `%2F` before routing. The web image uses the floating `caddy:2-alpine` tag, so Caddy matcher semantics must be verified against the deployed version | FastAPI 0.141.1, Starlette 1.6.0, uvicorn 0.52.4 with h11 (`uv.lock`); `deploy/Dockerfile.web` |

**Approved design** (not implemented): EI7E-D01 to EI7E-D07B, with the mechanics of [design section 25](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#25-ei-7e-approved-technical-closure-architecture-2026-11-28).

**Remaining deployment obligations** (D1 and V1, separately authorized):
- the ten checks of section 15.4;
- the anchored GET allow-list and default deny at the India gateway;
- the read-only mount, and the absence of the Futures volume and settings in the Equity container (EI7E-D04);
- journal-mode validation and operating controls (EI7-CF5-F);
- the gateway's handling of credentials, encoded paths, case and redirects;
- the database provisioning and recovery prerequisites of EI7E-D05.

No Caddy rule has been changed.

**Accepted limitations**, in addition to sections 7, 13.9 and 14.8, which stay in force:

- READABLE health is a healthy read dependency, never an integrity certification (EI7-SI2); corruption on pages no request reads stays undetected;
- strategy identities are bounded in practice by transport limits, not by any domain restriction (EI7E-D07A);
- V1 session lists carry no lifecycle state; the lifecycle is seen in the detail (EI7E-D06);
- a hot journal makes Equity reads unavailable until an authorized recovery workflow exists, and none is authorized for the Equity file (EI7E-D05);
- the WAL check-to-open race (EI7-CF5-F) stays; once deployed, the read-only mount is expected to mitigate it, which V1 must verify.

**Deployment blockers:**
- EI7E-D05: no provisioned database, and provisioning and recovery are unauthorized;
- D1 and V1 are not authorized;
- the India gateway's own deployment acceptance is not recorded.

> **Note, 2026-11-29.** "No Caddy rule has been changed" stays true of the active rules. D1-A (northstar-api #46) added a **staged, inactive** `deploy/india/Caddyfile.equity.staged` and an opt-in Compose overlay, read only when explicitly selected; the active `deploy/india/Caddyfile` and `deploy/india/compose.yaml` are unchanged. Every deployment blocker above stands. The staged gateway pattern refuses dot-only symbols; their support stays **OPEN** for the D1 activation review ([section 16.17](#1617-governance-clarifications-a-to-c), Clarification B).

> **Note, 2026-11-29 (EI-7G G0).** Source fact 7 above stays true of the code: EI7-CF7 is now approved ([section 17](#17-approved-ei7-cf7-synthetic-operator-decisions-2026-11-29)), but no Equity writer is implemented or authorized yet (EI-7G G2 needs a separate authorization), and the operator, once built, writes only explicit development targets; provisioning an operational Equity database stays EI7E-D05 (EI7-CF7-2).

### 15.11 Acceptance responsibilities

EI7-N01 to EI7-N24 stay **PLANNED — NOT TESTED** for full EI-7 acceptance. The third reconciliation, which names for each scenario the existing layer evidence and the evidence still owed by P1 and P2, E1, D1 and V1, and EI-7F and EI-7H, is in [design section 25.12](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2512-acceptance-and-negative-test-matrix). No scenario is added, removed or renumbered, and no result is recorded.

### 15.12 Status and implementation handoff

| Item | Status |
| --- | --- |
| R-1 to R-12 | **APPROVED — 2026-11-15** |
| EI7-CF1, EI7-CF2, EI7-CF4 | **APPROVED — 2026-11-20** |
| EI7-P1 to EI7-P8; EI7-EC1; EI7-FC1 to EI7-FC6 | **APPROVED — 2026-11-21** (EI7-FC5 accepted) |
| EI7-CF3, EI7-CF5, EI7-SI1, EI7-SI2 | **APPROVED — 2026-11-28** |
| EI7E-D01 to EI7E-D07B | **APPROVED — 2026-11-28** (governance contracts only) |
| EI7-CF6, EI7-CF7 | **PROPOSED — PENDING OWNER APPROVAL** |
| EI-7C | Authorized 2026-11-21; merged (#100, `16bb21a`); no acceptance record here |
| EI-7D | Authorized 2026-11-21; merged (#70, `caa2c46`); no acceptance record here |
| SI-A | Separately authorized by the owner; merged (northstar-application #101, `090bb54`, 2026-11-28); no acceptance record here |
| SI-B | Separately authorized by the owner; merged (northstar-infrastructure #71, `f65e66a`, 2026-11-28); no acceptance record here |
| EI-7E G (this record) | **AUTHORIZED, 2026-11-28** (documentation only); READY FOR OWNER REVIEW; not merged |
| EI-7E P1, P2, E1 | **NOT AUTHORIZED**; not implemented |
| EI-7E D1, V1 | **NOT AUTHORIZED**; no deployment change made |
| EI-7F, EI-7G, EI-7H | **NOT AUTHORIZED**; EI-7H not accepted |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |
| EI7-N01 to EI7-N24 | **PLANNED — NOT TESTED** (24) |
| EI-6B E1 to E9; EI-6C L1 to L13 | In force |
| EI-6C follow-ups F1 to F10 | **NOT AUTHORIZED** |
| EI4-C4 | **PENDING** |
| Unchanged boundaries | Single host; synthetic-only evidence; MODELED-only issuance; no cross-connection atomicity; no durable monitoring-run provenance; no broker execution, orders or fills; no real or provider market-data activation; no scheduler; no deployment change; no EI-8 performance claim |

- **Closure items still open after this record.** Each is settled in its slice within the approved contracts and stated in its PR:
  - the treatment of unknown query parameters on the five families (EI7-CF3-D; no new public code);
  - the default bind of the dedicated entry point outside a container (EI7-CF3-B; section 8.3's "never `0.0.0.0` by default outside a container" stands);
  - the Equity port and file location (D1);
  - journal-mode validation and operating controls (D1, V1).
- **Implementation handoff.** If the owner authorizes it, the next engineering step is P1, against EI7E-D02 and [design section 25.5](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#255-read-only-health-probe).

> **Note, 2026-11-29 (EI-7F F0 CF6 governance closure).** The table and bullets above record the state when section 15 was written. G, P1, P2, E1 and D1-A have since been separately authorized and merged, and EI7-CF6 is approved. The current status is in [section 16.20](#1620-status).

## 16. Approved EI7-CF6 and EI-7F decisions (2026-11-29)

This section records owner approvals given after section 15 was written, following the CF6 / EI-7F read-only governance and Web readiness audit. Sections 1 to 15 are not rewritten; dated notes there point here. Where earlier text in this register or in the [design](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md) differs from this section, **this section governs**. The decisions **supplement** every approval of sections 4 and 13 to 15 and replace none of them. The design mechanics are in [design section 26](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#26-ei-7f-approved-web-navigation-and-presentation-design-2026-11-29). **These are governance decisions only. Nothing here is implemented, and nothing here authorizes F1, F2, F3, F4, T1, EI-7G, EI-7H, D1 activation, V1 or any deployment change.**

### 16.1 Approval record and scope

| Item | Value |
| --- | --- |
| Decision package | CF6 / EI-7F governance closure: CF6-1 to CF6-12 and D-13 to D-15 |
| Approval date | 2026-11-29 |
| Status | **APPROVED — 2026-11-29** |
| Scope | Governance decisions only |

| ID | Owner label | Decision | Status |
| --- | --- | --- | --- |
| EI7-CF6-1 | CF6-1 | Routing architecture ([section 16.2](#162-ei7-cf6-1-routing-architecture)) | **APPROVED — 2026-11-29** |
| EI7-CF6-2 | CF6-2 | Deep links and watermark ([section 16.3](#163-ei7-cf6-2-deep-links-and-watermark)) | **APPROVED — 2026-11-29** |
| EI7-CF6-3 | CF6-3 | Existing legacy view and navigation ([section 16.4](#164-ei7-cf6-3-existing-legacy-view-and-navigation)) | **APPROVED — 2026-11-29** |
| EI7-CF6-4 | CF6-4 | Session layout ([section 16.5](#165-ei7-cf6-4-session-layout)) | **APPROVED — 2026-11-29** |
| EI7-CF6-5 | CF6-5 | Refresh semantics ([section 16.6](#166-ei7-cf6-5-refresh-semantics)) | **APPROVED — 2026-11-29** |
| EI7-CF6-6 | CF6-6 | Retry policy ([section 16.7](#167-ei7-cf6-6-retry-policy)) | **APPROVED — 2026-11-29** |
| EI7-CF6-7 | CF6-7 | Data retention on failure ([section 16.8](#168-ei7-cf6-7-data-retention-on-failure)) | **APPROVED — 2026-11-29** |
| EI7-CF6-8 | CF6-8 | Synthetic and modeled wording; time display ([section 16.9](#169-ei7-cf6-8-synthetic-and-modeled-wording-and-time-display)) | **APPROVED — 2026-11-29** |
| EI7-CF6-9 | CF6-9 | Health presentation ([section 16.10](#1610-ei7-cf6-9-health-presentation)) | **APPROVED — 2026-11-29** |
| EI7-CF6-10 | CF6-10 | Manual research lookup ([section 16.11](#1611-ei7-cf6-10-manual-research-lookup)) | **APPROVED — 2026-11-29** |
| EI7-CF6-11 | CF6-11 | Browser storage ([section 16.12](#1612-ei7-cf6-11-browser-storage)) | **APPROVED — 2026-11-29** |
| EI7-CF6-12 | CF6-12 | Detail versus session watermark ([section 16.13](#1613-ei7-cf6-12-detail-versus-session-watermark)) | **APPROVED — 2026-11-29** |
| EI7F-D13 | D-13 | Local integrated database policy ([section 16.14](#1614-ei7f-d13-local-integrated-database-policy)) | **APPROVED — 2026-11-29** |
| EI7F-D14 | D-14 | Persisted REJECTED evidence gap and T1 ([section 16.15](#1615-ei7f-d14-persisted-rejected-evidence-gap-and-t1)) | **APPROVED — 2026-11-29** |
| EI7F-D15 | D-15 | Merged-milestone status reconciliation ([section 16.16](#1616-ei7f-d15-merged-milestone-status-reconciliation)) | **APPROVED — 2026-11-29** |

- **Identifiers.** The owner's instruction labels the decisions CF6-1 to CF6-12 and D-13 to D-15. The CF6 parts are cited as **EI7-CF6-1** to **EI7-CF6-12**, as the parts of EI7-CF3 are cited as EI7-CF3-A to EI7-CF3-H. The three planning decisions are cited as **EI7F-D13** to **EI7F-D15**, so that they are not confused with the EI-7E technical-closure decisions EI7E-D01 to EI7E-D07B or any other `D` identifier. The EI-7F engineering slices keep the names **F0, F1, F2, F3, F4** and **T1** ([section 16.18](#1618-ei-7f-implementation-sequence-and-authorization-gates)).
- **EI7-CF6 is approved as amended.** The recommended contract of [section 8.6](#86-ei7-cf6-web-navigation-and-response-presentation) is approved as amended by EI7-CF6-1 to EI7-CF6-12. Its items that no decision here changes stand as approved: the detail header and panel set; the timeline content; "Not declared" and "Unknown" never shown as zero; a typed presentation per error code. Its two open questions are settled: the legacy view stays the default (EI7-CF6-3), and the banner wording is fixed (EI7-CF6-8). The proposed Web text of [design section 14](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#14-web-experience) is approved with the same amendments; [design section 26](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#26-ei-7f-approved-web-navigation-and-presentation-design-2026-11-29) governs its mechanics.
- **Unchanged.** The [Product Specification](Equity-Intraday-V1-Product-Specification.md), section 11, keeps its proposed dashboard screens as proposals; EI7-CF6 does not promote them. The Performance screen stays excluded (R-9).
- **Source.** The owner's EI-7F F0 instruction of 2026-11-29, which approves the fifteen decisions as recommended by the CF6 / EI-7F audit. The decisions are recorded from that instruction; nothing is added to them.
- **Engineering evidence.** The CF6 / EI-7F read-only audit (2026-11-29) inspected all six repositories, on `develop` with clean trees, at northstar-core `29bd34a`, northstar-application `1d17499`, northstar-infrastructure `8c3090c`, northstar-api `fa02976`, northstar-web `5aeb94c` and northstar-docs `05ed8b8`. It changed nothing and ran no test suite. Its findings are engineering evidence, not acceptance evidence. The source facts it relied on were re-verified for this record at the same commits.
- **Not authorized by this record:** any Web, API, Application, Infrastructure or Core change; F1 to F4; T1; EI-7G; EI-7H; a development seeding script; D1 activation; V1; Equity database provisioning, population, recovery or repair; any writer, broker or execution feature; any new public error code.

### 16.2 EI7-CF6-1: routing architecture

**APPROVED — 2026-11-29.** Owner label CF6-1. Settles the [section 8.6](#86-ei7-cf6-web-navigation-and-response-presentation) option "extend the existing hash routing, or add a router library", within R-8.

- **Approved behaviour.** EI-7F extends the existing lightweight hash routing of northstar-web. The existing routing model is sufficient. No router library (React Router or an equivalent) is added.
- **Rationale.** R-8 asks for the smallest suitable mechanism and prefers the existing hash routing when sufficient. The approved routes (EI7-CF6-2) are fully expressible in the location hash, whose `hashchange` handling already gives refresh and back and forward support.
- **Compatibility obligations.** The Futures route (`#futures`), the legacy view's behaviour, the existing navigation, browser refresh and back and forward keep working unchanged. The change is additive; the existing application is not redesigned.
- **Exclusions.** No router, state or data-fetching library; no server-side routing; no change to the Futures screens.
- **Acceptance scenarios.** EI7-N19.
- **Slice.** F2 (the route parser itself may be delivered in F1).

### 16.3 EI7-CF6-2: deep links and watermark

**APPROVED — 2026-11-29.** Owner label CF6-2. Settles the route patterns left open by R-8 and the [section 8.6](#86-ei7-cf6-web-navigation-and-response-presentation) deep-link proposal.

- **Approved behaviour.** Four stable Equity hash routes:

| Route | View |
| --- | --- |
| `#/equity` | Session chooser |
| `#/equity/sessions/NSE/{date}` | Session inspection; it may carry `?watermark=W` |
| `#/equity/recommendations/{issuance_id}` | Recommendation detail |
| `#/equity/research/{strategy}/NSE/{symbol}/{date}` | Research |

  - `W` is canonical non-negative decimal text (`0`, or a non-zero digit followed by digits), the syntax E1 accepts. It is kept as text and never converted to a JavaScript number.
  - `{strategy}` is the EI7E-D07A segment: the canonical unpadded RFC 4648 section 5 base64url encoding of the `StrategyIdentity` UTF-8 text. The decoded canonical identity from the API response is what is displayed, never the encoded segment.
  - `{issuance_id}` is the exact source identity text, `eiris1-sha256:` followed by 64 lowercase hexadecimal digits, carried literally. This replaces "the identity URI-encoded" of section 8.6.
  - A session link with W keeps that W across refresh, browser navigation, back and forward, and Retry. A historical link never silently becomes a latest-session request.
- **Rationale.** Stable, shareable URLs (R-8) and exact historical replay (section 13.2, item 5). The segment syntaxes are exactly those E1 decodes, so no second identity rule is introduced.
- **Compatibility obligations.** E1's route templates, query parameters and codecs are unchanged. Only the `watermark` query parameter of the two session routes is ever sent; no other query parameter, pagination or continuation is invented.
- **Exclusions.** No numeric conversion of identities, sequences or watermarks; no Core identity rule; no route for snapshots, lifecycles, lookups or browsing.
- **Acceptance scenarios.** EI7-N13, N15, N19.
- **Slice.** F1 (route parsing and the strategy codec), F2 (sessions), F3 (detail), F4 (research).

### 16.4 EI7-CF6-3: existing legacy view and navigation

**APPROVED — 2026-11-29.** Owner label CF6-3. Settles the [section 8.6](#86-ei7-cf6-web-navigation-and-response-presentation) open question "whether the legacy view stays the default".

- **Approved behaviour.**
  - The existing legacy view stays the default view.
  - Its navigation label becomes **Asset analysis (legacy)**.
  - A separate navigation entry, **Equity Intraday**, opens the new NSE Equity Intraday inspection interface.
  - The existing **Futures** navigation is kept.
- **Rationale.** The legacy view is the US single-asset analyzer of the Alpha. It is a current-state analysis surface, not a recommendation surface (specification section 3.3). Separate labels keep the two from being confused, and keeping the default changes nothing for existing use.
- **Compatibility obligations.** The legacy view's functionality and state preservation are unchanged. The terminology "Asset analysis (legacy)" and "Equity Intraday" is used consistently. Source fact: the legacy view calls `POST /analyze` and `POST /watchlist/refresh` without the `/api` prefix. The India gateway answers neither (`deploy/india/Caddyfile`), so no document or label may claim that the legacy view works through the India gateway.
- **Exclusions.** No redirect of every user into Equity Intraday; Futures is not made the default; the legacy view is not removed or rewritten.
- **Acceptance scenarios.** EI7-N19, N24.
- **Slice.** F2.

### 16.5 EI7-CF6-4: session layout

**APPROVED — 2026-11-29.** Owner label CF6-4. Applies EI7-CF1, EI7-P1, EI7-FC1 and EI7E-D06 to the Web.

- **Approved behaviour.**
  - The declared and recorded views appear together on one session page, both at the same recording watermark W.
  - **Latest session, no W:** the recorded view is requested first, and its `recording_watermark` W is then used to request the declared view. **Historical session, with W:** both views are requested at the requested W.
  - If either request fails, the two projections are not presented as one authoritative state (EI7-CF6-7).
  - The declared view keeps its declaration status, completeness boundary and order. The recorded view keeps its recording-sequence order, the recording position N, W and each item's `covered_by_declaration`. The lists are never merged into an invented order, and coverage is never inferred from recording alone.
  - `declaration.status: NONE` is legitimate HTTP 200 data, shown as **Not declared**, never as an error or an empty database.
  - On `DISCOVERY_LIMIT_EXCEEDED`, the page presents a whole-view refusal stating that the 50-record boundary was exceeded. There is no pagination, truncation or partial list, and no claim of corruption.
  - No detail request is made per session item, and no per-item lifecycle summary is shown (EI7E-D06).
- **Rationale.** Ledger rows with `recording_sequence <= W` are insert-only, so two reads pinned to one W return consistent projections (design section 13, note of 2026-11-21). Two unpinned reads could observe different positions.
- **Compatibility obligations.** The approved orders, the limit of 50, the declaration semantics and the N and W distinction are unchanged (section 13.2).
- **Exclusions.** No list-level lifecycle status; no strategy filter; no cross-session or date-range discovery.
- **Acceptance scenarios.** EI7-N07, N15, N16, N21.
- **Slice.** F2.

### 16.6 EI7-CF6-5: refresh semantics

**APPROVED — 2026-11-29.** Owner label CF6-5.

- **Approved behaviour.**
  - Refreshing a pinned historical session keeps its W.
  - A distinct action, **Load latest**, removes the W selection and requests the latest authoritative recording position.
  - W is never advanced silently, and data from different watermarks is never merged.
  - Retry keeps its original request scope: a latest request stays a latest request, and a pinned W stays pinned.
  - Opening a recommendation detail does not imply that the detail shares the session's W (EI7-CF6-12).
- **Rationale.** A historical inspection must stay reproducible; moving to a newer position is an explicit owner choice.
- **Compatibility obligations.** EI7-CF6-2 and EI7-CF6-4.
- **Exclusions.** No automatic refresh, polling or background update.
- **Acceptance scenarios.** EI7-N15, N19, N21.
- **Slice.** F2.

### 16.7 EI7-CF6-6: retry policy

**APPROVED — 2026-11-29.** Owner label CF6-6. Refines the proposed "a Retry button only for retryable errors" of [design section 14.8](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#148-error-and-empty-states).

- **Approved behaviour.**
  - **Manual Retry only; no automatic retry.**
  - **Contracted errors:** Retry is offered only when the error envelope has `retryable: true`. The only such approved public code is `DEPENDENCY_UNAVAILABLE`. No Retry for `ISSUANCE_NOT_FOUND`, `WATERMARK_AHEAD`, `DISCOVERY_LIMIT_EXCEEDED`, `EVIDENCE_CLASS_UNSUPPORTED`, `UNSUPPORTED_SCOPE`, `PERSISTED_AUTHORITY_INVALID`, `LIFECYCLE_HISTORY_INVALID` or `EQUITY_NOT_CONFIGURED`.
  - **Network or transport failure** (no HTTP response): manual Retry may be offered. It is not presented as `DEPENDENCY_UNAVAILABLE`, and no public code is invented for it.
  - **The non-contract HTTP 500 fallback of EI7E-D07B** (fixed `text/plain` body): a generic unexpected-failure state, with no Retry. It is never classified as `PERSISTED_AUTHORITY_INVALID`.
  - **A contract violation** (an invalid response shape, a missing or different `contract_id`, a JSON number, an unknown enumeration value): nothing partial is rendered, and it is not retried automatically.
  - **Retry keeps** the current route, the selected strategy, listing and date, the selected W and the request semantics.
- **Rationale.** The approved vocabulary marks only an outage of a required reader as retryable (section 13.3). A permanent integrity refusal is not an outage.
- **Compatibility obligations.** The approved status mapping and `retryable` values (section 13.3; EI7-CF5-D; EI7E-D07B) are taken from the response, never reinterpreted.
- **Exclusions.** No backoff, retry loop or timer; no new public error code.
- **Acceptance scenarios.** EI7-N05, N11, N12, N13, N14.
- **Slice.** F1 (the typed error model), F2 to F4 (presentation).

### 16.8 EI7-CF6-7: data retention on failure

**APPROVED — 2026-11-29.** Owner label CF6-7.

- **Approved behaviour.**
  - When a view's request fails, that view's previously loaded data is cleared. Old data is not kept with a stale-data warning.
  - A failed session consistency group (EI7-CF6-4) never shows a mixture of old and new projections.
  - A failure of one independent component need not clear unrelated successful sections of the application, such as the health status, but never creates a misleading combined authority claim.
  - A whole-detail permanent-integrity or lifecycle-history failure replaces the detail presentation with the refusal. It is never shown as an empty evidence panel.
- **Rationale.** No stale data is presented as current authority.
- **Compatibility obligations.** Optional evidence panels keep their own `UNAVAILABLE` and `INVALID` statuses while the required facts are verified (EI7-EC1; design section 23.4); that is panel data, not a request failure.
- **Exclusions.** No cache of responses beyond the current page; no stale-data mode.
- **Acceptance scenarios.** EI7-N10, N11, N12.
- **Slice.** F2 to F4.

### 16.9 EI7-CF6-8: synthetic and modeled wording and time display

**APPROVED — 2026-11-29.** Owner label CF6-8. Settles the [section 8.6](#86-ei7-cf6-web-navigation-and-response-presentation) open question on the banner wording, and amends the forbidden-word rule of [design section 14.6](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#146-labels-and-vocabulary).

- **Approved behaviour.**
  - A persistent caution banner, visible across every new Equity Intraday view: **Synthetic evidence · MODELED issuance · Not a trade, order or fill**.
  - Modeled terminology throughout. An `ENTRY_ACTIVATED` event reads **Entry activated (modeled)**. Nothing implies that a broker executed an order or that a modeled event was an actual execution.
  - No live-trading, executed-order, broker-fill or fill-price claim, no realized profit, and no P&L, win-rate, return or other EI-8 performance statistic.
  - **Forbidden-word tests are context-aware whole-word checks** that prohibit positive execution and performance claims, not accurate cautionary text. The approved banner, which uses "fill" in a negated statement, must pass them. Navigation uses labels such as **Back**, not "Return". Labels stay accessible.
  - **Time:** IST (Asia/Kolkata, UTC+05:30) is the primary display; the corresponding UTC instant is visible as secondary text, not in a tooltip only; `<time datetime>` carries the canonical UTC instant where appropriate. Source microseconds are never lost or fabricated. No recording time and no monitoring-run time is shown or invented (R-11).
- **Rationale.** R-9 and R-11; EI7-SI2's communication rule; the proposal of section 8.6.
- **Compatibility obligations.** A verified query result, a healthy read dependency and database-wide integrity stay distinct claims in every label (EI7-SI2).
- **Exclusions.** No performance view, chart or aggregate statistic; no execution, order or trading control.
- **Acceptance scenarios.** EI7-N08, N09, N19, N23, N24.
- **Slice.** F1 (time formatting), F2 to F4 (wording and tests).

### 16.10 EI7-CF6-9: health presentation

**APPROVED — 2026-11-29.** Owner label CF6-9.

- **Approved behaviour.**
  - A compact read-dependency status within the Equity Intraday experience. Its success wording is **Equity read dependency: readable**. It is never labelled "database healthy", "fully verified database", "complete history", "operationally ready" or "live trading available".
  - It distinguishes `READABLE`, `EQUITY_NOT_CONFIGURED`, `DEPENDENCY_UNAVAILABLE`, `PERSISTED_AUTHORITY_INVALID`, a network failure and an unexpected non-contract response. A missing or unconfigured database is never presented as an empty, valid database.
  - The health success body is exactly `{"contract_id": "northstar.equity-private-read/1", "status": "READABLE"}` (EI7E-D02). It carries no `evidence_class` ([Clarification A](#1617-governance-clarifications-a-to-c)).
  - No polling and no background monitoring: health is requested only by a user-initiated page load or Retry.
- **Rationale.** EI7E-D02 and EI7-SI2: READABLE is a healthy read dependency, never an integrity certification.
- **Compatibility obligations.** Retry follows EI7-CF6-6.
- **Exclusions.** No metric, history or timer; no operational-readiness claim.
- **Acceptance scenarios.** EI7-N12, N23, N24.
- **Slice.** F1 (client), F2 (presentation).

### 16.11 EI7-CF6-10: manual research lookup

**APPROVED — 2026-11-29.** Owner label CF6-10. Within R-12, EI7-P3, EI7-FC2 and EI7E-D07A.

- **Approved behaviour.**
  - A read-only manual research lookup form with three inputs: canonical strategy identity text, symbol and trading date. The exchange is NSE in the approved V1 scope.
  - No suggestions or autocomplete.
  - The form encodes the strategy identity by the EI7E-D07A transport rules and requests the approved research route.
  - Stored UNKNOWN and `NOT_QUERYABLE` stay distinct; a missing research timeline is never shown as `NO_SIGNAL`.
  - An `ISSUED` research state may link to the existing recommendation detail.
- **Rationale.** No authoritative universe exists (design section 20), so research for a listing without an issuance can be reached only by entering its identity.
- **Compatibility obligations.** The API alone decides canonicality. The Web does not normalize the entered identity into another one, and an invalid value is the API's `UNSUPPORTED_SCOPE`.
- **Exclusions.** No strategy or symbol universe endpoint; no generated recommendation; no live strategy evaluation; no generation search.
- **Acceptance scenarios.** EI7-N01, N02, N03, N04, N13.
- **Slice.** F4 (the codec in F1).

### 16.12 EI7-CF6-11: browser storage

**APPROVED — 2026-11-29.** Owner label CF6-11.

- **Approved behaviour.**
  - The last selected trading date is remembered, best effort. It is the only newly approved persistence preference.
  - The restored date text is validated before use.
  - The interface stays fully functional when storage is unavailable.
  - The stored date never creates an implicit "today" selection.
- **Rationale.** The convenience permitted by section 8.6.
- **Compatibility obligations.** The legacy view's existing watchlist storage is unchanged.
- **Exclusions.** No storage of recommendation responses, research timelines, lifecycle histories, credentials, tokens, database locations, strategy results or health history.
- **Acceptance scenarios.** EI7-N19.
- **Slice.** F2.

### 16.13 EI7-CF6-12: detail versus session watermark

**APPROVED — 2026-11-29.** Owner label CF6-12.

- **Approved behaviour.**
  - The detail displays: **Lifecycle as read now; not pinned to the session watermark.** A detail request is a separate authoritative read; its lifecycle is never presented as the exact state at a pinned session W, and no lifecycle watermark is invented.
  - Events stay in authoritative `sequence` order, never re-sequenced by time.
  - An open lifecycle reads **No later event recorded. Monitoring runs are not recorded.** An open state never implies that monitoring was performed.
- **Rationale.** Lifecycles have no watermark (section 13.9); the detail's issuance and lifecycle come from one transaction, independent of any session read.
- **Compatibility obligations.** EI7-CF6-5; section 13.2, item 7; EI7E-D06.
- **Exclusions.** No lifecycle watermark; no last-check or monitoring time.
- **Acceptance scenarios.** EI7-N06, N08, N21.
- **Slice.** F3.

### 16.14 EI7F-D13: local integrated database policy

**APPROVED — 2026-11-29.** Owner label D-13.

- **Approved behaviour.**
  - Local EI-7F and EI-7H engineering and acceptance use disposable, test-built synthetic SQLite databases, reusing the existing E1 and EI-7D test-fixture capabilities where appropriate.
  - **Allowed, in separately authorized tests:** disposable synthetic databases; deterministic fixtures; local HTTP integration; local read-only Web integration.
  - No general browsable demonstration-database generator is introduced in F0 or EI-7F. A development seeding script stays deferred to EI7-CF7 governance; it is that decision's option (c).
- **Rationale.** EI7E-D05 permits disposable synthetic fixtures for integration testing; a seeding script would pre-empt EI7-CF7.
- **Compatibility obligations.** EI7E-D05 is unchanged: test fixtures are never an approved deployment database.
- **Exclusions:** operational database provisioning; operational schema initialization; live recommendation import; broker data acquisition; deployment database recovery; repurposing Futures storage; a persistent development seeding service.
- **Acceptance scenarios.** EI7-N17, N20, and every scenario verified locally.
- **Slice.** Policy only; applied by T1, F1 to F4 tests and EI-7H. F0 implements no fixture or tooling.

### 16.15 EI7F-D14: persisted REJECTED evidence gap and T1

**APPROVED — 2026-11-29.** Owner label D-14.

- **Current evidence (source facts, 2026-11-29):**
  - Application tests exercise `REJECTED` research with in-memory doubles (northstar-application `test_read_equity_research_timeline.py`, `test_r04_a_rejected_timeline_shows_its_rejections_and_has_no_candidate`).
  - The E1 real-SQLite HTTP integration exercises no persisted `REJECTED` timeline entry. Its only research body holds `NO_SIGNAL`, `CANDIDATE` and `REPEAT_QUALIFYING` entries, and its non-SYNTHETIC test proves only that the evaluator's `REJECTED` is not presented.
  - Web fixtures can verify presentation only.
- **Approved behaviour.** A separate, tests-only slice **T1** is planned to close the EI7-N02 evidence gap. Using disposable synthetic data, T1 must:
  1. persist a genuine supported `REJECTED` research entry;
  2. read it through the accepted Infrastructure reader;
  3. retrieve it through the approved E1 HTTP endpoint;
  4. verify exact reason preservation;
  5. confirm that the response keeps the required authority and identity fields;
  6. confirm that no recommendation issuance is fabricated;
  7. confirm that no production or non-SYNTHETIC evidence is accepted;
  8. confirm that no new source or public contract behaviour is introduced.
- **Rationale.** EI7-N02 needs persisted evidence through every layer; component fixtures cannot provide it ([Clarification C](#1617-governance-clarifications-a-to-c)).
- **Compatibility obligations.** Tests only; no source change.
- **Exclusions.** T1 coding is not authorized; its exact repository boundary and implementation need separate authorization.
- **Acceptance scenarios.** EI7-N02 stays **PLANNED — NOT TESTED** for full EI-7 acceptance.
- **Slice.** T1.

### 16.16 EI7F-D15: merged-milestone status reconciliation

**APPROVED — 2026-11-29.** Owner label D-15.

- **Approved behaviour.** Authoritative status is updated by dated notes, verified on 2026-11-29 against the merge commits on each repository's `develop`:

| Slice | Repository | PR | Merge commit | Feature commit | Merged |
| --- | --- | --- | --- | --- | --- |
| EI-7E G | northstar-docs | #74 | `05ed8b8` | `c107609` | 2026-11-28 |
| EI-7E P1 | northstar-application | #102 | `1d17499` | `590ca09` | 2026-11-28 |
| EI-7E P2 | northstar-infrastructure | #72 | `8c3090c` | `3d6ae0b` | 2026-11-28 |
| EI-7E E1 | northstar-api | #45 | `5dcfe63` | `5ed3c37` | 2026-11-29 |
| EI-7E D1-A | northstar-api (`deploy/india/` and one test file) | #46 | `fa02976` | `9e9db5e` | 2026-11-29 |

  - Each slice was separately authorized by the owner before it was implemented.
  - Earlier statements in sections 9, 15.9 and 15.12 ("G … not merged", "P1, P2, E1 … NOT AUTHORIZED; not implemented") were accurate when written. They are kept, and the dated notes distinguish them from the later authorizations and merges.
  - **D1-A is a configuration-preparation slice, not D1 activation.** It added a staged, inactive opt-in Compose overlay, a staged Caddyfile and activation notes. The active `deploy/india/compose.yaml` and `deploy/india/Caddyfile` are unchanged, so merging D1-A exposes nothing. D1-A used the branch `feature/ei7e-d1a-india-equity-gateway-config`, not the branch reserved for D1 in section 15.9. The D1 deployment activation and V1 stay **NOT AUTHORIZED**, and EI7E-D05 stays unsatisfied.
- **Rationale.** The register is the authoritative status record; its current tables must not mislead.
- **Compatibility obligations.** No historical decision is rewritten (section 11).
- **Exclusions.** No operational acceptance of D1 or V1; no EI-7 acceptance.
- **Acceptance scenarios.** None; a status record only.
- **Slice.** F0 (this record).

### 16.17 Governance clarifications A to C

These clarifications record source facts and boundaries. They are not new decisions.

| Clarification | Statement |
| --- | --- |
| **A. Health schema** | The E1 health success body is exactly `contract_id` and `status: "READABLE"` (EI7E-D02; northstar-api `northstar_api/equity/wire.py`, `READABLE_BODY`). No `evidence_class` is required in it. The declared and recorded session bodies, the detail body and the research body carry `contract_id` and `evidence_class: "SYNTHETIC"`, each with its own source-specific fields. Every error envelope carries `contract_id` and `error`. The non-contract fallback is plain text. Section 13.3, item 4 ("fixed labels: `evidence_class: "SYNTHETIC"`") therefore applies to the data bodies, not to the health success body or the error envelope. The Web transport imposes no universal response shape beyond the fields truly common to every route |
| **B. Dot-only symbols** | Core `Symbol` accepts a value made only of dots, such as `.` or `..` (pattern `[A-Z0-9._&-]{1,32}`). Such a value is a URL dot segment. Browsers normalize it out of a request path, and the staged D1-A gateway pattern refuses it. The question of its support stays **OPEN** for the explicit D1 activation review. It is **not** accepted as a limitation by EI7-CF6. No gateway broadening and no Core change is made |
| **C. EI7-N02 coverage** | Web fixture tests alone cannot complete the persisted `REJECTED` acceptance. T1 is separately governed (EI7F-D14), and full EI7-N02 acceptance stays pending |

### 16.18 EI-7F implementation sequence and authorization gates

| Slice | Repository | Scope | Depends on | Authorization |
| --- | --- | --- | --- | --- |
| F0 | northstar-docs | This record (register section 16; design section 26). Branch `docs/ei7f-cf6-web-presentation-decisions`; commit `docs(equity): record EI7-CF6 Web navigation and presentation decisions` | — | **AUTHORIZED, 2026-11-29** (documentation only); **READY FOR OWNER REVIEW**, uncommitted; not merged |
| F1 | northstar-web | Transport foundation: typed E1 client, contract and enumeration guards, numeric-string preservation, the canonical base64url strategy codec, IST and UTC formatting, the typed error model, a Vite `/equity` development proxy, unit tests | F0 merged | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized |
| F2 | northstar-web | Shell and sessions: hash navigation, legacy-view preservation, the caution banner, the session chooser, the two pinned session projections, watermark handling, health presentation, Retry and refusal presentation | F1 merged | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized |
| F3 | northstar-web | Recommendation detail: the full approved presentation, exact price, quantity and cost text, provenance and not-assessed fields, lifecycle events, evidence panels, whole-response failures | F2 merged | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized |
| F4 | northstar-web | Research: timeline, `NO_SIGNAL` and `REJECTED` reasons, generation and issuance relationships, canonical research links, the manual lookup | F2 merged | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized |
| T1 | To be set by its authorization (tests only) | The persisted `REJECTED` evidence of EI7F-D14 | — | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized |
| EI-7G | northstar-api; northstar-infrastructure | Operator CLI and synthetic listing-eligibility source | EI7-CF7 approval | **NOT AUTHORIZED**; EI7-CF7 pending; no authority to provision an operational database |
| EI-7H | All | End-to-end synthetic acceptance, under EI7F-D13 | E1, F1 to F4; EI-7G for EI7-N22 | **NOT AUTHORIZED**; separately governed |
| D1 activation; V1 | northstar-api `deploy/india/`; deployment machine | Deployment and verification | EI7E-D05 satisfied; separate authorization | **NOT AUTHORIZED** |

- CI checks out sibling repositories at `develop`, so each slice merges only after the slices it depends on.
- No slice may introduce a writer, an execution or trading control, a public error code or a route family beyond the five.


> **Note, 2026-11-29 (EI-7G G0).** The table above records the state when section 16 was written. F0, EI-7F F1 to F4 and T1 are merged; EI7-CF7 is approved; the EI-7G and EI-7H rows are refined into EI-7G G0 to G2 and EI-7H H1 and H2 in [section 17.12](#1712-implementation-sequence-and-authorization-gates). The rule above still governs the Web slices; the EI-7G operator is a separately governed writer outside the Web and the HTTP read stack (EI7-CF7-1).

### 16.19 Acceptance responsibilities

EI7-N01 to EI7-N24 stay **PLANNED — NOT TESTED** for full EI-7 acceptance. A fourth reconciliation, which records the CF6 presentation obligations and names for each scenario the existing layer evidence and the evidence still owed by F1 to F4, T1, EI-7H, D1 and V1, is in [design section 26.15](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2615-acceptance-reconciliation). Application, Infrastructure and API tests are layer evidence, not integrated acceptance. No scenario is added, removed or renumbered, and no result is recorded.

### 16.20 Status

| Item | Status |
| --- | --- |
| R-1 to R-12 | **APPROVED — 2026-11-15** |
| EI7-CF1, EI7-CF2, EI7-CF4 | **APPROVED — 2026-11-20** |
| EI7-P1 to EI7-P8; EI7-EC1; EI7-FC1 to EI7-FC6 | **APPROVED — 2026-11-21** (EI7-FC5 accepted) |
| EI7-CF3, EI7-CF5, EI7-SI1, EI7-SI2 | **APPROVED — 2026-11-28** |
| EI7E-D01 to EI7E-D07B | **APPROVED — 2026-11-28** (governance contracts only) |
| EI7-CF6, as amended by EI7-CF6-1 to EI7-CF6-12 | **APPROVED — 2026-11-29** (governance only) |
| EI7F-D13 to EI7F-D15 | **APPROVED — 2026-11-29** (governance only) |
| EI7-CF7 | **PROPOSED — PENDING OWNER APPROVAL** |
| EI-7C; EI-7D | Merged (#100, `16bb21a`; #70, `caa2c46`); no acceptance record here |
| SI-A; SI-B | Merged (#101, `090bb54`; #71, `f65e66a`); no acceptance record here |
| EI-7E G; P1; P2; E1 | Merged (section 16.16); no acceptance record here |
| EI-7E D1-A | Merged (#46, `fa02976`); staged, inactive configuration only |
| EI-7E D1 activation; V1 | **NOT AUTHORIZED**; no deployment change made |
| EI-7F F0 (this record) | **AUTHORIZED, 2026-11-29** (documentation only); READY FOR OWNER REVIEW; not merged |
| EI-7F F1 to F4; T1 | **NOT AUTHORIZED**; not implemented |
| EI-7G; EI-7H | **NOT AUTHORIZED**; EI-7H not accepted |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |
| Dot-only symbol support | **OPEN** for the D1 activation review (Clarification B) |
| EI7-N01 to EI7-N24 | **PLANNED — NOT TESTED** (24) |
| EI-6B E1 to E9; EI-6C L1 to L13 | In force |
| EI-6C follow-ups F1 to F10 | **NOT AUTHORIZED** |
| EI4-C4 | **PENDING** |
| Unchanged boundaries | Single host; synthetic-only evidence; MODELED-only issuance; no cross-connection atomicity; no durable monitoring-run provenance; no broker execution, orders or fills; no real or provider market-data activation; no scheduler; no deployment change; no EI-8 performance claim |

- The EI-6C follow-ups F1 to F10 are unrelated to the EI-7F slices F1 to F4; the slices are always cited with "EI-7F".
- **Implementation handoff.** If the owner authorizes it after F0 is merged, the next engineering step is F1, against EI7-CF6-2, EI7-CF6-6, EI7-CF6-8, EI7-CF6-9 and [design section 26](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#26-ei-7f-approved-web-navigation-and-presentation-design-2026-11-29).

> **Note, 2026-11-29 (EI-7G G0 CF7 governance closure).** The table and bullets above record the state when section 16 was written. F0, EI-7F F1 to F4 and T1 have since been separately authorized and merged, and EI7-CF7 is approved. The current status is in [section 17.16](#1716-status).

## 17. Approved EI7-CF7 synthetic operator decisions (2026-11-29)

This section records owner approvals given after section 16 was written, following the CF7 / EI-7G read-only governance and implementation readiness audit. Sections 1 to 16 are not rewritten; dated notes there point here. Where earlier text in this register or in the [design](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md) differs from this section, **this section governs**. The decisions **supplement** every approval of sections 4 and 13 to 16 and replace none of them. The design mechanics are in [design section 27](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#27-ei-7g-approved-synthetic-operator-design-2026-11-29). **These are governance decisions only. Nothing here is implemented, and nothing here authorizes EI-7G G1, EI-7G G2, EI-7H H1, EI-7H H2, D1 activation, V1, any Equity database provisioning or any deployment change.**

### 17.1 Approval record and scope

| Item | Value |
| --- | --- |
| Decision package | CF7 / EI-7G governance closure: CF7-Q1 to CF7-Q10, with two owner refinements |
| Approval date | 2026-11-29 |
| Status | **APPROVED — 2026-11-29** |
| Scope | Governance decisions only |

| ID | Owner label | Decision | Status |
| --- | --- | --- | --- |
| EI7-CF7-1 | CF7-Q1 | Operator purpose: CF7 option (a), narrowed ([section 17.2](#172-ei7-cf7-1-operator-purpose)) | **APPROVED — 2026-11-29** |
| EI7-CF7-2 | CF7-Q2 | Database write authority ([section 17.3](#173-ei7-cf7-2-database-write-authority)) | **APPROVED — 2026-11-29** |
| EI7-CF7-3 | CF7-Q3 | Command set: `journey build` only ([section 17.4](#174-ei7-cf7-3-command-set)) | **APPROVED — 2026-11-29**, with owner refinement 1 |
| EI7-CF7-4 | CF7-Q4 | One fixed synthetic modeled-issuance journey ([section 17.5](#175-ei7-cf7-4-one-fixed-synthetic-journey)) | **APPROVED — 2026-11-29**, with owner refinement 2 |
| EI7-CF7-5 | CF7-Q5 | Synthetic listing-eligibility source owned by Infrastructure ([section 17.6](#176-ei7-cf7-5-synthetic-listing-eligibility-source)) | **APPROVED — 2026-11-29** |
| EI7-CF7-6 | CF7-Q6 | No inspection or diagnostics CLI ([section 17.7](#177-ei7-cf7-6-no-inspection-or-diagnostics-cli)) | **APPROVED — 2026-11-29** |
| EI7-CF7-7 | CF7-Q7 | No separate seeding script ([section 17.8](#178-ei7-cf7-7-no-separate-seeding-script)) | **APPROVED — 2026-11-29** |
| EI7-CF7-8 | CF7-Q8 | EI7-N22 is local synthetic operator acceptance ([section 17.9](#179-ei7-cf7-8-ei7-n22-local-scope)) | **APPROVED — 2026-11-29** |
| EI7-CF7-9 | CF7-Q9 | EI-7H scripted HTTP checks and structured real-browser checklist ([section 17.10](#1710-ei7-cf7-9-ei-7h-http-and-browser-evidence)) | **APPROVED — 2026-11-29** |
| EI7-CF7-10 | CF7-Q10 | Status reconciliation in this record ([section 17.11](#1711-ei7-cf7-10-status-reconciliation)) | **APPROVED — 2026-11-29** |

- **Owner refinements.** The owner approved CF7-Q1 to CF7-Q10 with two refinements, recorded exactly:
  1. **Build only.** Only `journey build` is authorized for the initial EI-7G operator. There is no `journey status` command.
  2. **One coherent journey.** The operator builds one complete, deterministic synthetic modeled-issuance journey. It does not generate a composite database containing every EI-7 acceptance scenario.
- **Identifiers.** The owner labels CF7-Q1 to CF7-Q10 are cited as **EI7-CF7-1** to **EI7-CF7-10**, as the parts of EI7-CF6 are cited as EI7-CF6-1 to EI7-CF6-12. The slices keep the names **EI-7G G0, G1, G2** and **EI-7H H1, H2**, always with their milestone prefix, so that they are not confused with the EI-7E slice G or other identifiers ([section 17.12](#1712-implementation-sequence-and-authorization-gates)).
- **Chronology.** EI7-CF7 was prepared on 2026-11-16 as a proposal ([section 8.7](#87-ei7-cf7-synthetic-operator-dependency)) and stayed **PROPOSED — PENDING OWNER APPROVAL** in every status table until this record. The owner approved it on **2026-11-29**, as amended by EI7-CF7-1 to EI7-CF7-10. It was not approved on its preparation date.
- **What changes in the section 8.7 proposal.** Option (a), an explicit operator CLI in northstar-api, is approved and narrowed: one command (EI7-CF7-3); one fixed journey (EI7-CF7-4); explicit synthetic development targets only (EI7-CF7-2). Its behaviour, idempotency, "never" rules, EI4-D11 wiring and the Infrastructure eligibility-source input stand as approved. Options (b) and (c) are not adopted, except that disposable test-built databases stay permitted under EI7F-D13 (EI7-CF7-7). The three open questions are settled: the command set (EI7-CF7-3), the fixture world (EI7-CF7-4) and where the eligibility source lives (EI7-CF7-5).
- **Source.** The owner's EI-7G G0 instruction of 2026-11-29, which approves CF7-Q1 to CF7-Q10 with the two refinements above. The decisions are recorded from that instruction; nothing is added to them.
- **Engineering evidence.** The CF7 / EI-7G read-only audit (2026-11-29) inspected all six repositories at northstar-core `29bd34a`, northstar-application `1d17499`, northstar-infrastructure `8c3090c`, northstar-api `a86dd23`, northstar-web `d9773b3` and northstar-docs `b742d6f`, on `develop` with clean trees, by static inspection only; it ran no test, import, builder or application. Its findings are engineering evidence, not acceptance evidence; the source facts used here were re-verified at the same commits.
- **Not authorized by this record:** any code in any repository; EI-7G G1 or G2; EI-7H H1 or H2; a `journey status` or any other operator command; a seeding script; Equity database provisioning, population, recovery or repair on any operational or deployment database; D1 activation; V1; browser-automation dependencies; any HTTP write.

### 17.2 EI7-CF7-1: operator purpose

**APPROVED — 2026-11-29.** Owner label CF7-Q1. Approves [section 8.7](#87-ei7-cf7-synthetic-operator-dependency) option (a), narrowed.

- **Approved behaviour.** EI-7G provides an explicit **synthetic journey operator** CLI: a controlled, write-capable composition root that produces one reproducible, authoritative synthetic Equity journey outside test code, using only the approved Application write use cases and the accepted Infrastructure adapters.
- **It is not:** a general Equity inspection CLI; a trading operator; a database repair, recovery or migration service; a provisioning tool.
- **Rationale.** EI7-N22 needs "an explicit CLI"; the approved EI7-CF5 text makes "the separately authorized operator path (EI7-CF7)" the only writer of the Equity file ([section 8.5](#85-ei7-cf5-database-and-adr-clarification)); and no non-test path produces even a synthetic Equity database today (finding A-8).
- **Compatibility obligations.** The HTTP and Web read stack stays read-only (R-1, R-4, EI7-CF5). The operator lives outside the dedicated Equity read application, which never imports it (EI7E-D01; [design section 27.3](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#273-operator-architecture)).
- **Exclusions.** No HTTP write path; no scheduler; no broker connectivity; no real or provider market data.
- **Acceptance scenarios.** EI7-N22, N20, N17.
- **Slice.** EI-7G G2.

### 17.3 EI7-CF7-2: database write authority

**APPROVED — 2026-11-29.** Owner label CF7-Q2.

- **Approved behaviour.** For its initial implementation and acceptance, the operator writes **only explicitly targeted, isolated, disposable development Equity files**:
  - the target is given explicitly as `--database PATH`; it is never taken from an environment variable, a configuration default or a discovered location, and no operational database is ever selected silently;
  - the target must be an absolute path;
  - a target that resolves to the Futures database is refused;
  - existing content that is incompatible with, or not owned by, the fixed journey is refused;
  - aliases, symbolic links and canonical-path equality are resolved **before** the write-capable runtime is opened; a file-name extension or a simple string comparison is never the only protection;
  - only SYNTHETIC evidence is written; no live, provider or non-SYNTHETIC evidence.
- **Deployment.** Any use on the deployment machine, or against a database meant for operational exposure, needs a **separate EI7E-D05 authorization**. CF7 approval grants no operational provisioning authority. **A synthetic operator implemented for development acceptance does not acquire authority to provision a deployment database merely because its code is available on the deployment machine.**
- **Rationale.** Keeps EI7E-D05 ([section 15.6](#156-ei7e-d05-deployable-equity-database-prerequisite)) intact: provisioning ownership "is not assigned to EI-7G automatically".
- **Compatibility obligations.** EI7-CF5-A (no fallback to the Futures file); EI7E-D04; EI7-EC1. The detailed canonical-path and filesystem safety mechanism is settled in EI-7G G2, within these mandatory constraints.
- **Exclusions.** Operational provisioning; writing an operational, deployment or Futures database.
- **Acceptance scenarios.** EI7-N17, N22.

> **Note, 2026-11-30 (EI7E-D05-G).** EI7-CF7-2 above stays binding for all ordinary operator use. A narrow amendment for the one-time provisioning of the sealed EI7E-D05A database was approved on 2026-11-30 and stays **INOPERATIVE** until the conditions of [section 20.4](#204-amendment-of-ei7-cf7-2-inoperative) are met. It grants no general operational writer permission, and it relaxes none of the operator's protections.
- **Slice.** EI-7G G2.

### 17.4 EI7-CF7-3: command set

**APPROVED — 2026-11-29**, with owner refinement 1. Owner label CF7-Q3. Settles the section 8.7 open question "the command set".

- **Approved behaviour.** One command only for the initial EI-7G:

  `northstar-equity-operator journey build --database PATH`

  It reports the result of each accepted write operation, in the outcome vocabulary of the use case or store that performed it.
- **Not authorized:** `journey status`; general inspection commands; repair, migration, recovery or delete commands; free-form generation commands; arbitrary strategy execution; database administration commands. No other operator command is authorized by this record.
- **Rationale.** The smallest surface that delivers the journey; E1 and the Equity Web already provide read-only inspection (EI7-CF7-6).
- **Compatibility obligations.** The existing console scripts and their tests stay valid; adding the operator's script is a deliberate, tested change in EI-7G G2.
- **Acceptance scenarios.** EI7-N22.
- **Slice.** EI-7G G2.

### 17.5 EI7-CF7-4: one fixed synthetic journey

**APPROVED — 2026-11-29**, with owner refinement 2. Owner label CF7-Q4. Settles the section 8.7 open question "the fixture world".

- **Approved behaviour.** The operator builds **one coherent, deterministic synthetic modeled-issuance journey** over one fixed NSE synthetic world, through the accepted Application write interfaces, in the order the merged contracts require ([design section 27.5](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#275-journey-contract)):
  1. synthetic candle ingestion;
  2. candle evidence and snapshot issuance;
  3. research timeline progression;
  4. synthetic reference and policy publication;
  5. a pre-generation session completeness declaration;
  6. recommendation generation and generation recording;
  7. MODELED recommendation issuance;
  8. a post-issuance declaration, as the accepted contract requires;
  9. explicit lifecycle monitoring of the recorded issuance at a fixed monitoring instant.
- **Not required.** The journey is not a general acceptance fixture generator. It need not create every REJECTED, NO_SIGNAL, incomplete-evidence, corrupt-database, unsupported-evidence-class, discovery-limit or terminal-lifecycle case; those belong to EI-7H disposable test-built worlds where appropriate (EI7F-D13).
- **Determinism.** A fixed trading date on or before **2026-10-19**, the end of the accepted NSE session evidence (finding A-9), that the accepted venue-day reference states as a normal session; fixed instants and identities; no wall-clock date, no implicit "today", no real-market input. Exact fixture identities and event instants are settled in EI-7G G1 and G2 within this scope.
- **Compatibility obligations.** Publication before generation (EI4-D10), the declaration rules (EI-6A; EI5-D3), generation recording and verification (EI4-D11; ADR-023), issuance (EI5-D1; ADR-024), writer validation and provenance requirements are never weakened.
- **Acceptance scenarios.** EI7-N22, N20.
- **Slice.** EI-7G G2 (with EI-7G G1).

### 17.6 EI7-CF7-5: synthetic listing-eligibility source

**APPROVED — 2026-11-29.** Owner label CF7-Q5. Settles the section 8.7 open question "where the eligibility source lives".

- **Approved behaviour.** northstar-infrastructure provides the missing non-test, **synthetic-only** implementation of the Application port `EquitySyntheticListingEligibilitySource`, following the existing contract.
- **Source fact (2026-11-29).** The port is defined at northstar-application `ports/equity_recommendation_references.py`; its only implementations are Infrastructure test fixtures (finding A-8, unchanged).
- **Exclusions.** No new exchange authority; no broader applicability than accepted; no real-market listings; no recommendation-generation policy.
- **Slice.** EI-7G G1, separately authorized after this record is merged.

### 17.7 EI7-CF7-6: no inspection or diagnostics CLI

**APPROVED — 2026-11-29.** Owner label CF7-Q6.

- **Approved behaviour.** EI-7G adds no general Equity inspection or diagnostics command. Session browsing, historical watermark inspection, recommendation details, research timelines, lifecycle details and health views stay with E1 and the Equity Web.
- **Operational recovery diagnostics** stay subject to EI7E-D05 governance.
- **Slice.** None.

### 17.8 EI7-CF7-7: no separate seeding script

**APPROVED — 2026-11-29.** Owner label CF7-Q7. Resolves the EI7F-D13 deferral of a development seeding script.

- **Approved behaviour.** No separate fixture-seeding script. The governed `journey build` command is the approved non-test synthetic journey creation path.
- **Unchanged.** Test-built disposable databases stay permitted in disposable development and acceptance environments under EI7F-D13. A test fixture builder never becomes an operational provisioning tool.
- **Slice.** None.

### 17.9 EI7-CF7-8: EI7-N22 local scope

**APPROVED — 2026-11-29.** Owner label CF7-Q8.

- **Approved behaviour.** EI7-N22 is **local synthetic operator acceptance** at this stage. It requires:
  - an explicit CLI invocation that builds the accepted fixed journey;
  - a second invocation against the same database with EQUIVALENT or other accepted no-new-events outcomes, and no duplicate authoritative writes;
  - stable persisted sequences, identities and fingerprints;
  - independent-process repeatability and restart and read stability;
  - no HTTP write trigger, no scheduler, no implicit clock read;
  - EI4-D11 writer-architecture compliance;
  - E1 reading the generated database.
- Operation-specific equivalent outcomes follow the actual Application and store contracts. Idempotency is shown on **authoritative logical state**, not merely on file-byte equality.
- **Not authorized:** deployment provisioning. EI7E-D05 and V1 keep operational database ownership and deployment verification.
- **Acceptance scenarios.** EI7-N22 (conditional until EI-7G is implemented and accepted), N20.
- **Slice.** EI-7G G2 (operator tests); EI-7H H1 (integrated acceptance).

### 17.10 EI7-CF7-9: EI-7H HTTP and browser evidence

**APPROVED — 2026-11-29.** Owner label CF7-Q9.

- **Approved behaviour.** EI-7H uses **scripted HTTP checks plus a structured real-browser inspection checklist**, against a real locally running dedicated Equity E1 process reading disposable synthetic SQLite evidence. The checklist covers desktop and mobile-width inspection and records reproducible evidence: deep links, history behaviour, errors, modeled lifecycle, research, historical watermark semantics and the existing Futures regression, scoped by EI7-N01 to N24.
- jsdom component tests do not prove real-browser acceptance.
- **Not authorized:** Playwright or any other new browser-automation dependency; separate approval is needed if it ever becomes necessary.
- **Unchanged.** Independent Linux CI evidence stays part of the EI-7H strategy where the design requires it (design sections 17 and 18).
- **Slice.** EI-7H H1.

### 17.11 EI7-CF7-10: status reconciliation

**APPROVED — 2026-11-29.** Owner label CF7-Q10.

- **Approved behaviour.** Completed milestone status is recorded in this record by dated notes, verified on 2026-11-29 against the merge commits on each repository's `develop`:

| Slice | Repository | PR | Merge commit | Feature commit | Merged |
| --- | --- | --- | --- | --- | --- |
| EI-7E E1 | northstar-api | #45 | `5dcfe63` | `5ed3c37` | 2026-11-29 |
| EI-7E D1-A | northstar-api | #46 | `fa02976` | `9e9db5e` | 2026-11-29 |
| EI-7F F0 | northstar-docs | #75 | `b742d6f` | `cddc9b6` | 2026-11-29 |
| EI-7F F1 | northstar-web | #10 | `a68b9fc` | `d3027f8` | 2026-11-29 |
| EI-7F F2 to F4 | northstar-web | #11 | `d9773b3` | `7dcd319` | 2026-11-29 |
| T1 | northstar-api | #47 | `a86dd23` | `d415c45` | 2026-11-29 |

  - Each slice was separately authorized by the owner before it was implemented.
  - "Merged" means code or documentation merged. Layer tests in those slices are layer evidence. **No full integrated acceptance and no operational deployment is recorded.** D1-A stays a staged, inactive configuration.
  - Earlier statements that these slices were not authorized or not merged were accurate when written; they are kept, and dated notes distinguish them.
- **Slice.** EI-7G G0 (this record).

### 17.12 Implementation sequence and authorization gates

| Slice | Repository | Scope | Depends on | Authorization |
| --- | --- | --- | --- | --- |
| EI-7G G0 | northstar-docs | This record (register section 17; design section 27). Branch `docs/ei7g-cf7-operator-decisions`; commit `docs(equity): record EI7-CF7 synthetic operator decisions` | — | **AUTHORIZED, 2026-11-29** (documentation only); **READY FOR OWNER REVIEW**, uncommitted; not merged |
| EI-7G G1 | northstar-infrastructure | Synthetic Listing Eligibility Infrastructure Source (EI7-CF7-5). Proposed branch `feature/ei7g-synthetic-listing-eligibility`; commit `feat(equity): add synthetic listing eligibility source`; PR "EI-7G G1: Add Synthetic Listing Eligibility Source" | EI-7G G0 merged | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized; not implemented |
| EI-7G G2 | northstar-api | Deterministic Synthetic Journey Operator: `journey build` (EI7-CF7-1 to EI7-CF7-4). Proposed branch `feature/ei7g-synthetic-journey-operator`; commit `feat(equity): add synthetic journey operator command`; PR "EI-7G G2: Implement Deterministic Synthetic Journey Operator" | EI-7G G0 and G1 merged | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not authorized; not implemented |
| EI-7H H1 | northstar-api (northstar-web read-only unless separately authorized) | Local integrated acceptance (EI7-CF7-9; design section 27.9) | EI-7G G2 merged | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not started |
| EI-7H H2 | northstar-docs | Engineering acceptance record and development handoff | EI-7H H1 executed | **SEPARATE OWNER AUTHORIZATION REQUIRED**; not started |
| EI7E-D05; D1 activation; V1 | Deployment machine; northstar-api `deploy/india/` | Operational database, gateway activation, deployment acceptance | Separate owner decisions | **NOT AUTHORIZED** |

- CI checks out sibling repositories at `develop`, so each slice merges only after the slices it depends on.
- No slice may introduce an HTTP write, a scheduler, a clock read in a write path, broker connectivity, real-market input or an operator command beyond EI7-CF7-3.

### 17.13 Responsibility boundaries

| Milestone | Owns | Does not own |
| --- | --- | --- |
| EI-7G | Creating the approved synthetic journey in an explicit development file | Inspection; operational provisioning; recovery; deployment |
| EI-7H | Local integrated acceptance against disposable synthetic evidence, a real local E1 process and the Web | Deployment validation; operational data |
| EI7E-D05 | Future operational database provisioning, data-source authority, recovery ownership and journal-mode controls | Development builds |
| EI-7E D1 | Activation and verification of the dedicated private India gateway | Database provisioning (EI7E-D05) |
| EI-7E V1 | Final deployment-stage operational acceptance | Development acceptance |

No responsibility moves between these milestones without a separate owner decision. The deployment-stage items still open are listed in [design section 27.10](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2710-responsibility-boundaries-and-deployment-stage-items); CF7 closes none of them.

### 17.14 Exclusions

Not authorized by EI7-CF7: general operator inspection; multiple or arbitrary synthetic worlds; general demonstration seeding scripts; real-market listing eligibility; broker connectivity; operational SQLite provisioning; HTTP write endpoints; scheduled journey execution; recovery or repair utilities; real-time market monitoring; a new Web interface; additional Equity V1 performance metrics; new browser-automation dependencies. Nothing here adds a requirement to Futures or Options work.

### 17.15 Acceptance responsibilities

EI7-N01 to EI7-N24 stay **PLANNED — NOT TESTED** for full integrated acceptance. A fifth reconciliation, for EI7-CF7-1 to EI7-CF7-10, is in [design section 27.11](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2711-acceptance-reconciliation). EI7-N22 gains a defined implementation path through EI-7G G1 and G2 but is not tested. The Application, Infrastructure, E1 HTTP, T1 and Web layer tests stay layer evidence. No scenario is added, removed or renumbered, and no result is recorded.

### 17.16 Status

| Item | Status |
| --- | --- |
| R-1 to R-12 | **APPROVED — 2026-11-15** |
| EI7-CF1, EI7-CF2, EI7-CF4 | **APPROVED — 2026-11-20** |
| EI7-P1 to EI7-P8; EI7-EC1; EI7-FC1 to EI7-FC6 | **APPROVED — 2026-11-21** (EI7-FC5 accepted) |
| EI7-CF3, EI7-CF5, EI7-SI1, EI7-SI2 | **APPROVED — 2026-11-28** |
| EI7E-D01 to EI7E-D07B | **APPROVED — 2026-11-28** (governance contracts only) |
| EI7-CF6, as amended by EI7-CF6-1 to EI7-CF6-12; EI7F-D13 to EI7F-D15 | **APPROVED — 2026-11-29** (governance only) |
| EI7-CF7, as amended by EI7-CF7-1 to EI7-CF7-10 | **APPROVED — 2026-11-29** (governance only) |
| EI-7C; EI-7D; SI-A; SI-B | Merged (#100 `16bb21a`; #70 `caa2c46`; #101 `090bb54`; #71 `f65e66a`); no acceptance record here |
| EI-7E G; P1; P2; E1 | Merged ([section 16.16](#1616-ei7f-d15-merged-milestone-status-reconciliation)); no acceptance record here |
| EI-7E D1-A | Merged (#46, `fa02976`); staged, inactive configuration only |
| EI-7F F0; F1; F2 to F4 | Merged ([section 17.11](#1711-ei7-cf7-10-status-reconciliation)); layer tests only; no acceptance record here |
| T1 | Merged (#47, `a86dd23`); persisted REJECTED backend layer evidence only |
| EI-7G G0 (this record) | **AUTHORIZED, 2026-11-29** (documentation only); READY FOR OWNER REVIEW; not merged |
| EI-7G G1; G2 | **NOT AUTHORIZED**; not implemented |
| EI-7H H1; H2 | **NOT AUTHORIZED**; not started; EI-7H not accepted |
| EI-7E D1 activation; V1 | **NOT AUTHORIZED**; no deployment change made; V1 not accepted |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied; EI7E-D05 not satisfied |
| Dot-only symbol support | **OPEN** for the D1 activation review (section 16.17, Clarification B) |
| EI7-N01 to EI7-N24 | **PLANNED — NOT TESTED** (24); EI7-N22 conditional on EI-7G |
| EI-6B E1 to E9; EI-6C L1 to L13 | In force |
| EI-6C follow-ups F1 to F10 | **NOT AUTHORIZED** |
| EI4-C4 | **PENDING** |
| Unchanged boundaries | Single host; synthetic-only evidence; MODELED-only issuance; no cross-connection atomicity; no durable monitoring-run provenance; no broker execution, orders or fills; no real or provider market-data activation; no scheduler; no deployment change; no EI-8 performance claim; the HTTP read stack is read-only |

- **Implementation handoff.** If the owner authorizes it after EI-7G G0 is merged, the next engineering step is EI-7G G1, against EI7-CF7-5 and [design section 27.7](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#277-ei-7g-g1-synthetic-listing-eligibility-source).

> **Note, 2026-11-30.** The table and handoff above record the state when EI-7G G0 was prepared and are not rewritten. EI-7G G1 and G2 and EI-7H H1 have since been merged. The later status is [section 18.7](#187-status).

## 18. EI-7H local integrated acceptance and owner decision EI7H-D01 (2026-11-30)

This section records the EI-7H H1 results, one owner decision and the EI-7H H2 acceptance record, all dated 2026-11-30. Sections 1 to 17 are not rewritten; dated notes there point here.

- **Authoritative record.** The detailed evidence, the full EI7-N01 to EI7-N24 matrix and the CI evidence are in the [EI-7H Local Integrated Engineering Acceptance Record](Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md). It is not duplicated here.
- **What this section is.** An owner decision (EI7H-D01) and an engineering acceptance record. Neither changes an earlier decision or a scenario's wording (section 11).

### 18.1 Approval record and scope

| Item | Value |
| --- | --- |
| Package | EI-7H H2: engineering acceptance record and development handoff |
| Authorization | The owner's EI-7H H2 instruction, **APPROVED — 2026-11-30** (documentation only, northstar-docs only) |
| Decision recorded | **EI7H-D01** ([section 18.2](#182-ei7h-d01-screen-reader-verification-deferred)) |
| Evidence | EI-7H H1, merged as northstar-api #49 (`a15a631`); the engineering runs of 2026-11-29 and 2026-11-30; GitHub CI metadata read 2026-11-30 |

- **Identifier.** EI7H-D01 follows the milestone-prefixed pattern of EI7E-D01 and EI7F-D13. It is the first EI-7H decision.
- **Not authorized by this section:**
  - any code, test, Web or deployment change;
  - the accessibility repairs;
  - EI7E-D05, the D1 activation, V1;
  - operational provisioning;
  - real data, brokers, orders, fills or trading.

### 18.2 EI7H-D01: screen-reader verification deferred

**OWNER APPROVED — 2026-11-30.** Recorded from the owner's EI-7H H2 instruction.

- **Decision.** Skip Windows Narrator and NVDA testing for the current private-use Equity V1 local acceptance. The acceptance process continues with the limitation documented.
- **Reason (the owner's).** Northstar is currently a private, personal-use platform. The owner does not consider actual screen-reader verification a release-blocking requirement for the present local synthetic V1 acceptance.
- **Mandatory facts recorded with it:**

  | Item | Result |
  | --- | --- |
  | Windows Narrator | **NOT EXECUTED** |
  | NVDA | **NOT EXECUTED** (not installed) |
  | Accessibility tree (Chrome) | PASS |
  | Keyboard navigation | PASS |
  | Browser history | PASS |
  | Typed research lookup | PASS |
  | Retry interaction | PASS |
  | Mobile device emulation | PASS |
  | Actual screen-reader spoken announcements | **UNVERIFIED** |
  | EI7-N19 / W17 screen-reader component | **PARTIAL — OWNER-DEFERRED** |

- **What it does not do.** EI7H-D01 does not establish that screen-reader accessibility passed. It is not a permanent cancellation of accessibility support, and it is not an accessibility certification. It does not change EI7-N19's wording (design section 16), design section 26.9, or EI7-CF6-8's "Labels stay accessible".
- **Scope.** It waives nothing else. In particular, it does not cover N03, N08, N18, the physical-phone check or gate EI7H-CI.
- **Findings.** The accessibility findings A11Y-01 to A11Y-04 stay visible at their evidence levels: A11Y-01 is an owner-accepted deferral for private V1, and the others are deferred or observations ([acceptance record, section 15.3](Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md#153-accessibility-findings-a11y-01-to-a11y-04)). None is resolved.

### 18.3 Status reconciliation

Verified on 2026-11-30 against the merge commits on each repository's `develop`. Merge dates are IST.

| Slice | Repository | PR | Merge commit | Feature commit(s) | Merged |
| --- | --- | --- | --- | --- | --- |
| EI-7G G0 | northstar-docs | #76 | `94e9884` | `827e7dc` | 2026-11-29 |
| EI-7G G1 | northstar-infrastructure | #73 | `e9b8f28` | `b1d95c3` | 2026-11-29 |
| EI-7G G2 | northstar-api | #48 | `dcb07a0` | `0f7b56b`, `ab2504b` | 2026-11-30 |
| WEB-H1-01 | northstar-web | #12 | `1800537` | `0f8387a` | 2026-11-30 |
| EI-7H H1 | northstar-api | #49 | `a15a631` | `f837f9b` | 2026-11-30 |

- Each slice was separately authorized by the owner before it was implemented.
- **WEB-H1-01** is the defect H1 found: the narrow session and research views overflowed. It is fixed by `grid-template-columns: minmax(0, 1fr)` on `.equity-view` and **RESOLVED** at the local-verification level (acceptance record, section 14).
- **Repository baselines** on 2026-11-30: core `29bd34a`, application `1d17499`, infrastructure `e9b8f28`, api `a15a631`, web `1800537`, docs `94e9884`. All are on `develop` with clean trees.

### 18.4 Acceptance outcome and gate EI7H-CI

- **Engineering verdict:** **PASS WITH DOCUMENTED LIMITATIONS — CONDITIONAL: engineering acceptance evidence complete except required CI verification.**
- **Matrix:** 15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL. None is FAIL, NOT TESTED or BLOCKED.
- **Gate EI7H-CI: OPEN.** Design sections 17 and 18 require independent Linux CI, with the checked-out sibling commits recorded, as part of the EI-7H gate.
  - **Verified:** GitHub job metadata, read without authentication, shows Linux CI job **SUCCESS** for every post-merge run of the EI-7 backend implementation PRs, including G1 #73, G2 #48 and H1 #49.
  - **Not verified:**
    - the northstar-web CI for #10, #11 and #12 (**LINUX_CI_NOT_INDEPENDENTLY_VERIFIED**: its GitHub resources answer 404 to unauthenticated reads);
    - the pytest summaries and the checked-out sibling commits of any backend run (job logs answer 403).
- **What closes EI-7H:**
  1. Recorded Web CI evidence for #10, #11 and #12.
  2. The H1 and G2 runs' checkout commits and pytest summaries from owner-supplied log excerpts, or an owner decision accepting the timing inference as a provenance limitation.
  3. A dated owner closure decision recorded in this register.

  Until then **EI-7H is not formally closed**. A merge is not CI evidence, and local results are never CI results.

### 18.5 Accepted limitations and deployment-stage items

- **Engineering limitations:** H-L1 to H-L9 (acceptance record, section 19), including EI7H-D01, the N03, N08 and N11 layer-only parts, and no physical phone.
- **Deployment-stage items stay open and unchanged:** EI7E-D05; the D1 activation, including the canonical-symbol and dot-only gateway review items; V1 (design section 27.10). EI-7H closes none of them.
- **Operational Equity exposure stays prohibited** until EI7E-D05 is satisfied.

### 18.6 Responsibility boundaries and next decision points

Section 17.13 is unchanged.

**Next decision points.** Each needs a separate owner decision, and none is authorized here:
1. Close gate EI7H-CI and record the EI-7H closure decision.
2. EI7E-D05.
3. The EI-7E D1 activation.
4. EI-7E V1.
5. The later Equity milestones of the product specification (EI-8, EI-9, EI-10).

### 18.7 Status

| Item | Status |
| --- | --- |
| R-1 to R-12; EI7-CF1 to CF7 and their amendments; EI7-P1 to P8; EI7-EC1; EI7-FC1 to FC6; EI7-SI1, SI2; EI7E-D01 to D07B; EI7F-D13 to D15 | **APPROVED**, unchanged (section 17.16) |
| **EI7H-D01** | **APPROVED — 2026-11-30** |
| EI-7G G0, G1, G2 | Merged (#76 `94e9884`; #73 `e9b8f28`; #48 `dcb07a0`) |
| WEB-H1-01 | Merged (#12 `1800537`); **RESOLVED** at the local-verification level |
| EI-7H H1 | Merged (#49 `a15a631`) |
| EI-7H H2 (this section and the acceptance record) | **AUTHORIZED, 2026-11-30** (documentation only); READY FOR OWNER REVIEW; uncommitted |
| EI-7H engineering acceptance | **PASS WITH DOCUMENTED LIMITATIONS — CONDITIONAL** |
| Gate EI7H-CI | **OPEN** (Web CI not independently verified; backend checkout provenance and pytest summaries not observed) |
| Formal EI-7H closure | **PENDING**; EI-7H is not formally closed |
| EI7-N01 to EI7-N24 | **15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL** (acceptance record, section 16); EI7-N22 evidenced for its local scope |
| EI7-N19 screen-reader component | **PARTIAL — OWNER-ACCEPTED LIMITATION** (EI7H-D01) |
| A11Y-01 to A11Y-04 | Open, deferred or observations; repairs **NOT AUTHORIZED** |
| EI-7E D1 activation; V1; EI7E-D05 | **NOT AUTHORIZED**; not started |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |
| Dot-only symbol support; gateway handling of manual non-canonical symbols | **OPEN** for the D1 activation review |
| EI-6B E1 to E9; EI-6C L1 to L13 | In force |
| EI-6C follow-ups F1 to F10 | **NOT AUTHORIZED** |
| EI4-C4 | **PENDING** |
| Unchanged boundaries | Single host; synthetic-only evidence; MODELED-only issuance; no cross-connection atomicity; no durable monitoring-run provenance; no broker execution, orders or fills; no real or provider market-data activation; no scheduler; no deployment change; no EI-8 performance claim; the HTTP read stack is read-only |

> **Note, 2026-11-30.** The table above records the state when EI-7H H2 was prepared and is not rewritten. Where it says EI-7H H2 is uncommitted, gate EI7H-CI is open or the acceptance is CONDITIONAL, [section 19.4](#194-status) records the later state.

## 19. EI-7H formal closure: EI7H-FINAL-ACCEPTANCE (2026-11-30)

This section records the owner's acceptance decision, the CI disposition and the one governance exception still open. Sections 1 to 18 are not rewritten. The CONDITIONAL outcome of section 18.4 stays as historical status.

- **Evidence.** The CI evidence, its provenance, the engineering cross-checks and the retained limitations are in the [EI-7H acceptance record, section 26](Equity-Intraday-V1-EI7H-Local-Integrated-Engineering-Acceptance-Record.md#26-closure-amendment-2026-11-30-ci-evidence-and-ei7h-final-acceptance).
- **Prior decision.** EI7H-D01 (section 18.2) is unchanged.
- **Latest state.** Sections 19.1 to 19.4 record the state before EI7H-D02 and are kept as dated history. The decision is [section 19.5](#195-ei7h-d02-historical-backend-ci-provenance-exception) and the latest status is [section 19.6](#196-final-status).

### 19.1 EI7H-FINAL-ACCEPTANCE

**OWNER APPROVED — 2026-11-30.**

| Item | Value |
| --- | --- |
| Decision ID | **EI7H-FINAL-ACCEPTANCE** (the final-acceptance pattern of EI6C-FINAL-ACCEPTANCE, EI-5 Decision Register section 23.5) |
| Date | 2026-11-30 |
| Status | **APPROVED** |
| Decision | **EI-7H — PASS WITH DOCUMENTED LIMITATIONS.** The owner approves the local integrated engineering acceptance of the private, synthetic Equity V1 experience. It rests on the merged implementation, the H1 and H2 evidence, the owner-supplied Linux CI results and the explicitly accepted limitations. The owner authorizes formal EI-7H local engineering closure |
| Source | The owner's EI-7H final CI reconciliation and formal closure instruction, 2026-11-30, and the owner's review corrections of the same date |
| Accepted limitations | N03 partial integrated generation-state coverage; N08 partial integrated lifecycle-state coverage; N18 deferred deployment-specific access verification; N19 deferred actual screen-reader verification (EI7H-D01); A11Y-01 to A11Y-04 as findings and observations; the documented lower-layer, browser-platform and evidence-provenance limitations (acceptance record, sections 19 and 26.10) |
| Scenario classification | Unchanged: **15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL**. The approval does not claim that every EI7-N scenario is fully VERIFIED |
| Effect as recorded | Not presumed to waive the unverified design section 17 requirement for ten backend implementation PRs (section 19.2). **Formal closure takes effect when that exception is closed** |
| Not authorized | Operational Equity database provisioning (EI7E-D05); D1 private-gateway activation; V1 deployment acceptance; real-market trading; broker execution; real orders or fills |
| Platform | Private use and synthetic only, for the accepted scope |

### 19.2 Gate EI7H-CI and the design section 17 exception

**EI7H-CI — PARTIALLY SATISFIED.**

| Part | Status |
| --- | --- |
| Linux CI job conclusions, all twelve EI-7 backend implementation merges (application #100 to #102; infrastructure #70 to #73; api #45 to #49) | **SUCCESS** (GitHub job metadata) |
| northstar-web #10, #11, #12 | **Met on owner-supplied evidence:** runs `46198288802`, `46200727354`, `46313861492`; 560, 774 and 777 tests in 10, 16 and 17 files; lint and build; SUCCESS on Ubuntu 26.04.1 LTS. The workflow checks out no sibling |
| api #48 (G2) | **Met on owner-supplied evidence:** PR run `46299376005`, checkout `d06dbca…`, 1,388 passed and 140 skipped. Post-merge push run `46299660010` is SUCCESS at job level only |
| api #49 (H1) | **Met on owner-supplied evidence:** PR run `46317339664`, checkout `860d12d…`, 1,407 passed and 140 skipped. Post-merge push run `46323397915` is SUCCESS at job level only |
| Sibling checkouts of #48 and #49 | Core `29bd34a`, application `1d17499`, infrastructure `e9b8f28`; identical in both runs |
| **Design section 17: checked-out sibling commits recorded for the ten other backend PRs** (#100, #101, #102, #70, #71, #72, #73, #45, #46, #47) | **NOT MET. OUTSTANDING GOVERNANCE EXCEPTION — owner authorization required** |

**Qualifications:**
- **Attribution.** The attribution of the #48 and #49 pytest summaries to their PR runs is **inferred** from the synthetic-merge checkouts and the step durations. It is not read from the logs.
- **Skip difference.** Linux skips 119 more API tests than Windows on the same tree, for a reason not established (acceptance record, sections 26.5 and 26.7).

**Additional approval required.** One of the following closes the exception (acceptance record, section 26.8):
1. **Evidence.** Owner-supplied checkout-step excerpts and pytest summaries for the ten PRs' runs.
2. **Decision.** A dated owner decision explicitly authorizing the exception, with its basis stated. The proposed identifier is **EI7H-D02**; it is not approved.

**Conflict noted.** EI7H-FINAL-ACCEPTANCE authorizes formal closure. Design sections 17 and 18 make this provenance a mandatory part of the EI-7H gate. The approval is therefore recorded as approved in intent, with formal closure effective only when the exception is closed. It is not read as an implicit waiver.

### 19.3 Not changed

- **Decisions.** No earlier decision, scenario wording or classification is changed. EI7H-D01 is unchanged.
- **Findings.** A11Y-01 to A11Y-04 stay open, deferred or observations. Their repairs are **NOT AUTHORIZED**.
- **Deployment-stage items.** The items of design section 27.10, EI7E-D05, the D1 activation and V1 stay open and **NOT AUTHORIZED**.
- **Exposure.** Operational Equity exposure stays prohibited until EI7E-D05 is satisfied.

### 19.4 Status

| Item | Status |
| --- | --- |
| EI7H-D01 | **APPROVED — 2026-11-30** (unchanged) |
| **EI7H-FINAL-ACCEPTANCE** | **APPROVED — 2026-11-30** |
| EI-7H H2 | Merged (northstar-docs #77, `81a4eff`) |
| EI-7H CI reconciliation and closure decision documentation (this section) | **AUTHORIZED, 2026-11-30** (documentation only); READY FOR OWNER REVIEW; uncommitted |
| Gate EI7H-CI | **PARTIALLY SATISFIED** |
| Design section 17 sibling provenance, ten backend PRs | **OUTSTANDING GOVERNANCE EXCEPTION — owner authorization required** (proposed EI7H-D02; not approved) |
| **EI-7H local engineering acceptance** | **PASS WITH DOCUMENTED LIMITATIONS — APPROVED; formal closure PENDING** the exception above |
| EI7-N01 to EI7-N24 | 15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL (unchanged) |
| EI7-N19 screen-reader component | **PARTIAL — OWNER-ACCEPTED LIMITATION** (EI7H-D01) |
| A11Y-01 to A11Y-04 | Open, deferred or observations; repairs **NOT AUTHORIZED** |
| EI7E-D05; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED**; not started |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |
| Other items of section 18.7 | Unchanged |

- **Handoff.**
  1. Close the design section 17 exception, by evidence or by an owner decision.
  2. Record EI-7H as **CLOSED: PASS WITH DOCUMENTED LIMITATIONS**.
  3. Then, each by its own owner decision: EI7E-D05 (operational database authority), the EI-7E D1 activation, and EI-7E V1.
- **Boundaries.** The development and deployment machines stay separate.

### 19.5 EI7H-D02: historical backend CI provenance exception

**OWNER APPROVED — 2026-11-30.**

| Item | Value |
| --- | --- |
| Decision ID | **EI7H-D02** |
| Title | Historical Backend CI Provenance Exception |
| Date | 2026-11-30 |
| Status | **APPROVED** |
| Decision | **APPROVED — One-time historical backend CI provenance exception for EI-7H local engineering acceptance** |
| Source | The owner's EI7H-D02 instruction, 2026-11-30 |
| Scope | Exactly ten previously merged implementation PRs: northstar-application #100 (`16bb21a`), #101 (`090bb54`), #102 (`1d17499`); northstar-infrastructure #70 (`caa2c46`), #71 (`f65e66a`), #72 (`8c3090c`), #73 (`e9b8f28`); northstar-api #45 (`5dcfe63`), #46 (`fa02976`), #47 (`a86dd23`) |
| Accepted | Their previously established successful independent Linux CI workflow conclusions (acceptance record, section 18), despite incomplete historical per-PR sibling-checkout SHA records and detailed pytest summaries |
| Resolves | The outstanding governance exception of section 19.2 (acceptance record, section 26.8), so that EI7H-FINAL-ACCEPTANCE takes effect |

**Mandatory qualifications:**
1. The missing sibling commits and pytest summaries of the ten PRs are **not** claimed to be independently verified.
2. All available GitHub Actions references and conclusions are preserved (acceptance record, sections 18 and 26).
3. The stronger evidence for northstar-api #48 and #49 and northstar-web #10 to #12 is preserved, as recorded.
4. The attribution of the G2 and H1 pytest summaries to their PR runs stays **inferred** until the logs confirm it.
5. Design section 17 is not rewritten.
6. This is not a general or recurring CI provenance waiver.
7. Future implementation PRs must continue to satisfy the original CI requirements.
8. No operational database provisioning, gateway activation, deployment or trading is authorized.

### 19.6 Final status

**EI7H-CI — SATISFIED WITH APPROVED PROVENANCE EXCEPTION (EI7H-D02).**
- Successful Linux CI execution is evidenced for all relevant PRs.
- Complete provenance is evidenced, on owner-supplied data, for northstar-web #10 to #12 and northstar-api #48 and #49.
- The historical provenance of the ten PRs above is accepted by exception, not verified.

**EI-7H LOCAL ENGINEERING ACCEPTANCE — CLOSED: PASS WITH DOCUMENTED LIMITATIONS.**

| Item | Status |
| --- | --- |
| EI7H-D01 | **APPROVED — 2026-11-30** (unchanged) |
| EI7H-FINAL-ACCEPTANCE | **APPROVED — 2026-11-30**; effective through EI7H-D02 |
| **EI7H-D02** | **APPROVED — 2026-11-30** |
| Gate EI7H-CI | **SATISFIED WITH APPROVED PROVENANCE EXCEPTION (EI7H-D02)** |
| **EI-7H local engineering acceptance** | **CLOSED: PASS WITH DOCUMENTED LIMITATIONS** (2026-11-30) |
| Historical statuses | The CONDITIONAL verdict (section 18.4), and the PARTIALLY SATISFIED and closure-pending states (sections 19.2 and 19.4), are kept as dated records |
| EI7-N01 to EI7-N24 | 15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL, 0 failed (unchanged). N03, N08, N18 and N19 stay PARTIAL |
| EI7-N19 screen-reader component | **PARTIAL — OWNER-ACCEPTED LIMITATION** (EI7H-D01); Narrator and NVDA not executed |
| A11Y-01 to A11Y-04 | Open, deferred or observations, at their recorded evidence levels; repairs **NOT AUTHORIZED** |
| EI7E-D05; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED**; separately gated; not started |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |
| Other items of section 18.7 | Unchanged |

- **Scope.** Local synthetic engineering acceptance only. Northstar stays private-use and synthetic-only for the accepted Equity V1 scope.
- **Not authorized:** broker integration or execution, real trading, actual orders or fills, or production market-data acceptance.
- **Handoff.** The next decision point is **EI7E-D05** (operational Equity database authority), then the EI-7E D1 activation, then EI-7E V1. Each needs its own owner decision.

## 20. EI7E-D05 sealed synthetic database decisions D05A to D05F (2026-11-30)

This section records owner decisions that sit **under** EI7E-D05 ([section 15.6](#156-ei7e-d05-deployable-equity-database-prerequisite)), which stays in force and unchanged: no operational exposure until an Equity database's provisioning and recovery are authorized and verified.

- **Relation to earlier sections.** Sections 1 to 19 are not rewritten. Dated notes there point here.
- **Mechanics.** The architecture is in [design section 29](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#29-ei7e-d05-sealed-synthetic-database-architecture-2026-11-30).
- **Acceptance.** The single authoritative acceptance matrix (D05-01 to D05-18) and the decision traceability are in the [EI7E-D05 Sealed Synthetic Database Acceptance Plan](Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md).
- **What this section does not do.** These are governance decisions only. **Nothing here is implemented, verified or executed.** EI7E-D05 is **not satisfied** and stays a deployment blocker.

### 20.1 Approval record and scope

| Item | Value |
| --- | --- |
| Decision package | EI7E-D05 governance: Option A, the sealed synthetic demonstration database, with ten owner refinements |
| Approval date | 2026-11-30 |
| Source | The owner's EI7E-D05-G instruction of 2026-11-30, given after reviewing the read-only EI7E-D05 governance and architecture review of the same date |
| Scope | Governance documentation (slice D05-G) only |

| ID | Decision | Status |
| --- | --- | --- |
| EI7E-D05A | Database model and content authority ([section 20.2](#202-ei7e-d05a-database-model-and-content-authority)) | **APPROVED — 2026-11-30**, for the initial scope |
| EI7E-D05B | Provisioning authority ([section 20.3](#203-ei7e-d05b-provisioning-authority)); amendment of EI7-CF7-2 ([section 20.4](#204-amendment-of-ei7-cf7-2-inoperative)) | **APPROVED IN PRINCIPLE — 2026-11-30; EXECUTION NOT AUTHORIZED** |
| EI7E-D05C | Database identity and permissions ([section 20.5](#205-ei7e-d05c-database-identity-and-permissions)) | **APPROVED — 2026-11-30** (principles); paths and ownership pending deployment verification |
| EI7E-D05D | Verification and sealing gate ([section 20.6](#206-ei7e-d05d-verification-and-sealing)) | **APPROVED — 2026-11-30** (requirements); the mechanism and passing evidence are pending |
| EI7E-D05E | Backup, restore and rebuild ([section 20.7](#207-ei7e-d05e-backup-restore-and-rebuild)) | **APPROVED POLICY — 2026-11-30**; executable recovery and restore-drill evidence pending |
| EI7E-D05F | Journal and recovery authority ([section 20.8](#208-ei7e-d05f-journal-and-recovery-authority)) | **APPROVED POLICY — 2026-11-30**; recovery execution pending |

**The owner's ten refinements**, recorded exactly:
1. The database is sealed after one controlled provisioning operation.
2. There is no operational writer after sealing.
3. Existing G2 operator use requires narrowly scoped, explicitly authorized provisioning conditions.
4. Verification and sealing tooling must be demonstrated before operational use.
5. Identical-image restoration is distinguished from creating a new image.
6. Database and filesystem permissions must be verified before deployment.
7. E1 remains read-only and never performs recovery.
8. Hot-journal and incomplete-build handling must be explicitly owned.
9. D05-V verification feasibility comes before declaring the operational runbook executable.
10. D1 and V1 remain separately gated.

**Identifiers.** EI7E-D05A to D05F follow the letter-suffix pattern of EI7E-D07A and EI7E-D07B. The slices are D05-G, D05-V, D05-R, D05-T and D05-X, always with the `D05-` prefix, so they are not confused with EI-7E slices G and V1 or with EI-7G G0 to G2.

**Not authorized by this record:**
- D05-V implementation;
- D05-R operational execution;
- D05-T;
- D05-X;
- any operational provisioning, sealing, backup or restore;
- the D1 activation or V1;
- any code, test, configuration, deployment or database change.

### 20.2 EI7E-D05A: database model and content authority

**APPROVED — 2026-11-30**, for the initial private Equity V1 deployment scope.

- **Model.** One **sealed, synthetic-only demonstration database**.
- **Content source.** SYNTHETIC evidence generated by the accepted EI-7G deterministic journey (EI7-CF7-4). It demonstrates:
  - candle evidence;
  - research outcomes;
  - policy and reference provenance;
  - recommendation generation;
  - MODELED issuance;
  - recording and declaration;
  - lifecycle monitoring.
- **What it is not.** It is not current market data and not evidence of real trading. EI7-EC1 and the SYNTHETIC-only boundary are unchanged.
- **Intended state sequence:**
  1. provisioned explicitly;
  2. verified;
  3. sealed;
  4. backup and manifest established;
  5. served read-only by E1, only after the applicable gates;
  6. **no further operational writes**.
- **No writer after sealing.** No live ingestion, scheduler, monitoring writer, generation or issuance writer is authorized against the sealed database.
- **Architectural scope.** A bounded synthetic demonstration deployment. It is **not** the final live-data operating architecture.
- **Live-writer model: DEFERRED, not rejected.** A continuously updated operational database needs separate governance of its authorized writers, ongoing ingestion, recommendation generation, lifecycle advancement, online backup, recovery and history rewind, schema evolution and operational monitoring.

### 20.3 EI7E-D05B: provisioning authority

**APPROVED IN PRINCIPLE — 2026-11-30; EXECUTION NOT AUTHORIZED.**

**Three levels**, distinguished explicitly:

| Level | Content | Status |
| --- | --- | --- |
| A. Architectural approach | One controlled provisioning operation, using the existing command `northstar-equity-operator journey build --database PATH` (EI7-CF7-3), into a new empty target | **APPROVED** |
| B. Implementing or validating the procedure | D05-V feasibility, and D05-T if needed | **NOT AUTHORIZED**; separate owner authorization required |
| C. Executing it on the deployment machine | D05-X | **NOT AUTHORIZED**; needs its own explicit owner authorization and its own prerequisites ([section 20.4](#204-amendment-of-ei7-cf7-2-inoperative)). It does not require the D1 activation or V1 acceptance to have happened; both stay blocked until the EI7E-D05 evidence is complete |

The operator **cannot** today provision an operational database; nothing here says that it can.

**Proposed execution model** (subject to D05-V; not verified):
- an explicit one-time invocation;
- a new empty target, given as an absolute, explicitly selected path;
- deployment-machine execution only after separate authorization;
- a dedicated, restricted provisioning process or container;
- no network access, if compatible with the verified implementation;
- no Futures volume and no Futures settings;
- only the approved Equity target mounted writable;
- no long-running writer, no scheduled execution and no background ingestion;
- **no automatic retry that could conceal a partial build.**

**Existing safeguards, preserved and not bypassed.** The G2 protections stay mandatory:
- absolute paths;
- refusal of configured databases;
- symbolic links and aliases;
- foreign content;
- invalid schema;
- WAL;
- SQLite sidecars;
- target replacement;
- filesystem permissions;
- the cross-process lock.

If the operator cannot run the controlled workflow unchanged, that is a **D05-V feasibility finding** requiring a separate implementation decision. **No code change is authorized here.**

### 20.4 Amendment of EI7-CF7-2 (inoperative)

**APPROVED — 2026-11-30, as a narrow amendment that is INOPERATIVE until its conditions are met.**

- **Unchanged.** [Section 17.3](#173-ei7-cf7-2-database-write-authority) stays binding for all ordinary operator use: explicitly targeted, isolated, disposable development files only, with every listed protection.
- **The exception.** It applies to exactly one future use: the one-time provisioning of the sealed EI7E-D05A database under EI7E-D05B.
- **When it takes effect.** Only when **all** of the following hold:
  1. D05-V has concluded that every mandatory EI7E-D05D check can be performed safely, and any required D05-T change is merged and verified;
  2. the D05-R runbook is approved as executable;
  3. D05-X is separately authorized for the deployment machine;
  4. the deployment-environment prerequisites of D05-X itself are approved and met: the selected host directory, ownership and mounts (EI7E-D05C), and the restricted provisioning process or container, prepared without activating the D1 gateway.
- **Order relative to D1 and V1.** The D1 activation and V1 acceptance are **not** prerequisites of this exception or of D05-X. Both stay blocked until the EI7E-D05 evidence is complete ([design section 25.10](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2510-deployment-prerequisites), item 1). Condition 3, an explicit D05-X authorization, is never waived.
- **What it does not grant:** a general operational writer permission; repeated or scheduled operator use; use against any other target; any relaxation of the operator's protections.

### 20.5 EI7E-D05C: database identity and permissions

**APPROVED — 2026-11-30** (isolation and least-privilege principles). Exact paths, ownership mappings and filesystem behaviour are **deployment-verification obligations**.

- **Identity.** The logical placeholder `<EQUITY_HOST_DIR>/equity.sqlite3`. It is **not** an approved host path. The directory, mount mappings and backup location are selected in deployment planning.
- **Isolation.** The Equity database stays separate from Futures files, volumes, locks and runtime configuration, and from disposable development databases and test fixtures.
- **Settings unchanged.** `NORTHSTAR_EQUITY_SQLITE_PATH` stays the E1 setting (EI7E-D04), separate from `NORTHSTAR_DATABASE`. Neither setting's implementation changes.
- **Ownership candidate.** UID 10001 (the image's `northstar` user) is the **candidate** reader identity, subject to deployment verification. The operator creates files with mode 0600, so the provisioning identity, the file owner and E1's identity must be reconciled and verified. An unverified UID or host mapping is not operationally approved.
- **Required outcome:**
  - the provisioning authority can create the file;
  - E1 can read it but cannot write or replace it;
  - unrelated processes gain no write authority;
  - the backup is stored outside the served directory;
  - Futures shares no access.
- **Required later tests.** Directory and file ownership; read permission; write refusal; mount layout; symbolic-link and alias protection; missing file; read-only filesystem; reader restart; Futures separation.

### 20.6 EI7E-D05D: verification and sealing

**APPROVED — 2026-11-30** (requirements). The executable mechanism and actual passing evidence are pending.

- **Gate.** No Equity database may become the served demonstration database until the verification and sealing gate passes. The twenty required checks are listed in the [acceptance plan, section 3](Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md#3-ei7e-d05d-required-checks).
- **Fail closed.** Any mandatory verification failure means **DO NOT SEAL. DO NOT SERVE.** No partial verification success is sufficient.
- **Stages kept distinct:** pre-seal verification; seal approval; backup verification; pre-serve verification; deployment acceptance.
- **D05-V prerequisite.** No complete, authorized operational verification tool exists: the operator's accepted-schema check is internal to its target inspection, and EI7-CF7-6 forbids an inspection CLI. D05-V must therefore establish, read-only, whether each check can be performed safely with existing authorized tooling, and name the smallest separately authorized slice for any gap. **D05-V is not satisfied.**

### 20.7 EI7E-D05E: backup, restore and rebuild

**APPROVED POLICY — 2026-11-30.** Executable recovery and restore-drill evidence are pending.

- **Backup.** Valid only after sealing, with no writer active. It records:
  - database identity;
  - file size;
  - SHA-256;
  - schema identity;
  - SQLite integrity and foreign-key integrity;
  - expected domain evidence and recording authority;
  - manifest version;
  - sealing date;
  - the approved content and source identity.

  It is stored outside the served Equity directory, never in a directory exposed to E1.
- **Identical-image restore.** Allowed only when all of these hold:
  1. E1 is stopped;
  2. no writer exists;
  3. the source is authenticated against the recorded manifest;
  4. the restored bytes are verified;
  5. integrity and schema checks pass;
  6. the domain evidence matches the accepted sealed identity;
  7. E1 is restarted only after successful verification.

  **A failed restore leaves E1 stopped.**
- **Rebuild is new provisioning.** An independently rebuilt database is **not** the sealed image. Logical identities may be stable where byte-for-byte reproducibility is not established. A rebuild therefore needs a new manifest, verified source identity and domain evidence, and explicit acceptance before serving. It is never silently substituted.
- **History.** No recovery may silently rewind the recording position N or change the meaning of a previously exposed watermark W (ADR-024 section 7; EI-6A design section 4.2; EI7-N21). This invariant stays explicit even though the sealed model has no post-seal writer. Restoring different or older content needs a separate governance decision.
- **Code rollback.** A software rollback never restores an older database automatically.

### 20.8 EI7E-D05F: journal and recovery authority

**APPROVED POLICY — 2026-11-30.** Recovery execution is pending.

- **Journal mode.** Rollback-journal SQLite only (EI7-CF5-F). E1 never repairs, recovers, migrates or changes the database (EI7-CF5-C, EI7-CF5-G).
- **Interrupted build, before sealing:**
  1. stop the provisioning process;
  2. quarantine or safely discard the incomplete target, by an approved procedure;
  3. preserve the necessary diagnostic evidence;
  4. rebuild into a **new empty target**;
  5. run the complete verification gate again.

  No uncontrolled in-place repair; no incomplete build is promoted to a sealed image.
- **Hot journal after sealing.** A hot journal or incompatible journal condition fails closed:
  1. stop or prevent E1 service;
  2. never let E1 recover the journal;
  3. preserve the diagnostic evidence;
  4. determine the affected database identity;
  5. restore the verified sealed image through the authorized offline procedure;
  6. re-verify before serving.

  A journal file having disappeared does not make a database safe. Deleting journal files from a live database is **not** an authorized repair.
- **Recovery ownership.** Recovery belongs to the separately authorized provisioning and recovery procedure and its designated operator. It never belongs to E1 HTTP handlers, E1 startup, read-only health checks, the Web, Caddy or Futures processes. The operating identity and procedure stay subject to D05-V, D05-R and V1.
- **Restart rule.** Every start of the served database needs the required journal-mode and file-state verification. Until a verifier is established, that is an explicit implementation prerequisite.

### 20.9 Slices and authorization gates

| Slice | Repository | Scope | Depends on | Authorization |
| --- | --- | --- | --- | --- |
| D05-G | northstar-docs | This record (register section 20; design section 29; the acceptance plan). Branch `docs/ei7e-d05-sealed-governance` | — | **AUTHORIZED, 2026-11-30** (documentation only); uncommitted for owner review |
| D05-V | Read-only review first; any repository only if a later slice is authorized | Verification feasibility and tooling contract: file and header checks, schema identity, integrity and foreign-key checks, domain evidence, journal and sidecar checks, manifests, permission and container compatibility | D05-G merged | **NOT AUTHORIZED**; separate owner authorization required |
| D05-T | To be set by its authorization | Focused implementation or tests, only for gaps D05-V finds (for example read-only filesystem, unreadable file, a safe verification interface, schema verification, journal preflight, container permissions) | D05-V conclusions | **NOT AUTHORIZED**; each change needs a separate owner authorization and independent CI |
| D05-R | northstar-docs | Operational runbook: provisioning, preflight, failure handling, verification, sealing, backup, restore drill, restart, rollback, STOP conditions, recovery authority. Documenting it does not make it executable against operational targets | D05-V (and D05-T if needed) | **NOT AUTHORIZED** |
| D05-X | Deployment machine | Provisioning, sealing, backup and restore acceptance | D05-R approved as executable; its own deployment-environment prerequisites (section 20.4, condition 4). Not the D1 activation or V1, which follow it and stay blocked until the EI7E-D05 evidence is complete | **NOT AUTHORIZED**; explicit owner authorization required |

- **No CI exception.** EI7H-D02 is historical and applies to none of these slices. No new CI provenance exception is approved; every implementation PR needs independent Linux CI with the checked-out sibling commits recorded (design section 17).

### 20.10 Acceptance responsibilities

- **Not satisfied.** D05-G completion does **not** satisfy EI7E-D05. EI7E-D05 stays a deployment blocker until the implementation, verification, provisioning and recovery evidence of the acceptance plan exists.
- **Matrix.** D05-01 to D05-18 are **PLANNED**; none is VERIFIED by this record.
- **Unchanged.** The D1 activation and V1 stay separately governed. EI-7H stays **CLOSED: PASS WITH DOCUMENTED LIMITATIONS** (section 19.6); EI7-N01 to EI7-N24 are unchanged.

### 20.11 Status

| Item | Status |
| --- | --- |
| EI7E-D05 (section 15.6) | **APPROVED — 2026-11-28**; unchanged; **NOT SATISFIED** |
| EI7E-D05A | **APPROVED — 2026-11-30** (initial scope) |
| EI7E-D05B | **APPROVED IN PRINCIPLE — 2026-11-30; EXECUTION NOT AUTHORIZED** |
| EI7-CF7-2 amendment | **APPROVED — 2026-11-30; INOPERATIVE** until section 20.4's conditions are met; ordinary operator restrictions unchanged |
| EI7E-D05C | **APPROVED — 2026-11-30** (principles); deployment verification pending |
| EI7E-D05D | **APPROVED — 2026-11-30** (requirements); mechanism and evidence pending |
| EI7E-D05E | **APPROVED POLICY — 2026-11-30**; evidence pending |
| EI7E-D05F | **APPROVED POLICY — 2026-11-30**; execution pending |
| D05-G | **AUTHORIZED, 2026-11-30** (documentation only); READY FOR OWNER REVIEW; uncommitted |
| D05-V; D05-T; D05-R; D05-X | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** (acceptance plan) |
| Live-writer operational model | **DEFERRED**; separate governance required |
| EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |
| EI-7H | **CLOSED: PASS WITH DOCUMENTED LIMITATIONS** (unchanged) |
| Not authorized | Real-data ingestion; live generation; scheduled or ongoing writers; broker orders or fills; trading; performance claims; Futures database changes; WAL; `immutable=1`; E1 recovery; automatic schema migration; uncontrolled database replacement; silent history rewind; any write endpoint; any change to the G2 operator or to EI7-CF5 |

> **Note, 2026-12-01 (EI7E-D05-R).** The table above records the state on 2026-11-30 and is not rewritten. The later progress of D05-V, D05-T1 and D05-R, and the owner decisions Z1 to Z5, are recorded in [section 21](#21-ei7e-d05-progress-record-d05-v-z1-to-z5-d05-t1-and-d05-r-2026-12-01).

## 21. EI7E-D05 progress record: D05-V, Z1 to Z5, D05-T1 and D05-R (2026-12-01)

This section records progress **under** EI7E-D05 and section 20, which stay in force and unchanged. It adds no decision beyond those the owner gave. **EI7E-D05 is not satisfied.**

### 21.1 Record scope and sources

| Item | Value |
| --- | --- |
| Prepared | 2026-12-01, slice D05-R (documentation only) |
| Sources | The owner's EI7E-D05-T1 instruction of 2026-11-30 (records Z1 to Z5: "The owner APPROVED Z1–Z4 following the completed D05-V feasibility review"); the owner's EI7E-D05-R instruction of 2026-12-01 |
| Repository state read | northstar-core `29bd34a`, northstar-application `1d17499`, northstar-infrastructure `e9b8f28`, northstar-web `1800537`, northstar-docs `76f8d3d` (all `develop`, equal to `origin/develop`, clean). northstar-api server `develop` is `a15a631`; the T1 commit `3b4b202` is the head of the open PR #50 (section 21.4) |

### 21.2 D05-V: verification feasibility review

**COMPLETED** (read-only review), before the Z1 to Z4 decisions of 2026-11-30. It took up the questions V-1 to V-10 of [design section 29.5](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#295-feasibility-questions-for-d05-v). Their disposition, as decided by the owner:

| Question | Disposition |
| --- | --- |
| V-1 New empty target not enforced by the operator | Enforced by the D05-R procedure, the operator unchanged (Z2, Option A) |
| V-2 No authorized verification interface | A dedicated read-only verifier (Z1), implemented as D05-T1 |
| V-3 Ownership | Same image and uid 10001 for provisioning and E1, E1 writes prevented by the read-only mount (Z3, in principle); deployment verification pending |
| V-4 Operator in the image | Unchanged inference; a D05-R preflight item |
| V-5 Isolation guard in deployment | Unchanged; rests on the mount layout; a D05-R preflight item |
| V-6 Anonymous `/data` volume | Unchanged inference; a D05-R preflight item |
| V-7 Lock file in the served directory | Accepted in the approved inventory; backups never there (D05-R) |
| V-8 Untested E1 failure modes | Open; D05-T2 decision pending (section 21.5) |
| V-9 Reproducibility | Not established across environments; a rebuild is a new image (EI7E-D05E) |
| V-10 No pre-start verifier | T1's pre-serve mode (Z4); D1 owns the start-command integration |

### 21.3 Owner decisions Z1 to Z5 (2026-11-30)

| ID | Decision | Status |
| --- | --- | --- |
| Z1 | A dedicated, offline, read-only, fail-closed sealed Equity database verifier in northstar-api, separate from the G2 operator and from E1, governed under EI7E-D05. Authorizes implementing and testing it; **not** operational database creation or use | **APPROVED — 2026-11-30** |
| Z2 | The G2 operator stays unchanged. The future provisioning procedure enforces a newly created dedicated directory, an absent target, restricted write access, one explicit build, no automatic retry, acceptance only of the full nine-stage `BUILT` outcome, and quarantine or discard of interrupted or adopted targets. The procedure is D05-R scope; no provisioning wrapper | **APPROVED — 2026-11-30** |
| Z3 | Provisioning and E1 use the same container image and uid 10001, with E1 write access prevented by the read-only mount. Requires deployment verification; no Docker, Compose or mount change | **APPROVED IN PRINCIPLE — 2026-11-30** |
| Z4 | Every E1 start eventually verifies the sealed database against its independently approved manifest before serving; a failure prevents the start; uncontrolled restart loops are avoided. T1 implements the verifier and its pre-serve mode; **D1 owns the start-command integration** | **APPROVED — 2026-11-30**; integration **NOT IMPLEMENTED** |
| Z5 | Storage form (host bind mount or named volume) | **DEFERRED** |

### 21.4 D05-T1: read-only sealed database verifier

- **Authorized** by the owner on 2026-11-30 (Z1).
- **Implemented** as `northstar-equity-db-verify` (`candidate`; `verify`, with `--full`), package `northstar_api/equity_db_verify`, commit `3b4b202`.
- **Merge state: NOT MERGED (blocking discrepancy).** The owner's D05-R instruction reported D05-T1 as merged. Git evidence, read against the GitHub server on 2026-12-01, shows otherwise:
  - northstar-api `develop` is `a15a631`;
  - its tree has no verifier module, no `northstar-equity-db-verify` script entry, neither T1 test file and neither inventory-test change;
  - no commit on any ref other than `3b4b202` touches a T1 path, so there was no normal, squash or rebase merge;
  - **PR #50 is open**, with head `3b4b202`. GitHub's test merge `refs/pull/50/merge` is `cb3c244`, with parents `a15a631` and `3b4b202` and a tree identical to `3b4b202`.

  T1 is **implemented, not merged**.
- **CI evidence.**
  - *Owner-supplied:* a Linux run of 1,506 passed and 140 skipped (131.57 s), against 1,622 passed and 24 skipped locally on Windows.
  - *Not reconciled:* the run ID; whether it tested PR #50's test merge `cb3c244`; the API and three dependency checkout SHAs; the Ruff and format results; the skip list; and the individual POSIX tests `f03`, `f05`, `r03` and `r06` ([runbook section 22](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#22-d05-t1-linux-ci-evidence-reconciliation)).
  - EI7H-D02 does not apply.
- **Scope kept; EI7-CF7-6 not broadened.** Under the narrow interpretation the owner approved, T1 is a distinct D05 verification capability, not an EI-7G inspection or diagnostics CLI:
  - it has two fixed commands;
  - it has no arbitrary SQL, row browsing, write, repair, migration, provisioning or HTTP surface;
  - it emits a fixed, versioned manifest only for the one profiled synthetic journey;
  - its refusals carry no stored values.

  A candidate manifest is never an approval.

> **Note, 2026-12-01 (EI7E-D05-T1-C).** The merge-state bullets above were accurate when observed: `develop` was still `a15a631` and PR #50 was open. They are not rewritten. PR #50 was merged later, on 2026-11-30 at 21:34:07 UTC (2026-12-01, 03:04 IST), as `3399233`. The merge, the CI runs and the remaining evidence gaps are recorded in [section 22](#22-ei7e-d05-t1-c-merge-and-ci-evidence-closeout-2026-12-01), which supersedes the merge-state and CI bullets of this section.

### 21.5 D05-T2

**PENDING OWNER DECISION.** The options and a recommendation are in [runbook section 23](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#23-d05-t2-disposition-analysis). D05-T2 is not approved, waived or complete.

> **Note, 2026-12-02 (EI7E-D05-T2-C).** The paragraph above was accurate when written and is not rewritten. The owner authorized D05-T2 on 2026-12-01, and it was merged on 2026-12-02 as northstar-infrastructure #74 (`0998d42`). The authorization, merge, CI evidence and V-8 disposition are recorded in [section 23](#23-ei7e-d05-t2-c-filesystem-reliability-evidence-closeout-2026-12-02), which supersedes this section and the V-8 row of section 21.2.

### 21.6 D05-R: operational runbook

- **Authorized** by the owner on **2026-12-01**, for documentation preparation only.
- **Status: DRAFTED — NOT AUTHORIZED FOR EXECUTION.** The [EI7E-D05 Sealed Synthetic Database Operational Runbook](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md) is the single D05-R procedure. It is not approved as executable; its approval criteria are in its section 24.
- It does not activate the EI7-CF7-2 amendment (section 20.4), whose condition 2 needs the runbook **approved as executable**.

### 21.7 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| D05-G | Merged (northstar-docs #79, `76f8d3d`) |
| D05-V | **COMPLETED** (read-only feasibility review) |
| Z1, Z2, Z4 | **APPROVED — 2026-11-30** |
| Z3 | **APPROVED IN PRINCIPLE — 2026-11-30**; deployment verification pending |
| Z5 | **DEFERRED** |
| D05-T1 | Implemented in PR #50 (`3b4b202`); **NOT MERGED** into `develop` (`a15a631`); Linux CI provenance **not reconciled** |
| D05-T2 | **PENDING OWNER DECISION** |
| D05-R | **AUTHORIZED — 2026-12-01** (documentation only); **DRAFTED**; not approved as executable |
| EI7-CF7-2 amendment | **INOPERATIVE** (section 20.4) |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |

> **Note, 2026-12-01 (EI7E-D05-T1-C).** The table above records the state when section 21 was written and is not rewritten. Its D05-T1 and D05-R rows are superseded by [section 22.6](#226-status).

> **Note, 2026-12-02 (EI7E-D05-T2-C).** The D05-T2 row of the table above is superseded by [section 23.10](#2310-status).

## 22. EI7E-D05-T1-C merge and CI evidence closeout (2026-12-01)

This section reconciles the D05-T1 merge and its CI evidence. It adds no decision. Z1 to Z4 (section 21.3), the deferral of Z5, the narrow EI7-CF7-6 interpretation (section 21.4) and EI7E-D05A to D05F (section 20) are unchanged. **EI7E-D05 is not satisfied.**

### 22.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | D05-T1-C, documentation only, authorized by the owner on 2026-12-01 |
| Sources | The owner's D05-T1-C instruction of 2026-12-01, confirming that PR #50 was merged. Git, read against the GitHub server (`git fetch`, `git ls-remote`). The public GitHub REST API: unauthenticated, read-only requests for the pull request, its workflow runs, jobs, check runs and annotations |
| Repository state read | northstar-core `29bd34a`, northstar-application `1d17499`, northstar-infrastructure `e9b8f28`, northstar-api `3399233`, northstar-web `1800537`, northstar-docs `ec9d091`; all `develop`, equal to `origin/develop`, clean |

### 22.2 The merge

- **PR #50** was **merged** on 2026-11-30 at 21:34:07 UTC (2026-12-01, 03:04 IST), by a normal merge commit: **`3399233`**, with parents `a15a631` and `3b4b202`. GitHub reports `merge_commit_sha` `3399233`.
- northstar-api `develop` is `3399233`, and `3b4b202` is its ancestor.
- **Equivalence.** `3399233`, the reviewed head `3b4b202` and the PR test merge `cb3c244` have the same tree (`dfe5613…`). The merged T1 source is byte-identical to what was reviewed.
- **Scope.** The merge adds exactly 13 files:
  - the eight modules of `northstar_api/equity_db_verify/`;
  - the `northstar-equity-db-verify` script entry in `pyproject.toml`;
  - `tests/test_ei7e_d05_t1_sealed_db_verifier.py` and `tests/test_ei7e_d05_t1_e1_parity.py`;
  - one entry each in the console-script inventories of `tests/test_cli.py` and `tests/test_ei7g_operator_architecture.py`.

  No operator, E1, Futures, `deploy/` or CI file changed.
- **Metadata.** The PR's title on GitHub is `feat(equity): add read-only sealed database verifier`, not the reserved title `EI7E-D05 T1: Add Read-Only Sealed Database Verifier`. This is recorded and does not block.

### 22.3 Confirmed T1 contract

Read from the merged blobs:
- `candidate --database PATH`;
- `verify --database PATH --manifest PATH [--full]`;
- exit codes 0 VERIFIED to 13 DATABASE_CHANGED;
- manifest format `northstar.equity-sealed-database-manifest/1`, with canonical sorted-key, compact, ASCII JSON;
- profile `northstar.equity-sealed-journey-profile/1`, at recording position N = 3;
- access only through `connect_read_only`;
- read-only `PRAGMA journal_mode`, `integrity_check` and `foreign_key_check`;
- the accepted schema computed on `:memory:`;
- pinned-file stability checks.

This matches the D05-R runbook (its section 2, F9 to F15). No runbook procedure needed correction.

### 22.4 CI evidence

**Established** (public GitHub REST API):

| Run | Event and commit | Times (UTC) | Conclusion |
| --- | --- | --- | --- |
| 46502587945 ("Python CI", run 108, attempt 1) | `pull_request`, head `3b4b202` | 2026-11-30 20:07:00 to 20:09:37 | **success** |
| 46518108250 (run 109, attempt 1) | `push` to `develop`, `3399233` | 2026-11-30 21:34:11 to 21:36:51 | **success** |

- Each run has one job, `test`, on `ubuntu-latest`. Every step concluded success, including the four checkouts, **Run Ruff**, **Run Ruff Formatter Check** and **Run Tests**.
- The only annotation on each run is the Actions runtime's Node.js 20 deprecation warning.

**Owner-supplied:** Linux 1,506 passed, 140 skipped (131.57 s); Windows 1,622 passed, 24 skipped. Which of the two runs produced the Linux numbers is not stated.

**Not established**, because the job-log endpoint requires repository admin rights and no authentication was added:
- the pytest summary;
- the API commit actually checked out (by `actions/checkout` default, `cb3c244` and `3399233`, both with the merged tree);
- the dependency checkout SHAs, inferred to be `29bd34a`, `1d17499` and `e9b8f28` because they predate both runs and have not moved;
- the skip list;
- the individual outcomes of `f03`, `f05`, `r03` (and its branch) and `r06`.

A static and collection-only analysis predicts exactly 140 Linux skips, consistent with those POSIX tests having run. That is analysis, not CI evidence ([runbook section 22](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#22-d05-t1-linux-ci-evidence-reconciliation)). EI7H-D02 does not apply.

> **Update, 2026-12-09.** The text above is not rewritten. Both runs' job logs have since been recovered, and their reconciliation is in [section 37.4](#374-criterion-2-recovered-historical-ci-evidence-2026-12-09).
>
> - **Superseded.** The "not established" list above is superseded for: the tested API commits (`cb3c244`, `3399233`), the three dependency checkout SHAs, both pytest summaries (1,506 passed and 140 skipped in each run), and a file-level skip inventory. The owner-supplied Linux figures (131.57 s) belong to run 46502587945.
> - **Still not established:** the identity and reason of each skipped test, and the internal branch `r03` took.

### 22.5 Effect on D05-R

- Runbook criterion 1 (T1 merged and re-confirmed) is **met**.
- Criterion 2 (CI reconciled) is **partly met**.
- D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**. The T1 merge does not make it executable, and the other criteria of runbook section 24 stay open.

### 22.6 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| D05-T1 | **MERGED** (northstar-api #50, `3399233`, 2026-11-30 21:34 UTC); CI runs 46502587945 and 46518108250 **success**; log-level provenance **outstanding** |
| D05-R | **DRAFTED**, merged as a draft (northstar-docs #80, `ec9d091`); **NOT AUTHORIZED FOR EXECUTION** |
| D05-T2 | **PENDING OWNER DECISION** |
| Z1, Z2, Z4; Z3; Z5 | Unchanged (section 21.3): approved; approved in principle; **DEFERRED** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |

> **Note, 2026-12-02 (EI7E-D05-T2-C).** The table above is not rewritten. Its D05-T2 row is superseded by [section 23.10](#2310-status).

## 23. EI7E-D05-T2-C filesystem reliability evidence closeout (2026-12-02)

This section records the D05-T2 authorization, merge and CI evidence, and closes D05-T2 as an engineering slice. It adds no decision beyond the owner's authorization of D05-T2. Z1 to Z4 and the deferral of Z5 (section 21.3), EI7E-D05A to D05F (section 20), EI7-CF5 (section 14.3) and the D05-T1 record (section 22) are unchanged. **EI7E-D05 is not satisfied.**

### 23.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | D05-T2-C, documentation only, authorized by the owner on 2026-12-02 |
| Sources | The owner's D05-T2-C instruction of 2026-12-02. It records the D05-T2 authorization of 2026-12-01, the merge of PR #74, the Windows results of the D05-T2 implementation report, the Linux pytest result, and the owner's own signed-in inspection of the CI job log. Git, read against the GitHub server (`git fetch`). The public GitHub REST API: unauthenticated, read-only requests for the pull request, its workflow runs, jobs, steps, check runs and annotations. A pytest collection-only pass (no test executed) on Windows at `0998d42` |
| Repository state read | northstar-core `29bd34a`, northstar-application `1d17499`, northstar-infrastructure `0998d42`, northstar-api `3399233`, northstar-web `1800537`, northstar-docs `3ce14ff`; all `develop`, equal to `origin/develop`, clean |

**Evidence classes used in this section:**

| Class | Meaning |
| --- | --- |
| **VERIFIED SOURCE FACT** | Read from Git or the merged source for this record |
| **VERIFIED CI METADATA** | Read from the GitHub REST API for this record: runs, jobs, steps, conclusions, annotations |
| **OWNER-CONFIRMED CI EVIDENCE** | Job-log content the owner inspected while signed in and confirmed. Not read independently for this record |
| **STATIC INFERENCE** | Derived from source, collection or metadata; not read from a log |
| **DEPLOYMENT-ONLY EVIDENCE REQUIRED** | Can only be shown on the deployment machine (D05-X; V1 where it re-verifies) |

### 23.2 Authorization and milestones

The four milestones are separate. Reaching one does not imply the next.

| Milestone | Status | Evidence |
| --- | --- | --- |
| Authorization to implement | **APPROVED — 2026-12-01**: a test-only northstar-infrastructure slice for V-8 | Owner authorization |
| Engineering implementation complete | **COMPLETE**: merged 2026-12-02 as `0998d42` (section 23.3) | VERIFIED SOURCE FACT |
| Linux CI accepted | **ACCEPTED BY THE OWNER**: runs 46526085769 and 46921235715 concluded success (section 23.6) | VERIFIED CI METADATA; OWNER-CONFIRMED CI EVIDENCE for the log content |
| Operational acceptance | **NOT STARTED**: D05-12 stays **PLANNED**; D05-X is not authorized | — |

**OD-8 (runbook section 26).** The authorization disposes of OD-8 (D05-T2 option A, B or C): D05-T2 was carried out. The implemented scope is the test scope of [runbook section 23](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#23-d05-t2-disposition-analysis) options B and C, which is the same for both. The sources do not say which of the two the owner chose. The difference no longer affects any gate, because the slice is merged with independent CI.

### 23.3 The merge

VERIFIED SOURCE FACT, and GitHub pull-request metadata:
- **PR #74**, `test(equity): cover read-only filesystem failure paths`, head `a1f9f24` (`test/ei7e-d05-t2-readonly-filesystem`), base `develop` at `e9b8f28`. It has one commit, committed 2026-11-30 at 22:19 UTC (2026-12-01, 03:49 IST).
- **Merged** on 2026-12-02 at 15:58:58 UTC (21:28:58 IST) by a normal merge commit, **`0998d42`**, with parents `e9b8f28` and `a1f9f24`. GitHub reports `merged: true` and `merge_commit_sha` `0998d42`. northstar-infrastructure `develop` is `0998d42`, and `a1f9f24` is its ancestor.
- **Equivalence.** `0998d42` and `a1f9f24` have the same tree (`1626102…`), and the test file has the same blob (`d98a034…`) in both. The merged test is byte-identical to the reviewed one.
- **Scope.** `e9b8f28..0998d42` adds exactly one file, `tests/test_ei7e_d05_t2_readonly_filesystem.py`: 579 lines, +579/−0. No production source, schema, SQLite adapter, `pyproject.toml`, `uv.lock`, workflow or deployment file changed. **Test-only.**

### 23.4 Accepted test scope

Read from the merged file (VERIFIED SOURCE FACT).
- **Fixtures.** Every database is a disposable copy of the accepted EI-7D fixture world in a pytest temporary directory, finalized in rollback-journal mode. Network connections are refused in every test.
- **Making a condition real.** On POSIX, `chmod` of the disposable file or directory. On Windows, a deny access-control entry for the current user's SID, set with `icacls` and removed with `icacls /remove:d`.
- **Proving it.** Before an assertion relies on a restriction, the test attempts the forbidden operation: reading the file, or creating a file in the directory. If the identity is not refused (for example root on POSIX), the test **skips; it never passes**.

| Test | Coverage |
| --- | --- |
| `a01` | **Unreadable file.** All six reader families (issuances, sessions, lifecycles, generations, timelines, snapshots) raise their typed, retryable unavailability, caused by the pre-open refusal over a real `PermissionError`. Never the permanent storage-integrity error; no path in the message; nothing created; file bytes and schema unchanged; the same answers once readable again |
| `a02` | **Unreadable file.** The dependency probe raises its retryable unavailability, never `READABLE` and never integrity; nothing created; `READABLE` again afterwards |
| `a03` | **Unreadable file.** The four EI-7C use cases E1 serves (recorded and declared session lists, recommendation detail, research timeline) refuse with retryable `DEPENDENCY_UNAVAILABLE`, never an empty session. The lifecycle summary is `UNAVAILABLE`. Nothing created or changed |
| `a04` | **Unreadable file.** With E1's pre-open header read bypassed, SQLite itself refuses (`SQLITE_CANTOPEN`), surfaced as typed unavailability; nothing created |
| `b01` `[file-rw]`, `[file-ro]` | **Non-writable directory**, with a writable and with a read-only file. Every reader method answers exactly as from a writable directory; every connection opened is closed; no journal, `-wal`, `-shm` or temporary file is created; a control read-write connection cannot write there; file bytes and schema unchanged |
| `b02` | **Non-writable directory.** The probe is `READABLE`; nothing created |
| `b03` | **Non-writable directory.** The use cases answer identically, including typed `NOT_FOUND` refusals, and never `DEPENDENCY_UNAVAILABLE`; nothing created |
| `b04` | **Hot journal in a non-writable directory.** Every family raises typed unavailability with `SQLITE_READONLY_ROLLBACK`, never integrity; the probe is unavailable; the database and journal bytes are unchanged: not recovered, deleted or repaired |
| `c01` | A failing test body still removes both restrictions |
| `c02` | A cleanup failure is attached to the primary failure as a note, and raised on its own when the body succeeded |
| `c03` | A restriction that cannot be proven is removed, and the test skips |
| `c04` | The restrictions leave a disposable tree fully removable |

**Count.** **12 test functions, 13 collected items**: `b01` is parametrized as `file-rw` and `file-ro`. The parametrization is unconditional and the module has no skip marker, so every platform collects 13. A collection-only pass at `0998d42` on Windows collected 13 items in the module and 4,006 in the suite (VERIFIED SOURCE FACT). The pre-merge CI audit's figure of "12 D05-T2 tests" counted test functions, not items. It was a counting error; **13 is the correct item count**, as the implementation report stated.

### 23.5 Windows evidence

**Implementation-review evidence**, from the D05-T2 implementation report (the engineering session that produced `a1f9f24`), as restated in the owner's D05-T2-C instruction. It was not re-run for this record.
- Focused: **13 passed**, each case under a Windows deny access-control entry.
- Full northstar-infrastructure regression: **3,979 passed, 27 skipped, 0 failed**.
- Ruff check, Ruff format check and the Git diff check passed.

A Windows deny entry is a real Windows permission refusal. It is not POSIX permission semantics, and it shows nothing about Linux.

### 23.6 Linux CI evidence

**VERIFIED CI METADATA:**

| Run | Event and commit | Times (UTC) | Conclusion |
| --- | --- | --- | --- |
| 46526085769 ("Python CI", run 150, attempt 1) | `pull_request` for #74, head `a1f9f24` | 2026-11-30 22:20:30 to 22:26:22 | **success** |
| 46921235715 (run 151, attempt 1) | `push` to `develop`, `0998d42` | 2026-12-02 15:59:02 to 16:04:31 | **success** |

- **Jobs and steps.** Each run has one job, `test`, on `ubuntu-latest`, which concluded success. Every step concluded success:
  - the checkouts of northstar-infrastructure, northstar-core and northstar-application;
  - Install uv, Set up Python, Verify workspace dependency layout, Sync dependencies;
  - **Run Ruff** (`ruff check .`), **Run Ruff Formatter Check** (`ruff format --check .`) and **Run Tests** (`pytest`).

  `python-ci.yml` has no `continue-on-error`, so a successful step means its command exited 0. #74 did not change the workflow.
- **Annotations.** The only one on each run is the Actions runtime's Node.js 20 deprecation warning.
- **Timing.** Run Tests took 340 s in run 46526085769 (22:20:39 to 22:26:19) and 310 s in run 46921235715. The reported 339.29 s is consistent with the pull-request run.

**Tested Infrastructure revision.**
- Run 46526085769 checked out GitHub's test merge of `a1f9f24` into `develop`, by `actions/checkout`'s default for a `pull_request` event. `develop` stayed `e9b8f28`, the parent of `a1f9f24`, until the merge, so that test merge has `a1f9f24`'s tree (STATIC INFERENCE from VERIFIED SOURCE FACTS). Its own SHA appears only in the job log and is not recorded here.
- Run 46921235715 tested the merged commit `0998d42`.

**OWNER-CONFIRMED CI EVIDENCE.** On 2026-12-02 the owner inspected run 46526085769's job log while signed in to GitHub and confirmed these items satisfactory:
- the pytest summary: **3,982 passed, 24 skipped in 339.29 s**;
- the execution of the D05-T2 tests;
- the northstar-core checkout revision;
- the northstar-application checkout revision.

**Dependency checkout SHAs.** The owner's confirmation did not transcribe them. They are inferred to be northstar-core `29bd34a` and northstar-application `1d17499`: those `develop` heads were committed on 2026-11-14 and 2026-11-28, before both runs, and have not moved (STATIC INFERENCE, consistent with the owner's confirmation). The workflow checks both out at `ref: develop`, unpinned.

**Not read for this record.** The job-log endpoint answered HTTP 403 to unauthenticated requests on 2026-12-02. No authentication was added, no CI setting was changed and no workflow was triggered. This record therefore did not itself read the pytest summary, the per-test outcomes, the skip reasons or the checkout SHAs. EI7H-D02 does not apply.

### 23.7 Linux skip reconciliation

| Skip source | Linux | Windows | Condition |
| --- | --- | --- | --- |
| `test_live_databento_futures_acceptance.py` (23 tests) | 23 | 23 | Module-level opt-in skip; the workflow does not set `NORTHSTAR_LIVE_DATABENTO` |
| `test_nse_equity_session_reference.py::test_production_evidence_matches_the_owner_approval_record_in_the_register` | 1 | 0 | Needs `northstar-docs` beside the repository; CI does not check it out |
| `test_nse_futures_session.py::test_the_host_timezone_does_not_move_a_session` (4 parameters) | 0 | 4 | Needs `time.tzset`, which is POSIX-only |
| `test_ei7e_d05_t2_readonly_filesystem.py` | 0 | 0 | No marker; a runtime skip only if a restriction is not enforced |
| **Total** | **24** | **27** | |

- **Totals.** Linux 3,982 + 24 and Windows 3,979 + 27 both equal 4,006, the collected count.
- **Evidence.** The skip conditions and the number of items behind each are VERIFIED SOURCE FACT (merged source and collection). That exactly these 24 skipped on Linux, and none in D05-T2, is STATIC INFERENCE, consistent with the owner-confirmed summary.
- **Not proof by arithmetic.** The arithmetic alone does not prove which tests ran. The evidence that the D05-T2 tests executed on Linux is the owner's log inspection.

### 23.8 V-8 and what remains

- **V-8 ([design section 29.5](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#295-feasibility-questions-for-d05-v)): engineering coverage RESOLVED.** E1's read path is tested against an unreadable file, a non-writable directory (also with a read-only file) and a hot journal in a non-writable directory. It ran on Windows under deny access-control entries and, by owner-confirmed CI evidence, on Linux under POSIX permissions.
- **D05-12: PLANNED, not VERIFIED.** T2 is local and CI engineering evidence for the E1 part of D05-12 only.
- **DEPLOYMENT-ONLY EVIDENCE REQUIRED** (D05-X; V1 where it re-verifies):
  - the real read-only host bind mount or named volume (Z5; runbook OD-1 and OD-2);
  - the container's read-only root filesystem;
  - E1 running as uid 10001 against the host's actual ownership and modes (Z3; OD-3);
  - manifest protection on the deployment machine (OD-4);
  - operational startup, with pre-serve verification on every start (Z4; D1; OD-6);
  - real backup and restore (D05-09 to D05-11);
  - the absence of an unexpected writer (D05-08).
- **A non-writable directory is not a read-only mount.** See [design section 29.8](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#298-d05-t2-filesystem-reliability-tests-2026-12-02).

### 23.9 Effect on D05-R

- Runbook criterion 3 (D05-T2 dispositioned by the owner, and any approved slice merged with independent CI) is **met**.
- Criteria 1 and 2 are unchanged (section 22.5).
- D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**. Merging T1 and T2 does not make it executable, and criteria 4 to 10 of runbook section 24 stay open.

### 23.10 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| D05-T1 | Unchanged (section 22.6) |
| D05-T2 | **APPROVED — 2026-12-01**; **MERGED** (northstar-infrastructure #74, `0998d42`, 2026-12-02 15:58 UTC); CI runs 46526085769 and 46921235715 **success**; log content owner-confirmed, not independently read; **ENGINEERING: CLOSED** |
| V-8 | Engineering coverage resolved by D05-T2; deployment repetition owed (D05-X) |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| Z1, Z2, Z4; Z3; Z5 | Unchanged (section 21.3): approved; approved in principle; **DEFERRED** |
| OD-1 to OD-7, OD-9 | **OPEN** (runbook section 26). OD-8 disposed (section 23.2) |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED**; D05-12 is not VERIFIED |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |

## 24. EI7E-D05-H2-X Option B storage evidence and Z5 host-access risk acceptance (2026-12-04)

This section records the operator-reported H2-I2 and H2-B results on the deployment host and the owner's host-access risk acceptance of 2026-12-04, and reconciles them with the H2-P2 Z5 acceptance criteria. It adds no decision beyond the owner's risk acceptance. Z1 to Z4 (section 21.3), EI7E-D05A to D05F (section 20) and sections 22 and 23 are unchanged. **EI7E-D05 is not satisfied.**

### 24.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | H2-X Option B / Z5 documentation closeout, documentation only, 2026-12-04 |
| Sources | The owner's instruction of 2026-12-04, which reports the H2-I2 and H2-B results and records the owner's decision. The EI7E-D05-H2-P2 hardened controlled storage test plan (engineering report of 2026-12-02, delivered in the engineering session and not committed to a repository): its section S, the Z5 acceptance matrix, and section C, the resource inventory |
| Repository state read | northstar-core `29bd34a`, northstar-application `1d17499`, northstar-infrastructure `0998d42`, northstar-api `3399233`, northstar-web `1800537`, northstar-docs `bfdc614`; all `develop`, clean |

**Evidence classes used in this section:**

| Class | Meaning |
| --- | --- |
| **OPERATOR-REPORTED HOST EVIDENCE** | Results of operator-executed runs on PARADOX, as stated in the owner's instruction. Not re-run, not read from logs, and no archived evidence reviewed for this record |
| **OWNER DECISION** | Recorded from the owner's instruction |
| **H2-P2 CRITERION** | A row of the H2-P2 Z5 acceptance matrix |

### 24.2 What was run (OPERATOR-REPORTED HOST EVIDENCE)

- **Host:** PARADOX, the deployment machine.
- **Image (H2-I2):** a dedicated Equity image, built successfully, `sha256:9328a76ac6396ed024e4897ee28ae5a3049cf39924d28343d80529cee7246a25`. This is H2-P2 image Path 2, a dedicated build.

| Run | Coverage | Result |
| --- | --- | --- |
| v2 | Named-volume ownership; nine-stage G2 synthetic generation; T1 full verification | **PASS** |
| v3, v4 | Filesystem read-only enforcement; G2 `NOT_WRITABLE` refusal | **PASS** |
| v5 | Cross-process lock contention, graceful release and reacquisition | **PASS** |
| v6 | Five Equity API endpoints returned HTTP 200 with read-only and read-write mounts; database inventories unchanged; response hashes matched | **PASS** |
| v7 | Linux mode and permission enforcement; replaced-database detection (T1 exit 12) | **PASS** |
| v8 | Nine `EROFS` refusals; four repeated T1 verifications; lock recovery after the holder's termination (exit 137); final database integrity; Futures snapshot unchanged | **PASS** |

**Cleanup.** Every completed run reported cleanup of its own disposable containers and volumes.

**Limits of this evidence:**
- These were **focused smoke tests**. They are **not** the complete H2-X procedure of H2-P2, whose mandatory path is 101 containers across stages S2 to S9, with a step registry and per-step evidence.
- The results are operator-reported. **No archived evidence was independently verified** for this record.
- The sources do not report the H2-P2 S2 image check of the dedicated image: its four package source hashes, uid 10001 and the entry points.

### 24.3 Owner decision: host-access residual risk (2026-12-04)

| Item | Value |
| --- | --- |
| Decision | The owner **ACCEPTED** the residual risk that Docker Desktop administrators and users with Docker daemon access can potentially mount or modify Docker named-volume contents |
| Host | PARADOX |
| Intended deployment | Private, single operator |
| Preferred storage | Option B, the Docker named volume |
| Scope | Risk acceptance only. **Not** authorization for operational provisioning, D05-X, the D1 activation or V1, and **not** the formal Z5 selection |

This disposes of the owner decision that H2-P2 criterion 4 required for Option B.

### 24.4 Reconciliation with the H2-P2 Z5 acceptance matrix

H2-P2 section S: "Nothing passes from configuration … a missing record means NOT PASSED". Its conclusion was that Option B is approvable only if every mandatory row passes and the owner accepts the residual exposure of row 4.

| # | H2-P2 criterion | Class | Reported evidence | Reconciliation |
| --- | --- | --- | --- | --- |
| 1 | Read-only enforcement | Mandatory | v3/v4; v8 (nine `EROFS`); v6 (inventories unchanged) | **DEMONSTRATED** (operator-reported) |
| 2 | UID 10001 access | Mandatory | v2 (named-volume ownership, G2, T1 VERIFIED); v6 (HTTP 200) | **DEMONSTRATED IN FUNCTION.** The uid value itself is not stated in the reported results |
| 3 | Linux ownership and mode enforcement | Mandatory for a Linux seal | v7 | **DEMONSTRATED** (operator-reported) |
| 4 | Windows-side modification exposure | Mandatory: a demonstrated control or owner decision (Option B) | — | **OWNER DECISION: residual risk ACCEPTED**, 2026-12-04 (section 24.3) |
| 5 | Cross-process locking | Mandatory | v5; v8 (recovery after exit 137) | **DEMONSTRATED.** Not mapped step by step to the nine H2-P2 lock steps |
| 6 | T1 compatibility | Mandatory | v2; v7 (exit 12 on replacement); v8 (four repeated verifications) | **DEMONSTRATED.** The absence of a false exit 13 is not reported separately |
| 7 | SQLite nonmutation | Mandatory | v6 (inventories unchanged, response hashes matched); v8 (final integrity) | **DEMONSTRATED** (operator-reported) |
| 8 | Container recreation | Mandatory (verification) | v8 (four repeated T1 verifications) | **PARTIAL.** Verification in each fresh container is not stated |
| 13 | Isolation from Futures | Mandatory (run validity) | v8 (Futures snapshot unchanged) | **DEMONSTRATED at the end of v8.** The stage-by-stage snapshots of H2-P2 are not reported |
| 17 | G2 provisioning on the storage | Mandatory | v2 (nine-stage G2 on the named volume) | **DEMONSTRATED** (operator-reported) |
| 9 | Unexpected writer exposure | Advisory | — | Covered by the accepted risk (section 24.3) |
| 10, 11 | Backup and restore complexity | Advisory | Not tested | **OPEN** (section 24.6) |
| 16 | Compose compatibility | Advisory | Not tested | **OPEN.** Per H2-P2, Option B needs a D1 Compose change (`external: true`) (section 24.6) |
| 12, 14, 15 | Operator error risk, reproducibility, auditability | Advisory | Not reported | Not assessed |

No H2-P2 disqualifying condition is reported: no FAIL_STOP, false exit 13, non-exclusive lock, reader mutation or G2 failure on the named volume.

### 24.5 Demonstrated behaviour and formal acceptance

| Milestone | Status |
| --- | --- |
| Option B technical behaviour on PARADOX | **DEMONSTRATED** by focused, operator-reported smoke tests (sections 24.2 and 24.4) |
| Host-access residual risk (row 4) | **ACCEPTED** by the owner, 2026-12-04 |
| Complete H2-X procedure (101 containers, per-step evidence) | **NOT EXECUTED** |
| Independent review of archived evidence | **NOT PERFORMED** |
| Formal Z5 acceptance | **NOT GIVEN.** Z5 stays **DEFERRED** |

### 24.6 Z5 and what remains

**For formal Z5 closure.** Owner decisions only; no new test is implied:
1. **Scope acceptance.** Either accept the focused, operator-reported v2 to v8 results as sufficient Z5 evidence, in place of the complete H2-X procedure and independent evidence review, or require the gaps of section 24.4 to be evidenced: rows 2, 5, 6, 8 and 13, and the S2 image check of section 24.2.
2. **Z5 selection.** Formally select Option B, the Docker named volume, which disposes of runbook OD-1.

**Carried forward to D05-X.** These are existing open items, not new milestones. They are not needed to close Z5, but they block provisioning:
- **Backup and restore arrangement** for a named volume (H2-P2 rows 10 and 11; acceptance-plan checks D05-09 to D05-11; runbook OD-5).
- **Deployment configuration:**
  - the named-volume declaration in the D1 Compose configuration (H2-P2 row 16; D1 is NOT AUTHORIZED);
  - the read-only transition and the ownership on the chosen storage (runbook OD-2 and OD-3);
  - the host command sequences (runbook OD-7).

### 24.7 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| H2-I2 (dedicated Equity image `sha256:9328a76a…7246a25`) | **BUILT** on PARADOX (operator-reported) |
| H2-B focused tests v2 to v8 (Option B) | **PASS** (operator-reported; not the complete H2-X procedure; archived evidence not independently verified) |
| Host-access residual risk for Option B | **ACCEPTED** by the owner, 2026-12-04 |
| Z1, Z2, Z4; Z3 | Unchanged (section 21.3): approved; approved in principle |
| Z5 | **DEFERRED.** Option B preferred; row-4 risk accepted; scope acceptance and formal selection pending (section 24.6) |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| OD-1 | **OPEN**, pending the Z5 selection. OD-2 to OD-7 and OD-9 stay **OPEN**; OD-8 disposed (section 23.2) |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |

## 25. Z5 final storage decision: H2-X evidence scope and Option B selection (2026-12-04)

This section records two owner decisions that dispose of the two items of section 24.6, "For formal Z5 closure". Section 24 is not rewritten: its evidence classes, reconciliation and limitations stand. Z1 to Z4 (section 21.3) and EI7E-D05A to D05F (section 20) are unchanged. **EI7E-D05 is not satisfied.**

### 25.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | Z5 final storage decision, documentation only, 2026-12-04 |
| Source | The owner's final Z5 storage decision instruction of 2026-12-04 |
| Repository state read | northstar-docs `c70b726` (`develop`, including section 24 as northstar-docs #83) |

### 25.2 Owner decisions (2026-12-04)

| ID | Decision | Status |
| --- | --- | --- |
| Decision 1: H2-X evidence scope | The focused, operator-reported H2-B v2 to v8 smoke-test evidence (section 24.2) is accepted in place of executing the 101-container H2-X procedure. The technical limitations and evidence-class distinctions of sections 24.2, 24.4 and 24.5 remain acknowledged and are accepted for this scoped decision | **APPROVED — 2026-12-04** |
| Decision 2: Z5 storage form | **Option B, the Docker named volume.** Host PARADOX; private, single-operator Northstar Equity deployment. The Docker host-access residual risk was accepted earlier the same day (section 24.3) | **APPROVED — 2026-12-04** |

**What these decisions are not:**
- **Owner acceptance, not new evidence.** Decision 1 accepts the reported evidence as sufficient for Z5. It does not mean the 101-container procedure was executed, or that archived evidence was independently verified. The H2-B results remain **OPERATOR-REPORTED HOST EVIDENCE**, and the gaps listed in section 24.4 remain as recorded, accepted rather than closed.
- **No operational authority.** Neither decision authorizes provisioning, the creation of a production or operational Equity database, D05-X, the D1 activation or V1.

### 25.3 Effect on existing records

| Record | Effect |
| --- | --- |
| Z5 (section 21.3: "Storage form (host bind mount or named volume)") | **Decided**: Option B, the Docker named volume. Section 21.3 is not rewritten; this section supersedes its "DEFERRED" |
| Runbook OD-1 (storage form: host bind or named volume) | **Resolved** by the Z5 selection. The runbook's P0 prerequisite E3 is decided |
| Runbook section 24, criterion 8 | OD-1 is resolved. OD-2, OD-3 and OD-5 stay open, so the criterion stays **not met** |
| Runbook OD-7 (host command sequences, "after OD-1") | Its precondition, OD-1, is resolved. OD-7 itself stays **OPEN** |
| Section 24.4 reconciliation | Unchanged. Its rows keep their reported status, and the scope acceptance covers them |

### 25.4 What remains (unchanged requirements, not new ones)

D05-X stays **NOT AUTHORIZED** and needs its own owner authorization (section 20.4). Before it, these existing items remain:
- **Backup and restore:** acceptance-plan checks D05-09 to D05-11, and runbook OD-5 (restore switch-over).
- **Deployment configuration:**
  - the named-volume declaration in the D1 Compose configuration, including `external: true` (pending; D1 is **NOT AUTHORIZED**);
  - runbook OD-2 (read-only transition) and OD-3 (UID, GID and ownership), each under its existing requirements;
  - runbook OD-7 (host command sequences).
- **D05-R:** criteria 4 to 10 of runbook section 24 stay open, and D05-R stays **DRAFT — NOT AUTHORIZED FOR EXECUTION**.
- **Other open items:** OD-4, OD-6 and OD-9 are unchanged.

### 25.5 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| H2-X evidence scope (Decision 1) | **APPROVED — 2026-12-04** (owner acceptance of operator-reported evidence) |
| Z5 (storage form) | **APPROVED — 2026-12-04: Option B, Docker named volume**, PARADOX, private single-operator use |
| Host-access residual risk | **ACCEPTED** (section 24.3) |
| Z1, Z2, Z4; Z3 | Unchanged (section 21.3): approved; approved in principle |
| OD-1 | **RESOLVED** (Z5) |
| OD-2 to OD-7, OD-9 | **OPEN**; OD-8 disposed (section 23.2) |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under these decisions |

## 26. D05-X named-volume backup and restore policies: OD-2, OD-3, OD-5 and backup destination (2026-12-05)

This section records four owner-approved policies for backing up and restoring the sealed database on the Z5 Option B named volume. They are **policies**: exact paths, volume names and command sequences stay pending (OD-7). Sections 20 to 25 are unchanged. **EI7E-D05 is not satisfied.**

### 26.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | D05-X named-volume backup and restore governance, documentation only, 2026-12-05 |
| Source | The owner's D05-X named-volume backup and restore governance instruction of 2026-12-05 |
| Repository state read | northstar-docs `aaac38c` (`develop`); northstar-api `3399233` (T1 source and tests, read only) |

### 26.2 Owner decisions (2026-12-05)

| Item | Approved policy | Status |
| --- | --- | --- |
| OD-5: restore switch-over | Restore into a fresh, isolated Docker named volume. Verify the restored database against the approved manifest with T1 `verify --full`. Never overwrite the served named volume during a restore. Switch E1 to the verified replacement only through the approved D1 deployment configuration and pre-serve gate. If verification fails, E1 stays stopped. **No volume switch-over is authorized yet** | **APPROVED — 2026-12-05** (policy) |
| Backup destination | A separate, access-controlled **host** backup location: outside Docker-managed volumes, the Northstar source workspace and Futures resources; preferably on a different physical storage device or destination; never mounted into E1. The exact path, access permissions, retention and recovery arrangements remain deployment-planning requirements | **APPROVED — 2026-12-05** (policy). **No path is approved** |
| OD-2: sealing | Linux filesystem ownership and permission controls are enforced. E1 mounts the approved sealed database read-only. Ordinary write-capable processes must not modify a sealed database. The exact, safe transition from writable generation to sealed storage is documented (runbook section 10). The Docker-administrator residual-risk acceptance of Z5 (section 24.3) is unchanged | **APPROVED — 2026-12-05** (policy); exact command sequences subject to review |
| OD-3: database ownership | The database owner and the intended E1 reading identity are **UID 10001**. The existing `0600` database-file requirement is respected (runbook F8). Pre-seal and post-seal directory permissions and ownership transitions are defined (runbook section 10). Backup and restore use an explicitly authorized identity able to read the file. No privileged-container access or permission bypass may be introduced as an undocumented workaround | **APPROVED — 2026-12-05** (policy) |

**What these decisions are not:**
- **Not a path or a name.** No host backup path, volume name or retention period is approved. The backup-destination policy is recorded separately from its still-unselected physical location.
- **Not commands.** Command sequences are host-specific and stay subject to review and validation (OD-7). Nothing in them is tested.
- **Not execution.** Nothing authorizes provisioning, sealing, a backup, a restore, a drill, a volume switch-over, D05-X, the D1 activation or V1.

### 26.3 Unresolved D05-10 and D1 sequencing dependency

- **D05-10** (acceptance plan, section 5) requires a restore drill that ends with E1 restarted and identical responses ("E1 stopped; verify; restart").
- **Restart path.** Runbook step R16 and the OD-5 policy permit an E1 restart, or a switch-over, only through the pre-serve gate and the approved D1 configuration.
- **The gate belongs to D1.** Z4, OD-4 and OD-6 place it there. It is **NOT IMPLEMENTED** (runbook section 15), and D1 is **NOT AUTHORIZED**.
- **Verification alone is not completion.** A successfully verified restore file does **not** complete D05-10; identical E1 responses after a gated restart are required.
- **The conflict.** D05-X does not require D1, yet D05-10 cannot be completed without the D1 gate. This sequencing conflict **needs a separate governance resolution**. No interim bypass is chosen or authorized.

### 26.4 Effect on existing records

| Record | Effect |
| --- | --- |
| Runbook OD-2, OD-3, OD-5 | **Decided at policy level**, 2026-12-05. Their exact mechanisms are recorded in the runbook as mandatory pre-execution gates, pending OD-7 |
| Runbook OD-7 | **OPEN**: host-specific command sequences require review and validation |
| Runbook P0 E5 | The backup-destination policy is decided; the physical location stays to be selected and recorded in the authorization record |
| Runbook section 24, criterion 8 | OD-1 is resolved (section 25); OD-2, OD-3 and OD-5 are decided as policy. Whether the gates as documented meet criterion 8 is for the owner's executable review of D05-R. Not assessed as met here |
| D05-09, D05-10, D05-11 | Stay **PLANNED**. The runbook now defines their named-volume procedures and drills (sections 11.1, 12.1 to 12.3) |

### 26.5 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| OD-5 (restore switch-over) | **APPROVED — 2026-12-05** (policy); switch-over **not authorized** |
| Backup destination | **APPROVED — 2026-12-05** (policy); physical path **not selected** |
| OD-2 (sealing) | **APPROVED — 2026-12-05** (policy); command sequences pending |
| OD-3 (ownership, UID 10001) | **APPROVED — 2026-12-05** (policy) |
| OD-7 | **OPEN** |
| OD-4, OD-6, OD-9 | **OPEN** (unchanged); OD-1 resolved (section 25); OD-8 disposed (section 23.2) |
| D05-10 and D1 sequencing | **UNRESOLVED**; needs separate governance resolution (section 26.3) |
| Z5; H2-X evidence scope | Unchanged (section 25) |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under these decisions |

## 27. Staged D05-10 restore acceptance and D1 sequencing (2026-12-05)

This section records the owner's decision that resolves the D05-10 and D1 sequencing conflict of section 26.3. It supersedes that section's "UNRESOLVED" status; section 26.3 itself is not rewritten. No D05-10 requirement is removed. Z5 (section 25), and OD-2, OD-3, OD-5 and the backup-destination policy (section 26), are unchanged. **EI7E-D05 is not satisfied.**

### 27.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | D05-10 and D1 sequencing governance, documentation only, 2026-12-05 |
| Source | The owner's D05-10 and D1 sequencing instruction of 2026-12-05 |
| Repository state read | northstar-docs `113b785` (`develop`, including section 26 as northstar-docs #85) |

### 27.2 Owner decision (2026-12-05)

**APPROVED — 2026-12-05.** D05-10 ([acceptance plan, section 5](Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Acceptance-Plan.md#5-acceptance-matrix-d05-01-to-d05-18)) is split into two stages. Every original requirement is kept.

| Stage | Owed by | Responsibilities | Status |
| --- | --- | --- | --- |
| **Stage A: restore integrity** | **D05-X** | 1. Create a fresh, isolated restore destination on the Z5-approved Docker named-volume storage. 2. Restore the approved backup without overwriting the served volume. 3. Run T1 `verify --full` against the approved manifest. 4. Demonstrate invalid-backup rejection. 5. Record the evidence in A5, A6 and the other applicable records. 6. Ensure that failures stop the procedure and can never result in serving an invalid database. **Stage A requires neither starting E1 nor a volume switch-over** | Not implemented; not executed. D05-X **NOT AUTHORIZED** |
| **Stage B: restore serving acceptance** | **D1** | 1. Implement and validate the mandatory pre-serve gate. 2. Configure E1 to use the verified restored named volume. 3. Start E1 only after the pre-serve gate succeeds. 4. Demonstrate identical API responses against the required reference. 5. Record the remaining D05-10 restore-serving evidence. **Stage B must not bypass any existing security or integrity requirement** | Not implemented. D1 **NOT AUTHORIZED** |

**Overall acceptance.** D05-10 is fully accepted **only after both Stage A and Stage B pass**. Successful T1 verification alone is insufficient.

### 27.3 The circular dependency and its resolution

**The conflict, as recorded before this decision:**
1. **D05-X owes D05-10.** The acceptance plan's D05-10 row names D05-R and D05-X. Its environment note says deployment evidence "is produced under D05-X, which does not require the D1 activation or V1 acceptance first".
2. **Full D05-10 needs D1.** It requires an E1 restart through the pre-serve gate, which D1 integrates (Z4; OD-4; OD-6). Runbook section 12.2 and section 26.3 record this.
3. **D1 waits for EI7E-D05.** D1's entry condition is [design section 25.10](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#2510-deployment-prerequisites), item 1: "EI7E-D05 satisfied". It applies to D1 through the D1 row of section 15.9 ("the approved deployment prerequisites"). It is restated in:
   - section 20.4 ("Both stay blocked until the EI7E-D05 evidence is complete");
   - the D05-X row of section 20.9;
   - [design section 29.6](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md#296-dependencies);
   - runbook section 25.

   That evidence includes all of D05-10, so D1 could never start.

**The amendment.** This is the smallest change that breaks the cycle:

| Gate | As amended on 2026-12-05 |
| --- | --- |
| **D05-X acceptance** | D05-X is evaluated against **D05-10 Stage A** and its other, unchanged obligations (D05-01 to D05-18 as assigned). The Stage B part of D05-10 is not a D05-X obligation |
| **D1 entry** (design section 25.10 item 1, as applied through section 15.9 to D1) | Satisfied when every EI7E-D05 obligation **other than D05-10 Stage B** is met, **including D05-10 Stage A**. Every other D1 prerequisite (design section 25.10 items 2 to 7) is unchanged |
| **D1 acceptance** | D1 owes **D05-10 Stage B**. D1 is not accepted until Stage B passes. How D1 sequences Stage B relative to enabling the gateway routes is part of D1's own authorization and design, and must keep the prohibition below |
| **EI7E-D05 satisfaction** | Only when every D05-01 to D05-18 row passes, **including both stages of D05-10** |
| **V1 and operational exposure** | Unchanged in substance: V1 requires EI7E-D05 to be fully satisfied, including Stage B. Operational Equity exposure stays **prohibited** until EI7E-D05 is satisfied |

**What this does not change:**
- D05-X does **not** start E1 or switch volumes.
- No interim gate, bypass or E1 start outside the pre-serve gate is authorized.
- D05-X, D1 and V1 each still need their own explicit owner authorization.

### 27.4 Effect on existing records

These are dated amendments; the historical text is not rewritten.

| Record | Amendment |
| --- | --- |
| Section 26.3 (UNRESOLVED) | Resolved by section 27 |
| Sections 20.4, 20.9 and 15.9; design sections 25.10 and 29.6 | "Until the EI7E-D05 evidence is complete" reads, for **D1's entry**, as section 27.3. A dated note is added at design section 25.10 |
| Acceptance plan, section 5 (D05-10) | A dated staged-acceptance note: Stage A under D05-X, Stage B under D1 |
| Runbook sections 12.1, 12.2, 21 and 25 | Dated notes: section 12.1 is Stage A; section 12.2's conflict is resolved; R16 and the identical-response comparison belong to Stage B |

### 27.5 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| Staged D05-10 acceptance | **APPROVED — 2026-12-05** |
| D05-10 | **PLANNED**. Stage A (D05-X): not implemented or executed. Stage B (D1): not implemented or authorized. Fully accepted only when both pass |
| D05-10 and D1 sequencing | **RESOLVED** by staged acceptance (section 27.3) |
| D05-X | **NOT AUTHORIZED**; evaluated against Stage A and its other unchanged obligations |
| EI-7E D1 activation | **NOT AUTHORIZED**; entry per section 27.3; owes Stage B |
| EI-7E V1 | **NOT AUTHORIZED**; requires EI7E-D05 fully satisfied |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| OD-7 | **OPEN** |
| Z5; OD-2, OD-3, OD-5; backup destination | Unchanged (sections 25 and 26); backup path and operational configurations **pending** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this decision |

## 28. OD-7 host-specific procedure preparation: backup location and UID access evidence (2026-12-05)

This section records three things:
- the owner's selection of the physical backup location;
- the operator-reported UID 10001 access test;
- the preparation of host-specific command templates for OD-7, in [runbook section 27](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#27-od-7-host-specific-procedures-on-paradox-templates-2026-12-05).

It adds no governance decision and no identifier. Sections 20 to 27 are unchanged. **OD-7 stays OPEN. EI7E-D05 is not satisfied.**

### 28.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | OD-7 host-specific procedure finalization, documentation only, 2026-12-05 |
| Source | The owner's OD-7 host-specific procedure instruction of 2026-12-05, which reports the backup-location selection, its access-control preparation and the UID access test |
| Repository state read | northstar-docs `4b1d167` (`develop`, including section 27 as northstar-docs #86); northstar-api `3399233` (T1, the G2 operator, `deploy/Dockerfile.api` and the staged D1-A overlay, read only); northstar-infrastructure `0998d42` (the read-only connection, read only) |

**Evidence classes:** **OWNER SELECTION** and **OPERATOR-REPORTED HOST EVIDENCE**, as in section 24.1: stated in the owner's instruction, not re-run, and no archived evidence independently reviewed. **SOURCE FACT**: read in the merged source above.

### 28.2 Backup location (OWNER SELECTION, 2026-12-05)

| Item | Value |
| --- | --- |
| Selected path | `C:\Local Disk(E)\Codes\Northstar-Equity-Backups`, on PARADOX |
| Drive | **C:**, despite the parent folder's name |
| Replaces | The earlier proposal `C:\Northstar-Equity-Backups`, made in an engineering session and never recorded in governance |
| Preparation | Created and verified with the approved access-control preparation script (OPERATOR-REPORTED) |
| NTFS access control | `PARADOX\dhrub`: Modify. `NT AUTHORITY\SYSTEM`: Full Control. `BUILTIN\Administrators`: Full Control. Inheritance disabled. No general Users or Authenticated Users entries. Empty after preparation (OPERATOR-REPORTED) |
| Classification | A **local** backup and restore-drill destination. **Not** an independent disaster-recovery copy |
| Housekeeping | A sibling of the Northstar source workspace. It stays excluded from repository cleanup and unrelated workspace operations |

**Against the backup-destination policy of section 26.2:**
- **Met** (as reported):
  - a host location;
  - outside Docker-managed volumes;
  - outside the source workspace (a sibling, not a child);
  - outside Futures resources;
  - access-controlled.
- **Never mounted into E1.** This stays a rule (runbook section 27.7).
- **Not met: the stated preference** for a different physical storage device or destination. The owner's classification above records this; whether D05-X may proceed with a same-device local backup is listed in section 28.6.
- **Still open:** retention and recovery arrangements.

### 28.3 UID 10001 access test (OPERATOR-REPORTED HOST EVIDENCE, 2026-12-05)

| Item | Value |
| --- | --- |
| Run ID | `northstar-od7-uid-20261205t060729z-861ea564` |
| Image | `sha256:9328a76ac6396ed024e4897ee28ae5a3049cf39924d28343d80529cee7246a25` (the H2-I2 image of section 24.2) |

**Results:**
- UID 10001 wrote and read a temporary file through the approved Windows bind mount of the backup folder, and the Windows-side readback passed.
- The restricted NTFS access control was unchanged.
- No Docker volume was created.
- The exact temporary container and file were removed, and the folder was empty afterwards.
- The protected Futures resources were unchanged.

**What it does not establish:**
- that T1 can open and verify a SQLite file through a **read-only** bind mount of this folder (runbook PV-6);
- the copy of a database file;
- named-volume initialization, the sealing transition, a restore or a rejection drill;
- any complete procedure.

The test is **not to be repeated** for this record. It does not validate the backup procedure.

### 28.4 Procedure preparation (runbook section 27)

| Area | Runbook | Status |
| --- | --- | --- |
| Host conventions, helper profile, pre-start inspection, exact-resource cleanup | 27.2, 27.3 | **TEMPLATE — NOT EXECUTED** |
| Named-volume initialization with UID 10001 ownership | 27.4 | **TEMPLATE — NOT EXECUTED**. Relies on Docker's copy of the image's `/data` ownership into an empty volume, which is DOCKER-DOCUMENTED. H2-B v2's ownership PASS is operator-reported, and its mechanism is not recorded, so equivalence is **not established** |
| OD-2 and OD-3 sealing transition (`0700`/`0600` to `0500`/`0400`) | 27.6 | **TEMPLATE — NOT EXECUTED** |
| D05-09 backup (B1 to B7) | 27.7 | **TEMPLATE — NOT EXECUTED** |
| D05-10 Stage A restore (R1 to R15) | 27.8 | **TEMPLATE — NOT EXECUTED** |
| D05-11 invalid-backup rejection drills | 27.9 | **TEMPLATE — NOT EXECUTED** |
| PARADOX validation items PV-1 to PV-10 | 27.10 | **Not validated** |

**Source facts found during preparation** (northstar-api `3399233`):
1. **Image GID not established.** `deploy/Dockerfile.api` creates the image user with `useradd --system --uid 10001` and no `--gid`, so its group has a system-assigned GID. OD-3 fixes the **UID** at 10001. GID 10001 is not assumed; the observed GID is recorded.
2. **`VOLUME ["/data"]` and `/equity`.** The image declares `VOLUME ["/data"]`. A container that mounts the Equity volume at `/equity` (the D1-A path) and leaves `/data` uncovered makes Docker create an anonymous volume. The templates cover `/data` with a tmpfs. The **staged D1-A overlay** mounts a tmpfs at `/tmp` but not at `/data`; this is recorded for D1 and is not changed (D1 is **NOT AUTHORIZED**).
3. **Plain `verify` exit codes.** Plain `verify` compares the file name before anything else in the database, and the header before size and SHA-256 (`verifier.verify_approved`). A one-byte change or size change gives exit 12 only if the 100-byte header is intact. A header change can give 5 or 6, and a file shorter than 100 bytes gives 5.
4. **`verify --full` exit codes.** `verify --full` compares the file name first (12), then reruns every candidate check, and compares manifests last. Any of 4 to 10, 12 or 13 can therefore be returned, and exit 12 is **never assumed** for a full-verification failure.

**Docker behaviour the templates take into account (DOCKER-DOCUMENTED, not validated on PARADOX):**
- `docker volume create` returns an existing volume of the same name without an error. A volume's absence must therefore be checked first.
- Volume labels cannot be changed after creation, so a FAILED restore volume is recorded in A6, not by a label.

### 28.5 Effect on existing records

| Record | Effect |
| --- | --- |
| Section 26.2, backup destination | Policy unchanged. The physical location is now **selected** (section 28.2) |
| Runbook section 4 (`<SEALED_BACKUP_LOCATION>`) and P0 E5 | Dated notes: location selected; still recorded in A1 |
| Runbook OD-2, OD-3 | Policies unchanged. Proposed command sequences are in runbook sections 27.4 and 27.6, not reviewed |
| Runbook OD-7 | **OPEN**. Templates written; review, PARADOX validation and runbook section 27.11 remain |
| Runbook section 24, criterion 10 | Written as templates, not reviewed: **not met** |
| D05-09, D05-10, D05-11 | **PLANNED** |
| Acceptance plan | Unchanged |

### 28.6 Remaining prerequisites before a D05-X authorization

The complete list is runbook section 27.11. In summary:
- **Owner review** of the section 27 templates.
- **PV validation.** How PV-1 to PV-10 are validated: a narrowly scoped, separately authorized validation, or STOP-gated checkpoints at the start of D05-X.
- **Names and locations:**
  - the served and restore volume names;
  - the approved manifest's location and protection (OD-4);
  - the evidence location and retention (OD-9).
- **Drill and backup decisions:**
  - the mismatched-image drill: accept the local `m09` and `m04` evidence, or authorize a disposable image;
  - the fallback if T1 cannot verify a copy through the bind mount;
  - whether a same-device local backup suffices for D05-X.
- **Facts to record:**
  - the image GID;
  - the H2-P2 S2 image check (section 24.2);
  - the Futures snapshot method.
- **Procedures not yet written:** byte-exact capture of the S1 candidate manifest, and the S1 and P1 host templates.
- **D05-R:** the other open criteria (runbook section 24).
- **Authorization:** the EI7-CF7-2 amendment conditions (section 20.4), A1, and D05-X's own owner authorization.

### 28.7 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| Backup location | **SELECTED** by the owner, 2026-12-05: `C:\Local Disk(E)\Codes\Northstar-Equity-Backups`; local drill destination, not disaster recovery |
| UID 10001 bind-mount access test | **OPERATOR-REPORTED PASS**; not a validation of any procedure |
| OD-7 templates (runbook section 27) | **PREPARED — TEMPLATE — NOT EXECUTED**; not reviewed; not validated on PARADOX |
| OD-7 | **OPEN** |
| OD-2, OD-3, OD-5; backup-destination policy | Unchanged (section 26) |
| OD-4, OD-6, OD-9 | **OPEN** (unchanged) |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this record |

## 29. OD-7 PV-1 to PV-10 evidence reconciliation and PV-6 read-only bind result (2026-12-05)

This section records the operator-reported PV-6 result and reconciles the PARADOX validation items PV-1 to PV-10 ([runbook section 27.10](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#2710-paradox-validation-items)) against the evidence already on record. It adds no governance decision and no identifier. Sections 24 to 28 are unchanged, and the H2-X evidence scope and Z5 (section 25) are not reopened. **OD-7 stays OPEN. EI7E-D05 is not satisfied.**

### 29.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | OD-7 PV evidence reconciliation, documentation only, 2026-12-05 |
| Source | The owner's OD-7 PV-1 to PV-10 evidence reconciliation instruction of 2026-12-05, which reports the PV-6 run |
| Repository state read | northstar-docs `ef8d91e` (`develop`, including section 28 as northstar-docs #87); northstar-api `3399233` (T1 `verifier.py` and `storage.py`, read only) |

**Evidence classes:** **OPERATOR-REPORTED HOST EVIDENCE**, as in section 24.1: stated in the owner's instruction, not re-run, and no archived evidence independently reviewed. **SOURCE FACT**: read in the merged source above.

### 29.2 PV-6 run (OPERATOR-REPORTED HOST EVIDENCE, 2026-12-05)

| Item | Value |
| --- | --- |
| Run ID | `northstar-od7-pv6-20261205t074324z-dfa631db` |
| Image | `sha256:9328a76ac6396ed024e4897ee28ae5a3049cf39924d28343d80529cee7246a25` (H2-I2, section 24.2) |
| Bind source | An isolated, temporary subfolder of the selected backup location `C:\Local Disk(E)\Codes\Northstar-Equity-Backups` (section 28.2) |
| Database SHA-256 | `B8396C5EE7E7AD654BAB2BD96A6C30E2919DC2AA8177A6593CD62635AD811C95` (disposable synthetic test database) |
| Final result | `OD7 PV6 READONLY BIND PASS` |

**Reported sequence and results:**
1. A disposable named volume was initialized.
2. G2 generated the full nine-stage synthetic database on it.
3. A T1 candidate manifest was generated and verified.
4. The original database passed `verify --full`.
5. Only `equity.sqlite3` was copied to the isolated Windows subfolder.
6. The Windows-side SHA-256 of the copy equalled the original's.
7. T1 `verify --full` returned **VERIFIED** on the copy, read through a **read-only** Windows bind mount, against the original candidate manifest read from the disposable volume.
8. The database SHA-256 and inventory were unchanged.
9. The six test containers, the disposable volume, the copied file and the temporary folder were removed.
10. The backup location's access control and the protected Futures resources were unchanged.

**What it establishes:** T1 `verify --full` can open, read and verify a SQLite file through a read-only Docker Desktop bind mount of the selected backup location, without SQLite locking failure and without changing the file.

**What it does not establish:**
- **Plain `verify`** through the bind mount: not run. Its file and SQLite operations are a subset of `verify --full`'s (SOURCE FACT: both use `PinnedFile`, `require_no_sidecars` and `read_only_database`; `verifier.py` at `3399233`), but that is a static finding, not a runtime result.
- **The D05-09 backup procedure.** The run is a test-only synthetic operation, not a backup. It differs from runbook section 27.7 as follows:

| Aspect | PV-6 run (as reported) | Runbook section 27.7 | Consequence |
| --- | --- | --- | --- |
| Copy method | Not reported | B3: a helper with the source volume read-only at `/equity`, the new folder writable at `/backup`, `$DataCover`, `umask 077`, an empty-folder check and `cp` | **B3 is not evidenced** |
| Source | Unsealed disposable volume | Sealed served volume (`0500`/`0400`) | Copy from a sealed volume not evidenced |
| Manifest | Candidate manifest read from the disposable volume | Approved manifest through a single-file read-only bind (`$ManifestMount`) | PV-7 not evidenced |
| B4 mounts | The disposable volume was mounted with the copy | The source volume is **not** mounted in B4 | B4's exact mount map not evidenced |
| Helper profile | Not reported | H-1 to H-4 (user, network, read-only root, capabilities, pre-start inspection) | PV-5 and PV-8 not evidenced |
| Folder | An isolated subfolder; its access control not reported | B1: `New-Item` new folder with its access control checked | PV-10 not evidenced |
| Windows hash | Matched; method not reported | B6: `Get-FileHash` and length against A4 | Method not evidenced |

**Conclusion.** PV-6's evidence extends only to the T1-through-read-only-bind question that B4, R7 and the drills share. It does not extend to B1, B3 or B6, or to D05-09 as a whole. PV-6 is **not to be repeated**.

### 29.3 PV-1 to PV-10 reconciliation

The item-by-item table is in [runbook section 27.10](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#2710-paradox-validation-items). In summary:

| Assessment | Items |
| --- | --- |
| **DEMONSTRATED** as worded | None |
| **PARTIAL** | PV-2 (image identity and entry points only); PV-3 (UID 10001 write access to a fresh volume, mechanism not recorded); PV-6 (`verify --full` demonstrated; plain `verify` not run) |
| **NOT TESTED** | PV-1, PV-4, PV-5, PV-7, PV-8, PV-9, PV-10 |

**Unresolved host and image prerequisites:**
- **Docker CLI** (PV-1, PV-4, PV-5): Docker Desktop and Engine versions; `--pull never`, the tmpfs `--mount` options and `--filter volume=`; tmpfs cover of `VOLUME ["/data"]`; `inspect` of an unstarted helper.
- **Image tools** (PV-2): `sh`, `stat`, `chmod`, `cp`, `ls` and `wc` in the pinned image, whose build file is in no repository; the NV2 configuration line.
- **Filesystem** (PV-3, PV-7, PV-10): the copy-up result of NV6 (owner, `<IMAGE_GID>`, copied mode, `chmod 0700`); the single-file manifest bind; the access control of a new child folder of the backup location.
- **PowerShell** (PV-8, PV-9): the edition, the H-3 stderr capture, and the drill alteration templates.
- **Image GID.** Still **not established**; GID 10001 is not assumed.

### 29.4 Shortest outstanding checklist for OD-7

**Technical validation.** Either one narrowly scoped, separately authorized validation on a disposable volume, or STOP-gated checkpoints at the start of D05-X; the choice is the owner's (runbook section 27.11, item 2). It need not repeat PV-6, the UID access test or H2-B:
1. PV-1: record the Docker versions; confirm the three CLI features with the first created helper.
2. PV-2: NV2 output; one probe for the six tools; record `<IMAGE_GID>` (runbook section 27.11, item 9).
3. PV-3, PV-4, PV-5: NV3 to NV7 as written on a disposable volume, with the pre-start inspection of H-2.
4. PV-7: one T1 run reading the manifest through `$ManifestMount`.
5. PV-8: the PowerShell edition, and one H-3 collection of a T1 result line.
6. PV-9 and PV-10, host-only, with no Docker: the drill alteration templates on a scratch copy, and the access control of a new child folder. Both are also self-evidencing at first use (drill records; the B1 STOP check).
7. PV-6, plain `verify`: the owner accepts the source finding of section 29.2, or plain `verify` is checked at the first drill.

**Facts and procedures** (runbook section 27.11, items 10 to 13): the H2-P2 S2 image check; the Futures snapshot method; byte-exact S1 manifest capture; the S1 and P1 host templates.

**Owner decisions** (runbook section 27.11; none decided here):
- review of the section 27 templates (item 1, and runbook section 24, criterion 10);
- the PV validation method (item 2);
- the served and restore volume names and labels (item 3);
- the approved manifest location and protection, OD-4 (item 4);
- `<EVIDENCE_DIR>`, and evidence and backup retention, OD-9 (item 5);
- drill 4 (item 6);
- whether D05-X proceeds with a same-device local backup (item 8). The same-device limitation is accepted only for the local backup and restore-drill classification of section 28.2; that acceptance is **not** extended to independent disaster recovery.

Item 7 (the fallback if PV-6 fails) is not triggered by the current evidence. B4's own STOP rule still applies at first use.

### 29.5 Effect on existing records

| Record | Effect |
| --- | --- |
| Runbook section 27.1 | Dated note: T1 through a read-only bind mount is OPERATOR-REPORTED for `verify --full` |
| Runbook sections 27.7, 27.10, 27.11 and 27.12 | Dated notes: PV-6 result and limits; the PV-1 to PV-10 reconciliation; item 7 not triggered |
| Runbook OD-7 (section 26) | Dated note; still **OPEN** |
| Runbook section 24, criterion 10 | Unchanged: **not met** (templates not reviewed) |
| D05-09, D05-10, D05-11 | **PLANNED**. No backup, restore or drill has been executed |

### 29.6 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| PV-6 | **OPERATOR-REPORTED PASS for `verify --full`**; plain `verify` not run; not a validation of D05-09 |
| PV-1 to PV-10 | None fully demonstrated; PV-2, PV-3 and PV-6 partial; seven not tested (section 29.3) |
| OD-7 templates (runbook section 27) | **PREPARED — TEMPLATE — NOT EXECUTED**; not reviewed |
| OD-7 | **OPEN**. Not ready for closure |
| OD-4, OD-6, OD-9 | **OPEN** (unchanged) |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this record |

## 30. OD-7 focused and host-only PV validation results (2026-12-05)

This section records two operator-reported PARADOX runs and updates the PV reconciliation of section 29 accordingly. It adds no governance decision and no identifier. Section 29 is not rewritten; where its PV assessments, checklist or status differ from this section, this section supersedes them. The H2-X evidence scope and Z5 (section 25) are not reopened. **OD-7 stays OPEN. EI7E-D05 is not satisfied.**

### 30.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | OD-7 focused and host-only PV evidence, documentation only, 2026-12-05 |
| Source | The owner's OD-7 documentation reconciliation instruction of 2026-12-05, which reports both runs |
| Repository state read | northstar-docs `323828c` (`develop`, including section 29 as northstar-docs #88) |

**Evidence class:** **OPERATOR-REPORTED HOST EVIDENCE**, as in section 24.1: stated in the owner's instruction, not re-run, and no archived evidence independently reviewed.

### 30.2 Focused disposable-volume run: PV-1 to PV-5, PV-7, PV-8

| Item | Value |
| --- | --- |
| Run ID | `northstar-od7-pvfocus-20261205t120708z-b5f3a911` |
| Script | `northstar_od7_pv1_5_7_8_focus_v2.ps1` (not in a repository) |
| Outcome | `OD7 PV1-5-7-8 FOCUS PASS` |
| Runtime | Docker CLI and Engine 29.8.0, context `desktop-linux`. Windows PowerShell 5.1.26100.9818 |
| Image | `sha256:9328a76ac6396ed024e4897ee28ae5a3049cf39924d28343d80529cee7246a25` (H2-I2) |

**Reported results:**
- **PV-2:** the required tools are present; the image user is UID 10001 with **GID 999**.
- **PV-3:** the root of a disposable named volume had mode `0700`.
- **PV-4:** with a tmpfs at `/data`, no unplanned anonymous volume was created.
- **PV-5:** the requested and effective mount inspections passed before the container started.
- **PV-7:** a read-only single-file bind mount of a manifest appeared to T1 as a regular, non-symbolic-link file, and T1 returned **VERIFIED**.
- **PV-8:** stderr was captured byte-exact, separately from stdout.
- **Disposable manifest:** a manifest exported during the run had SHA-256 `C8A281EAF24E377A40C4847A33735E66586FC014C840B52E050045B1EF7720F2`. It is disposable test evidence, **not** an approved A4 manifest.
- **Cleanup:** six owned disposable containers, the named volume, the temporary manifest and the temporary folder were removed. The protected Futures snapshot, the backup root's access control, the empty backup root and the Docker volume inventory were unchanged.

**Boundaries:**
- **Scope.** A focused test on disposable resources. Not NV1 to NV8, sealing, a backup or a restore on an authorized volume.
- **Not stated in the report:**
  - the Docker Desktop application version (PV-1);
  - the volume root's mode before `chmod` (PV-3);
  - the T1 mode used for the PV-7 check;
  - whether the stderr capture used H-3's `cmd` redirection exactly (PV-8).
- **GID.** GID 999 is an observed value. The templates still read `<IMAGE_GID>` in NV6 and NV7 of each run, and GID 10001 is not assumed.
- **Manifest.** The disposable manifest is not a byte-exact S1 capture under runbook section 8, and it says nothing about OD-4.

### 30.3 Host-only run: PV-9, PV-10

| Item | Value |
| --- | --- |
| Run ID | `northstar-od7-pv9pv10-20261205t122448z-491ce742` |
| Script | `northstar_od7_pv9_pv10_host_only_v1.ps1` (not in a repository) |
| Outcome | `OD7 PV9 PV10 HOST PASS` |
| Docker or database operations | None |

**Reported results:**
- **PV-9:**
  - an exact one-byte change at offset 512, with the size and prefix unchanged;
  - a one-byte append, with the prefix preserved;
  - a wrong file name, with byte-identical contents;
  - an exact two-byte mismatch, with a different SHA-256.
- **PV-10:** a `<backup-id>` folder and all four drill folders inherited exactly the three approved access-control entries and their rights.
- **Cleanup:** the owned scratch folder was removed. The backup root's access control was unchanged, and the root was empty.

**Boundaries:**
- **PV-9 is fixture scope.** The alterations ran on scratch fixtures, not on drill copies of a COMPLETE A5 backup. **No T1 rejection outcome** of runbook section 27.9 was run or demonstrated.
- **PV-10 is access-control scope.** No backup was taken into the folders. B1 still checks each new folder at first use.
- **Not D05-11.** Neither part is a D05-11 drill or its acceptance.

### 30.4 Updated PV assessment

| PV | Assessment | Basis |
| --- | --- | --- |
| PV-1, PV-2, PV-3, PV-4, PV-5, PV-7, PV-8 | **OPERATOR-REPORTED PASS**, at focused disposable host-test scope | Section 30.2 |
| PV-9 | **OPERATOR-REPORTED PASS**, at host-only fixture scope | Section 30.3 |
| PV-10 | **OPERATOR-REPORTED PASS**, at host-only access-control scope | Section 30.3 |
| PV-6 | **PARTIAL**, unchanged | Section 29.2: `verify --full` passed; plain `verify` was not run. Its subset relationship with `--full` in source is not runtime proof |

The item-by-item matrix is [runbook section 27.10](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#2710-paradox-validation-items).

**Not established by either run:**
- that D05-09 steps B1, B3, B4 or B6 have run;
- that the T1 rejection outcomes of runbook section 27.9 hold;
- any part of D05-10 or D05-11;
- the OD-4 manifest location and authenticity, or the OD-9 evidence location and retention.

### 30.5 Remaining OD-7 checklist

This supersedes the technical part of section 29.4. The owner decisions are unchanged.

**Technical:**
1. **PV-6, plain `verify`.** Either the owner accepts the source finding of section 29.2, or plain `verify` is checked at the first drill. The first-drill STOP conditions of runbook sections 27.7 and 27.9 stay in force:
   - an environmental failure, such as exit 4, makes the run FAILED, with no improvised workaround;
   - an exit code other than the expected one is a recorded deviation for owner review;
   - exit 0 on any drill copy is a critical STOP.
2. **The H2-P2 S2 image check** of the pinned image: its four package source hashes and entry points (runbook section 27.11, item 10).
3. **The Futures snapshot method** in governance (item 11). The runs report snapshots, but the method is not recorded.
4. **Byte-exact capture of the S1 candidate manifest** (item 12), and the **S1 and P1 host templates** (item 13).

**Owner decisions** (runbook section 27.11; none decided here):
- review of the section 27 templates (item 1, and runbook section 24, criterion 10);
- the PV validation method (item 2): whether the operator-reported runs of sections 29 and 30 are accepted as the PV validation, and how PV-6 is disposed;
- the served and restore volume names and labels (item 3);
- the approved manifest location and protection, OD-4 (item 4);
- `<EVIDENCE_DIR>`, and evidence and backup retention, OD-9 (item 5);
- drill 4 (item 6);
- whether D05-X proceeds with a same-device local backup (item 8). The same-device limitation is accepted only for local backup and restore drills (section 28.2), not for independent disaster recovery.

**Recorded as an operator-reported fact:** item 9, `<IMAGE_GID>` observed as 999 (section 30.2). Item 7 stays not triggered.

### 30.6 Effect on existing records

| Record | Effect |
| --- | --- |
| Runbook sections 27.1, 27.2 and 27.10 to 27.12 | Dated notes; the section 27.10 matrix is updated in place |
| Runbook OD-7 (section 26) | Dated note; still **OPEN** |
| Runbook section 24, criterion 10 | Unchanged: **not met** (templates not reviewed) |
| D05-09, D05-10, D05-11 | **PLANNED**. No backup, restore or drill has been executed |

### 30.7 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| PV-1 to PV-5, PV-7, PV-8 | **OPERATOR-REPORTED PASS** (focused disposable host-test scope) |
| PV-9, PV-10 | **OPERATOR-REPORTED PASS** (host-only fixture and access-control scope); not drill acceptance |
| PV-6 | **PARTIAL** (`verify --full` only) |
| OD-7 templates (runbook section 27) | **PREPARED — TEMPLATE — NOT EXECUTED**; not reviewed |
| OD-7 | **OPEN**. Not ready for closure |
| OD-4, OD-6, OD-9 | **OPEN** (unchanged) |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this record |

## 31. OD-7 owner decision and closure readiness reconciliation (2026-12-05)

This section prepares the owner decisions that remain in [runbook section 27.11](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#2711-remaining-prerequisites-before-a-d05-x-authorization), reviews the section 27 templates, and reconciles OD-7 against its acceptance definition. It is analysis and recommendation only. **It records no owner decision and adds no governance identifier.** Statuses: **APPROVED** (an owner decision on record), **PROPOSED** (a recommendation ready for decision), **OPEN** (no recommendation can yet be made, or an owner choice is still needed) and **BLOCKED** (cannot be decided until a named prerequisite exists). Sections 24 to 30 are unchanged; the H2-X evidence scope and Z5 (section 25) are not reopened. **OD-7 stays OPEN. EI7E-D05 is not satisfied.**

### 31.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | OD-7 owner decision and operational readiness reconciliation, documentation only, 2026-12-05 |
| Source | The owner's OD-7 owner decision and readiness instruction of 2026-12-05 |
| Repository state read | northstar-docs `aec75a6` (`develop`, including section 30 as northstar-docs #89); northstar-api `3399233` (T1 `verifier.py` and `storage.py`, read only) |
| Evidence used | Sections 24.2, 28.3, 29.2, 30.2 and 30.3, all **OPERATOR-REPORTED**; T1 source (**SOURCE FACT**); one Windows PowerShell 5.1 language check of `Compare-Object`, with no Docker, database or Northstar resource (section 31.6) |

### 31.2 What OD-7 closure requires

The governing definition is the OD-7 row of [runbook section 26](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#26-open-decisions): host-specific command sequences **for P1 to S3**; the named-volume prerequisites of runbook sections 10.1, 11.1 and 12.1 resolved; and the commands **written, reviewed and validated**. Runbook section 24, criterion 10 requires them **written and reviewed**.

**What closure does not require:**
- **Operational execution.** No governing text requires D05-X, a seal, a backup, a restore or a drill to have run before OD-7 closes. Execution evidence belongs to D05-X (D05-01 to D05-18).
- **Everything in runbook section 27.11.** That list is the wider set of prerequisites **before a D05-X authorization**, not only OD-7's.
- **S4.** The pre-serve gate (runbook section 15) is outside OD-7's P1-to-S3 scope. It is D1 work, with OD-4 (its gate part) and OD-6.
- **Fixed placeholders.** By design, volume names, `<APPROVED_MANIFEST_PATH>` and `<EVIDENCE_DIR>` are fixed in A1, A4 and A6 (runbook section 4). Templates that carry them are written. Choosing them is a D05-X prerequisite.

### 31.3 Owner decision matrix (runbook section 27.11, items 1 to 8)

| # | Decision | Governing requirement | Existing approval and evidence | Recommended decision | Alternatives and tradeoffs | Residual risk | Missing before decision | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Review and approval of the section 27 templates | Runbook section 24, criterion 10; OD-7 "reviewed" | None. Templates **PREPARED — NOT EXECUTED**; PV evidence in sections 29 and 30 | Approve sections 27.3, 27.4 and 27.6 to 27.9 **after** findings 1 to 4 of section 31.6 are corrected, and the missing templates are written and reviewed | Approve now with defects noted: faster, but known defects would be found at first use. Defer all review until D05-X: no benefit | Manual STOP enforcement in several steps (section 31.6, finding 5) | S1 capture and P1 templates (items 12, 13); Futures snapshot commands (item 11); findings 1 to 4 corrected | **BLOCKED** |
| 2 | How the PV items are validated | Runbook section 27.10 ("established before the step that depends on it") | PV-1 to PV-5, PV-7, PV-8: operator-reported PASS, focused scope; PV-9, PV-10: host-only scope; PV-6 PARTIAL (sections 29, 30) | Accept the focused and host-only runs as the PV validation at their stated scope. Every dependent step's own STOP checks stay mandatory at first use in D05-X. PV-6 as section 31.7 | Require a full H-1-profile rehearsal of NV1 to B7 on disposable resources: stronger, but repeats PASS work and still is not D05-X | The reports do not state whether every test helper used the full H-1 profile (read-only root, no `/tmp`) (section 31.6, finding 6) | None | **PROPOSED** |
| 3 | Served and restore volume names and labels | Runbook sections 27.2, 27.4 (NV1, NV4), A1, A6 | None. NV4 fixes the three label keys | Approve the constraints only: one new name per provisioning or restore event, never reused, distinct from every Futures and existing volume, checked absent at NV3, with NV4's labels. Exact names are fixed in A1 and A6 | Approve fixed names now: simpler records, but names would be reused across events, which NV3 forbids | None beyond NV3's STOP | None for the constraints. The exact names are owner choices at A1 and A6 | **PROPOSED** (constraints); names **OPEN** |
| 4 | `<APPROVED_MANIFEST_PATH>` location and protection (OD-4) | Runbook sections 9, 27.2, 27.6 (SL1); OD-4 | None. A disposable manifest (section 30.2) is not an A4 manifest | Section 31.4 | Section 31.4 | Section 31.4 | The host path; the independent anchor location | **PROPOSED** (policy); path **OPEN** |
| 5 | `<EVIDENCE_DIR>`, evidence and backup retention (OD-9) | Runbook sections 4, 27.2, 27.9 (drill folders kept until OD-9) and Appendix A | None | Section 31.5 | Section 31.5 | Section 31.5 | The host path; the off-host destination; the retention period | **PROPOSED** (policy); path, destination and period **OPEN** |
| 6 | Drill 4 (mismatched image) | Runbook sections 12.3, 27.9 | Local T1 tests `m09`, `m04` (TESTED, local and CI only) | Accept the local `m09` and `m04` evidence for drill 4 | Authorize a separately provisioned disposable image: real deployment evidence, but needs a new provisioning event (runbook section 13) and its own A1 | T1's file-level refusal of a different image is shown only locally | None | **PROPOSED** |
| 7 | Fallback if PV-6 fails | Runbook section 27.11, item 7 | PV-6 passed for `verify --full` (section 29.2) | No decision now. B4's STOP rule stays: an environmental failure makes the backup FAILED, with no workaround | — | If B4 fails at first use, D05-09 stops until the owner decides | — | **OPEN** (contingent; not triggered) |
| 8 | Same-device local backup for D05-X | Section 26.2 (a different device is *preferred*); section 28.2 | Location selected; classified local, not disaster recovery (section 28.2) | Approve the same-device location for D05-X's backup, restore and drill evidence (D05-09 to D05-11), recorded as **not** disaster recovery | Require a different device before D05-X: closer to the policy preference, but adds hardware and a path decision, and D05-09 to D05-11 do not require it | Loss of drive C: loses the database and its backup together | None | **PROPOSED** |

**Proposed approval wording** (PROPOSED — NOT APPROVED; for the owner's use only):
- **Item 2.** "The operator-reported runs `northstar-od7-pvfocus-20261205t120708z-b5f3a911` and `northstar-od7-pv9pv10-20261205t122448z-491ce742` are accepted as the PARADOX validation of PV-1 to PV-5 and PV-7 to PV-10 at their recorded scope. Every STOP check of the dependent steps stays mandatory at first use. PV-6 is disposed as register section 31.7."
- **Item 3.** "Equity volume names are fixed per event in A1 or A6. Each is new, never reused, distinct from every Futures and existing Docker volume, absent at NV3, and carries the NV4 labels."
- **Item 6.** "Drill 4 relies on the local T1 evidence `m09` and `m04`. No separately provisioned image is authorized for it."
- **Item 8.** "D05-X may use the selected local backup location, `C:\Local Disk(E)\Codes\Northstar-Equity-Backups`, for D05-09 to D05-11 evidence. It is not an independent disaster-recovery copy, and this approval does not extend to disaster recovery."
- **OD-4 and OD-9:** sections 31.4 and 31.5.

**Other section 27.11 items:**

| Item | Status |
| --- | --- |
| 9 `<IMAGE_GID>` | Observed as 999 (OPERATOR-REPORTED, section 30.2). Still read in NV6 and NV7 of each run |
| 10 H2-P2 S2 image check | **OPEN**. A D05-X P0 fact (E13 to E15), not an OD-7 item |
| 11 Futures snapshot method | **OPEN**. The templates require a snapshot (NV1, NV8, H-4), but its commands are not written. **OD-7 blocker** |
| 12 Byte-exact S1 manifest capture | **OPEN**. Not written. **OD-7 blocker** |
| 13 S1 and P1 host templates | **OPEN**. P1 is a profile only (runbook section 27.5); S1 has no host template. **OD-7 blocker** |
| 14, 15, 16 D05-R criteria, EI7-CF7-2 conditions, A1 and D05-X authorization | **OPEN**. D05-R and D05-X authorization, not OD-7 |

### 31.4 OD-4: approved manifest storage and authenticity (PROPOSED)

The manifest trust model of runbook section 9 is unchanged: the **A4 record**, not the manifest file, is the trust anchor, and T1 cannot establish approval (F16). Only an A4-approved manifest qualifies. The disposable manifest `C8A281EA…EF7720F2` (section 30.2) and any S1 candidate before A4 are not approved manifests.

| Element | Recommendation |
| --- | --- |
| Storage | One dedicated host folder for approved manifests, outside every Docker volume, the backup root, `<EVIDENCE_DIR>`, the source workspace and Futures resources. One file per A4, never overwritten. **Path: owner choice** |
| Windows access control | The same restricted pattern as the backup root (section 28.2): the operator account Modify; SYSTEM and Administrators Full Control; inheritance disabled; no Users or Authenticated Users entries. The file is set read-only after placement |
| Container access | Only a single-file **read-only** bind mount (`$ManifestMount`, PV-7). Never a folder mount, never writable, never into a backup or drill helper as a writable path |
| Independent anchor | A4 records the manifest's SHA-256. A copy of that hash is also kept **off the host's writable paths**. Recording it in this register at sealing is one option; an off-host evidence copy (section 31.5) is another. **Choice: owner** |
| Placement | From the self-checked S1 capture (runbook section 8) into the manifest folder by a reviewed copy step. `Get-FileHash` of the placed file must equal A4's manifest identity before SL1 |
| Check before every use | `Get-FileHash` equals A4 before SL1, B2 to B5, R6 and every drill. In D1, the pre-serve gate needs the same check (runbook section 9); how the expected hash reaches the gate stays D1 design |
| Deployment configuration | The D1 configuration that names the manifest path and the expected hash is changed only by an owner-approved D1 change. D1 work; not designed here |
| Digest change | A manifest is never replaced in place. A different manifest means a rebuild or new acceptance (runbook section 13): new A4, new file, old file retained |
| Tampering detection | A hash mismatch against A4 detects replacement or modification. T1 adds exit 11 for an invalid manifest and exit 12 when the database does not match. Neither proves approval |
| Failure and STOP | A missing manifest, a hash mismatch or T1 exit 11 is a **STOP**: do not seal, back up, restore or serve; never regenerate the manifest from the database; recover only from the protected record (runbook section 19, rows 18 and 19); escalate to the owner |

**Residual risk.** On a single-operator host, the same account can change the manifest folder and the host's own records. Only an off-host anchor detects a coordinated change to both. Docker administrator access stays under the risk accepted in section 24.3.

**Owner choices still missing:**
1. the manifest folder path;
2. where the independent A4 hash is kept;
3. whether a split is accepted: storage and protection decided before D05-X, and the pre-serve gate mechanism decided in D1 design (runbook section 26, OD-4).

### 31.5 OD-9: evidence location and retention (PROPOSED)

| Element | Recommendation |
| --- | --- |
| Per-event folders | `<EVIDENCE_DIR>\<RUN_ID>`, created new by `New-Item -ErrorAction Stop`; never reused (section 31.6, finding 2) |
| Host storage | Outside every Docker volume, the backup root, the manifest folder, the source workspace and Futures resources. Never mounted into a container except as a new, writable capture folder for one run |
| Access control | The restricted pattern of section 28.2. Completed records set read-only |
| Off-host copy | After each completed procedure, the run folder and its hash list are copied to an owner-selected off-host destination. The approval records (A1, A4, A6) are included |
| Integrity | A SHA-256 list per run folder, with the `<RUN_ID>`, recorded in the run's record. Approval records are recorded by hash in the governing record when they are signed |
| Retention: alternatives | (a) for the life of the sealed image plus a fixed period after its replacement; (b) indefinitely, until the owner deletes; (c) a fixed period from creation. **No period is selected; owner choice** |
| Scope | The same rule applies to FAILED backup folders, drill folders and failed restore volumes. Runbook sections 27.7 to 27.9 keep these until OD-9 is decided |
| Deletion authority | The owner only, by exact `<RUN_ID>`, folder or volume name, with the deletion recorded. Never a bulk or pattern cleanup |
| Recovery and audit | The off-host copy is the audit source of record. Its hashes are re-checked against the host copy when an audit or recovery needs them |

**Owner choices still missing:**
1. the `<EVIDENCE_DIR>` path;
2. the off-host destination;
3. the retention period;
4. whether one retention applies to evidence, backups and drill folders.

### 31.6 Runbook template review (no template executed)

**Findings that need a correction before approval:**
1. **Empty volume list.** `Compare-Object $VolumesBefore (docker volume ls --quiet)` (H-2, H-4) throws in Windows PowerShell 5.1 when either side is `$null`, as it is when `docker volume ls --quiet` prints nothing. This was checked locally, with no Docker. Proposed correction: wrap both sides in `@( … )`.
2. **Evidence folder never created.** `$Ev` is defined (runbook section 27.2), but no template creates it, so every H-2 and H-3 `Set-Content` would fail. Proposed correction: a `New-Item -ItemType Directory -Path $Ev -ErrorAction Stop` step at the start of each run.
3. **Approved manifest placement.** SL1 requires the approved manifest at `<APPROVED_MANIFEST_PATH>`, but no step moves the accepted S1 capture there and checks its hash. It depends on item 12 and OD-4.
4. **Quarantine on a named volume.** Runbook sections 7 and 14.1 require quarantine of a failed target. On a named volume, no template states it. By analogy with runbook section 27.8, it would mean: keep the volume, record it FAILED in A2, never mount it into E1, and never remove it without authorization.

**Residual observations** (first-use STOP rules cover them; no correction required):
5. **Manual STOP checks.** Several STOP conditions are checked by the operator reading the output, not by the script. Examples: NV4's exit status, the H-2 comparison and the H-4 removal. This is acceptable for an observed procedure if it is stated in the review.
6. **Full H-1 profile not reported.** The reports do not state whether T1 and G2 ran under the full H-1 profile, which has a read-only root and no `/tmp` tmpfs. A failure at first use is a STOP.
7. **No commas in mount paths.** `--mount` values are comma-separated, so `<APPROVED_MANIFEST_PATH>`, `<EVIDENCE_DIR>` and backup paths must not contain a comma. The selected backup path, with its space and parentheses, was bound successfully in sections 29.2 and 30.2.

| Stage | Template | Syntactically complete | Inputs and paths defined | Named-volume architecture | Unsupported host assumption | Evidence of success | Failure that must STOP | Owner authorization |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Common | H-1 to H-4 (section 27.3) | Yes, except findings 1 and 2 | Placeholders until A1; `$Ev` not created | Yes | None after the findings are corrected | H-2 records equal the step's mount map; state `exited 0 false` | Any H-2 difference; any new volume; non-zero exit | Per procedure |
| Volume | NV1 to NV8 (section 27.4) | Yes | Names fixed in A1 or A6 (item 3) | Yes | None (PV-1 to PV-5, focused) | NV6 and NV7 output `10001:<IMAGE_GID>:700`, empty; NV8 anchor | Name exists; ownership or mode differs | A1 or A6 |
| P1 | Profile only (section 27.5) | **No**: profile, not a procedure (item 13) | Partly | Yes | — | Runbook section 7 step 6: exit 0, nine stages, `BUILT`, exact inventory | Any rejected outcome of runbook section 7 | A1; D05-X |
| S1 | None in section 27 | **No** (items 12, 13) | Runbook section 8 only | — | Byte-exact capture method not defined | Candidate VERIFIED; self-check `verify --full` exit 0; capture hash recorded | Non-zero exit; capture fails self-check | A1; D05-X |
| S2 | SL1 to SL9 (section 27.6) | Yes, except finding 3 | Manifest path (OD-4) | Yes | None | SL6 modes `500`/`400`/`600`; SL4 and SL7 VERIFIED; A4 signed | Any other container; a sidecar; non-zero exit; mode differs | A4 (owner) |
| S3 backup | B1 to B7 (section 27.7) | Yes | Manifest path (OD-4); `<backup-id>` | Yes | None (UID test; PV-6 `--full`; PV-10) | B4 VERIFIED; B6 length and hash equal A4; A5 COMPLETE | Folder exists; non-zero exit; listing or hash differs | A4 scope; D05-X |
| S3 restore | R1 to R15 (section 27.8) | Yes | Restore name (item 3); A5 | Yes | None | R11 and R12 modes and VERIFIED; served volume unchanged; A6 | Any R-step difference; E1 present | A6; D05-X |
| S3 drills | Drills 1 to 3 (section 27.9) | Yes; `<OFFSET>` is a placeholder | Drill folder; A5 | Yes | None (PV-9 fixture) | Both modes refuse; restore stops at R7 | Exit 0 on a drill copy (critical); unexpected code (deviation) | A6; D05-X |
| S4 | Runbook section 15 concept only | Not an OD-7 template | — | D1 | Gate **NOT IMPLEMENTED** | A7 | Any non-zero gate exit | D1 |

### 31.7 PV-6 disposition (PROPOSED)

| Evidence level | PV-6 status |
| --- | --- |
| Source analysis | Plain `verify`'s file and SQLite operations are a subset of `verify --full`'s (section 29.2). **Not runtime evidence** |
| Focused host verification | `verify --full` through a read-only Windows bind mount: OPERATOR-REPORTED PASS (section 29.2). Plain `verify`: **not run** |
| Full operational acceptance | None. D05-09 to D05-11 are **PLANNED** |

**Finding (SOURCE FACT, `verifier.verify_approved` at `3399233`).** Plain `verify` refuses on the file name (drill 3) and on size or SHA-256 (drills 1 and 2) **before** it opens SQLite. Drills 1 to 3 as written therefore exercise plain `verify`'s file reads through the bind mount, but **never** its SQLite open or locking. A plain `verify` that is meant to succeed through a bind mount appears in no template: B4 and R7 use `--full`, and SL7 and the S4 gate read a named volume, not a bind mount.

**Recommended disposition.** PV-6 stays **PARTIAL** until runtime evidence exists. The owner may approve a **mandatory, STOP-gated checkpoint at the first authorized drill**: before drill 1's alteration, plain `verify` on the unaltered drill copy must exit 0.
- **Any other exit is a STOP,** with no workaround (runbook section 27.7).
- **Template amendment.** This adds one step to runbook section 27.9, needing the owner's template approval (item 1).
- **Alternative: accept the residual,** because no template relies on plain `verify` succeeding through a bind mount. It is cheaper, but PV-6 then stays PARTIAL permanently.
- **Not recommended:** a separate re-run, which would repeat PV-6.

**Proposed approval wording** (PROPOSED — NOT APPROVED): "PV-6 remains PARTIAL. At the first authorized D05-11 drill, plain `verify` on the unaltered drill copy, through the read-only bind mount, must exit 0 before any alteration. Any other result is a STOP, and the drill does not proceed."

### 31.8 OD-7 closure matrix

| Requirement | Evidence | Missing | Owner decision | Future milestone | Status |
| --- | --- | --- | --- | --- | --- |
| UID 10001 root of a fresh volume, without privilege (runbook sections 10.1 prerequisite 1; 12.1) | NV templates; PV-3; H2-B v2 | Pre-`chmod` mode not reported | Item 2 | D05-X NV6, NV7 | **B** focused scope |
| Sealing command sequence (10.1, prerequisite 2) | SL1 to SL9 | Finding 3; review | Item 1 | D05-X S2 | **E** blocker |
| Modes and read-only mount refuse E1 writes (10.1, prerequisite 3) | H2-B v3, v4, v7, v8 (accepted H2-X scope) | Sealed-state check with E1 | — | D05-X SL6 to SL8; D1, V1 | **D** deferred |
| No implicit volume creation (11.1, prerequisite 1) | NV3 to NV5; anchors; PV-1 | — | Item 2 | D05-X | **B** |
| Copy capability (11.1, prerequisite 2) | PV-2 tools | B3 not run | Item 2 | D05-X B3, B6 | **B** |
| Host-location semantics (11.1, prerequisite 3) | UID test; PV-6 `--full`; PV-10 | Plain `verify` (PV-6) | Item 2; section 31.7 | First drill | **B**, PV-6 **PARTIAL** |
| Anonymous volume (11.1, prerequisite 4) | PV-4 | — | Item 2 | — | **B** |
| Mount verification and owned cleanup (11.1, prerequisite 5) | H-2, H-4; PV-5 | Findings 1, 2 | Item 1 | — | **E** blocker |
| Explicit restore-volume creation (12.1) | NV3 to NV5 with `$Role = 'restore'` | — | Items 2, 3 | D05-X R8 | **B** |
| P1 commands written | Profile only | Item 13; finding 4 | Item 1 | D05-X P1 | **E** blocker |
| S1 commands written | None | Items 12, 13 | Item 1 | D05-X S1 | **E** blocker |
| Futures snapshot commands | Snapshots reported, method unrecorded | Item 11 | Item 1 | — | **E** blocker |
| Commands reviewed (criterion 10) | None | Review | Item 1 | — | **E** blocker (owner) |
| Commands validated | Sections 29, 30 | PV-6 plain `verify` | Item 2; section 31.7 | First drill | **C** owner decision |
| Volume names; manifest path; evidence location | None | Owner choices | Items 3, 4, 5 | A1, A4, A6 | **C** (D05-X prerequisite, not OD-7) |
| Drill 4; same-device backup | Local `m09`, `m04`; section 28.2 | — | Items 6, 8 | D05-X | **C** (D05-X prerequisite) |
| `<IMAGE_GID>` | 999 (section 30.2) | — | — | Re-read at NV6 | **B** |
| H2-P2 S2 image check | Not reported | Item 10 | — | D05-X P0 (E13 to E15) | **D** |
| S4 pre-serve gate | Concept (runbook section 15); **NOT IMPLEMENTED** | OD-4 gate part; OD-6 | — | D1 | **D** (outside OD-7) |

**A. Fully resolved** (owner decisions on record; not reopened): Z5 Option B and the H2-X evidence scope (section 25); the OD-2, OD-3 and OD-5 policies and the backup-destination policy (section 26); staged D05-10 acceptance (section 27); the backup location (section 28.2).

**B. Resolved only at focused or host-only test scope:**
- PV-1 to PV-5, PV-7 and PV-8 (focused);
- PV-9 and PV-10 (host-only);
- `<IMAGE_GID>`;
- runbook sections 10.1 prerequisite 1, 11.1 prerequisites 1 to 4, and 12.1, subject to item 2.

**C. Owner decisions:** items 2, 3, 4 (OD-4), 5 (OD-9), 6 and 8, and the PV-6 disposition.

**D. Deferred to authorized work:**
- **D05-X:** the H2-P2 S2 image check; the operational evidence for D05-01 to D05-18; the sealed-state write refusal.
- **D1:** the S4 gate; the OD-4 gate part; OD-6; D05-10 Stage B.
- **V1:** deployment acceptance.

**E. Genuine OD-7 closure blockers:**
1. **Unwritten templates:** S1 byte-exact capture and S1 host template (items 12, 13); P1 host template (item 13); Futures snapshot commands (item 11).
2. **Review defects:** findings 1 to 4 corrected (section 31.6).
3. **Owner template review** (item 1; runbook section 24, criterion 10).
4. **Owner acceptance of the PV validation** (item 2), including the PV-6 disposition.

**Reconciliation with runbook section 24 (D05-R executable-readiness).** No criterion's status changes.

| Criterion | Status |
| --- | --- |
| 1, 3 | Met |
| 2 | Partly met |
| 4 | Not met until S1 is written |
| 5 | Not assessed as met; P0 E1 to E4 under D05-X |
| 6 | Not met: OD-4 open |
| 7 | Not assessed as met; finding 4 |
| 8 | Owner's executable review |
| 9 | Not assessed |
| 10 | **Not met** |

### 31.9 Effect on existing records

| Record | Effect |
| --- | --- |
| Runbook sections 24 (criterion 10), 26 (OD-4, OD-7, OD-9), 27.10, 27.11 and 27.12 | Dated notes pointing to this section |
| Runbook templates (section 27) | **Not changed.** Findings 1 to 4 and the PV-6 checkpoint are proposals for the owner's template review |
| OD-4, OD-9 | **OPEN**; recommendations **PROPOSED** |
| D05-09, D05-10, D05-11 | **PLANNED** |

### 31.10 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| Section 27.11 items 2, 3 (constraints), 6, 8; OD-4 policy; OD-9 policy; PV-6 checkpoint | **PROPOSED**; not approved |
| Section 27.11 item 1 (template review) | **BLOCKED** (section 31.3) |
| PV-6 | **PARTIAL** |
| OD-7 templates (runbook section 27) | **PREPARED — TEMPLATE — NOT EXECUTED**; not reviewed; review findings recorded |
| OD-7 | **OPEN**. Not ready for closure (section 31.8, E) |
| OD-4, OD-6, OD-9 | **OPEN** |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this record |

## 32. OD-7 host template completion (2026-12-05)

This section records the completion of the OD-7 host command templates in [runbook section 27](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#27-od-7-host-specific-procedures-on-paradox-templates-2026-12-05), their independent safety review, the remediation of that review, and the reconciliation that results. It is **documentation only**:
- no template was executed, and no Docker command was run;
- no owner decision is recorded, and no governance identifier is added. Step labels such as PB1, CV1, MP1, Q1, FS1 and D0-1 are procedure-local, like NV1 and B1.

Sections 24 to 31 are unchanged. Where section 31's blockers, the status of item 1 or the closure position differ from this section, this section supersedes them. **OD-7 stays OPEN. EI7E-D05 is not satisfied.**

### 32.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | OD-7 template completion, independent safety review and remediation; documentation only; 2026-12-05 to 2026-12-06 |
| Sources | The owner's OD-7 template completion instruction (2026-12-05); the independent template safety review (2026-12-05: BLOCKERS 1 to 3, MAJOR 4, MINOR 5 to 16); the owner's remediation instruction (2026-12-06) |
| Repository state read | northstar-docs `46bd0a2` (`develop`, including section 31 as northstar-docs #90). Read only, from northstar-api `3399233`: T1 `cli.py`, `manifest.py` (`encode`: ASCII, one trailing LF) and `verifier.py`; the operator's `cli.py` (`_render`); `deploy/compose.yaml` and `deploy/india/compose.yaml` (Futures inventory) |

### 32.2 What was written

All are **TEMPLATE — NOT EXECUTED**; none is reviewed by the owner.

| Unit | Runbook | Form | Execution blocked by |
| --- | --- | --- | --- |
| Settings block | 27.2 | Variables only; every `<ANGLE_BRACKET>` value is refused when used | Owner and A1 values |
| Run library: `Start-NsRun`, `Invoke-NsHelper` with the H-2 gate, `Invoke-NsPostRun`, checked I/O and inventories | 27.3 | Pasted verbatim into every procedure script | OD-9 (`<EVIDENCE_DIR>`) |
| Recovery script | 27.3 | Complete script | As above |
| Futures snapshot | 27.3.1 | Settings and function | The owner's scope and `.env` decisions; A1 paths |
| `Invoke-NsVolumeInit` (NV1 to NV8) | 27.4 | Function | Item 3 (naming policy); A1 or A6 |
| Failed-volume quarantine (Q1 to Q6) | 27.4.1 | Q1 to Q3 automatic in post-run; Q4 to Q6 policy | — |
| P1 (PB1 to PB9) | 27.5.1 | Complete script | A1; D05-R executable; D05-X |
| S1 (CV1 to CV9) | 27.5.2 | Complete script | As P1; item 10 (T1 provenance) |
| Approved manifest placement (MP1 to MP8) | 27.5.3 | Complete script | **OD-4**; A4 |
| SL, B and R steps | 27.6 to 27.8 | Fragments inside the same script shape; their bare `docker` calls replaced by checked calls | A4; D05-X |
| Drill 0 (PV-6 checkpoint) and drills 1 to 3 | 27.9 | Complete scripts | A4, A5, A6; D05-X |

**Key properties:**
- **Fail-closed by construction**, not by convention:
  - every script runs with `$ErrorActionPreference = 'Stop'` and strict mode, which `Assert-NsSession` checks;
  - every file read, JSON parse and Docker call goes through a checked function;
  - absence is shown by exact inventories, never by an expected failure.
- **Candidate versus approval.** S1 ends in a **candidate**, labelled CANDIDATE — NOT APPROVED. Only the owner's A4 acceptance of the exact CV5 SHA-256, followed by MP1 to MP8, gives an approved manifest. The A4 inputs are typed from the signed record and never computed.
- **Byte-exact capture.** `sh` redirects T1's stdout to a `.partial` file with no overwrite. The host checks T1's byte form, then gives the file its final name without overwriting.
- **No reuse, no destruction.** A failed volume is quarantined and never deleted or pruned; its name is spent at NV1 and never reused. Only this run's created or exited helpers are removed, by exact ID, after they are recorded.
- **Futures.** The snapshot is read-only and identity-only. It is blocked until the owner decides its scope and the `.env` handling.

### 32.3 Evidence classes and validation

| Class | Meaning here | What it covers |
| --- | --- | --- |
| **Source-reviewed** | Read in merged source; not run | T1 manifest form and result lines; the operator's stage and result lines; the Futures inventory |
| **Mock-tested** | Run in Windows PowerShell 5.1 (5.1.26100.9711, the engineering machine) against a local mock of the Docker CLI | Template logic: stop propagation, inventories, gate checks, failure handling, recovery |
| **Host-verified** | Run on PARADOX | Only the earlier PV runs (sections 29 and 30). **Nothing in this section** |
| **Pending owner approval** | A proposal or a blocked setting | Section 32.8 |
| **Not tested** | — | Real Docker 29.8.0 output formats and behaviour; PARADOX access control; the templates as a whole on any host |

**Mock testing: method.**
- **No real Docker or Futures call was possible.** `docker`, `cmd` and `Export-ScheduledTask` were replaced by local test functions, and a dummy `docker.cmd` was placed first on `PATH`. The engineering machine has no Docker CLI.
- **The documented code is the tested code.** Each scenario ran in a fresh `powershell.exe` process, composed of the units **extracted from the runbook text**: settings, Futures block, run library, `Invoke-NsVolumeInit` and the procedure script.
- **What the mock emulates:**
  - Docker's silent `volume create` of an existing name;
  - automatic creation of a missing `--mount` volume;
  - an anonymous `/data` volume when nothing covers `/data`;
  - Go's omission of false and empty fields;
  - Docker Desktop's bind-source translation.
- **Scratch only.** All files were in scratch folders, removed afterwards. Every mocked call was logged, so each test could show that no later step ran and that nothing was changed.

**Result: 68 scenarios, 68 passed.**

| Area | Scenarios (expected result, demonstrated) |
| --- | --- |
| Session and reads | EAP not `Stop`; strict mode off; missing file; locked file; stale value after a failed read (library and raw); malformed JSON. All STOP, and the next step never ran |
| Docker results | Zero, one and many volumes; JSON arrays of 0, 1 and 2; an empty `Devices` array not mistaken for a device; a native failure STOPs |
| A4 inputs | Undefined, placeholder, lower-case, short, identical, or changed during a run: STOP. Valid: accepted. An approved manifest whose database hash disagrees with A4: STOP |
| Evidence and paths | No overwrite; an unresolved placeholder STOPs with a clear message |
| Futures | Only the `india-operations` one-off is excluded; a one-off `india-api` run is detected; a cross-project mount of a Futures volume, an unapproved scope or `.env` handling: STOP; `metadata` and `exclude` modes |
| Procedures | The runbook settings **as written** STOP before any Docker call. P1, S1, MP, drill 0 and drill 1 complete. A second MP refuses to overwrite. Plain `verify` exit 0 in a drill is a critical STOP. Unset A4 STOPs before any helper |
| H-2 gate (no `container start` logged) | User, network, writable root, privileged, added capability, missing `no-new-privileges`, a `NORTHSTAR_*` variable, any other environment difference, an extra requested mount, a flipped read-only flag, an unexpected effective mount, a wrong effective read-write mode, a differing command, a Compose label, an invalid create output |
| Mount policy (no `container create` logged) | A Futures volume; a bind into the Futures deployment folder; a bind outside the approved roots; `/data` uncovered; a writable mount not allowed for the step |
| Failure handling | Failure after start; partial candidate output (no final-named manifest); a forged final name; an NV4 race with a pre-existing volume; a native failure mid-run. Each ends `RECOVERED`, with helpers recorded then removed and the subject volume quarantined |
| Interruption and recovery | Process killed mid-helper: no post-run runs, and new runs are refused. Recovery 1 leaves the running helper in place (`INCOMPLETE`). Recovery 2 records and removes it, and quarantines (`RECOVERED`). Recovery 3 is idempotent, with nothing overwritten |
| Identity | A run-label mismatch and two ambiguous containers are never removed (`INCOMPLETE`); new runs are refused until the owner resolves them. A spent volume name is refused after the owner's removal. An anchor mismatch STOPs at CV1 |
| Syntax | Every PowerShell block in runbook section 27 parses in Windows PowerShell 5.1 |

**Defects found and fixed during remediation** (in templates written for this slice; none had been executed):
1. `$script:NsImageEnv` was read before being set. Strict mode caught it.
2. `@( … )` around functions that return arrays nested them. The same happened when piping `Get-NsProp` output to `Where-Object`: an empty array would have caused a false STOP.
3. `"$var:"` interpolation is parsed as a scope qualifier.
4. A run that failed before its volume baseline or FS1 could never close, and would have blocked every later run.
5. Post-run artifact names matched the post-run record pattern.
6. The state check relied on `$Matches` after `-cnotmatch`.

### 32.4 Resolution of the independent review findings

| # | Severity | Finding | Resolution | Evidence class |
| --- | --- | --- | --- | --- |
| 1 | BLOCKER | Non-terminating errors let STOP checks be skipped | **Resolved.** `$ErrorActionPreference = 'Stop'` and strict mode in every script, enforced by `Assert-NsSession`. Checked reads, JSON parsing and Docker calls. NV3 and H-4 use exact inventories instead of `2>$null` probes (which `Stop` would itself break) | Mock-tested |
| 2 | BLOCKER | Undefined A4 variables skipped the drill checks | **Resolved.** The A4 inputs are in the settings block; `Assert-NsA4Inputs` STOPs on undefined, placeholder, malformed or identical values, and on a change during the run. `Assert-NsApprovedManifest` cross-checks the database hash. Used by MP, SL, B, R, drill 0 and drills 1 to 3 | Mock-tested |
| 3 | BLOCKER | The H-2 gate was not enforced | **Resolved.** `Assert-NsHelperConfig` runs before start and STOPs on any of the listed differences, including requested and effective mounts, environment, user, network, capabilities and privileges. The mount policy STOPs before create. Properties not reliably inspectable before start are listed as blocking first-use prerequisites (runbook section 27.3) | Mock-tested; Docker format **not tested** |
| 4 | MAJOR | No post-STOP handling | **Resolved.** The try/catch/finally script shape; `Write-NsFailure` keeps the original error; `Invoke-NsPostRun` reconciles helpers, volumes, quarantine and Futures; a recovery script for interruption; open-run and leftover-container guards; repeatable, non-overwriting recovery | Mock-tested |
| 5 | MINOR | One-off exclusion too broad; cross-project mounts accepted | **Resolved.** Only the `india-operations` one-off is excluded; each Futures volume is tied to its own project | Mock-tested |
| 6 | MINOR | NV5 identity printed, not asserted | **Resolved.** `Assert-NsNewVolumeIdentity` checks name, driver, scope, options and exactly three labels; an NV4 race is detected. `CreatedAt` is recorded, not compared with the host clock (VM clock skew) | Mock-tested |
| 7 | MINOR | The PB5 anchor had to be typed | **Resolved.** NV8 writes `nv8-anchor.txt`; `Assert-NsVolumeAnchor` re-checks it at PB5, PB9, CV1, SL2, B1, B6 and R4 | Mock-tested (PB, CV); fragments parse-checked |
| 8 | MINOR | Name reuse checked manually | **Resolved.** NV1 refuses any name in any run's `volume-name.txt`; the naming policy is a blocking setting (section 32.8) | Mock-tested |
| 9 | MINOR | A partial candidate kept the manifest name | **Resolved.** `.partial` until CV5, then a non-overwriting rename | Mock-tested |
| 10 | MINOR | No `/tmp` tmpfs | **Owner decision** (section 32.8); default-safe: a failure is a STOP | Not tested |
| 11 | MINOR | Ctrl+C forwarded to the helper; no timeout | **Partly resolved.** `--sig-proxy=false`; an interrupted procedure is FAILED and quarantined (recovery script). **No timeout**: the executor observes the run | Mock-tested (interruption) |
| 12 | MINOR | Container ID not validated | **Resolved.** Exactly one 64-hex line | Mock-tested |
| 13 | MINOR | Snapshot omits networks, the `Caddyfile` and CME deployment files | **Owner decision** (scope; section 32.8). Access is not widened without approval | — |
| 14 | MINOR | `.env` hash in Equity evidence | **Owner decision** (`hash`, `metadata` or `exclude`); blocked until decided | Mock-tested (modes) |
| 15 | MINOR | Misleading overlap diagnostic; no source-workspace check | **Resolved.** `Resolve-NsFullPath` names the unresolved path; `<NORTHSTAR_SOURCE_WORKSPACE>` added to the overlap checks (A1) | Mock-tested |
| 16 | MINOR | Overstated claims | **Resolved.** The "fail-closed" claims now rest on the mechanisms above. The coverage matrix is rebuilt (section 32.5), and every claim is classed per section 32.3 | — |

### 32.5 STOP-condition coverage

The [runbook section 19](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#19-failure-and-stop-matrix) rows that apply from P1 to S3 are covered by these template steps. Unless marked, each mechanism is mock-tested.

| Section 19 rows | Covered by |
| --- | --- |
| 1, 2 Invalid or missing path | Mount policy and H-2 requested-mount check; T1 exit 3 in CV4, CV6, drill 0 (any exit other than expected is a STOP) |
| 3 Existing target | NV1 (spent names), NV3 (present names), NV5 (labels); PB5 empty container list; the in-container empty test |
| 4 Unexpected contents | PB8, CV5, D0-4 inventories; SL3 and B6 (fragments) |
| 5 to 7 G2 incomplete, unexpected or non-zero | PB6 exit, PB7 (nine F3 stages, exact `BUILT`); then quarantine |
| 8 to 17 T1 database refusals | Any exit other than the expected codes STOPs in `Invoke-NsHelper` (CV4, CV6, drill 0; SL4, SL7, B2 to B5, R7, R12 as fragments) |
| 18, 19 Missing or invalid manifest | MP3 to MP6; `Assert-NsApprovedManifest` before each use; T1 exit 11 |
| 20 Manifest mismatch | Drills 1 to 3 and drill 0; MP4 and MP6 hash checks; B4, R7, R12 (fragments) |
| 21 File changed during verification | T1 exit 13; CV7 identity lines; D0-4 hash |
| 22 Permission failure | NV6 (`chmod`); PB8 owner and group; restricted-root and inherited-entry checks (H-0, CV2, MP, drill folders) |
| 23 Lock contention | T1 exit 4; PB5 and SL2 container lists |
| 24 Disk full | Checked evidence writes; CV5 byte form; B6 hash |
| 25, 26 Backup mismatch or interruption | B4, B6 (fragments); post-run on interruption |
| 27, 31 Interrupted restore; different content | Runbook section 27.8; quarantine of the restore volume |
| 28 Read-only mount failure | **H-2 gate**: requested read-only flags and effective read-write modes (mock-tested); `EROFS` behaviour (H2-B, accepted scope) |
| 29 Unexpected writer | PB5, SL2 and R4 container lists; post-run's container reconciliation |
| 32 Futures database selected | Mount policy (no Futures volume or path); H-2 environment check; FS1 and FS2 |
| 30 Startup gate | **D1 scope (S4)**; not in OD-7 |

**New STOP conditions with no section 19 row:**
- **Session and inputs:** an unsafe session; a malformed `<RUN_ID>`; an unresolved placeholder; an unapproved Futures scope.
- **Run state:** an open earlier run; a leftover run-labelled container; an ambiguous container.
- **Evidence and resources:** an evidence overwrite; a volume-set difference; a spent or present volume name; an NV4 race.
- **Values:** a GID other than 999; an A4 input changed during a run.
- **Drills:** drill 0 failing.
- **Futures:** any Futures identity changing.

### 32.6 Reconciliation

| Reference | Position |
| --- | --- |
| Section 31.6 findings 1 to 4 | Corrected (section 31's proposals, then this review's BLOCKERS 1 to 3 and MAJOR 4) |
| Section 31.6 observations 5 to 7 | 5: the gate and the checks are now scripted. 6: a blocking first-use prerequisite, with an owner decision on `/tmp`. 7: a path rule, enforced by `Resolve-NsFullPath` |
| Runbook section 27.10 | PV-1 to PV-5 and PV-7 to PV-10: unchanged. PV-6: **PARTIAL**; drill 0 written and mock-tested, **not executed** |
| Runbook section 27.11 | Items 11 to 13 written. Item 1 **OPEN**, for owner review. Items 2 to 6, 8 and 10 unchanged; item 7 not triggered |
| Runbook section 24, criterion 10 | **Not met**: written, not reviewed |
| Runbook section 24, criteria 4 and 7 | Not assessed as met; for the owner's executable review |
| S4 | **D1 scope**, unchanged |

### 32.7 OD-7 closure position

| Section 31.8 E blocker | Position |
| --- | --- |
| 1. Unwritten templates (items 11 to 13) | **Cleared** as written templates |
| 2. Review findings | **Cleared**: section 31.6 findings 1 to 4, and the independent review's BLOCKERS 1 to 3 and MAJOR 4 (section 32.4). MINOR 10, 13 and 14 are owner decisions |
| 3. Owner template review (item 1; runbook section 24, criterion 10) | **Open** |
| 4. Owner acceptance of the PV validation (item 2), with the PV-6 disposition | **Open** |

**OD-7 is not closed and not declared ready for closure.** Under its definition (section 31.2), it can close once the owner has reviewed and approved the templates and accepted the PV validation, without operational execution. Completing the templates does not make D05-R executable: criteria 2 and 4 to 10 of runbook section 24 stay as recorded.

### 32.8 Owner decisions, first-use prerequisites and placeholders

**Owner decisions** (none is made here; every one is PROPOSED — NOT APPROVED):

| # | Decision | Alternatives | Default until decided | Proposed approval wording |
| --- | --- | --- | --- | --- |
| 1 | Template review (section 27.11, item 1) | Approve; approve with changes; reject | **Blocked**: no execution | "The OD-7 templates of runbook section 27, as revised on 2026-12-06, are approved as templates for D05-X, subject to their first-use prerequisites." |
| 2 | PV validation and PV-6 (item 2; section 31.7) | Accept the focused and host-only runs, with drill 0 as the PV-6 checkpoint; or require more | PV-6 **PARTIAL** | As section 31.3, item 2, and section 31.7 |
| 3 | Volume naming (item 3) | `run-id`: `equity-served-<RUN_ID>` and `equity-restore-<RUN_ID>`, unique by construction. `ledger-only`: free names, checked against `volume-name.txt` records. **Recommended: `run-id`** | **Blocked** (`$VolumeNamePolicy` unset) | "Equity volumes are named `equity-served-<RUN_ID>` or `equity-restore-<RUN_ID>`, are never reused, and are checked at NV1." |
| 4 | **OD-4** manifest folder and anchor (item 4; section 31.4) | As section 31.4 | **Blocked** (MP and later steps) | As section 31.4 |
| 5 | **OD-9** evidence root, off-host copy, retention (item 5; section 31.5) | As section 31.5 | **Blocked** (H-0, so every procedure) | As section 31.5 |
| 6 | Futures snapshot scope | (a) As written; (b) plus networks and `Caddyfile`; (c) Docker metadata only | **Blocked** (FS1) | Runbook section 27.3.1 |
| 7 | Futures `.env` handling | `hash`; `metadata`; `exclude` (tradeoffs in runbook section 27.3.1) | **Blocked** (FS1) | Runbook section 27.3.1 |
| 8 | `/tmp` for T1 and G2 helpers | (a) None, as written: if T1 or G2 needs a writable `/tmp`, it fails, and that is a STOP. (b) Add a size-limited tmpfs at `/tmp`: a template and gate-policy change, then reviewed | (a); a failure is a STOP, never a workaround | "Helpers keep a read-only root with no `/tmp`; a failure caused by it is a STOP for a separate decision." |
| 9 | Drill 4; same-device backup (items 6, 8) | As section 31.3 | As section 31.3 | As section 31.3 |
| 10 | A1 confirmations | `<FUTURES_DEPLOY_DIR>`, `<FUTURES_EVIDENCE_ROOT>`, `<NORTHSTAR_SOURCE_WORKSPACE>`, presence of the CME stack | **Blocked** (H-0) | Recorded in A1 |

**First-use prerequisites** (each fails closed; a difference on PARADOX is a STOP):

| Area | Prerequisite |
| --- | --- |
| **Docker 29.8.0 formats** | `HostConfig.Mounts` bind sources as given; `.Mounts` before start; `CapDrop`, `SecurityOpt` and `IpcMode` field forms; `docker info` engine ID; `{{json .}}` labels |
| **Access control on PARADOX** | The backup and evidence roots pass `Assert-NsRestrictedRoot`, which requires every entry to be inheritable and free of generic rights |
| **Host behaviour** | T1 and G2 under a read-only root; `sh` writing through the capture bind mount; GID 999 at NV6 |
| **Records** | The H2-P2 S2 image check, recorded before CV3 |
| **Console** | Run from a console window, not the ISE or a remote session |
| **No timeout** | `docker container start --attach` has none; the executor observes the run |

**Unresolved placeholders:**

| Kind | Placeholders |
| --- | --- |
| Paths | `<EVIDENCE_DIR>`; `<APPROVED_MANIFEST_PATH>`; `<FUTURES_DEPLOY_DIR>`; `<FUTURES_EVIDENCE_ROOT>`; `<NORTHSTAR_SOURCE_WORKSPACE>` |
| Names and identifiers | `<SERVED_EQUITY_VOLUME>`; `<RESTORE_EQUITY_VOLUME>`; `<RUN_ID>`; `<BACKUP_ID>`; `<DRILL_0_ID>`; `<DRILL_ID>`; `<OFFSET>`; the drill number |
| From owner records | `<A1_REFERENCE>`; `<A6_REFERENCE>`; `<A4_REFERENCE>`; the A4 source; `<A4_MANIFEST_SHA256>`; `<A4_DATABASE_SHA256>`; the volume naming policy; the Futures scope approval; the `.env` mode |
| From run records | The NV8 anchor path; the accepted S1 candidate path; the drill 0 evidence path; the T1 source revision |

### 32.9 Effect on existing records

| Record | Effect |
| --- | --- |
| Runbook sections 27.2 to 27.9 | Templates written, corrected and revised; marked with dated notes |
| Runbook sections 24 (criterion 10), 26 (OD-7) and 27.10 to 27.12 | Dated notes |
| Section 31.3, item 1 | **BLOCKED** superseded by **OPEN** (for owner review) |
| Section 31.8, E blockers 1 and 2 | Cleared (section 32.7) |
| OD-4, OD-9 | **OPEN**; MP and H-0 blocked from execution |
| D05-09, D05-10, D05-11 | **PLANNED** |

### 32.10 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| OD-7 templates (runbook section 27) | **COMPLETE AS TEMPLATES — NOT EXECUTED**; mock-tested (68 of 68); not host-verified; not reviewed by the owner |
| Independent review BLOCKERS 1 to 3; MAJOR 4 | **Resolved in the templates** (mock-tested) |
| Independent review MINOR 5 to 16 | Resolved, partly resolved (11), or owner decisions (10, 13, 14) |
| Section 27.11 item 1 (template review) | **OPEN** (for owner review) |
| PV-1 to PV-5, PV-7 to PV-10 | Unchanged (section 30) |
| PV-6 | **PARTIAL**; drill 0 written and mock-tested, not executed |
| OD-7 | **OPEN**. Not closed; closure needs the owner's template review and PV acceptance |
| OD-4, OD-6, OD-9 | **OPEN** |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this record |

## 33. OD-7 owner acceptance: documentation-level closure with limitations (2026-12-06)

This section records the owner's approval of a limited OD-7 acceptance package and reconciles OD-7 against its exact closure criteria.
- **It separates documentation acceptance from operational authorization:** nothing here authorizes, executes or host-verifies anything.
- **Sections 24 to 32 are not rewritten.** Where their OD-7, item 1, item 2 or PV-6 status differs from this section, this section supersedes it.
- **No governance identifier is added.** "CLOSED WITH DOCUMENTED LIMITATIONS" is a status of OD-7, not a new decision identifier.

### 33.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | OD-7 owner acceptance record, documentation only, 2026-12-06 |
| Source | The owner's OD-7 owner acceptance instruction of 2026-12-06, which approves the limited OD-7 acceptance package |
| Repository state read | northstar-docs `ac7622c` (`develop`, including section 32 as northstar-docs #91) |

### 33.2 Owner decisions (2026-12-06)

| # | Decision | Status |
| --- | --- | --- |
| 1 | The merged P1 to S3 host command templates (runbook section 27, as merged in northstar-docs #91) are accepted as **documentation-ready only**. This includes their supporting run library, recovery script and Futures snapshot. It disposes of runbook section 27.11, item 1 (template review) at documentation level | **APPROVED — 2026-12-06** |
| 2 | PV-1 to PV-5 and PV-7 to PV-10 are accepted **strictly within** their demonstrated scopes: PV-1 to PV-5, PV-7 and PV-8 at focused disposable host-test scope (section 30.2); PV-9 at host-only fixture scope and PV-10 at host-only access-control scope (section 30.3). It disposes of runbook section 27.11, item 2 (the PV validation method) for these items | **APPROVED — 2026-12-06** |
| 3 | PV-6 stays **PARTIAL**. A positive plain T1 `verify` of the pristine, unaltered drill copy, through the read-only Windows bind mount, is **mandatory at the first authorized drill** (drill 0, runbook section 27.9), before any altered copy is tested. Any result other than exit 0 with `"mode":"verify","result":"VERIFIED"` is a **STOP**. This adopts the disposition proposed in section 31.7 | **APPROVED — 2026-12-06** |
| 4 | No real Docker or PARADOX runtime acceptance is inferred from these decisions, from the mock tests of section 32.3, or from the focused PV runs beyond their recorded scope | **APPROVED — 2026-12-06** |

**What these decisions are not:**
- **Not operational authorization.** Nothing authorizes provisioning, sealing, backup, restore, a drill, D05-X, the D1 activation or V1.
- **Not runtime validation.** The templates stay **TEMPLATE — NOT EXECUTED**; their first-use prerequisites (section 32.8) remain STOP-gated.
- **Not the other owner choices.** OD-4, OD-9, volume naming, retention, the Futures snapshot scope and `.env` handling, `/tmp`, drill 4, the same-device backup and the A1 confirmations are **not decided** (section 33.6).

### 33.3 OD-7 closure reconciliation

The governing definition is the OD-7 row of [runbook section 26](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md#26-open-decisions), read with runbook section 24, criterion 10 and section 31.2 (closure does not require operational execution).

| Criterion | Evidence | Assessment |
| --- | --- | --- |
| Host-specific command sequences for P1 to S3 **written** | Runbook sections 27.3 to 27.9 (northstar-docs #91): P1, S1, manifest placement, sealing, backup, restore and drill scripts or fragments | **Met** |
| Commands **reviewed** (also runbook section 24, criterion 10) | Owner review, decision 1, following the independent safety review and its remediation (section 32.4) | **Met at documentation level** |
| Commands **validated** | PV-1 to PV-5 and PV-7 to PV-10 accepted within scope (decision 2). PV-6 PARTIAL, with a mandatory first-drill checkpoint (decision 3). Template logic mock-tested (section 32.3) | **Met at documentation level, with limitations.** No template has run on PARADOX (decision 4) |
| Runbook section 10.1 prerequisite 1: UID 10001 ownership of a fresh volume without privilege | NV1 to NV8 templates; PV-3 at focused scope; H2-B v2 (accepted H2-X scope, section 25.2) | **Met at documentation level** |
| Runbook section 10.1 prerequisite 2: the reviewed transition command sequence | SL1 to SL9 templates, accepted by decision 1 | **Met at documentation level** |
| Runbook section 10.1 prerequisite 3: **verification on PARADOX** that the resulting modes and the read-only mount refuse every write by E1 | H2-B v3, v4, v6, v7 and v8 (read-only enforcement, `EROFS` refusals, mode enforcement, API reads with inventories unchanged), accepted within the H2-X evidence scope (section 25.2). Every helper's read-only flags are gate-checked (H-2). SL6 to SL8 check the sealed modes and the absence of writable mounts | **Carried, not met at runtime.** It is a runtime verification by definition, and cannot exist before a sealed volume and E1 exist. Under section 31.2 it is carried as a **mandatory, STOP-gated obligation**: SL6 to SL8 under D05-X, and E1 against the sealed volume under D1 and V1 (section 31.8, category D) |
| Runbook section 11.1 prerequisites 1 to 5 | NV3 to NV5 and anchors; PV-2 tools; the UID access test, PV-6 `--full` and PV-10; PV-4 tmpfs; the H-2 gate and H-4 cleanup | **Met at documentation level** (prerequisite 3 for plain `verify`: the PV-6 checkpoint) |
| Runbook section 12.1: explicit restore-volume creation | `Invoke-NsVolumeInit` with the restore role; R8 and R9 | **Met at documentation level** |

### 33.4 Verdict

**OD-7: CLOSED WITH DOCUMENTED LIMITATIONS — 2026-12-06.**
- **Closure scope.** OD-7 is **closed at documentation and preparation scope**, under the owner-approved acceptance in section 33.2. Every OD-7 criterion is met at that scope. This follows section 31.2: OD-7 closure does not require operational execution.
- **Runtime criterion stays unmet.** Runbook section 10.1 prerequisite 3, runtime verification that E1 writes are refused, remains **UNMET** at operational runtime scope.
- **Runtime verification is mandatory.** Verifying at runtime that writes to the sealed volume are refused stays **mandatory and non-waivable**. It is a STOP-gated obligation during authorized D05-X (SL6 to SL8) and during D1 and V1 acceptance (E1 against the sealed volume). This closure does not waive, defer or weaken it.
- **Documentation acceptance only.** Closure at documentation level is **not** operational verification and **not** an operational or deployment authorization. It does not make D05-R executable.
- **Consistency.** This disposition is consistent with section 31.2 and with the rest of section 33.

### 33.5 Recorded limitations

1. **No runtime acceptance.** No template has run on Docker or PARADOX. Mock tests prove template logic only (section 32.3).
2. **PV scopes.** PV-1 to PV-5, PV-7 and PV-8 hold at focused disposable scope; PV-9 at host-only fixture scope; PV-10 at host-only access-control scope. None shows the T1 rejection outcomes of the drills, or any D05-09 to D05-11 execution.
3. **PV-6 PARTIAL.** Plain `verify` through the read-only bind mount is shown by source analysis only. The first authorized drill must show it (drill 0), or STOP.
4. **Runbook section 10.1 prerequisite 3** is carried to D05-X (SL6 to SL8) and D1 and V1 (E1 against the sealed volume).
5. **First-use prerequisites** stay STOP-gated, each failing closed (section 32.8):
   - Docker 29.8.0 field formats and pre-start inspection behaviour;
   - access control of the PARADOX roots;
   - T1 and G2 under a read-only root;
   - writes through the capture bind mount;
   - GID 999;
   - console host only;
   - **no helper timeout**.
6. **Blocked by placeholders.** Executing any template stays blocked by its unresolved placeholders (section 32.8) until the owner decisions of section 33.6 and the A1, A4 and A6 records exist.

### 33.6 What remains open

**Owner decisions** (not decided here; the proposals of sections 31.3 to 31.5 and 32.8 stand):

| Decision | Blocks |
| --- | --- |
| **OD-4**: approved manifest folder, protection and independent anchor | MP1 to MP8 and every later step |
| **OD-9**: evidence root, off-host copy and retention, including backup and drill-folder retention | H-0, and therefore every procedure |
| Volume naming policy (section 27.11, item 3) | NV1 |
| Futures snapshot scope and `.env` handling | FS1, and therefore every run |
| `/tmp` for T1 and G2 helpers | The first use; a failure is a STOP |
| Drill 4 (item 6); same-device backup for D05-X (item 8) | D05-11; D05-09 |
| A1 confirmations: Futures paths, source workspace, presence of the CME stack | H-0 |
| OD-6 (D1 restart policy) | D1 |

**Facts and records still owed** before D05-X:
- the H2-P2 S2 image check, including the T1 source revision (item 10);
- `<IMAGE_GID>` re-read at NV6;
- the A1, A4 and A6 records.

**D05-R and authorization:**
- runbook section 24, criteria 2 and 4 to 9;
- the EI7-CF7-2 amendment conditions (section 20.4);
- D05-X's own explicit owner authorization.

### 33.7 Effect on existing records

| Record | Effect |
| --- | --- |
| Runbook section 26, OD-7 | **CLOSED WITH DOCUMENTED LIMITATIONS** (dated note) |
| Runbook section 24, criterion 10 | **Met at documentation level** (dated note). D05-R stays **DRAFT — NOT AUTHORIZED** |
| Runbook section 27.11, items 1 and 2 | **APPROVED** at documentation level and within scope (dated notes); items 3 to 6, 8 and 10 open |
| Runbook section 27.10, PV-6 | **PARTIAL**; the drill 0 checkpoint is **mandatory** (owner decision 3) |
| Runbook sections 27.12 and the Status table | Dated notes |
| Sections 31.10 and 32.10 | Their OD-7 and item 1 statuses are superseded by section 33.8 |
| D05-09, D05-10, D05-11 | **PLANNED** |

### 33.8 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| OD-7 | **CLOSED WITH DOCUMENTED LIMITATIONS — 2026-12-06** (documentation level; section 33.5) |
| OD-7 templates (runbook section 27) | **ACCEPTED AS DOCUMENTATION-READY — 2026-12-06**; **TEMPLATE — NOT EXECUTED**; not host-verified |
| PV-1 to PV-5, PV-7 to PV-10 | **ACCEPTED within their demonstrated scopes — 2026-12-06** |
| PV-6 | **PARTIAL**; the first-drill positive plain `verify` checkpoint is mandatory, with a STOP on failure |
| Docker and PARADOX runtime acceptance | **NOT GIVEN** |
| OD-4, OD-6, OD-9; volume naming; retention; Futures snapshot scope and `.env`; `/tmp`; first-use prerequisites | **OPEN** |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this record |

## 34. OD-4 and OD-9 policy approval (2026-12-06)

This section records the owner's approval of the OD-4 and OD-9 **policies**.
- **Policy only.** It decides policy and nothing else. The exact host details stay pending, so neither decision is operationally closed. Nothing here authorizes, executes or host-verifies anything.
- **Sections 31 to 33 are not rewritten.** Where their OD-4 or OD-9 status (**PROPOSED** in sections 31.4 and 31.5, **OPEN** in sections 33.2, 33.6 and 33.8) differs from this section, this section supersedes it.
- **No governance identifier is added.** "POLICY APPROVED, HOST DETAILS PENDING" is a status, not a new decision identifier.

### 34.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | OD-4 and OD-9 policy approval record, documentation only, 2026-12-06 |
| Source | The owner's OD-4 and OD-9 policy approval instruction of 2026-12-06 |
| Repository state read | northstar-docs `02ebcdc` (`develop`, including section 33 as northstar-docs #92) |

### 34.2 OD-4: approved manifest storage and authenticity

**Status: POLICY APPROVED — 2026-12-06; HOST DETAILS PENDING.** The approved policy is listed below.

| # | Approved policy element |
| --- | --- |
| 1 | A **dedicated, protected manifest directory** on PARADOX |
| 2 | The manifest is kept **independent of** the database, the backups, the evidence root, the source workspace and Futures resources |
| 3 | **Restricted host ACLs**, and **read-only** container access only |
| 4 | The **independently approved A4 SHA-256** is the trust anchor. A4 is not derived from a candidate (runbook section 9) |
| 5 | Authenticity is **verified before every authorized use** |
| 6 | **No unapproved overwrite or replacement** |
| 7 | **No additional digital-signing service** for V1 |

**This adopts in substance the recommendation of section 31.4**, with two limits:
- **Pending owner choices.** Where section 31.4 left a choice to the owner, the choice stays pending (section 34.5).
- **D1 work stays D1 work.** How the D1 pre-serve gate receives the expected hash stays D1 design (runbook section 9; OD-4 row of runbook section 26). This record does not design it.

**Pending owner confirmation:**
- the exact manifest directory path;
- the location of the independent anchor;
- the actual A4 manifest and database SHA-256 values. These exist only after an authorized S1 and an independent A4 approval.

### 34.3 OD-9: evidence location and retention

**Status: POLICY APPROVED — 2026-12-06; HOST DETAILS PENDING.** The approved policy is listed below.

| # | Approved policy element |
| --- | --- |
| 1 | **Protected per-run A1 to A7 evidence directories** |
| 2 | **SHA-256 inventories** and **failure evidence** are kept for each run |
| 3 | **One verified, encrypted off-host evidence copy** |
| 4 | **Acceptance-critical evidence** is retained for the lifetime of the associated image, its backups and its successors, **plus 12 months after final retirement** |
| 5 | Unresolved evidence is **never deleted automatically** |
| 6 | Temporary and drill cleanup needs **explicit approval** |
| 7 | **Same-device backups are not disaster recovery.** This is consistent with section 28.2: the selected backup root is accepted for local drills only |

**This adopts in substance the recommendation of section 31.5**, with these choices made:
- the off-host copy is **encrypted and verified**;
- retention is section 31.5 alternative (a), with the period fixed at **12 months after final retirement**.

**Cleanup.**
- **Explicit approval needed.** Deleting temporary material, drill folders, FAILED backup folders or quarantined volumes needs explicit approval, by exact identity. This follows section 31.5's deletion-authority rule.
- **No automatic deletion.** Nothing in this policy permits automatic, bulk or pattern-based deletion.

**Pending owner confirmation and verification:**
- the exact evidence root (`<EVIDENCE_DIR>`);
- the off-host destination;
- the transfer method, including the encryption method and how the copy is verified;
- the access controls on both copies.

### 34.4 Effect on existing records

| Record | Effect |
| --- | --- |
| Runbook section 26, OD-4 and OD-9 rows | **POLICY APPROVED, HOST DETAILS PENDING** (dated notes) |
| Runbook section 24, criterion 6 | **Not met**: the policy is approved, but the manifest path, the anchor location and the A4 record do not exist yet (dated note) |
| Runbook section 27.11, items 4 and 5 | Policy **APPROVED**; host details pending (dated notes) |
| Runbook section 27.12 | Dated row |
| Placeholders `<APPROVED_MANIFEST_PATH>`, `<EVIDENCE_DIR>`, the A4 inputs `A4ManifestSha256` and `A4DatabaseSha256` | **Unchanged and unfilled.** H-0 (and so every procedure) stays blocked by `<EVIDENCE_DIR>`. MP1 to MP8, and every step that uses the approved manifest, stay blocked by the manifest path, the anchor location and the A4 values |
| Section 33.6, owner decisions | OD-4 and OD-9 move from "not decided" to **policy approved**. Their host details stay open, and they still block the same steps |
| Section 28.2 (backup root) | Unchanged. It is accepted for local drills, not disaster recovery |

### 34.5 Outstanding host details

| Decision | Pending detail | Blocks |
| --- | --- | --- |
| OD-4 | The manifest directory path on PARADOX, and its ACL verification | MP1 to MP8 |
| OD-4 | The location of the independent anchor | MP7 |
| OD-4 | The actual A4 manifest and database SHA-256 values, from an authorized S1 and an independent A4 approval | MP, SL1, drills 0 to 3, and every check before use |
| OD-9 | The exact evidence root (`<EVIDENCE_DIR>`), and its ACL verification | H-0, and so every procedure |
| OD-9 | The off-host destination, the transfer and encryption method, and how the copy is verified | Completion of each run's evidence record |
| OD-9 | The access controls on the host and off-host copies | Each run's evidence record |

**Other decisions this record does not touch.** It does not decide:
- the volume naming policy;
- the Futures snapshot scope and `.env` handling;
- `/tmp` for T1 and G2 helpers;
- drill 4;
- the same-device backup for D05-X;
- the A1 confirmations;
- OD-6;
- the H2-P2 S2 check;
- runbook section 24 criteria 2 and 4 to 9;
- the EI7-CF7-2 conditions;
- D05-X authorization.

All of these stay as recorded in section 33.6.

### 34.6 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| OD-4 | **POLICY APPROVED — 2026-12-06; HOST DETAILS PENDING**; not operationally closed |
| OD-9 | **POLICY APPROVED — 2026-12-06; HOST DETAILS PENDING**; not operationally closed |
| OD-7 | **CLOSED WITH DOCUMENTED LIMITATIONS — 2026-12-06** (section 33.4); unchanged |
| PV-6 | **PARTIAL**; unchanged |
| OD-6; volume naming; Futures snapshot scope and `.env`; `/tmp`; first-use prerequisites | **OPEN** |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this record |

## 35. OD-9 off-host destination: conditional OneDrive selection (2026-12-06)

This section records the owner's conditional selection of the off-host destination for OD-9 evidence archives.
- **Destination only, under conditions.** It selects a destination service. It does not fix the archive folder, the encryption or transfer method, or the access controls, and it does **not** close OD-9. Nothing here authorizes, executes or host-verifies anything.
- **Section 34 is not rewritten.** Where sections 34.3, 34.5 and 34.6 list the off-host destination as pending, this section supersedes them for the choice of service only. Every other OD-9 host detail stays pending (section 35.7).
- **No governance identifier is added.** "CONDITIONALLY SELECTED" is a status, not a new decision identifier.

### 35.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | OD-9 off-host destination record, documentation only, 2026-12-06 |
| Source | The owner's OD-9 OneDrive destination approval instruction of 2026-12-06 |
| Repository state read | northstar-docs `491d933` (`develop`, including section 34 as northstar-docs #93) |

### 35.2 Owner decision (2026-12-06)

| # | Decision | Status |
| --- | --- | --- |
| 1 | **Personal Microsoft OneDrive** is the off-host destination for **encrypted** Northstar Equity OD-9 **A1 to A7 evidence archives only**. It is the destination of the "one verified, encrypted off-host evidence copy" of section 34.3, policy element 3 | **APPROVED — 2026-12-06; CONDITIONAL.** Operational acceptance needs every condition of section 35.4 |

**What this decision is not:**
- **Not operational acceptance.** No condition of section 35.4 is met. No archive, upload, encryption set-up or copy exists or was made under this record.
- **Not a destination for database backups.** Database backups are **out of scope** (section 35.5).
- **Not OD-9 closure.** OD-9 stays **POLICY APPROVED, HOST DETAILS PENDING**.
- **Not any other decision.** `<EVIDENCE_DIR>`, the OD-4 host details and the decisions listed at the end of section 34.5 are not decided.

### 35.3 Host facts (OWNER-REPORTED, 2026-12-06)

The owner reported these facts as verified on PARADOX. This record did not verify them. They are a snapshot of 2026-12-06, not a capacity guarantee.

| Fact | Value |
| --- | --- |
| Account | Personal Microsoft OneDrive, configured on PARADOX |
| Synchronization | Syncing successfully |
| Total storage | 5 GB |
| Used storage | About 0.8 GB |
| Available storage | About 4.2 GB |
| OneDrive local root | On drive **C:** |

**Observations (not decisions):**
- **The local folder is not the off-host copy.** The OneDrive local root is on C:, the same drive as the selected backup root (section 28.2). Only the cloud-side copy is off-host.
- **Capacity is unassessed.** The 4.2 GB is the free space of the whole personal account. It has not been compared with the expected size of the A1 to A7 archives over the OD-9 retention period (condition 2).

### 35.4 Conditions for operational acceptance

All seven are required before the destination is operationally accepted. **None is met** on 2026-12-06.

| # | Condition | Status |
| --- | --- | --- |
| 1 | **Exact archive destination**: the exact OneDrive folder for the archives is fixed and recorded | **PENDING** |
| 2 | **Evidence-size and capacity assessment**: the expected archive size, per run and over the retention period of section 34.3, element 4, is assessed against the available capacity | **PENDING** |
| 3 | **Client-side encryption and recovery-key custody**: archives are encrypted on the client before they reach OneDrive; the encryption method and the custody of the recovery key are recorded | **PENDING** |
| 4 | **Unique, versioned archives without routine overwrite**: each archive has a unique, versioned identity, and no existing archive is routinely overwritten | **PENDING** |
| 5 | **Retention meeting the approved OD-9 policy** (section 34.3, elements 4 to 6) | **PENDING** |
| 6 | **Verified archive integrity and restoration**: the integrity of each archive is verified, and restoration from the off-host copy is demonstrated | **PENDING** |
| 7 | **Restricted access controls** on the destination and the archives | **PENDING** |

**Synchronization is not retention.** OneDrive synchronization, or recovery from the OneDrive recycle bin, does **not** by itself prove long-term backup retention. Neither satisfies condition 5 or condition 6.

### 35.5 Scope

| In scope | Out of scope |
| --- | --- |
| **Encrypted** OD-9 A1 to A7 evidence archives (section 34.3) | **Database backups** of any kind, including the D05-09 `<backup-id>` folders under the backup root (section 28.2) |
| | Unencrypted evidence |
| | Anything that is not an encrypted A1 to A7 evidence archive |

**Database backups stay as recorded.** The backup root is a local drill destination, not disaster recovery (sections 28.2 and 34.3, element 7). Whether D05-X may proceed with a same-device backup stays open (runbook section 27.11, item 8; section 33.6). This decision changes neither.

### 35.6 Effect on existing records

| Record | Effect |
| --- | --- |
| Sections 34.3 and 34.5, "the off-host destination" | **Conditionally selected**: personal Microsoft OneDrive, for encrypted A1 to A7 evidence archives only. The transfer and encryption method, the verification of the copy and the access controls stay pending (section 35.7) |
| Section 34.6, OD-9 row | Still **POLICY APPROVED, HOST DETAILS PENDING**, with the off-host destination conditionally selected (section 35.8) |
| Runbook section 26, OD-9 row | Dated note |
| Runbook section 27.11, item 5 | Dated note. Item 8 is unchanged |
| Runbook section 27.12 | Dated row |
| `<EVIDENCE_DIR>`, the settings block and every template | **Unchanged and unfilled.** No placeholder or template is added or changed. H-0, and so every procedure, stays blocked by `<EVIDENCE_DIR>` |
| Sections 28.2 and 33.6 | Unchanged |

### 35.7 Outstanding host details

**OD-9.** `<EVIDENCE_DIR>` blocks H-0, and so every procedure. Each other item blocks operational acceptance of the destination, and so the completion of each run's evidence record (section 34.5).

| Pending detail | Source |
| --- | --- |
| The exact evidence root `<EVIDENCE_DIR>`, and its ACL verification | Section 34.5 |
| The exact OneDrive archive destination | Condition 1 |
| The evidence-size and capacity assessment | Condition 2 |
| The client-side encryption method and the recovery-key custody | Condition 3 |
| The archive naming and versioning scheme, without routine overwrite | Condition 4 |
| How retention meets the approved OD-9 policy | Condition 5 |
| Archive integrity verification and a restoration test | Condition 6 |
| The access controls on the host copy and on the OneDrive destination | Condition 7; section 34.5 |
| The transfer method | Section 34.5 |

**OD-4** (unchanged from section 34.5): the manifest directory path and its ACL verification; the location of the independent anchor; the actual A4 manifest and database SHA-256 values.

**Other decisions** stay as recorded in sections 33.6 and 34.5.

### 35.8 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| OD-4 | **POLICY APPROVED — 2026-12-06; HOST DETAILS PENDING**; not operationally closed; unchanged |
| OD-9 | **POLICY APPROVED — 2026-12-06; HOST DETAILS PENDING**; off-host destination **CONDITIONALLY SELECTED — 2026-12-06** (personal Microsoft OneDrive, encrypted A1 to A7 evidence archives only); **not operationally closed** |
| OD-9 off-host destination, operational acceptance | **NOT GIVEN**; conditions 1 to 7 of section 35.4 **PENDING** |
| Off-host copy of database backups | **Out of scope** of this decision; not decided |
| OD-7 | **CLOSED WITH DOCUMENTED LIMITATIONS — 2026-12-06** (section 33.4); unchanged |
| PV-6 | **PARTIAL**; unchanged |
| OD-6; volume naming; Futures snapshot scope and `.env`; `/tmp`; first-use prerequisites | **OPEN** |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this record |

## 36. OD-4 and OD-9 conditional host-path selection (2026-12-06)

This section records the owner's **conditional** selection of the OD-4 and OD-9 host paths and of the A4 trust-anchor model.
- **Selection, not verification.** Every path here is an **APPROVED CONDITIONAL PATH SELECTION**, never an **OPERATIONALLY VERIFIED HOST CONFIGURATION** (section 36.3). Nothing here creates a directory, changes an access control, uploads, authorizes, executes or host-verifies anything. Neither OD-4 nor OD-9 is operationally closed.
- **Sections 34 and 35 are not rewritten.** This section supersedes them only where they list as pending:
  - the manifest directory path (sections 34.2 and 34.5);
  - the anchor location, for the anchor model only (sections 34.2 and 34.5);
  - the evidence root (sections 34.3, 34.5 and 35.7);
  - the exact OneDrive archive destination (section 35.4, condition 1, and section 35.7).

  Every other host detail stays pending (section 36.7).
- **No governance identifier is added.** "CONDITIONAL PATH SELECTED" and "OPERATIONAL VERIFICATION PENDING" are statuses, not new decision identifiers.

### 36.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | OD-4 and OD-9 host-path selection record, documentation only, 2026-12-06 |
| Source | The owner's OD-4 and OD-9 host-path selection instruction of 2026-12-06 |
| Repository state read | northstar-docs `3f8cef4` (`develop`, including section 35 as northstar-docs #94) |

### 36.2 Owner decisions (2026-12-06)

| # | Decision | Selected value | Status |
| --- | --- | --- | --- |
| 1 | **OD-4 approved manifest directory** (section 34.2, element 1) | `C:\ProgramData\Northstar-Equity\approved-manifest` | **APPROVED — 2026-12-06; CONDITIONAL PATH SELECTION** |
| 2 | **OD-9 local evidence root**, `<EVIDENCE_DIR>` (section 34.3, element 1) | `C:\Northstar-Equity-Evidence` | **APPROVED — 2026-12-06; CONDITIONAL PATH SELECTION** |
| 3 | **OD-9 off-host archive folder** (section 35.4, condition 1) | `Northstar-Equity-OD9-Archives`, a folder **name** under the configured **personal** OneDrive root on PARADOX. It is **not an absolute path**. The profile path of the OneDrive root is not recorded | **APPROVED — 2026-12-06; CONDITIONAL PATH SELECTION** |
| 4 | **A4 trust anchor** (section 34.2, element 4) | The **authoritative** A4 manifest and database SHA-256 values must originate from a **separately owner-controlled approval record**, protected independently of PARADOX's normal manifest-placement process. A local `a4-anchor` directory may hold a **protected runtime copy**, but **must not** become the independent source of truth | **APPROVED — 2026-12-06** (anchor model). The `a4-anchor` path is not selected |

**What these decisions are not:**
- **Not host configuration.** No directory, ACL, archive or A4 record exists or was made under this record.
- **Not hash values.** No A4 SHA-256 value is recorded or implied (section 36.4, C5).
- **Not authorization.** D05-R stays a draft; D05-X, the D1 activation and V1 stay **NOT AUTHORIZED**.
- **Not a reopening of OD-7**, and not new engineering scope. No template is changed.

### 36.3 Selection versus verification

| Status | Meaning |
| --- | --- |
| **APPROVED CONDITIONAL PATH SELECTION** | The owner has chosen the path, and records may name it. No procedure may rely on it until every applicable condition of section 36.4 is met and evidenced |
| **OPERATIONALLY VERIFIED HOST CONFIGURATION** | The path exists, was created under a separate authorization, and has passed the checks of section 36.4, with recorded evidence |

| Path or record | Approved conditional path selection | Operationally verified host configuration |
| --- | --- | --- |
| `C:\ProgramData\Northstar-Equity\approved-manifest` | **Yes** — 2026-12-06 | **No.** It does not exist. Its ACL, isolation and reparse and overlap checks are not verified |
| `C:\Northstar-Equity-Evidence` | **Yes** — 2026-12-06 | **No.** As above |
| OneDrive `Northstar-Equity-OD9-Archives` | **Yes** — 2026-12-06 | **No.** It does not exist. Section 35.4, conditions 2 to 7, are unverified |
| Local `a4-anchor` directory | **No**: permitted as a runtime copy only; no path selected | **No** |
| Owner-controlled A4 approval record | **No path is involved.** The anchor model is approved | **No.** It cannot exist before an authorized S1 and an independent A4 approval |

### 36.4 Mandatory conditions

All are preserved from the owner's instruction. **None is met** on 2026-12-06.

| # | Condition | Applies to | Status |
| --- | --- | --- | --- |
| C1 | **Futures locations.** The exact active Futures deployment and evidence locations need authoritative confirmation. The runbook's values are documented defaults for "the Windows deployment machine", to be confirmed for PARADOX in A1 (runbook section 27.3.1; section 33.6, A1 confirmations) | Every isolation check (C2) | **PENDING** |
| C2 | **Isolation, reparse and overlap.** The final paths must pass isolation and reparse and overlap verification against the paths each must stay apart from: for the manifest, section 34.2, element 2, and runbook MP3; for the evidence root, runbook H-0 | Manifest directory; evidence root; any `a4-anchor` directory | **PENDING** |
| C3 | **Not created.** The directories do **not** currently exist (owner-reported). Creating them needs a separate authorization | All three selected paths | **NOT CREATED** |
| C4 | **Restricted ACLs.** Restricted NTFS ACLs must be **verified after** the separately authorized creation | The local directories; for OneDrive, section 35.4, condition 7 | **PENDING** |
| C5 | **A4 values.** The actual A4 manifest and database SHA-256 values remain pending an **authorized S1 verification** and a **separate owner approval** | OD-4; runbook MP1, MP4, MP6 to MP8 and every later check | **PENDING** |
| C6 | **OneDrive.** Archive capacity, client-side encryption, independent versioning, retention, integrity and restoration remain **unverified** (section 35.4, conditions 2 to 6) | The OneDrive archive folder | **UNVERIFIED** |
| C7 | **BitLocker.** BitLocker protection of PARADOX's storage is **UNKNOWN**. No at-rest encryption of the local paths is assumed | All local paths, including the OneDrive local root (on C:, section 35.3) | **UNKNOWN** |

### 36.5 Observations from the runbook (not decisions)

1. **Reparse points are not checked by the templates.** `Test-NsPathOverlap` (runbook section 27.3) compares resolved path strings from `GetFullPath`. It does not follow junctions, symbolic links or other reparse points, and no template tests for them. The reparse part of C2 therefore needs its own evidence; the H-0 and MP3 overlap checks alone do not show it. This record changes no template.
2. **Folder, not file.** `<APPROVED_MANIFEST_PATH>` is a file path. MP3 treats its parent folder as the restricted root. Decision 1 selects that folder. The file name is fixed per acceptance in A4, and a replacement uses a new name (runbook section 27.5.3, "Replacement"), so the placeholder stays unfilled.
3. **Inherited access.** The inspected existing ancestor directories contain broad write grants. The proposed directories do not yet exist, so their effective ACLs are unverified. Provisioning must establish restricted permissions and satisfy the runbook's ACL checks, including for the intermediate `C:\ProgramData\Northstar-Equity` directory. Inheritance protection, or another verified restrictive ACL configuration, may be necessary. MP3 checks only the manifest folder itself, not the intermediate `C:\ProgramData\Northstar-Equity`. Its access belongs to the C4 verification.
4. **String comparison only.** As strings, neither selected local path overlaps the backup root or the runbook's documented Futures defaults. This is **not** C2 verification: the Futures locations (C1) and the source workspace (A1) are unconfirmed, and reparse points are unchecked.
5. **A4 inputs already come from the owner's record.** The settings block's A4 inputs are copied by the executor from the owner-signed A4 record (runbook section 27.5.3). Under decision 4 they are never taken from the local `a4-anchor` copy. MP7's anchor location, "off the host's writable paths", is the owner-controlled approval record, not that copy.
6. **The OneDrive folder is local first.** The archive folder sits under the OneDrive local root on C: (section 35.3). Only its cloud-side copy is off-host. It holds encrypted archives only (section 35.5), never the evidence root itself.

### 36.6 Effect on existing records

| Record | Effect |
| --- | --- |
| Sections 34.2 and 34.5: the manifest directory path | **Conditionally selected** (decision 1). Its ACL verification stays pending (C4) |
| Sections 34.2 and 34.5: the anchor location | **Anchor model approved** (decision 4). Recording the owner-controlled approval record in A4 (runbook MP2) stays pending |
| Sections 34.3, 34.5 and 35.7: `<EVIDENCE_DIR>` | **Conditionally selected** (decision 2). Its ACL verification stays pending (C4) |
| Section 35.4, condition 1 | Folder **conditionally selected** (decision 3); not created or verified. Conditions 2 to 7 unchanged and **PENDING** |
| Sections 34.6 and 35.8: OD-4 and OD-9 rows | Superseded by section 36.8 |
| Runbook section 24, criterion 6 | Dated note. Still **not met** |
| Runbook section 26, OD-4 and OD-9 rows | Dated notes |
| Runbook section 27.2: the `<APPROVED_MANIFEST_PATH>` and `<EVIDENCE_DIR>` rows | Dated notes |
| Runbook section 27.3 (H-0) and section 27.5.3 (MP1 to MP8) | Dated notes. Both stay **BLOCKED** |
| Runbook section 27.11, items 4 and 5; section 27.12 | Dated notes; dated row |
| The settings block, every placeholder and every template | **Unchanged and unfilled.** `<APPROVED_MANIFEST_PATH>`, `<EVIDENCE_DIR>` and the A4 inputs stay placeholders until the paths are operationally verified and recorded in A1 and A4 |
| Sections 28.2, 33 and 35.5 | Unchanged |

### 36.7 Outstanding first-use requirements

Before any procedure may use a selected path:
1. **Futures and workspace locations**: authoritative confirmation of the active Futures deployment and evidence locations, and of the source workspace (C1; the A1 confirmations of section 33.6).
2. **Creation**: a separate authorization to create the manifest directory, the evidence root and the OneDrive archive folder (C3).
3. **Access**: restricted NTFS ACL verification after creation, including the intermediate `C:\ProgramData\Northstar-Equity` (C4; observation 3).
4. **Isolation**: isolation and reparse and overlap verification of the final paths, with evidence (C2; observation 1).
5. **Anchor**:
   - the location of the owner-controlled A4 approval record, recorded in A4 (runbook MP2, MP7);
   - the `a4-anchor` path and its protection, if a runtime copy is used.
6. **A4 values**: an authorized S1 and a separate owner approval of the A4 manifest and database SHA-256 values (C5), and the approved manifest's file name (observation 2).
7. **OneDrive**: section 35.4, conditions 2 to 7, and the transfer method (C6; section 35.7).
8. **BitLocker**: protection status is **UNKNOWN** (C7). Whether it is required is not decided.

**Other decisions** stay as recorded in sections 33.6 and 34.5:
- the volume naming policy;
- the Futures snapshot scope and `.env` handling;
- `/tmp` for T1 and G2 helpers;
- drill 4;
- the same-device backup for D05-X;
- OD-6;
- the H2-P2 S2 check;
- runbook section 24, criteria 2 and 4 to 9;
- the EI7-CF7-2 conditions;
- D05-X authorization.

### 36.8 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| OD-4 | **POLICY APPROVED; CONDITIONAL PATH SELECTED — 2026-12-06; OPERATIONAL VERIFICATION PENDING**; not operationally closed |
| OD-9 | **POLICY APPROVED; CONDITIONAL LOCAL AND OFF-HOST PATHS SELECTED — 2026-12-06; OPERATIONAL VERIFICATION PENDING**; not operationally closed |
| Selected paths (section 36.2) | **APPROVED CONDITIONAL PATH SELECTION**; not created; **NOT OPERATIONALLY VERIFIED** |
| A4 trust-anchor model | **APPROVED — 2026-12-06**; A4 SHA-256 values **PENDING** (C5) |
| OneDrive conditions 2 to 7 (section 35.4) | **UNVERIFIED** |
| BitLocker protection | **UNKNOWN** |
| Off-host copy of database backups | **Out of scope** (section 35.5); not decided |
| OD-7 | **CLOSED WITH DOCUMENTED LIMITATIONS — 2026-12-06** (section 33.4); unchanged |
| PV-6 | **PARTIAL**; unchanged |
| OD-6; volume naming; Futures snapshot scope and `.env`; `/tmp`; first-use prerequisites | **OPEN** |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this record |

## 37. D05-R executable-review preparation (D05-R-P1, 2026-12-07)

This section records a bounded preparation slice for the owner's executable review of D05-R (runbook section 24).
- **Preparation only.** It changes documentation and PowerShell templates. Nothing is decided, authorized, executed or host-verified, and no criterion of runbook section 24 is owner-determined. D05-R stays **DRAFTED; NOT AUTHORIZED FOR EXECUTION**.
- **A template delta, not a reopening.** The changes amend the templates the owner accepted as documentation-ready on 2026-12-06 (section 33.2, decision 1).
  - **Status of the delta.** It is **TEMPLATE — NOT EXECUTED**, mock-tested only, and **not owner-reviewed**. Its review is a checkpoint 1 decision (section 37.7).
  - **OD-7.** OD-7 stays **CLOSED WITH DOCUMENTED LIMITATIONS** and is not reopened.
- **Sections 33 to 36 are not rewritten.**
- **No governance identifier is added.** "D05-R-P1" names this slice only, like D05-R or D05-T2.

### 37.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | D05-R-P1, documentation and template preparation, 2026-12-07 |
| Source | The owner's D05-R-P1 instruction of 2026-12-07. The read-only D05-R gap review of 2026-12-06 served as a worklist; each finding was re-verified against the merged sources |
| Repository state read | northstar-docs `26435ad` (`develop`, including section 36 as northstar-docs #95); northstar-api `develop` at `3399233`, whose `equity_db_verify` package is unchanged since the T1 merge |

### 37.2 What changed in the runbook

| Change | Where | Gap |
| --- | --- | --- |
| `Get-NsPathAttributes`, `Assert-NsLocalDrive` and `Assert-NsNoReparsePath`: every component of a protected local path must be a plain directory or file on a local fixed drive that is not a SUBST alias. A junction, symbolic link or other reparse point STOPs, and no reparse target is followed. Unreadable metadata STOPs. `~` is refused, because it may be an 8.3 short-name alias. A preparation form (`-AllowMissing`) verifies only the existing ancestors | Run library (section 27.3) | G2 |
| The gate is applied: in `Initialize-NsRunRoot` (evidence, backup, Futures and source-workspace paths); in `Start-NsRun` (any reparse point in the evidence root); in `Open-NsRun`; in `New-NsOwnedFolder` (its root and the new folder); in `Assert-NsMountPolicy` (every bind source); in `Assert-NsApprovedManifest` (the manifest file); and in MP3 (the manifest directory and every ancestor). The string comparison of `Test-NsPathOverlap` is now made only between reparse-free paths | Run library; MP3 | G2 |
| `Get-NsAclLines`, `Assert-NsApprovedAclSpec` and `Assert-NsApprovedAcl`: a security descriptor, owner included, must equal its owner-approved entry set exactly. An extra principal, a different right or flag, or a different owner or protection STOPs. `Assert-NsRestrictedRoot` is kept and still runs on every root | Run library; H-0 (evidence root); MP3 (manifest directory and the intermediate directory) | G3 |
| `New-NsApprovedDirectory`, and host-directory preparation HP1 to HP8. It creates the three selected folders with their approved entry sets, adopts nothing, runs no Docker command, and needs its own host-operation authorization | Run library; runbook section 27.13 | G3 |
| Settings: `$ApprovedManifestDir`; the three approved ACL entry sets; `$A4ApprovalIdentity`; `$A4ManifestFileName`. All are fail-closed placeholders. `Assert-NsA4Inputs` requires the new A4 inputs. `Assert-NsApprovedManifest` and MP3 require the A4-approved file name, directly in the OD-4 directory | Settings block (section 27.2); run library; MP3 | G1, G5 |
| A1 fields: the source workspace; the authoritative Futures deployment and evidence paths; the Futures scheduled-task scope, including any confirmed CME task; the snapshot scope and `.env` handling; the Equity roots and their actual ACL output; the reparse and isolation evidence; the OD-9 archive references; BitLocker as observed. Unknown facts stay **UNKNOWN** | Appendix A1 | G3, G4, G6 |
| A4 fields: the approved manifest directory; the file name approved for the S1 candidate; the full file path; the manifest and database SHA-256; the independent owner-controlled record location (authoritative); the reference and approval identity; an optional local anchor copy, **not authoritative** | Appendix A4 | G1, G5 |
| The OD-9 encrypted archive, AR1 to AR11, with its functions. The encryption and decryption functions STOP until a reviewed amendment writes in the owner-approved method | Runbook section 27.14 | G6 |
| Manifest recovery for failure routes 18 and 19 (MR1 to MR8). `Assert-NsManifestDirectory` holds the MP3 gates unchanged and is shared by MP3 and MR3. A dated note under the section 19 matrix, and a manifest-recovery field in A6. The existing recovery script of section 27.3 is unchanged | Runbook sections 19, 27.5.3 and 27.5.4; Appendix A6 | Criterion 7 |
| Dated notes: runbook sections 24 and 27.12, the MP3 row and the H-0 description; the governing and related documents | Runbook | — |

**Unchanged:**
- 34 of the 41 baseline library functions are byte-identical;
- every tagged procedure script except MP (section 27.5.3), and every untagged fragment;
- T1, the G2 operator, every Futures resource and every placeholder value.

### 37.3 Runbook section 24: criteria assessment

Assessed against the merged sources on 2026-12-07. **The owner has determined none of these.**

**Legend:**
- **Assessment.** MET, PARTIAL, NOT MET or NOT ASSESSED.
- **Gate.** Whether what remains is preparation, before executable approval, or a runtime check, at first use under D05-X or later.

| # | Requirement | Evidence and source | Assessment | What remains before owner executable approval | Gate |
| --- | --- | --- | --- | --- | --- |
| 1 | T1 (PR #50) merged; runbook sections 2 and 8 re-confirmed; merged tree equal to `3b4b202` | Merge commit `3399233`, tree identical (section 22.2). On 2026-12-07 the `equity_db_verify` package on northstar-api `develop` is unchanged since `3399233` | **MET** | Nothing | — |
| 2 | T1 Linux CI reconciled for the run that tested the merged content | *Updated 2026-12-09.* The historical job logs are **recovered** (section 37.4). Directly verified: the run IDs; the tested API commits (`cb3c244`, and `3399233` for the merged content); the three dependency checkout SHAs; the Ruff and format results; both pytest summaries (1,506 passed, 140 skipped). `f03`, `f05`, `r03` and `r06` are PASS by module-level corroboration. A file-level skip inventory of 140. Not established: each skip's identity and reason, and the `r03` branch | **PARTIAL** | The owner's determination whether the file-level skip inventory satisfies "the skip list", or whether further evidence is needed (section 37.4) | Preparation |
| 3 | D05-T2 dispositioned, and any slice merged with independent CI | Authorized 2026-12-01; northstar-infrastructure #74 (`0998d42`); CI success (section 23) | **MET** | Nothing | — |
| 4 | The verifier's actual capabilities match every procedure step | T1 at `3399233` (`cli.py`) offers exactly `candidate --database PATH` and `verify --database PATH --manifest PATH [--full]`. Its stderr result line has modes `candidate`, `verify` and `verify-full`, and its exit codes are 0 to 13 (only 0 succeeds). Every T1 call in the templates uses only these, with absolute in-container paths: CV4, CV6, SL4, SL7, B2, B4, B5, R7, R12, drill 0 and drills 1 to 3. Each expected result line matches the source. T1 writes a manifest only to stdout, and the capture (CV4) saves it. Approval stays outside T1 (A4, MP) | **MET at source level** | The owner's confirmation. At runtime, plain `verify` through the read-only bind is the mandatory drill 0 checkpoint (PV-6 stays **PARTIAL**) | Preparation (determination); runtime (drill 0) |
| 5 | The new-target controls of section 7 are enforceable on the chosen host (E1 to E4) | E3 decided (Z5, Option B). E4 by NV3 to NV5: absence in the exact inventory, explicit creation, labelled identity. Also the NV7 emptiness check and the P1 pre-build guards. PV-1, PV-3, PV-4 and PV-5 accepted within their focused disposable scope (section 33.2). E2: Docker 29.8.0 (operator-reported). E1, the volume's filesystem, is not recorded | **PARTIAL** | The owner's determination whether the focused-scope evidence plus the first-use STOPs suffice. E1 is recorded at P0 | Preparation; P0 (runtime) |
| 6 | Manifest approval independently controlled (section 9; OD-4 decided) | Section 37.5 | **NOT MET** | Section 37.5 | Preparation (interpretation); D05-X (A4, MP1 to MP8) |
| 7 | Every failure and recovery route of runbook section 19 has an owner and an approved mechanism | Every row needs a new owner authorization, so the owner owns every route. Written mechanisms exist for: STOP with quarantine or a new target (sections 7, 14.1, 27.4.1), rows 3 to 7; journal handling (section 14), rows 10 and 11; restore Stage A or rebuild (sections 12, 13, 27.8), rows 2, 8, 9, 12 to 14, 16, 17, 20, 21, 23, 27 and 29; a new attempt, rows 24 to 26; a rerun of the stage or of P0, rows 1, 22 and 32; governance, rows 15 and 31. **Rows 18 and 19** (missing or invalid manifest): a documented mechanism since 2026-12-07, in runbook section 27.5.4 (MR1 to MR8). Their traceability is in the table below. **Rows 28 and 30** are D1 routes, through E1's read-only mount and the pre-serve gate | **PARTIAL**: every route now has a documented mechanism or an explicit owner escalation; none is owner-accepted | The owner's determination of criterion 7. Acceptance of MR1 to MR8 as documentation-ready (C1-3). The route 19 disposition approach (C1-2). Rows 28 and 30 confirmed as D1 routes | Preparation |
| 8 | Storage, ownership and deployment prerequisites resolved, or defined as mandatory pre-execution gates | OD-1 resolved. OD-2, OD-3 and OD-5 approved as policy, with their mechanisms (runbook sections 10.1, 11.1, 12.1) templated and accepted as documentation-ready (section 33). The OD-4 and OD-9 paths are conditional only (section 36). Each runbook section 6 (P0) item is established at runtime and is a STOP | **PARTIAL** | The owner's determination. The OD-4 and OD-9 host evidence (section 37.8) | Preparation; host preparation |
| 9 | No unapproved operational capability is assumed | Each capability the templates use is either operator-reported or gated. **Operator-reported:** the Docker CLI options (PV-1), the image tools (PV-2), the tmpfs cover (PV-4), inspection (PV-5), the single-file bind (PV-7), the alteration mechanics (PV-9). **Gated:** operator provisioning is the EI7-CF7-2 amendment, inoperative until section 20.4 is met; the Futures snapshot STOPs until its scope and `.env` handling are decided; host-directory creation needs its own authorization; encryption STOPs until a method is approved. **Unknown:** the `Export-ScheduledTask` rights, and Docker Desktop's bind of the new roots (section 37.8). Each is a first-use STOP | **PARTIAL** | The owner's determination; the decisions of section 37.7 | Preparation |
| 10 | The host-specific command sequences (OD-7) are written and reviewed | Met at documentation level for the set accepted on 2026-12-06 (section 33.2). The delta of section 37.2 is written but **not owner-reviewed** | **PARTIAL** | The owner's review of the delta (checkpoint 1) | Preparation |

**Criterion 7: traceability of routes 18 and 19** (added 2026-12-07).
- **Documented mechanism.** Written in a governing document, as a template or as an explicit manual STOP.
- **Owner accepted.** Accepted by the owner's decision.
- **Runtime verified.** Shown on PARADOX.

| Route | Mechanism and exact location | STOP | Recovery authority | Documented mechanism | Owner accepted | Runtime verified | Awaiting the owner |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 18: missing approved manifest | Runbook section 27.5.4, MR1 to MR8; a dated note under the section 19 matrix; a field in A6. An authorized MR run checks the independent A4 record (MR1) and the failure and original-placement evidence (MR2). It re-checks the MP3 directory gates (MR3), re-places the identical bytes from the accepted S1 capture only (MR4, MR5), verifies them against the A4 SHA-256 (MR6), re-checks the mount policy (MR7), and leaves the interrupted procedure to run again as a new run (MR8) | `Assert-NsApprovedManifest` before every use (MP8); T1 exit 11; `Write-NsFailure` records the step and error in the failing run | The owner's separate recovery authorization (A6; runbook section 3), with confirmation that the A4 inputs were re-read from the independent owner-controlled record. The A4 record is authoritative | **YES** (TEMPLATE — NOT EXECUTED; mock-tested) | **NO** | **NO** | Acceptance of MR1 to MR8 (C1-3); the determination of criterion 7 (C1-2) |
| 19: invalid manifest present | Runbook section 27.5.4, MR3, and its "Manual STOP and owner escalation" list. The present object is recorded (attributes; SHA-256 and size if it is a plain file), and the run STOPs. No script overwrites, moves or deletes it. Its disposition is manual and owner-only: preserve it outside the manifest directory by exact identity, or decide a new acceptance (runbook section 13). Then a **new** MR run takes route 18 | As route 18 | As route 18, plus the owner's disposition of the present object | **YES**: detection, recording and STOP are templated; the disposition is an explicit manual STOP with owner escalation, with no template | **NO** | **NO** | The route 19 disposition approach, including where a present object is preserved. `<QUARANTINE_LOCATION>` (runbook section 4) is **not selected** |

**Result:** D05-R is **not yet eligible** for executable approval. Three things are still needed:
- the disposition of criterion 2;
- a resolution of criterion 6;
- the owner's determinations on criteria 4, 5, 7, 8, 9 and 10.

### 37.4 Criterion 2: recovered historical CI evidence (2026-12-09)

*Rewritten 2026-12-09.* The version of 2026-12-07 recorded the job logs as not obtained. The owner has since downloaded both historical job-log archives, and this subsection reconciles them.
- **What it supersedes.** The "not established" items of section 22.4, to the extent stated below.
- **What it does not do.** It makes no owner determination.

**Criterion 2 requires** (runbook section 24) reconciliation, for the run that tested the merged content, of:
- the run ID;
- the tested API commit;
- all three dependency checkout SHAs;
- the Ruff and format results;
- the outcomes of `f03`, `f05`, `r03` and `r06`;
- the skip list.

**Sources and custody:**

| Item | Value |
| --- | --- |
| Reconciliation | `Northstar_D05R_Criterion2_CI_Evidence_Reconciliation.md`, prepared on 2026-12-09 from the two downloaded archives. This record states its findings; **this record did not itself open the archives** |
| Archive, run 46502587945 | `logs_125779599178.zip`; SHA-256 `52e28592e87174f7bca0a44728813d899296ba516b810932d93be2e2af1439d4` |
| Archive, run 46518108250 | `logs_125821104763.zip`; SHA-256 `4cc115378d3ced4888bce298c26c345d5101f16a8191cebf37bb8b0980146905` |
| Storage | Held by the owner outside the repositories. No permanent location is recorded, and no archive or raw log is committed |
| Run-to-archive mapping | **Source.** The read-only GitHub REST investigation of 2026-12-09: unauthenticated requests for the runs, jobs, check runs and branch activity. **Consistency.** It agrees with each archive's `test/system.txt` ref: `refs/pull/50/merge` for 46502587945, and `refs/heads/develop` for 46518108250. **Limit.** The archives do not themselves embed the run IDs |
| Runs | Both: `Northstar-Dhruba/northstar-api`, workflow `.github/workflows/python-ci.yml`, job `test`, attempt 1, 2026-11-30 UTC, conclusion **success**. **Run 46502587945 / job 142144263126:** PR #50 validation, workflow head `3b4b202`. **Run 46518108250 / job 142199132080:** post-merge `push` to `develop`, head `3399233`. Run 46518108250 tested the merged content |

**Directly verified** (from the job logs, per the reconciliation; line numbers are those of each archive's `0_test.txt`):

| Item | Run 46502587945 | Run 46518108250 | Log lines (46502587945 / 46518108250) |
| --- | --- | --- | --- |
| API commit actually checked out | `cb3c244e9387aa6503892d193604e43b28abd4b3` (the PR test merge) | `3399233ec467c6064a000aaf13621bc171b4d0b6` (merged `develop`) | 129–130 / 116–117 |
| northstar-core checkout | `29bd34ac97810e6b471ed6c2ba4618ebaa57d9c6` | Same | 205–206 / 192–193 |
| northstar-application checkout | `1d17499d0fdf7b70207a7786bc71f6dbac452858` | Same | 281–282 / 268–269 |
| northstar-infrastructure checkout | `e9b8f2863659f8583d7b539d22f7188ff77662b2` | Same | 357–358 / 344–345 |
| Runner | Ubuntu 26.04.1 LTS; image `ubuntu-26.04`, version 20261122.9.1 | Same | 11–20 / 11–20 |
| Python; pytest | 3.13.18; 9.1.1 | Same | Not given by the reconciliation |
| Ruff check; Ruff format | PASS ("All checks passed!"); PASS ("97 files already formatted") | Same | 554–567 / 541–554 |
| Pytest summary (`uv run pytest`) | 1,506 passed, 140 skipped, 131.57 s; no failure or error reported | 1,506 passed, 140 skipped, 134.32 s; no failure or error reported | 651 / 638 |
| Verifier module, `tests/test_ei7e_d05_t1_sealed_db_verifier.py` | 93 passed, 0 skipped | Same | 586–587 / 573–574 |

**Notes on the checkout SHAs:**
- **Source of each SHA.** Each is the output of `git log -1 --format=%H` immediately after its checkout. None is a workflow head SHA.
- **Tree equality.** The logs prove the two different API SHAs, not tree equality. That `cb3c244` and `3399233` share tree `dfe5613` comes from the source review of section 22.2.

**Reconciliation checks by this record (2026-12-09):**
- **The full SHAs resolve.** All four SHAs exist as commits: in the local repositories, and for `cb3c244` through the GitHub API.
- **Dependencies match the branch state.** The three dependency SHAs equal the `develop` heads during both runs, according to the repositories' branch activity. Nothing was pushed to those branches between 2026-11-30 20:07 and 21:37 UTC.
- **The totals reconcile.** Each run's 1,506 + 140 = 1,646 equals the collected total of runbook section 22. The six file-level skip counts below sum to 140. The owner-supplied figures of section 22.4 (131.57 s) belong to run 46502587945.
- **The module count matches.** A collection-only listing of the verifier module at `3399233` (unchanged on `develop`) gives 93 items. This is a source fact, not CI evidence.

**Corroborated: the named verifier cases:**

| Case | Conclusion | Basis | Limitation |
| --- | --- | --- | --- |
| `f03`, `f05`, `r06` | **PASS — MODULE-LEVEL CORROBORATION** | Each is collected once, unparametrized, in the verifier module at `3399233`. In both runs that module shows 93 passed and **0 skipped**, so none of their runtime skip conditions applied | The historical default output prints no test names, so no individually named result exists |
| `r03` | **PASS — MODULE-LEVEL CORROBORATION** | As above | As above. **The internal accepted branch (replacement detected, or prevented) is not established** |

**File-level skip inventory** (directly verified; identical in both runs):

| Test file | Skips per run |
| --- | --- |
| `tests/test_ei7g_operator_target_safety.py` | 1 |
| `tests/test_fg93_reviewed_candle_acceptance.py` | 3 |
| `tests/test_india8e_indian_deployment.py` | 1 |
| `tests/test_india_windows_docker_acceptance.py` | 14 |
| `tests/test_india_windows_operations_scheduler.py` | 120 |
| `tests/test_operations_lock.py` | 1 |
| **Total** | **140** |

This file-level distribution is consistent with the static skip analysis of runbook section 22. That consistency is not an identification of the skipped tests.

**Not established:**
- **The skipped tests.** The identity and reason of each of the 140 skipped tests. Default `uv run pytest` output gives only per-file `s` progress, with no `-rs` reasons or verbose names.
- **The `r03` branch.** Which internal accepted branch `r03` took.
- **No substitute.** A later execution of those tests would be new evidence, with its own provenance, and not historical CI evidence. None is used here.

**Status: PARTIAL — owner determination pending.**
- **The logs are recovered.** The historical logs are no longer the obstacle. Directly verified: the run ID, the tested API commit, the three dependency checkout SHAs, the Ruff and format results, and the pytest summaries. `f03`, `f05`, `r03` and `r06` are PASS by module-level corroboration.
- **The owner decides.** Criterion 2 names "the skip list". Whether the recovered file-level inventory satisfies it is the owner's determination (section 37.7, C1-2). So is the alternative: whether further evidence is needed, and with what provenance.
- **Nothing weakened.** This record neither weakens the criterion nor marks it MET. No provenance exception is proposed, and EI7H-D02 does not apply (section 20.9).

### 37.5 Criterion 6: the A4 and S1 sequencing issue

**The requirement.** "Manifest approval is independently controlled (section 9; OD-4 decided)." Its 2026-12-06 status note reads "Not met: the manifest path, the anchor location and an A4 record do not exist yet".

**The issue.** The governing order is:
1. D05-R approved as executable;
2. D05-X authorized (A1);
3. P0, P1 and S1;
4. the owner's A4;
5. MP1 to MP8.

An A4 record and its digests can exist only after an authorized S1. S1 needs D05-X, and D05-X needs D05-R approved. Read as "an A4 record exists", criterion 6 can therefore never be met before the approval it gates. This is a circular dependency of the same kind as the D05-10 and D1 conflict that section 27 resolved by staging.

**What exists on 2026-12-07:**
- the OD-4 policy (section 34.2);
- the conditionally selected manifest directory and the A4 anchor model (section 36.2, decisions 1 and 4);
- the gates of runbook section 27.5.3, as amended here:
  - `Assert-NsA4Inputs` requires six owner-record inputs, including the record location, the approval identity and the file name;
  - `Assert-NsApprovedManifest` checks every use;
  - MP1 to MP8 are mandatory.

**Assessment: NOT MET.** The directory is not operationally verified, the custody of the independent A4 record is not decided, and the owner has approved no interpretation.

**PROPOSED staged resolution (PROPOSED — NOT APPROVED):**

| Stage | When | Met when |
| --- | --- | --- |
| **6A: the control is defined** | Checkpoint 1 (D05-R executable approval) | All of these are owner-approved: the OD-4 policy (done); the manifest directory; the custody and reference form of the independent A4 record; and, as documentation-ready, the A4 inputs and the MP1 to MP8 checks |
| **6B: the control is in effect** | D05-X, before SL1 | An authorized S1 has captured the candidate. The owner separately accepted its exact bytes and digests in the independent record (A4). MP1 to MP8 passed with those inputs |

**What the staging preserves:**
- the actual A4 exists only after an authorized S1;
- the owner's acceptance of the exact candidate bytes and digests stays separate;
- MP1 to MP8 stay mandatory;
- a missing approval is a STOP;
- nothing is sealed before 6B.

**Proposed approval wording** (for the owner's use only):

> "Runbook section 24, criterion 6, is met for D05-R executable approval when the manifest control is decided and its gates are approved. That means: the OD-4 policy; the approved manifest directory; the custody of the independent A4 record; and the A4-input and MP1 to MP8 checks of runbook section 27.5.3. The A4 record and its digests are created only during D05-X, after an authorized S1 and the owner's separate acceptance of the exact candidate bytes. MP1 to MP8 then remain mandatory, a missing approval is a STOP, and no sealing step may run before they pass."

### 37.6 Gaps resolved at documentation level

| Gap | Status after this slice | Remaining |
| --- | --- | --- |
| G1 Manifest file identity | **Resolved at documentation level.** The file name is an A4 input. MP3 and every use require the A4-named file directly in the OD-4 directory. No name or digest is invented | A naming convention (optional); the name itself, in A4 |
| G2 Reparse-safe isolation | **Resolved at documentation level**, and mock-tested | Host verification of the final paths. Not covered: hard links to the manifest file (its SHA-256 is checked before every use), and reparse points deep inside Futures trees, which Equity never reads |
| G3 Restricted ACLs | **Resolved at documentation level** (exact entry sets; the intermediate folder; the HP template) | The owner's entry sets; the HP run under authorization |
| G4 Futures isolation | **Not resolved: a host fact.** A1 can record it, and every run now STOPs unless the Futures paths exist and are reparse-free | The authoritative confirmation (section 37.8) |
| G5 Independent A4 anchor | **Resolved at documentation level** (inputs and fields) | The custody decision; the actual A4 |
| G6 OD-9 archive | **Template written** (AR1 to AR11) | The owner's choices; host verification |
| G7 Other governance | Unchanged | Consolidated in section 37.7 |
| G8 Runtime gates | **Preserved:** drill 0; SL6 to SL8; the E1 write refusal under D1 and V1 | Runtime only |

### 37.7 Consolidated owner decision package (PROPOSED — none made)

**Checkpoint 1: the D05-R executable review.**

| # | Decision | Notes |
| --- | --- | --- |
| C1-1 | Criterion 6 | Section 37.5, proposed wording |
| C1-2 | The criteria determinations | Section 37.3: 4, 5, 7, 8, 9 and 10. For criterion 2, whether the recovered file-level skip inventory satisfies "the skip list", or whether further evidence is needed, and with what provenance (section 37.4). For criterion 7, the route 19 disposition approach, including where an invalid manifest object is preserved (`<QUARANTINE_LOCATION>` is not selected) |
| C1-3 | The template delta of section 37.2 | Accept as documentation-ready, or with changes |
| C1-4 | The approved ACL entry sets | For the evidence root, the manifest directory, the intermediate directory and the archive staging folder, each as `Get-NsAclLines` lines. The owner and the principals come from PARADOX; none is assumed. For reference only: the backup root's pattern (section 28.2) is the only one with Docker bind evidence (the UID access test) |
| C1-5 | Custody of the independent A4 record | Where it is kept, and how it is protected from PARADOX's normal manifest placement; the reference form; the approval identity form; whether a local anchor copy is used, and its path and protection (never authoritative) |
| C1-6 | The manifest file-name convention | Optional; otherwise fixed per A4 |
| C1-7 | The Futures snapshot scope and `.env` handling | Section 32.8, items 6 and 7, including whether a confirmed CME scheduled task is in scope |
| C1-8 | The volume naming policy | Section 32.8, item 3 (`run-id` proposed) |
| C1-9 | The OD-9 archive approach | The client-side encryption method; recovery-key custody; the archive identity and versioning convention; the retention mechanism over the period of section 34.3; the transfer method; the restoration approach and frequency (default: every archive); the archive staging folder |
| C1-10 | The scope of one bounded PARADOX host-preparation phase | Proposed contents: the read-only confirmation of the Futures deployment and evidence paths, the source workspace and the Futures scheduled tasks; the H2-P2 S2 image check; HP1 to HP8; disposable bind tests at the new roots; a read-only BitLocker status record; the OneDrive folder; and an archive round trip with synthetic, non-Equity content |

**Checkpoint 2: the D05-X authorization.**

| # | Decision |
| --- | --- |
| C2-1 | Acceptance of the verified host-preparation evidence (the HP8 run, the confirmations, the bind tests, BitLocker as observed, the archive readiness record) |
| C2-2 | A1: the approval, the executor, the execution window, the served volume name and the image identity |
| C2-3 | The H2-P2 S2 source-image evidence (runbook section 27.11, item 10) |
| C2-4 | The same-device backup limitation (section 31.3, item 8) and the drill scope (drill 4, section 31.3, item 6) |
| C2-5 | Any remaining mandatory D05-X decision: the EI7-CF7-2 conditions (section 20.4); `/tmp` (section 32.8, item 8), unless already confirmed; D05-X's own authorization |

**During D05-X.**

| # | Decision |
| --- | --- |
| D-1 | Acceptance of the S1 candidate's exact bytes (the CV5 SHA-256) |
| D-2 | The independent A4 approval: the manifest and database digests, the file name, the record location and reference, the approval identity |
| D-3 | The drill approvals (A6, per drill) and the acceptance of D05-09 to D05-11 and D05-10 Stage A |
| D-4 | The final D05-X acceptance |

**Later, D1 and V1.**

| # | Decision |
| --- | --- |
| L-1 | OD-6 (restart policy) and the serving requirements, including the pre-serve gate |
| L-2 | The runtime write-denial evidence for the sealed volume (runbook section 10.1, prerequisite 3: E1 against the sealed volume), D05-10 Stage B, and V1 |

### 37.8 Remaining host and runtime verifications

**Host preparation, under the checkpoint 1 authorization:**
- **Futures and workspace locations.** The authoritative Futures deployment and evidence locations and the source workspace, including the status of any staging folder and any CME scheduled task.
- **The three new folders.** HP1 to HP8, with the actual ACL output.
- **Ancestors of the existing roots.** The reparse check on every ancestor of the existing roots. Whether any component of the backup root's path, `C:\Local Disk(E)\…`, is a reparse point is **UNKNOWN**. If one is, every run STOPs at H-0 until the owner decides.
- **Docker Desktop bind behaviour** at the new roots, under their approved ACL: the writable capture bind under the evidence root (CV4) and the single-file read-only bind of the manifest. This is **UNKNOWN**. A CV4 failure would quarantine the served volume (CV9).
- **`subst.exe` and the drive-type query** of `Assert-NsLocalDrive`, at first use.
- **BitLocker:** **UNKNOWN**, to be recorded as observed.
- **OneDrive:** the capacity estimate; encryption and key custody; versioning; retention; transfer; restoration from the cloud copy; the access state.

**First-use prerequisites, unchanged (section 32.8):** the Docker 29.8.0 field formats; GID 999; T1 and G2 under a read-only root; `/tmp`; the `Export-ScheduledTask` rights; a console session; no helper timeout.

**Runtime gates, unchanged:**
- the positive plain `verify` of drill 0 (PV-6);
- SL6 to SL8;
- the E1 write refusal under D1 and V1.

### 37.9 Validation of this slice

**Method.** As in section 32.3:
- **Composition.** Each scenario ran in a fresh `powershell.exe` (Windows PowerShell 5.1.26100.9711), composed of units **extracted from the runbook text**.
- **Mocks.** `docker` and `Export-ScheduledTask` were mocked, and a dummy `docker.cmd` was placed on `PATH`. OneDrive was emulated by local folders and a junction. Encryption was emulated by a ZIP mock replacing the stubs.
- **Fixtures.** All synthetic, in a scratch folder, and removed afterwards.
- **Reparse fixtures.** Junctions were made with `mklink /J`. The engineering machine cannot create a symbolic link without administrator rights, so the symbolic-link cases use Windows' built-in `C:\Users\All Users` (a `<SYMLINKD>`), by metadata read only.
- **Unreadable fixtures.** Unreadable metadata used a scratch folder with a deny entry. An unreadable security descriptor used `C:\System Volume Information`, by a read attempt only.

**Result: 90 cases, 90 passed.** The first 75 were run before the route 18 and 19 correction and again after it; the last run passed all 90.

| Area | Cases | Demonstrated |
| --- | --- | --- |
| Parsing | 1 | All 19 PowerShell blocks of the runbook parse |
| Plain protected folders | 5 | The gates pass. `Start-NsRun` and post-run end COMPLETE. MP1 to MP8 place the manifest read-only. HP1 to HP8 create the three folders with exactly the approved entry sets. `Start-NsRun` accepts the closed host-preparation run |
| Junction at a root or ancestor | 8 | STOP for the evidence root, an evidence-root ancestor, the intermediate manifest folder, a bind source, the Futures evidence path, a folder inside the evidence root, a `New-NsOwnedFolder` root and an HP ancestor. Nothing created; no Docker call where the gate precedes it |
| Symbolic link at a root or ancestor | 3 | STOP, including in preparation form and for the source workspace |
| Missing or unreadable metadata | 5 | STOP at operational gates. The preparation form returns the first missing component, but treats unreadable metadata as a STOP, never as missing |
| Intermediate-folder mismatch | 2 | An extra principal STOPs MP3. An approved set giving Users write STOPs HP2 before any creation |
| Unapproved principal | 5 | An extra principal (evidence root, manifest folder), a different owner and a broad principal STOP. The existing broad-principal refusal is kept |
| Unfilled placeholders | 10 | STOP before any Docker call: H-0, MP, drill 0, HP (the real `C:\` targets untouched), both archive phases, the new A4 inputs, the OD-4 directory, a file name other than A4's |
| OneDrive boundary | 3 | The archive destination check does not apply the local reparse gate, which refuses the same path. A OneDrive root containing an Equity root STOPs |
| OD-9 archive | 14 | Phase A and phase B complete, with the closed run byte-unchanged and the record free of the OneDrive root path. STOP for: an open run; a reused identity; an existing destination archive (not overwritten); encryption that changes the run; the unreplaced stub; insufficient capacity; a reparse point in the run; a download differing from the ciphertext; a restoration losing a file; a second record |
| Preserved behaviour | 19 | Session rules; evidence never overwritten; A4 refusals (lower-case, identical, changed during a run); mount-policy refusals and a passing bind; an open run refused; FS1 scope; a second MP refused; a manifest database-hash mismatch; folder reuse refused. **Code identity:** 34 of the 41 baseline library functions are byte-identical, the 7 changed and the 8 added are exactly the intended ones, every other tagged procedure script and all 4 untagged fragments are unchanged |
| Manifest recovery, routes 18 and 19 | 15 | **Route 18:** a missing approved manifest STOPs drill 0 before any helper, and the failure is recorded in a closed run. An authorized MR run re-places the identical bytes, read-only and verified against A4. A later new run passes the manifest gate again. **Route 19:** a SHA-256 mismatch STOPs drill 0. MR records the present file and STOPs; the file is unchanged. **Refusals:** no recovery authorization, a missing independent A4 record, or no confirmation of it STOP before any run, file or Docker call. A4 inputs differing from the original placement STOP. An S1 capture differing from A4 STOPs, with nothing regenerated or placed. The script as written STOPs. (Includes 5 setup steps) |

**Limits:**
- **The 68-scenario baseline was not rerun.** Its harness (section 32.3) was removed after that slice. The code-identity checks and the preserved-behaviour cases above stand in for it. The 68 scenarios themselves are not re-demonstrated.
- **Not tested:** real Docker; PARADOX; Docker Desktop bind behaviour; the OneDrive client and cloud; any real encryption method; PARADOX access control.

### 37.10 Status

| Item | Status |
| --- | --- |
| EI7E-D05 | **NOT SATISFIED** |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION**. Not yet eligible for executable approval (section 37.3) |
| Runbook section 24 | Criteria 1 and 3 **MET**; 4 **MET at source level**; 2, 5, 7, 8, 9 and 10 **PARTIAL**; 6 **NOT MET** (staged resolution **PROPOSED**). None owner-determined |
| Criterion 2 evidence (2026-12-09) | Historical CI logs **recovered** and reconciled (section 37.4). **PARTIAL**: the owner's determination of skip-list sufficiency is pending. Not MET |
| D05-R-P1 template delta | **TEMPLATE — NOT EXECUTED**; mock-tested (90 of 90); **not owner-reviewed**; **not host-verified** |
| Failure routes 18 and 19 | **DOCUMENTED MECHANISM** (runbook section 27.5.4); **not owner-accepted**; **not runtime-verified**. The route 19 disposition is a manual STOP with owner escalation |
| OD-4 | **POLICY APPROVED; CONDITIONAL PATH SELECTED; OPERATIONAL VERIFICATION PENDING**; unchanged |
| OD-9 | **POLICY APPROVED; CONDITIONAL LOCAL AND OFF-HOST PATHS SELECTED; OPERATIONAL VERIFICATION PENDING**; unchanged |
| OD-7 | **CLOSED WITH DOCUMENTED LIMITATIONS — 2026-12-06** (section 33.4); not reopened |
| PV-6 | **PARTIAL**; unchanged |
| Host-preparation phase | **NOT AUTHORIZED** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; none may be created under this record |

## 38. D05-R owner criteria determinations (2026-12-09)

This section records the owner's determinations of 2026-12-09 on runbook section 24, criteria 2 and 4 to 10.
- **What they are.** Criterion-level determinations only. They are **not** D05-R's executable approval, which stays **PENDING**.
- **What they do not authorize:** PARADOX host preparation, any recovery execution, D05-X, the D1 activation or V1.
- **Earlier sections are not rewritten.** Sections 22 and 33 to 37 stand. Where the criterion statuses of sections 37.3 and 37.10, or the "not owner-accepted" status of routes 18 and 19 (section 37.3; runbook section 19), differ from this section, this section supersedes them.
- **Section 37.7, checkpoint 1.** These determinations decide items C1-1 (criterion 6), C1-2 (the criteria determinations) and C1-3 (the template delta). Items C1-4 to C1-10 stay **open**.
- **No governance identifier is added.**

### 38.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | D05-R owner criteria determinations, documentation only, 2026-12-09 |
| Source | The owner's consolidated determination instruction of 2026-12-09 |
| Inputs considered | Section 37, including the criterion 2 evidence of section 37.4. The read-only engineering reviews of 2026-12-09 on criteria 4 and 5, and on criteria 7 to 10 (engineering session; not stored in a repository) |
| Repository state read | northstar-docs `caeef17` (`develop`, including section 37.4 as northstar-docs #97) |

### 38.2 Determinations

**Columns:**
- **Owner determination:** the owner's decision.
- **Documentation or design acceptance:** what is accepted, and at what level.
- **Remaining preparation:** what is still needed before executable approval or execution.
- **Mandatory runtime evidence:** what only authorized execution on PARADOX can show.

| Criterion | Owner determination | Documentation or design acceptance | Remaining preparation | Mandatory runtime evidence |
| --- | --- | --- | --- | --- |
| 1. T1 merged and re-confirmed | **No new determination.** The existing assessment stands: MET (sections 22.5 and 37.3) | — | — | — |
| 2. T1 Linux CI reconciled | **OWNER APPROVED WITH DOCUMENTED LIMITATION** | The recovered historical Linux CI evidence of section 37.4, **including the file-level inventory of 140 skips**, is accepted as sufficient **for this criterion 2 review** | None for criterion 2 | None. The limitation stays recorded |
| 3. D05-T2 dispositioned | **No new determination.** The existing assessment stands: MET (sections 23 and 37.3) | — | — | — |
| 4. Verifier capabilities match every step | **OWNER APPROVED** | The T1 capability-to-implementation mapping is accepted for D05-R documentation review | The H2-P2 S2 image and source check: the T1 revision in image `sha256:9328a76a…7246a25` (runbook section 27.11, item 10; P0 E13 to E15; CV3 STOPs without it) | T1 and G2 under the hardened helper profile (read-only root, no `/tmp`; section 32.8). **Drill 0:** a positive plain `verify` of a pristine copy through the read-only bind, mandatory (PV-6 stays **PARTIAL**). **No host-runtime verification has passed** |
| 5. New-target controls enforceable (E1 to E4) | **OWNER APPROVED STAGED INTERPRETATION** | The documented enforcement design is accepted: E1 and E10 recorded at P0; E2 by the H-1 and H-2 gate; E3 decided (Z5 Option B); E4 by NV1 to NV8 and PB5 to PB8 | — | Actual E1 to E4 verification at the P0 and P1 checkpoints. **Any unresolved or failed mandatory prerequisite is a STOP.** Runbook section 10.1's sealed-volume write refusal stays a separate requirement |
| 6. Manifest approval independently controlled | **OWNER APPROVED STAGED INTERPRETATION** (section 37.5's staging) | **At D05-R:** the independent A4 custody arrangement, the manifest location, the approval-record controls (A4 inputs and fields) and the MP1 to MP8 gates must be **defined and reviewed** | **Pending verification.** The independent A4 custody arrangement is **not yet decided** (C1-5). The manifest location is **conditionally selected, not operationally verified** (section 36). **Criterion 6 is therefore not met yet** | **During authorized D05-X:** S1 generates the candidate. The owner separately approves the exact candidate bytes and the manifest and database SHA-256 values. A4 exists before any manifest placement or use. No approval may be self-generated or bypassed |
| 7. Failure and recovery routes have an owner and mechanism | **OWNER APPROVED AT DOCUMENTATION LEVEL** | Runbook section 19's mechanisms are accepted, including MR1 to MR8 for routes 18 and 19 (runbook section 27.5.4). **The serving-time portions of routes 11, 28, 29 (S5) and 30 remain D1 obligations** | Disposing of an invalid manifest (route 19) needs a separate, case-specific owner authorization | Every D05-X sealing, mount and failure gate stays mandatory. **No recovery execution is authorized** |
| 8. Storage, ownership and deployment prerequisites | **OWNER APPROVED STAGED MANDATORY-GATE APPROACH** | Unresolved host prerequisites are mandatory pre-execution STOP gates. Section 38.3 maps P0 items E9, E16 and E17 | The P0 record of E1 to E19 (A1), with section 38.3 applied | Each gate in its own stage; see section 38.3 |
| 9. No unapproved capability assumed | **OWNER APPROVED AT DESIGN LEVEL** | The documented fail-closed treatment of unapproved capabilities is accepted | Pending capabilities stay blocked until authorized and verified: encryption, ACL entry sets, the Futures snapshot, the A4 inputs, Docker first-use formats, the archive and the others in section 37.3 | **Documentation and mock tests are not operational evidence** |
| 10. Host-specific command sequences written and reviewed | **OWNER APPROVED DOCUMENTATION READINESS**, subject to the wording correction of section 38.4 | Accepted as **documentation-ready only**, in addition to the set accepted on 2026-12-06 (section 33.2): the reparse and exact-ACL checks; HP1 to HP8; AR1 to AR11; the A1 and A4 template updates; the `Assert-NsManifestDirectory` extraction; MR1 to MR8 | — | **None executed on PARADOX** |

**Recorded limitations:**
- **Criterion 2.** These stay **UNKNOWN**: the identity and reason of each of the 140 skips, and `r03`'s internal branch. Both runs succeeded and tested the checkout SHAs of section 37.4, with 1,506 passed and 140 skipped each. All 93 T1 verifier-module tests passed. `f03`, `f05`, `r03` and `r06` pass by module-level corroboration only.
- **Criterion 10.** 90 of 90 focused mock cases passed, and all 19 PowerShell blocks parsed. **The historical 68-case harness was not fully rerun.**

### 38.3 Criterion 8: stage applicability of P0 items E9, E16 and E17

**The conflict.** Runbook section 6 requires every P0 item to be "established and recorded on the actual deployment host". It also says that "any unresolved item is a STOP". E9, E16 and E17, however, concern the **serving** E1 process, which D05-X never starts (runbook sections 3 and 25). Read literally, a D05-X P0 could therefore never pass them.

**The reconciliation.** It rests on existing governance and adds no authorization:
- **The carry-over.** Section 33.4 already carries the runtime write refusal, runbook section 10.1 prerequisite 3 (the substance of E9), to SL6 to SL8 and to D1 and V1, as a mandatory, STOP-gated obligation.
- **OD-6.** It already assigns E1's restart policy to D1 (runbook section 15).
- **D05-X without D1.** Section 20.4 and runbook section 25 let D05-X proceed without D1.

The owner's determination applies these, item by item, to D05-X's P0. It is recorded as a dated clarification in runbook section 6.

| Item | What a D05-X P0 records | Not satisfied by that record | STOP |
| --- | --- | --- | --- |
| E9 | That E1's serving write refusal is **not established**, carried to SL6 to SL8 (D05-X) and to the D1 and V1 runtime write-refusal evidence | E9 itself: it stays **unresolved for serving** | A missing record STOPs P0. A failed SL6 to SL8 is a STOP. No serving until the D1 and V1 evidence exists |
| E16 | The **expected** serving-process identity (command and user), from the approved configuration (F21) | The actual identity, validated before serving (runbook section 16; D1) | A missing record STOPs P0. A mismatch before serving is a STOP |
| E17 | That E1's **actual** restart behaviour is **not established**, and is verified under D1 through OD-6. D05-X's own helpers run with `--restart no`, which H-2 checks | E17 itself: it stays **unresolved for serving** | A missing record STOPs P0. No serving until D1 has verified it |

**Limits:**
- **No general bypass.** Every other P0 item must still be established on the host, and any unresolved item stays a STOP.
- **Not satisfied.** E9 and E17 are **not** marked satisfied.
- **Unchanged:** runbook section 10.1 prerequisite 3, SL6 to SL8 and OD-6.

### 38.4 Runbook corrections made with this record

| Correction | Where | Change |
| --- | --- | --- |
| A: the run-state wording | Runbook section 27.5.4 ("What is recorded"); the MR6 and MP6 STOP cells | **Before:** "Post-run then closes the run as FAILED"; "post-run records FAILED"; "post-run records the run FAILED". **After:** failure evidence and the FAILED procedure outcome are kept apart from the run's state. Post-run writes `completed False`, then `outcome RECOVERED` (the run is **closed**) or `outcome INCOMPLETE` (the run stays **open**, and every new run is refused until recovery ends `RECOVERED`). MR2 still accepts only a closed failure run. **Wording only:** no PowerShell changed, and behaviour is unchanged |
| B: the P0 clarification | Runbook section 6, after the P0 table | The stage applicability of E9, E16 and E17, as in section 38.3. The table and its STOP rule are unchanged |

### 38.5 Remaining runbook section 24 blockers to executable approval

- **Criterion 6 (preparation controls).** Its Stage 6A needs the **independent A4 custody arrangement decided** (C1-5) and the preparation controls **verified**. Until then, criterion 6 is **not met**.
- **D05-R's executable approval itself.** This is a separate owner decision. It is **PENDING**.

**Checkpoint 1 decisions still open (section 37.7):**
- C1-4: the ACL entry sets;
- C1-5: A4 custody, which also gates criterion 6;
- C1-6: the manifest file-name convention (optional);
- C1-7: the Futures snapshot scope and `.env` handling;
- C1-8: the volume naming policy;
- C1-9: the OD-9 archive approach;
- C1-10: the host-preparation scope.

All other criteria now have owner determinations. Their runtime evidence stays mandatory at the stages shown in section 38.2.

### 38.6 Status

| Item | Status |
| --- | --- |
| Criteria 1 and 3 | **MET**; no new determination |
| Criterion 2 | **OWNER APPROVED WITH DOCUMENTED LIMITATION — 2026-12-09** |
| Criterion 4 | **OWNER APPROVED — 2026-12-09**; runtime items mandatory |
| Criterion 5 | **OWNER APPROVED STAGED INTERPRETATION — 2026-12-09**; E1 to E4 verified at P0 and P1, STOP-gated |
| Criterion 6 | **STAGED INTERPRETATION OWNER APPROVED — 2026-12-09**; preparation controls **PENDING VERIFICATION**; **not met** |
| Criterion 7 | **OWNER APPROVED AT DOCUMENTATION LEVEL — 2026-12-09**; serving-time routes are D1 obligations |
| Criterion 8 | **OWNER APPROVED STAGED MANDATORY-GATE APPROACH — 2026-12-09**; E9, E16 and E17 as in section 38.3 |
| Criterion 9 | **OWNER APPROVED AT DESIGN LEVEL — 2026-12-09** |
| Criterion 10 | **OWNER APPROVED DOCUMENTATION READINESS — 2026-12-09** |
| D05-R | **DRAFTED**; **NOT AUTHORIZED FOR EXECUTION**; executable approval **PENDING** |
| PARADOX host preparation | **NOT AUTHORIZED** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| OD-7 | **CLOSED WITH DOCUMENTED LIMITATIONS**; unchanged |
| OD-4; OD-9 | Conditional paths approved; **operational verification pending**; unchanged |
| PV-6 | **PARTIAL**; unchanged |
| EI7E-D05 | **NOT SATISFIED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; no real PARADOX runtime acceptance exists |

## 39. C1-5 A4 custody model revision for PARADOX operations (2026-12-12)

This section records the owner's revision, on 2026-12-12, of the custody model for the independent A4 approval record (section 37.7, item C1-5).
- **What is superseded.** Only the earlier custody **location**: the proposal, and the owner's approval of it, that the authoritative A4 record would reside on the development machine (section 39.2).
- **What is preserved.** The independent-approval **security requirement**: section 34.2, elements 4 to 6; section 36.2, decision 4; and the staged criterion 6 interpretation of section 38.2.
- **Provenance of the superseded decision.** That proposal and approval were made in the owner's engineering session. **No merged document records them**: section 38.5 still lists C1-5 as open. This section supersedes them as the owner's instruction of 2026-12-12 describes them, and records them here for the first time only so that they can be superseded.
- **C1-5 is not closed.** The owner has decided the model's principles (section 39.3). Every concrete location, access model and procedure stays **PENDING** (section 39.7).
- **Nothing else is decided, authorized or done.** No PARADOX operation, directory, ACL, OneDrive configuration or transfer, hash or approval record is made or implied. No template is changed.
- **Earlier sections are not rewritten.** Sections 34 to 38 stand.
- **No governance identifier is added.**

### 39.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | C1-5 A4 custody model revision, documentation only, 2026-12-12 |
| Source | The owner's C1-5 A4 custody model revision instruction of 2026-12-12 |
| Repository state read | northstar-docs `7abeb8d` (`develop`, including section 38 as northstar-docs #98) |

### 39.2 Owner decision (2026-12-12): what is superseded and what is preserved

| # | Item | Before | From 2026-12-12 | Status |
| --- | --- | --- | --- | --- |
| 1 | **Custody location** of the authoritative A4 record | Proposed, and approved by the owner, as the development machine (not recorded in a merged document; see above) | **No longer required to reside on the development machine.** Northstar operational preparation and deployment are managed on **PARADOX**, the operational machine. The authoritative record is **owner-controlled and independently protected off-host** (section 39.3, principle 3). Its exact location is **PENDING** (section 39.7) | **SUPERSEDED — 2026-12-12** |
| 2 | **Independent-approval security requirement** (section 34.2, elements 4 to 6; section 36.2, decision 4) | The authoritative A4 values originate from a separately owner-controlled approval record, protected independently of PARADOX's normal manifest-placement process. A local `a4-anchor` copy is never the source of truth | **Unchanged and preserved**, and made explicit by the principles of section 39.3 | **PRESERVED** |
| 3 | **Criterion 6 staged interpretation** (section 38.2) | Owner approved 2026-12-09 | Unchanged | **APPROVED**; preparation controls **NOT YET SATISFIED** (section 39.8) |

### 39.3 Approved principles (2026-12-12)

All eight are **APPROVED — 2026-12-12** as principles. None is host-implemented or verified.

| # | Principle |
| --- | --- |
| 1 | **PARADOX is the operational machine.** |
| 2 | **Runtime copy only.** PARADOX may hold a protected local A4 runtime copy. That copy is **not** the independent authoritative approval record (as section 36.2, decision 4) |
| 3 | **Off-host authority.** The authoritative A4 approval is **owner-controlled** and **independently protected off-host** |
| 4 | **Scripts cannot write the authority.** Deployment scripts must not be able to create, approve, overwrite or replace the authoritative A4 record |
| 5 | **Separate owner approval.** The owner separately approves the exact S1 candidate and its manifest and database SHA-256 values (section 37.7, items D-1 and D-2) |
| 6 | **Verified on every use.** Every authorized manifest use verifies the approved values against the independent A4 authority, through a **defined and reviewed** retrieval and verification mechanism |
| 7 | **Fail closed.** If independent approval cannot be verified, the operation **STOPs** |
| 8 | **No development-machine dependency.** Operational workflows must not depend on the development machine being available |

### 39.4 Owner management versus independent custody

- **Managing is permitted.** The owner may manage the approval workflow from PARADOX.
- **Reaching off-host storage from PARADOX is not, by itself, independent custody.**
- **No uncontrolled write authority on PARADOX.** The ordinary PARADOX deployment account, the deployment scripts and any automatic synchronization process must not have uncontrolled modification authority over the authoritative A4 record.
- **To be selected and verified.** An independent off-host access and protection model must be **selected and verified before C1-5 closes**. None is selected by this record.

### 39.5 OneDrive and the existing development-machine folder

**OneDrive: no implicit A4 authorization.**
- **Scope of the existing approval.** The OD-9 OneDrive approval covers **encrypted A1 to A7 evidence archives only** (sections 35.2 and 35.5), with its conditions of section 35.4 unmet. It does **not** extend to custody of the authoritative A4 record.
- **Not assumed.** The existing personal OneDrive sync folder on PARADOX is **not** assumed to satisfy section 39.3, principles 3 and 4, or section 39.4. It is synchronized automatically on PARADOX (section 35.3), which section 39.4 says does not by itself establish independence.
- **A separate decision.** Any use of OneDrive, or any other service, for the authoritative A4 record needs its own owner decision and verification.

**The development-machine folder.**

| Item | Value |
| --- | --- |
| Folder | `Northstar-Owner-Records\A4-Approvals`, under the owner's user profile on the development machine. As in section 36.2, decision 3, the profile path is not recorded |
| Local ACL checks | Satisfactory (**OWNER-REPORTED**; this record did not verify them) |
| Role under this decision | **Not** the authoritative operational A4 location |
| Migration or deletion | **None authorized.** The folder is left as it is |
| Further development-machine setup | **Not** a Northstar operational prerequisite (section 39.3, principle 8) |

### 39.6 Observations against the current templates (not decisions)

No template is changed by this record.
1. **Values are copied, not retrieved.** The executor copies the A4 inputs into the settings block from the owner-signed record (runbook sections 27.2 and 27.5.3). `Assert-NsA4Inputs` checks their form and that they do not change during a run. `Assert-NsApprovedManifest` compares the manifest with those settings values. **No template retrieves or verifies the values against the independent authority itself.** MR1's `$A4RecordConfirmation` is a recorded confirmation, not a verification mechanism. Principle 6's mechanism is therefore **PENDING** (section 39.7, item 7). Whether it is a recorded owner or executor step in each run, or a template, is **not decided**. A template change would need its own review.
2. **No template writes the record.** The templates only read `$A4Source` and the other A4 inputs as settings values. That is a fact about documentation. It is not the access-control enforcement principle 4 requires, which is host evidence and **PENDING** (section 39.7, items 3, 4 and 8).
3. **Consistent fields.** The A4 fields "Independent owner-controlled record location (`$A4Source`). **Authoritative**" and "Local anchor copy (optional) … **NOT AUTHORITATIVE**" (runbook Appendix A4), and MP7's anchor "off the host's writable paths", agree with principles 2 and 3. Their values stay unfilled.
4. **No development-machine step.** No runbook procedure names the development machine. The development-machine work in D05 governance is engineering mock testing only (section 37.9). Principle 8 therefore needs no runbook change.

### 39.7 Remaining C1-5 requirements

All are **PENDING**. C1-5 closes only when items 1 to 8 are decided and verified. Item 9 belongs to D05-X.

| # | Requirement | Status |
| --- | --- | --- |
| 1 | The exact PARADOX location of the local A4 runtime copy, **if** one is used, and its protection | **PENDING** |
| 2 | The exact independently protected **off-host** location of the authoritative record | **PENDING** |
| 3 | The owner-only approval and write access model | **PENDING** |
| 4 | Prevention of modification by deployment scripts, the ordinary PARADOX deployment account and any automatic synchronization (section 39.4) | **PENDING** |
| 5 | Encryption and recovery-key custody, where applicable | **PENDING** |
| 6 | Independent backup and retention of the authoritative record | **PENDING** |
| 7 | The record retrieval and verification procedure for every authorized manifest use (principle 6; section 39.6, observation 1) | **PENDING** |
| 8 | Verification of access control and of restoration | **PENDING** |
| 9 | The actual A4 record, after an authorized S1 and the owner's separate approval (section 37.7, items D-1 and D-2) | **PENDING**; D05-X only |

### 39.8 Criterion 6

- **Interpretation.** The staged A4 and S1 interpretation of section 38.2 stays **APPROVED**.
- **Stage 6A (D05-R).** It needs the independent A4 custody arrangement decided and verified: section 39.7, items 1 to 8. They are **PENDING**, so criterion 6's preparation controls are **NOT YET SATISFIED**.
- **Stage 6B (D05-X).** Item 9, and MP1 to MP8 with the verified A4 inputs. Unchanged.
- **Criterion 6 is not met.**

### 39.9 Effect on existing records

| Record | Effect |
| --- | --- |
| The earlier development-machine custody location proposal and approval (not recorded in a merged document) | **SUPERSEDED** (section 39.2, item 1) |
| Section 34.2, elements 4 to 6; section 36.2, decision 4 | **Preserved**; unchanged |
| Section 36.7, item 5 (anchor) | Still pending. The record's location must now be off-host and independently protected (principle 3) |
| Section 37.7, item C1-5 | Principles decided (section 39.3); every concrete item pending (section 39.7). C1-5 stays **OPEN** |
| Section 38.2, criterion 6; sections 38.5 and 38.6 | Unchanged. Criterion 6 is **not met** |
| Sections 35.2, 35.4 and 35.5 (OneDrive) | Unchanged and **not extended** to A4 custody |
| Runbook section 24, criterion 6 | Dated cross-reference to this section |
| Runbook settings block, templates, MP1 to MP8, MR1 to MR8 and Appendix A4 | **Unchanged**; placeholders unfilled |

### 39.10 Status

| Item | Status |
| --- | --- |
| Development-machine custody location of the authoritative A4 record | **SUPERSEDED — 2026-12-12** |
| Independent-approval security requirement | **PRESERVED**; independent off-host custody **mandatory** |
| A4 custody principles (section 39.3) | **APPROVED — 2026-12-12**; not host-implemented; not verified |
| C1-5 | **OPEN**; items 1 to 9 of section 39.7 **PENDING** |
| OneDrive for A4 custody | **NOT AUTHORIZED**; OD-9 approval unchanged and limited to encrypted A1 to A7 archives |
| Development-machine `A4-Approvals` folder | Not the authoritative operational location; no migration or deletion authorized |
| Criterion 6 | Staged interpretation **APPROVED**; preparation controls **NOT YET SATISFIED**; **not met** |
| D05-R | **DRAFT — NOT AUTHORIZED FOR EXECUTION**; executable approval **PENDING** |
| PARADOX host preparation | **NOT AUTHORIZED** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| OD-7 | **CLOSED WITH DOCUMENTED LIMITATIONS**; unchanged |
| OD-4; OD-9 | Conditional paths approved; **operational verification pending**; unchanged |
| Runtime gates | **Preserved and mandatory:** drill 0 (PV-6 stays **PARTIAL**); SL6 to SL8; the D1 and V1 runtime write-refusal evidence |
| EI7E-D05 | **NOT SATISFIED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; no real PARADOX runtime acceptance exists |

## 40. C1-5 A4 custody destination: conditional Personal Vault selection and signed approval requirement (2026-12-12)

This section records the owner's decisions of 2026-12-12, made after section 39 was merged.
- **What it records.** The **conditional** selection of an off-host custody destination for the authoritative A4 record, and the requirement that A4 approvals be signed.
- **What it does not record.** Any choice of mechanism. The mechanisms are recommended in the [C1-5 Signed A4 Custody Implementation and Acceptance Package](Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md), which is **PROPOSED — FOR OWNER REVIEW**. Nothing in it is approved by this section.
- **Sections 34 to 39 are not rewritten.** Section 39 stands. This section decides part of section 39.7, item 2, conditionally, and adds the signed-approval requirement to the principles of section 39.3.
- **No governance identifier is added.**

### 40.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | C1-5 custody destination and signed-approval record, with the implementation and acceptance package; documentation only, 2026-12-12 |
| Source | The owner's C1-5 signed A4 custody implementation and acceptance instruction of 2026-12-12 |
| Repository state read | northstar-docs `bf3f89c` (`develop`, including section 39 as northstar-docs #99); northstar-api `3399233`; northstar-core `29bd34a`; northstar-application `1d17499`; northstar-infrastructure `0998d42`; northstar-web `1800537` |

### 40.2 Owner decisions (2026-12-12)

| # | Decision | Status |
| --- | --- | --- |
| 1 | **PARADOX operational model.** Section 39 is merged. It permits PARADOX-based A4 operations and removes the development-machine operational dependency. Development-machine configuration is not an operational prerequisite | **APPROVED** (section 39); restated |
| 2 | **Host fact.** The existing personal OneDrive **Personal Vault** on PARADOX is available and can be unlocked | **OWNER-REPORTED**; not verified by this record |
| 3 | **Destination.** That Personal Vault is the off-host **authoritative A4 custody destination** | **APPROVED — 2026-12-12; CONDITIONAL** (section 40.3) |
| 4 | **Signed approval.** Every authoritative A4 approval is **digitally signed** and **owner-controlled**. An unsigned, or script-generated, A4 is not an approval | **APPROVED — 2026-12-12** (requirement only; no mechanism) |
| 5 | **Independent recovery.** The authoritative A4 records have an independently protected recovery copy, separate from PARADOX automation and from the OneDrive account | **APPROVED — 2026-12-12** (requirement only; no mechanism) |
| 6 | **Host fact, later on 2026-12-12.** PARADOX has `OpenSSH_for_Windows_9.5p2`, with `ssh.exe`, `ssh-keygen.exe` and `ssh-sk-helper.exe` installed, and advertises the `sk-ssh-ed25519` and `sk-ecdsa-sha2-nistp256` key types ([package, section 6.2](Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md#62-recommendation-a4-p1-openssh-sshsig-with-a-fido2-key)) | **OWNER-REPORTED: SOFTWARE PREREQUISITES VERIFIED.** Physical hardware signing is **NOT VERIFIED**. No key is bought, enrolled or used |

**Not approved:**
- the exact signing algorithm and tooling;
- private-key custody and the recovery arrangement;
- the final verifier architecture;
- the exact off-host record format and retention procedure;
- the final location of the local A4 runtime copy;
- any operational execution.

**What decision 3 does not authorize:**
- storing any actual A4 approval;
- creating or using any signing key;
- deploying any verification change;
- D05-R execution;
- D05-X, the D1 activation or V1.

### 40.3 Conditions of the destination selection

All are **PENDING** on 2026-12-12.

| # | Condition |
| --- | --- |
| 1 | **Not sufficient alone.** The Personal Vault is custody, not authority. A4 authenticity rests on the owner's signature, verified against an independently anchored public key (decision 4) |
| 2 | **Unlocked exposure.** Unlocking the vault on PARADOX does not isolate it from other local software during the unlocked interval (section 39.4). The placement method must keep deployment scripts, the ordinary deployment account and automatic sync from uncontrolled modification of the authoritative record |
| 3 | **No credentials in automation.** No deployment script holds owner cloud credentials, tokens or vault write authority, and there is no unattended upload with an owner credential |
| 4 | **File limit.** The vault's three-file limit on this account (no qualifying subscription assumed; section 35.3) is accommodated without overwriting or losing history |
| 5 | **Retention.** OneDrive's 30-day version history and its recycle bin are **not** retention. Retention rests on the independent recovery copy (decision 5) |
| 6 | **Verification.** Placement, receipt, lock state, restoration and access control are verified on PARADOX under a separate authorization |

### 40.4 Scope

| In scope | Out of scope |
| --- | --- |
| Signed A4 approval records, their custody receipts and their trust-anchor history | **OD-9 evidence archives.** They stay in `Northstar-Equity-OD9-Archives` under the OneDrive root, for encrypted A1 to A7 archives only (sections 35.2, 35.5 and 36.2, decision 3). Neither scope extends the other |
| | Database backups (section 35.5) |
| | Any manifest, database or evidence file other than the A4 records |

### 40.5 Effect on existing records

| Record | Effect |
| --- | --- |
| Section 39.7, item 2 (off-host location) | **Conditionally selected:** the Personal Vault. Not verified |
| Section 39.7, items 1 and 3 to 9 | Unchanged: **PENDING**. The package recommends answers; none is approved |
| Section 39.3 | Unchanged; decision 4 adds the signed-approval requirement |
| Section 39.5 (OneDrive) | Unchanged. The selection is a **separate, explicit** decision, limited to signed A4 records in the Personal Vault. It is not an extension of the OD-9 approval |
| Sections 34.2, 36.2 (decision 4) and 38.2 (criterion 6) | Unchanged |
| Runbook section 24, criterion 6; runbook section 27.5.3 | Dated cross-references to this section |
| Runbook templates, settings and appendices | **Unchanged**; placeholders unfilled |

### 40.6 Status

| Item | Status |
| --- | --- |
| Personal Vault as the A4 custody destination | **APPROVED — 2026-12-12; CONDITIONAL**; not verified; no record stored |
| Signed, owner-controlled A4 approval | **APPROVED — 2026-12-12** (requirement); mechanism **PROPOSED** |
| Independent recovery of A4 records | **APPROVED — 2026-12-12** (requirement); mechanism **PROPOSED** |
| C1-5 Signed A4 Custody Implementation and Acceptance Package | **PROPOSED — FOR OWNER REVIEW**; revised later on 2026-12-12 with four design corrections; 58 acceptance scenarios (the original 49 kept), all **PLANNED** |
| PARADOX signing software | **SOFTWARE PREREQUISITES VERIFIED** (owner-reported, section 40.2, item 6); physical hardware signing **NOT VERIFIED** |
| C1-5 | **OPEN** |
| Criterion 6 | Staged interpretation **APPROVED**; preparation controls **NOT SATISFIED**; **not met** |
| Actual A4 approval hashes | Exist only after an authorized S1; none exists |
| D05-R | **DRAFT — NOT AUTHORIZED FOR EXECUTION**; executable approval **PENDING** |
| PARADOX host preparation | **NOT AUTHORIZED** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| OD-7 | **CLOSED WITH DOCUMENTED LIMITATIONS**; unchanged |
| OD-4; OD-9 | Conditional approvals; **host checks pending**; unchanged |
| Runtime gates | **Preserved and mandatory:** drill 0 (PV-6 stays **PARTIAL**); SL6 to SL8; the D1 and V1 runtime write-refusal evidence |
| EI7E-D05 | **NOT SATISFIED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; no real PARADOX runtime acceptance exists |

## 41. C1-5 design-direction approval and A4-V1 mock verifier slice (2026-12-12)

This section records the owner's approval, on 2026-12-12, of the C1-5 design direction, and the first bounded engineering slice it allows, A4-V1.
- **What it records:**
  - a **design direction**, not a full approval of the [C1-5 package](Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md): of its pending decisions A4-P1 to A4-P12, only A4-P6 is decided (section 41.3);
  - the explicit acceptance of RT-1's delayed revocation;
  - an isolated, synthetic-only verifier and its mock tests.
- **What it does not authorize:** procurement; physical key enrollment; real signing; any PARADOX operation; production approval generation; D05-R, D05-X, D1 or V1 execution.
- **Earlier sections are not rewritten.** Sections 34 to 40 stand. This section decides A4-P6 and narrows A4-P1, A4-P2, A4-P8 and A4-P11 to an approved direction.
- **No governance identifier is added.** "A4-V1" names the engineering slice only.

### 41.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | C1-5 design-direction record and the A4-V1 signed-approval verifier with mock acceptance; northstar-docs only; prepared 2026-12-13 |
| Source | The owner's A4-V1 instruction of 2026-12-12, which states the design-direction approval |
| Repository state read | northstar-docs `b07dcbc` (`develop`, including the C1-5 package as northstar-docs #100); every other repository read-only and unchanged |

### 41.2 Owner decisions (2026-12-12)

| # | Decision | Status |
| --- | --- | --- |
| 1 | **Hardware-backed SSHSIG** for the authoritative A4 approval | **APPROVED — DESIGN DIRECTION.** No device is selected |
| 2 | **`ed25519-sk` preferred**, with a **validated `ecdsa-sk` fallback** | **APPROVED — DESIGN DIRECTION** |
| 3 | **Two independently enrolled hardware keys** | **APPROVED — DESIGN DIRECTION.** Purchase and enrollment are **NOT AUTHORIZED** |
| 4 | **Owner-controlled OneDrive Personal Vault custody** | **APPROVED — DESIGN DIRECTION.** The destination selection stays **CONDITIONAL** (section 40.3) |
| 5 | **RT-1:** signed local verification before every authorized manifest use | **APPROVED** (decides A4-P6) |
| 6 | An **independently authenticated current-approval reference** for anti-rollback | **APPROVED — DESIGN DIRECTION.** The publication channel is not decided (A4-P11) |
| 7 | **RT-1 delayed revocation** | **EXPLICITLY ACCEPTED** (the package's gap A4-G7) |
| 8 | **Separate encrypted offline recovery** | **APPROVED — DESIGN DIRECTION.** The precise method is not decided (A4-P8) |
| 9 | **Mock verification before host acceptance** | **APPROVED**: the A4-V1 slice of section 41.4 |

### 41.3 The package's pending decisions after this record

| Decision | Status |
| --- | --- |
| A4-P1 Signing algorithm and tooling | Direction approved (decisions 1 and 2). The device, and the HE-1 to HE-6 evidence, are pending |
| A4-P2 Key custody and lost-key recovery | Direction approved (decision 3). The custody and recovery arrangements of package sections 6.3 and 6.6 are **not approved**; purchase **not authorized** |
| A4-P3 Verifier architecture | **OPEN.** A4-V1 is an isolated engineering verifier, not the final architecture; the D1 part is untouched |
| A4-P4 Record format and bundle retention | **OPEN.** A4-V1 implements the package's proposed record contract as written; implementing it does not approve it |
| A4-P5 Runtime copy location | **OPEN** |
| A4-P6 Runtime freshness | **DECIDED: RT-1**, with delayed revocation accepted (decisions 5 and 7) |
| A4-P7 Vault placement method | **OPEN** |
| A4-P8 Recovery medium and encryption | Direction approved (decision 8); the method is **OPEN** |
| A4-P9 Mock harness home | For A4-V1: northstar-docs, as instructed. For the runbook integration: **OPEN** |
| A4-P10 Operational execution | **NOT AUTHORIZED** |
| A4-P11 Current-approval reference channel | Direction approved (decision 6); the channel is **OPEN** |
| A4-P12 Purchase and enrollment | **NOT AUTHORIZED** |

### 41.4 A4-V1: mock engineering authorization and result

**Authorized.** One isolated PowerShell 5.1 verification library, and deterministic synthetic tests, in northstar-docs, using test-only keys in a temporary directory.

**Not authorized:**
- runbook template changes, and wiring into MP1 to MP8 or MR1 to MR8;
- northstar-api, Dockerfile or D1 changes;
- PARADOX, OneDrive and Docker;
- production keys and real A4 approvals.

| Item | Value |
| --- | --- |
| Record | [EI7E-D05 A4-V1 Signed Approval Verifier](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md) |
| Code | `operations/equity-d05-a4-verifier/NorthstarA4Verifier.psm1`; tests in `operations/equity-d05-a4-verifier/tests/Invoke-NsA4VerifierTests.ps1` |
| Implements | The package's record contract; EB1 to EB7 (EB6 as a checker); TA2 to TA7; V1 to V11, V13 and V14. **Not** V12 (custody receipt) |
| Production outcome | At most **NOT_AUTHORIZED**: no production authority for the trust anchor or the current-approval reference is established. Test keys are refused in production mode |
| Results (engineering machine, 2026-12-13; not PARADOX) | Windows PowerShell 5.1.26100.10229; OpenSSH_for_Windows_9.5p2. **90 of 90 PASS** under two console input encodings. Without `ssh-keygen`: 14 PASS and 76 NOT RUN, exit 2 |
| Coverage of A4-T01 to A4-T58 | **32 VERIFIED — A4-V1 verifier scope; 5 PARTIAL; 21 PLANNED** (verifier record, section 9). Verifier scope means synthetic records and test-only keys only. No physical device, custody, host ACL, PARADOX, runbook integration or D1 start was tested |
| Finding | .NET Framework writes the console input encoding's preamble to a child's stdin. On a console whose input encoding is UTF-8 with a BOM, that alters the signed bytes. The verifier now prevents and checks for it (verifier record, section 6). Any future stdin-fed integration must keep this guard |

### 41.5 Effect on existing records

| Record | Effect |
| --- | --- |
| C1-5 package, section 2 (A4-P1 to A4-P12) | As section 41.3 |
| C1-5 package, section 11 (A4-T01 to A4-T58) | Statuses updated to the A4-V1 coverage, with a dated note; no scenario added or removed |
| C1-5 package, section 15 (A4-G7) | Accepted (decision 7) |
| Section 40.3 | Unchanged: the Personal Vault selection stays conditional |
| Runbook templates, settings and appendices | **Unchanged**; the verifier is not wired in |

### 41.6 Status

| Item | Status |
| --- | --- |
| C1-5 | Design direction **APPROVED — 2026-12-12**; implementation acceptance **PENDING**; C1-5 is not closed |
| A4-V1 verifier | **ENGINEERING SLICE — SYNTHETIC MOCK ACCEPTANCE ONLY**; 90 of 90 tests pass on the engineering machine; **NOT INTEGRATED**; **NOT AUTHORIZED FOR OPERATIONAL USE** |
| Procurement; physical enrollment; real signing; production approval generation | **NOT AUTHORIZED** |
| Criterion 6 | Staged interpretation **APPROVED**; preparation controls **NOT SATISFIED**; **NOT MET** |
| Actual A4 approval hashes | Only after an authorized S1; none exists |
| D05-R | **DRAFT — NOT AUTHORIZED FOR EXECUTION** |
| PARADOX host preparation | **NOT AUTHORIZED** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| OD-7 | **CLOSED WITH DOCUMENTED LIMITATIONS**; unchanged |
| OD-4; OD-9 | Conditional approvals; **host checks pending**; unchanged |
| Runtime gates | **Preserved and mandatory:** drill 0 (PV-6 stays **PARTIAL**); SL6 to SL8; the D1 and V1 runtime write-refusal evidence |
| EI7E-D05 | **NOT SATISFIED** |
| D05-01 to D05-18 | **PLANNED** |
| Operational Equity database and exposure | **Prohibited**; no real PARADOX runtime acceptance exists |

## 42. A4-V2A trust-authority boundary and test-only preflight (2026-12-13)

This section records an engineering slice. **No owner decision is made or implied.**

| Item | Value |
| --- | --- |
| Source | The owner's A4-V2A instruction (received 2026-12-13) |
| Repository state read | northstar-docs `3944087` (`develop`, including A4-V1 as northstar-docs #101) |
| Record | [EI7E-D05 A4-V2A Trust Authority and Test-Only Preflight](../operations/Equity-Intraday-V1-EI7E-D05-A4-V2A-Trust-Authority-and-Test-Only-Preflight.md) |
| Built | `operations/equity-d05-a4-verifier/NorthstarA4Preflight.psm1`, and 30 new cases in the existing suite. The A4-V1 module is unchanged |
| Authority classes | INDEPENDENTLY-AUTHENTICATED (production resolver **UNAVAILABLE**); TEST-ONLY-SIMULATED (test entrypoint only; best outcome VERIFIED_TEST_ONLY); UNAUTHENTICATED (executor-supplied; always refused) |
| Production | `Invoke-NsA4Preflight` and `Assert-NsA4Preflight` take only the request, and always end **NOT_AUTHORIZED** / STOP. No flag, variable, hook or fallback can change this |
| Results (engineering machine; not PARADOX) | **120 of 120 PASS** under two console encodings. Without `ssh-keygen`: 16 PASS and 104 NOT RUN, exit 2. A4-T01 to A4-T58 statuses: **unchanged** (32 / 5 / 21) |
| Historical 90-case template baseline | **NOT RERUN**: its harness was never retained in a repository (section 37.9) |

**Proposed for owner decision** (record, sections 2, 3 and 5):
1. **A4-P4.** Accept the merged A4-V1 contract, with IC-1 to IC-11, as the V1 baseline.
2. **P4-1.** A contract conflict: key-revocation recovery cannot pass as the package describes it. Recommended: a new chain genesis under a new trust-anchor decision. *Decided 2026-12-13: **APPROVED** as epoch-aware revocation and recovery (section 43), superseding this recommendation.*
3. **A4-P11.** An owner-signed authority statement in a new namespace, with a strictly increasing revision, bound to one A1, and freshness from a high-water store writable only by a separate owner account. Enabling it needs that decision and the host protection evidence of the record, section 5.

**Status: unchanged.**
- C1-5: design direction **APPROVED**; implementation acceptance **PENDING**.
- Criterion 6: **NOT MET**.
- D05-R: **DRAFT — NOT AUTHORIZED FOR EXECUTION**.
- D05-X, the D1 activation and V1: **NOT AUTHORIZED**.
- EI7E-D05: **NOT SATISFIED**.
- Drill 0, SL6 to SL8 and the D1 and V1 write-refusal evidence stay mandatory.

## 43. P4-1 approved: epoch-aware A4 key revocation and recovery (2026-12-13)

This section records the owner's approval of the A4-P4 sub-decision **P4-1** ([A4-V2A note, section 2](../operations/Equity-Intraday-V1-EI7E-D05-A4-V2A-Trust-Authority-and-Test-Only-Preflight.md#2-a4-p4-proposed-resolution)).
- **Only P4-1 is decided.** The rest of A4-P4 (the V1 baseline, IC-1 to IC-11 and P4-2) and A4-P11 stay **PENDING**.
- **Nothing is implemented.** The verifier keeps its current strict, fail-closed behaviour (a `REVOKED` key refuses every record it signed) until replacement code is tested. That is more restrictive than rule 2, never less.
- **Earlier sections are not rewritten.** Section 42, and C1-5 package sections 6.5 and 6.6, stand. Where package section 6.5's revocation and recovery text conflicts with this section, this section governs.
- **No governance identifier is added.**

### 43.1 Record scope and sources

| Item | Value |
| --- | --- |
| Slice | P4-1 decision record, documentation only, 2026-12-13 |
| Source | The owner's P4-1 decision of 2026-12-13 |
| Repository state | Branch `feature/equity-d05r-a4-v2-trust-preflight` on northstar-docs `3944087`, with the uncommitted A4-V2A work of section 42 |

### 43.2 Owner decision (2026-12-13): P4-1 approved

**Epoch-aware A4 key revocation and recovery. APPROVED.**

| # | Rule |
| --- | --- |
| 1 | **Normal retirement** keeps historical signatures auditable, but prohibits new approvals under the retired key |
| 2 | **Prospective revocation** keeps previously valid history, while preventing further authorization by that key |
| 3 | **Suspected or confirmed compromise** requires fail-closed handling, quarantine of the affected authority, and independently authenticated recovery and re-approval |
| 4 | **Loss of all trusted signing authority** requires a separately authenticated, owner-approved **new trust epoch** |
| 5 | **Historical chains** stay immutable and retained. Historical validity is **not** current authorization |
| 6 | **Revocation boundaries and epoch transitions** rest on independently authenticated sequence and authority evidence, not on self-declared timestamps alone |
| 7 | **Anti-rollback protection,** including the high-water boundary, survives recovery and every epoch change |
| 8 | **No new epoch** may self-authorize its trust anchors, or reset the current-approval sequence to bypass earlier revocations |

**What this decision is not:**
- not approval of the rest of A4-P4, of IC-1 to IC-11, or of any key-state vocabulary, epoch format or record change;
- not approval of A4-P11;
- not authorization of any key, enrollment, signing, PARADOX operation, D05-R, D05-X, D1 or V1.

### 43.3 Effect on existing records

| Record | Effect |
| --- | --- |
| C1-5 package, sections 6.5 and 6.6 | The revocation and lost-key recovery semantics are governed by section 43.2. The package text is not rewritten |
| Section 42, P4-1 | Decided; its recommendation is superseded by section 43.2 |
| A4-V2A note, sections 1, 2 and 7 | Dated cross-references. Section 9 lists the exact verifier, preflight and test changes for the next slice |
| `NorthstarA4Verifier.psm1`, `NorthstarA4Preflight.psm1` and the test suite | **Unchanged.** Strict behaviour stays until replacement code is tested |
| Runbook templates | **Unchanged** |

### 43.4 Status

| Item | Status |
| --- | --- |
| P4-1 | **APPROVED — 2026-12-13**; **NOT IMPLEMENTED** |
| A4-P4 (other parts); A4-P11 | **PENDING** |
| A4 verifier behaviour | Strict, fail-closed; unchanged |
| C1-5 | Design direction **APPROVED**; implementation acceptance **PENDING** |
| Criterion 6 | **NOT MET** |
| D05-R | **DRAFT — NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| EI7E-D05 | **NOT SATISFIED** |
| Runtime gates | **Preserved and mandatory:** drill 0; SL6 to SL8; the D1 and V1 runtime write-refusal evidence |

## 44. A4-V2B-1: synthetic implementation of P4-1 epoch-aware revocation and recovery (2026-12-13)

This section records implementation evidence for section 43. **No owner decision is made or implied.**

| Item | Value |
| --- | --- |
| Source | The owner's A4-V2B-1 instruction (2026-12-13) |
| Repository state read | northstar-docs `1089d44` (`develop`, including A4-V2A and section 43 as northstar-docs #102) |
| Record | [A4-V1 verifier record, section 13](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#13-a4-v2b-1-epoch-aware-revocation-and-recovery) |
| Changed | `NorthstarA4Verifier.psm1` and `NorthstarA4Preflight.psm1`; the suite (4 cases revised, 30 added, 120 preserved by identifier) |
| Contract | Key-states format 2 and record format 2 (`EPOCH-TRANSITION` only); version-1 formats keep their meaning. **PROPOSED**, as part of A4-P4's remaining decisions, with IC-12 to IC-22 |
| Results (engineering machine; not PARADOX) | **150 of 150 PASS** with and without a BOM console input encoding. Without `ssh-keygen`: 17 PASS and 133 NOT RUN, exit 2. Six control mutations were each caught |
| Coverage | Package matrix: 64 scenarios. A4-T59 to A4-T64 added; A4-T26 and A4-T41 PLANNED → PARTIAL; now 38 VERIFIED, 7 PARTIAL and 19 PLANNED. Synthetic verifier scope only, which is **not** operational recovery evidence |

**Status:**
- P4-1: **APPROVED** (section 43); **SYNTHETICALLY IMPLEMENTED**, within the test evidence above.
- A4-P4 (remaining decisions, including the contract extensions): **PENDING**.
- A4-P11 (production authority): **PENDING**.
- Physical hardware: **NOT VERIFIED**.
- Production trust: **NOT ESTABLISHED**; production verification and preflight stay **NOT_AUTHORIZED**.
- Criterion 6: **NOT MET**.
- D05-R: **DRAFT — NOT AUTHORIZED FOR EXECUTION**.
- D05-X, the D1 activation and V1: **NOT AUTHORIZED**.
- EI7E-D05: **NOT SATISFIED**.
- Drill 0, SL6 to SL8 and the D1 and V1 write-refusal evidence stay mandatory.

## 45. IC-16 and IC-17 approved; A4-V2B-2 fail-closed runbook integration (2026-12-13)

This section records two owner decisions and the A4-V2B-2 implementation evidence. **No other owner decision is made or implied.**

### 45.1 Record scope and sources

| Item | Value |
| --- | --- |
| Source | The owner's A4-V2B-2 instruction (2026-12-13), which states that IC-16 and IC-17 were approved and must be recorded here |
| Repository state read | northstar-docs `3e0b5b4` (`develop`, including A4-V2B-1 and section 44 as northstar-docs #103) |
| Record | [A4-V1 verifier record, section 14](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#14-a4-v2b-2-fail-closed-runbook-integration) |

### 45.2 Owner decisions (2026-12-13)

| # | Decision | Status |
| --- | --- | --- |
| IC-16 | Recovery from compromise always opens a new trust epoch; there is no recovery within an epoch | **OWNER APPROVED 2026-12-13** |
| IC-17 | The current approval must lie in the current epoch, so every epoch change, rotation included, requires re-approval | **OWNER APPROVED 2026-12-13** |

IC-12 to IC-15 and IC-18 to IC-22 stay **PROPOSED**, as part of A4-P4's remaining decisions (section 44).

### 45.3 A4-V2B-2 implementation evidence

| Item | Value |
| --- | --- |
| Changed | The [D05 runbook](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md): sections 19, 27.2, 27.3, 27.5.3, 27.5.4, 27.8 (restore fragment) and 27.12, and Appendices A1 and A4. The suite gained 29 integration cases. The verifier and preflight modules are **unchanged** |
| Boundary | Every A4 procedure calls the **production** preflight at run start and before every use of the approved manifest. It STOPs `PRODUCTION_AUTHORITY_UNAVAILABLE` while the resolver is UNAVAILABLE. No test-only entrypoint, environment variable or flag can bypass it |
| Results (engineering machine; not PARADOX) | **179 of 179 PASS** with and without a BOM console input encoding. Without `ssh-keygen`: 18 PASS and 161 NOT RUN, exit 2. Twelve gate and ordering mutations were each caught. No side effects outside the temporary test directory |
| T32 correction (2026-12-13) | A run-start A4 refusal now comes **before the run folder and any Docker call** (verifier record, section 14.9). A missing or different approved manifest stays a recorded manifest failure (routes 18 and 19), which MR2 needs. A4-T32 stays **PARTIAL**: its verified route-18 path runs only under the harness double |
| Coverage | Package matrix: 69 scenarios. A4-T65 to A4-T69 added; A4-T31 and A4-T32 PLANNED → PARTIAL; A4-T34 and A4-T49 PLANNED → VERIFIED, static template scope. Now 45 VERIFIED, 9 PARTIAL and 15 PLANNED. A4-T33 stays PLANNED: the historical 90 template cases were not retained and **were not rerun** |
| Recommended, not approved | The decision table of the verifier record, section 14.1: the A4-P4 remaining details, A4-P11, trust-anchor provisioning, reference authentication, high-water protection, epoch publication, revocation and V12 custody |

### 45.4 Status

- P4-1: **APPROVED** (section 43). IC-16 and IC-17: **OWNER APPROVED 2026-12-13**.
- A4-P4 (remaining decisions): **PENDING**.
- A4-P11 (production authority): **PENDING**. The production resolver stays **UNAVAILABLE**.
- C1-5 implementation acceptance: **PENDING**.
- Physical hardware: **NOT VERIFIED**.
- Production trust: **NOT ESTABLISHED**; every A4 procedure STOPs.
- Criterion 6: **NOT MET**.
- D05-R: **DRAFT — NOT AUTHORIZED FOR EXECUTION**.
- D05-X, the D1 activation and V1: **NOT AUTHORIZED**.
- EI7E-D05: **NOT SATISFIED**.
- Drill 0, SL6 to SL8 and the D1 and V1 write-refusal evidence stay mandatory.

## 46. A4-P4 and A4-P11 design directions conditionally approved; A4-V3A signed authority verification (2026-12-20)

This section records the owner's conditional design approval of 2026-12-20, and the A4-V3A synthetic implementation evidence.
- **Conditional.** The approval is a design direction only. It does **not** approve every IC choice, actual host ACLs, key enrollment or execution.
- **No production authority** is established by this approval.
- **Earlier sections are not rewritten.** Sections 41 to 45 stand.
- **No governance identifier is added.** "A4-V3A" names the engineering slice only.

### 46.1 Record scope and sources

| Item | Value |
| --- | --- |
| Source | The owner's A4-V3A instruction (2026-12-20), which states the approval below |
| Repository state read | northstar-docs `9298227` (`develop`, including A4-V2B-2 and section 45 as northstar-docs #104); every other repository read-only and unchanged |
| Record | [A4-V1 verifier record, section 15](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md#15-a4-v3a-owner-signed-authority-statement-and-trust-verification) |

### 46.2 Owner decisions (2026-12-20)

| # | Decision | Status |
| --- | --- | --- |
| A4-P4 | Use the merged versioned record contract as the **proposed production V1 baseline**, subject to final IC-by-IC reconciliation | **DESIGN DIRECTION APPROVED — CONDITIONAL** |
| A4-P11 | An **independently authenticated, owner-signed authority statement**, proposed namespace `northstar-a4-authority@1` | **DESIGN DIRECTION APPROVED — CONDITIONAL** |
| A4-P11: binding | The statement binds the exact A1, the owner approval identity, the authority revision, the trust epoch, the current approval, the current reference and its SHA-256, the permitted signer keys and states, the applicable candidate, and the required verification provenance | Part of the direction |
| A4-P11: freshness | An independently authenticated current reference, and a protected monotonic high-water | Part of the direction |
| A4-P11: runtime | RT-1: signed local-copy verification before each authorized manifest use | Part of the direction (A4-P6, section 41.2) |
| A4-P11: trust | Deployment scripts receive verification-only authority, and cannot mint owner approvals | Part of the direction |
| A4-P11: recovery | Owner-controlled recovery, with no epoch or high-water rollback | Part of the direction |
| P4-1, IC-16, IC-17 | Remain approved | **APPROVED** (sections 43 and 45) |

**What this decision is not:**
- not approval of IC-1 to IC-15 or IC-18 to IC-22, of P4-2, or of the A4-V3A implementation choices AS-1 to AS-12;
- not approval of a production trust-anchor source, a current-evidence source or a high-water store;
- not approval of actual host ACLs, key purchase or enrollment;
- not authorization of any signing, PARADOX operation, D05-R, D05-X, D1 or V1.

### 46.3 A4-V3A implementation evidence

| Item | Value |
| --- | --- |
| Built | `operations/equity-d05-a4-verifier/NorthstarA4Authority.psm1` (new), and 45 `A4V3A-*` cases. `NorthstarA4Verifier.psm1`, `NorthstarA4Preflight.psm1` and the runbook are **unchanged, byte for byte** |
| Contract | `northstar-a4-authority 1`, 25 fields; a detached SSHSIG in `northstar-a4-authority@1`; the verifier's canonical byte rules. **PROPOSED** (AS-1 to AS-12) |
| Root of trust | A separate, typed authority trust anchor. The statement never supplies its own key, and `ssh-keygen` sees only the anchor's lines. Forbidden sources: the candidate, the statement, the executor's settings, a writable file, a Git checkout, OneDrive |
| Freshness | The head statement must equal independently authenticated current evidence (revision and SHA-256), and must not fall below the protected high-water. No timestamp is compared |
| Production | No production trust-anchor, evidence or high-water source exists. Production ends at most `AUTHORITY_UNAVAILABLE`, and a test-only input offered to it is `TEST_ONLY_TRUST_REFUSED`. The production resolver stays **UNAVAILABLE**, and every A4 procedure STOPs |
| Results (engineering machine; not PARADOX) | **224 of 224 PASS** with and without a BOM console input encoding. Without `ssh-keygen`: 27 PASS and 197 NOT RUN, exit 2. 22 control mutations were each caught |
| Coverage | Package matrix: 78 scenarios. A4-T70 to A4-T78 added, VERIFIED — A4-V3A verifier scope (synthetic). Now 54 VERIFIED, 9 PARTIAL and 15 PLANNED |
| Reconciliation | Verifier record, section 15.1: every IC, P4-1, P4-2 and A4-P11, with its implementation consequence and blocking uncertainty |

### 46.4 Status

| Label | Status |
| --- | --- |
| A4-P4; A4-P11 | **DESIGN DIRECTION APPROVED** — conditional (2026-12-20) |
| A4-V3A authority-statement verification | **SYNTHETIC IMPLEMENTATION VERIFIED** |
| Production authority | **NOT ESTABLISHED** |
| Host evidence (trust-anchor custody, evidence source, high-water store, HE-1 to HE-6) | **PENDING** |
| Execution | **NOT AUTHORIZED** |

- IC-1 to IC-15, IC-18 to IC-22, P4-2 and AS-1 to AS-12: **PENDING**. P4-1, IC-16 and IC-17: **APPROVED**.
- V12 custody: **NOT IMPLEMENTED**. A signed statement establishes no custody (verifier record, section 15.7).
- C1-5 implementation acceptance: **PENDING**.
- Physical hardware: **NOT VERIFIED**.
- Criterion 6: **NOT MET**.
- D05-R: **DRAFT — NOT AUTHORIZED FOR EXECUTION**.
- D05-X, the D1 activation and V1: **NOT AUTHORIZED**.
- EI7E-D05: **NOT SATISFIED**.
- Drill 0, SL6 to SL8 and the D1 and V1 write-refusal evidence stay mandatory.

## 47. PARADOX two-account architecture conditionally approved; host-preparation package (2026-12-22)

This section records the owner's approval, on 2026-12-22, of a **two-account architectural direction** for PARADOX, the owner-reported host facts, and the host-preparation package that follows from them.
- **Direction only.** No account, credential, Docker installation, scheduled task, directory, ACL, trust anchor or production authority is created, changed or activated.
- **The package.** [EI7E-D05 PARADOX Two-Account Host Preparation](../operations/Equity-Intraday-V1-EI7E-D05-PARADOX-Two-Account-Host-Preparation.md) is **PROPOSED — FOR OWNER REVIEW**. Nothing in it is approved by this section.
- **Earlier sections are not rewritten.** Sections 28 and 34 to 46 stand.
- **No governance identifier is added.** "H1" to "H6", "HA-", "HD-", "DK-", "RC-", "PE-" and "D1" to "D8" are package labels only. The package's D1 to D8 are directory labels, unrelated to the EI-7E D1 activation.

> **Note, 2026-12-23.** This section is not rewritten. Its decisions 1 to 3 (the two-account direction and the sequential H2 methodology) are **SUPERSEDED FOR V1** by the single-account decision of [section 48](#48-single-account-v1-host-model-on-paradox-two-account-direction-superseded-for-v1-2026-12-23). They stay in the record as historical decisions. The H1 and H2 procedures are **SUPERSEDED — NOT APPLICABLE**, and none of their checks is reported as passed.

### 47.1 Record scope and sources

| Item | Value |
| --- | --- |
| Source | The owner's PARADOX host-preparation instruction of 2026-12-22, which states the decision and the host facts below |
| Repository state read | northstar-docs `4cc717f` (`develop`, including A4-V3A and section 46 as northstar-docs #105); every other repository read-only and unchanged |
| External sources | Docker Desktop documentation for Windows (installation modes, permission requirements, WSL 2), read 2026-12-22 (package, section 4.1) |

### 47.2 Owner decision (2026-12-22)

| # | Decision | Status |
| --- | --- | --- |
| 1 | **Owner account.** `PARADOX\dhrub`: the existing Microsoft-linked Windows account, an administrator. Responsible for owner-controlled A4 approval, custody and protected authority management. **Not** the intended routine unattended deployment identity | **APPROVED — 2026-12-22; CONDITIONAL** (architectural direction) |
| 2 | **Deployment account.** `PARADOX\northstar-runner`: a proposed dedicated local **standard** account, not a member of Administrators. It cannot authorize or sign A4 approvals, cannot modify owner-controlled trust anchors, current-reference authority or high-water, and may access only explicitly approved deployment resources | **APPROVED — 2026-12-22; CONDITIONAL** (architectural direction). The account **has not been created** |
| 3 | *Later on 2026-12-22.* **H2 test methodology: sequential.** H2 tests a separate runner-owned Docker environment **sequentially, not concurrently**. `dhrub`'s existing Docker installation is **preserved**. The test may use a **separately authorized maintenance window** during which `dhrub`'s Docker Desktop is stopped. Concurrent operation of two Docker Desktop environments is **not a requirement** | **APPROVED — 2026-12-22: TEST METHODOLOGY ONLY** |

**Not approved:**
- account creation;
- password or credential configuration;
- Docker installation or reinstallation;
- scheduled-task migration;
- directory creation;
- ACL changes;
- trust-anchor publication;
- production authority activation;
- any D05-R or D05-X execution.

**What decision 3 does not authorize:**
- creating `northstar-runner`;
- stopping Docker Desktop, or opening a maintenance window;
- installing or configuring another Docker;
- creating or deleting WSL distributions;
- modifying existing images or volumes;
- changing Windows permissions or scheduled tasks;
- migrating Futures;
- executing H1 or H2;
- activating production A4 authority.

### 47.3 Host facts (OWNER-REPORTED, read-only inspection; not verified by this record)

| Item | Value |
| --- | --- |
| Host; OS | PARADOX; Windows 11 Home Single Language, build 26300 |
| Administrator | `PARADOX\dhrub` |
| Local accounts | `Administrator` (disabled), `CodexSandboxOffline`, `CodexSandboxOnline`, `DefaultAccount` (disabled), `dhrub`, `Guest` (disabled), `WDAGUtilityAccount` (disabled). The sandbox accounts are **not** repurposed |
| Northstar scheduled tasks | `Northstar Futures Daily`: **Disabled**. `Northstar India Operations`: **Disabled**. Both run as `dhrub` |
| C: encryption | XTS-AES 128; 100% encrypted; protection On. This answers the observation of section 36.4, condition C7 (BitLocker **UNKNOWN**), as an owner-reported fact. Whether at-rest encryption is *required* stays undecided, and recovery-key custody is not recorded |
| Docker Desktop | Running under `dhrub`; **per-user** installation at `C:\Users\dhrub\AppData\Local\Programs\DockerDesktop`; context `desktop-linux`; Linux engine reachable. The exact backend and cross-account compatibility are **NOT VERIFIED** |
| Selected Equity paths | `C:\ProgramData\Northstar-Equity\approved-manifest` and `C:\Northstar-Equity-Evidence`: **absent or inaccessible** at the latest inspection. **Not created** |
| Personal OneDrive and Personal Vault | Available on PARADOX (as section 40.2, item 2) |
| Authoritative A4 custody; V12 | **NOT IMPLEMENTED** |
| *Later on 2026-12-22* | WSL 2.7.14. Docker client and server 29.8.0. Per-user Docker under `dhrub`; its backend is **not independently established**. Physical memory about 15.4 GB, **2.65 GB free** at inspection. 198.04 GB free on C:. The Northstar scheduled tasks are disabled. These facts do **not** establish that a second per-user installation is supported or isolated |

### 47.4 Docker compatibility (uncertain)

**Documented** (package, section 4.1):
- a per-user installation needs no administrator, uses WSL 2 or Docker VMM, and installs no privileged service;
- `docker-users` is not required for WSL 2 Linux containers;
- `docker-users` membership is documented as equivalent to administrative privileges;
- containers and images are not shared between accounts with the WSL 2 backend, although the same page also states the opposite.

**Finding** (package, section 4.2):
- A process that can reach `dhrub`'s engine can bind-mount anything `dhrub` can write, so `northstar-runner` must **never** use it.
- The model therefore needs a **separate per-user Docker Desktop for `northstar-runner`** (package option DK-1).
- DK-1 is recommended **for verification only**, with disposable resources (H2). `docker-users` is not recommended.

**Sequential H2** (decision 3; package, section 4.6):
- **The method.** The runner's environment is tested only while `dhrub`'s Docker Desktop is stopped, inside a separately authorized maintenance window (package MW-1 to MW-8; HD-13).
- **Preservation and restoration.** A preservation baseline is taken before the stop, and restoration and comparison checks run afterwards, always. Every modification or deletion of an owner resource is refused.
- **The checks.** HA-10, HA-12, HA-13 and HA-16 are revised. HA-39 (the stop), HA-40 (restoration) and HA-41 (the runner refused at `dhrub`'s running engine and data) are added. HA-13's concurrency element is dropped by decision 3, and no other expectation is relaxed.
- **Isolation unchanged.** An independent engine, and Windows-account isolation, stay mandatory. The runner must not gain access to `dhrub`'s Docker engine, owner-owned bind-mount paths, credentials or A4 protected data, whether that engine is running or stopped.

**Unverified, and each is blocking:**
- whether the runner's environment installs and starts while `dhrub`'s is stopped, without a machine-wide change, and leaves `dhrub`'s intact on restart. It **may prove incompatible**; sequential execution is not assumed to work;
- that the runner is refused at `dhrub`'s engine, before the runner's installation and after `dhrub`'s restoration;
- that the runner's bind mounts carry only the runner's rights;
- `dhrub`'s actual backend;
- whether one Linux VM for the runner fits in the memory freed by stopping `dhrub`'s.

If any fails, the two-account model is **BLOCKED** for Docker-based procedures, `dhrub`'s installation is restored, and the next owner decision is the package's HD-11: a Docker Engine in a runner-owned WSL distribution, or another host. Whether routine operation may run the two environments in turn is a later, separate decision.

**Runbook consequences (not changed).** Package section 4.5, RC-1 to RC-7:
- FS1 and FS2 would query the runner's engine, not the Futures engine;
- the backup root grants `dhrub` only;
- the PV evidence and the pinned image belong to `dhrub`'s engine;
- MP placement rights;
- the authority-module hash;
- the work-root ACL check;
- HP's three-folder scope.

### 47.5 Host-preparation phase plan (PROPOSED; NOT AUTHORIZED)

| Phase | Scope | Checks |
| --- | --- | --- |
| H1 | Account preparation and security checks | HA-01 to HA-08 |
| H2 | Disposable Docker compatibility verification, **sequential**, inside a separately authorized maintenance window (decision 3) | HA-09 to HA-17; HA-39 to HA-41 |
| H3 | Protected directories and ACLs (D1 to D5; the backup root unchanged) | HA-18 to HA-23 |
| H4 | Trust-anchor and high-water protection, with TEST artefacts only | HA-24 to HA-31 |
| H5 | A4 pre-run work root | HA-32 to HA-34 |
| H6 | Host acceptance, restart and rollback review | HA-35 to HA-38 |

41 checks (HA-39 to HA-41 added later on 2026-12-22; HA-01 to HA-38 unchanged in identity), all **PLANNED — NOT VERIFIED**. **Dependencies:** H1 → H2 → H3 → (H4, H5) → H6. H1 stays separately gated: neither H2's authorization nor the maintenance window includes it. HA-28 also needs a TEST security key (A4-P12, not authorized).

### 47.6 Unresolved A4-P4 and A4-P11 details

Unchanged from section 46, plus the host-dependent items the package identifies (package, section 7):
- **A production trust-anchor source class.** None exists in code. The package proposes an owner-protected local store whose exact entry set the resolver checks, bootstrapped by the owner against the Register publication (TA1).
- **Publish-before-advance.** Each authority-statement revision and SHA-256 is published off-host before the local current reference and high-water advance, so that recovery never falls below a published revision.
- **The resolver's new checks:** the D6 entry set, and anchor continuity against the high-water.
- **Host evidence PE-1 to PE-10**, which must all be met before `Resolve-NsA4ProductionAuthority` may become available. A reviewed implementation slice must then enable it.
- IC-1 to IC-15, IC-18 to IC-22, P4-2 and AS-1 to AS-12: **PENDING**. P4-1, IC-16 and IC-17: **APPROVED**.

### 47.7 Pending approvals

**Exact ACLs and locations (none approved):**
- **Proposed paths:** `C:\ProgramData\Northstar-Equity\a4-runtime`, `C:\ProgramData\Northstar-Equity\a4-modules`, `C:\ProgramData\Northstar-A4-Authority` and `C:\ProgramData\Northstar-Equity-A4-PreRun`. They are **PROPOSED**, not approved.
- **Conditional paths:** `C:\ProgramData\Northstar-Equity`, its `approved-manifest` folder and `C:\Northstar-Equity-Evidence` stay **APPROVED CONDITIONAL PATH SELECTIONS** (section 36). They are not verified, and not created.
- **Entry sets:** the proposed sets of package section 5.3 are C1-4 material. They are **not approved**, and carry SID placeholders.

**Other owner decisions:** HD-1 to HD-13 (package, section 10). They include:
- the H1 to H5 authorizations;
- the H2 maintenance window (HD-13), required before any Docker stop;
- the backup-root entry for the runner;
- FS1 under two engines;
- the PV re-demonstration and image transfer;
- the manifest placement rights;
- the trust-anchor source class;
- the TEST security key;
- the Docker concurrency fallback.

### 47.8 Effect on existing records

| Record | Effect |
| --- | --- |
| Section 37.7, C1-4 and C1-10 | **Still OPEN.** The package proposes content for both and decides neither |
| Section 39.7, items 1, 3, 4 and 8 | Still **PENDING**. The package proposes the runtime-copy location, the owner-only write model, deployment-account prevention and the access-control verification |
| Section 36.4, C7 (BitLocker) | Owner-reported fact recorded (section 47.3). The condition's "required or not" stays undecided |
| A4-V2A note section 5, host protection evidence items 1 to 6 | Mapped to the package's PE-1 to PE-6; still **PENDING** |
| Runbook section 27.13 (`$A4PreRunWorkRoot`) | Dated cross-reference to the package's proposed path; still **PENDING** |
| Runbook templates, settings, run library; verifier, preflight and authority modules | **Unchanged** |

### 47.9 Status

| Item | Status |
| --- | --- |
| Two-account architecture | **APPROVED — 2026-12-22; CONDITIONAL** (direction only) |
| `PARADOX\northstar-runner` | **NOT CREATED** |
| Host-preparation package | **PROPOSED — FOR OWNER REVIEW** |
| H1 to H6; PARADOX host preparation | **NOT AUTHORIZED** |
| Docker compatibility for two accounts | **NOT VERIFIED**; may prove incompatible |
| H2 test methodology | **APPROVED — 2026-12-22: SEQUENTIAL** (decision 3); methodology only |
| H2 maintenance window; Docker stop | **NOT AUTHORIZED** |
| Proposed paths and entry sets | **PROPOSED**; none approved, none created |
| A4-V3A | Merged; synthetic verification only; 224 of 224 PASS (owner-reported) |
| P4-1; IC-16; IC-17 | **APPROVED** |
| A4-P4; A4-P11 | Conditional design directions **APPROVED**; remaining details **PENDING** |
| Production authority | **NOT ESTABLISHED**; resolver **UNAVAILABLE** |
| C1-5 | Implementation acceptance **PENDING** |
| Criterion 6 | **NOT MET** |
| D05-R | **DRAFT — NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| EI7E-D05 | **NOT SATISFIED** |
| Runtime gates | **Preserved and mandatory:** drill 0 (PV-6 stays **PARTIAL**); SL6 to SL8; the D1 and V1 runtime write-refusal evidence |

> **Note, 2026-12-23.** The table above records the state on 2026-12-22 and is not rewritten. Its two-account, `northstar-runner`, Docker compatibility, H2 methodology and maintenance-window rows are superseded by [section 48.9](#489-status). Its H1 to H6 row is superseded for H1 and H2; H3 to H6 stay **NOT AUTHORIZED**, pending reassessment (section 48.5, 48C-6).

## 48. Single-account V1 host model on PARADOX; two-account direction superseded for V1 (2026-12-23)

This section records the owner's decision of 2026-12-23 to run Northstar V1 on PARADOX under **one Windows account**, `PARADOX\dhrub`. It also records the effect of that decision on the A4 security requirements, and a V1 readiness summary.
- **Section 47 superseded for V1.** Section 47's decisions 1 to 3 stay in the record as historical decisions. Their text is not rewritten. Section 47 carries dated notes that point here.
- **No host change.** Nothing on PARADOX is created, changed, stopped, deleted or activated by this decision.
- **No security gate is relaxed.** The single account removes the intended Windows identity boundary between owner and deployment execution. Requirements that depended on that boundary are **not waived**: they need alternative protection, or stay blocked until a new owner decision (section 48.5).
- **Earlier sections are not rewritten.** Sections 28 and 34 to 46 stand. Section 47 stands, superseded for V1 as stated here.
- **No governance identifier is added.** The labels 48A-1 to 48D-5 in section 48.5 are record labels only.

### 48.1 Record scope and sources

| Item | Value |
| --- | --- |
| Source | The owner's single-account V1 instruction of 2026-12-23, which states the decision below |
| Repository state read | northstar-docs `c6eeeae` (`develop`, including section 47 and the host-preparation package as northstar-docs #106); every other repository read-only and unchanged |
| Records reviewed | Sections 28 to 47; the [host-preparation package](../operations/Equity-Intraday-V1-EI7E-D05-PARADOX-Two-Account-Host-Preparation.md); [runbook section 27.13](../operations/Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md); the [A4-V2A note](../operations/Equity-Intraday-V1-EI7E-D05-A4-V2A-Trust-Authority-and-Test-Only-Preflight.md), section 5; the [C1-5 package](Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md), sections 4 and 6. The [verifier record](../operations/Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md) was searched for account-model assumptions (D-9) |

### 48.2 Owner decision (2026-12-23)

| # | Decision | Status |
| --- | --- | --- |
| 1 | **One Windows account for V1.** `PARADOX\dhrub` is the primary Windows execution identity for Northstar V1 on PARADOX: the existing Microsoft-linked administrator account, with its existing Docker Desktop installation, in an owner-controlled operational environment | **APPROVED — 2026-12-23** (architecture) |
| 2 | **No deployment account.** `PARADOX\northstar-runner` is **not** created | **APPROVED — 2026-12-23** |
| 3 | **No second Docker Desktop.** No second Docker Desktop instance is installed | **APPROVED — 2026-12-23** |
| 4 | **Section 47 superseded for V1.** The conditional two-account direction (section 47.2, decisions 1 and 2) and the sequential H2 methodology (decision 3) are superseded for V1. Both are preserved as historical decisions. The package's H1 and H2 account-isolation procedures are **SUPERSEDED — NOT APPLICABLE**. None of their checks was executed, and none is reported as passed | **APPROVED — 2026-12-23** |
| 5 | **Futures Docker policy** (section 48.3) | **APPROVED — 2026-12-23** (policy). No operation is authorized |
| 6 | **A future scheduler** (section 48.4) | Intent recorded. **No mechanism is selected** |

**Not authorized by this decision:**
- any host operation on PARADOX;
- any Docker deletion, cleanup, volume removal, database destruction, reset or reinstall;
- any scheduled-task change;
- selecting or implementing a scheduler;
- directory creation or any ACL change;
- key purchase or enrollment, or trust-anchor publication;
- production A4 authority;
- D05-R or D05-X execution, the D1 activation, or V1.

### 48.3 Futures Docker configuration

- **No longer a mandatory preservation constraint** for the V1 deployment architecture. The existing Futures Docker configuration may be retired, replaced or rebuilt **if it causes a real conflict**.
- **Nothing destructive is authorized.** No deletion, Docker cleanup, volume removal, database destruction, reset or reinstall.
- **Before any destructive operation, two things are required:**
  - an inventory of the affected resources: containers, images, volumes, networks, bind-mounted host paths, scheduled tasks and Docker Desktop settings;
  - a **separate owner approval** covering data retention, backups and the exact removal scope.
- **Futures data is not assumed disposable.**
- **Unchanged.** The D05 runbook's Futures bracketing snapshots (FS1 and FS2) and their open scope (C1-7); the Futures scheduled tasks; the backup root of section 28. A D05 procedure still never changes a Futures resource.

### 48.4 Future scheduler

- **Intent.** Northstar will introduce scheduled execution later.
- **Not selected.** Candidates include Windows Task Scheduler, application-level scheduling and a container-based cron-style service. None is evaluated or implemented here.
- **Existing tasks unchanged.** `Northstar Futures Daily` and `Northstar India Operations` stay as reported in section 47.3: Disabled, running as `dhrub`.
- **Requirements on any future scheduler.** These are recorded requirements. Nothing that exists meets them yet:
  - it runs the applicable fail-closed A4 preflight before every protected operation, and STOPs whenever the preflight does not permit the operation;
  - it holds verification-only authority: it cannot sign, approve, advance a high-water or current reference, or publish an authority revision;
  - its own configuration is never an A4 trust input, as `EXECUTOR-SETTINGS` is refused today.
- **A constraint, not a selection.** Docker Desktop is not a headless service, and a Windows task that needs it runs only while its account is signed in ([Futures runbook](../operations/Indian-Futures-Deployment-Runbook.md), section A).
- **The same principal.** A scheduler running as `dhrub` is the same principal as every other `dhrub` process, so the limitation of section 48.5 applies to it in full.

### 48.5 A4 security reassessment

**The limitation.**
- **One principal.** `dhrub` is an administrator, and is now also the runtime identity. The following all act with `dhrub`'s Windows rights, and can reach administrator rights through elevation:
  - the deployment scripts;
  - a future scheduler;
  - containers started through `dhrub`'s Docker engine, whose bind mounts carry `dhrub`'s rights (package, section 4.2);
  - any malware in `dhrub`'s session.

  This record does not treat the UAC elevation prompt as a security boundary.
- **No ACL boundary.** NTFS ACLs on PARADOX give **no** owner-versus-runtime boundary. An entry set that `dhrub` owns, or that an administrator can change or take ownership of, does not stop a process running as `dhrub`. Exact entry-set checks still detect drift and accidental change. They are not independent protection.
- **Local files are not an independent authority.** A file on PARADOX that `dhrub` can write, replace or restore cannot by itself establish authority against a compromise of `dhrub`. That covers the trust anchor, the current reference, the high-water, the runtime copy, the modules, the run library and the A1 settings. An actor with those rights can replace the anchor, the current reference and the high-water consistently. The C1-5 package recorded this as a residual (section 4, T-4; section 6.8, TA8). Under one account it applies to **every runtime process**.
- **External authority only if the runtime cannot rewrite it.** An off-host source is **not independent** if any credential usable from `dhrub`'s session can rewrite it. This covers the Register on GitHub, OneDrive and the Personal Vault. Such credentials include a Git credential, a `gh` token, a browser session, the OneDrive sync client and an unlocked vault (A4-V2A note, section 5, channel table). Whether any of them exists on PARADOX is **not recorded**.
- **What still holds: signing.** Every signature needs the owner's hardware key present, its PIN and a physical touch, and the private key never leaves the device (C1-5 package, section 6.2: isolation without an account model). A compromised `dhrub` session cannot mint a signature without the owner's touch. Two residuals remain:
  - it can request a signature at a moment when the owner touches the key for another purpose;
  - it can replay or substitute **older** valid signatures. The freshness controls exist to catch exactly that, and they are the ones blocked below.

**A. Unchanged.** Each requirement and its status stand.

| # | Requirement | Source | Status |
| --- | --- | --- | --- |
| 48A-1 | Hardware-backed owner signing: SSHSIG, `ed25519-sk` preferred with a validated `ecdsa-sk` fallback, two independently enrolled keys | Section 41.2, decisions 1 to 3; C1-5 package, section 6.2 | Direction **APPROVED**; purchase and enrollment **NOT AUTHORIZED** |
| 48A-2 | RT-1 signed local verification before every authorized manifest use; delayed revocation accepted | Section 41.2, decisions 5 and 7 | **APPROVED** |
| 48A-3 | Epoch-aware revocation and recovery | P4-1, IC-16, IC-17 (sections 43 and 45) | **APPROVED** |
| 48A-4 | Fail-closed A4 preflight; no silent fallback (PA-4); the production resolver **UNAVAILABLE** until enabled by a reviewed slice | Section 45; A4-V2A note, PA-4; section 46.3 | Unchanged |
| 48A-5 | Owner-signed authority statement `northstar-a4-authority@1`, its bindings, and RT-1 runtime use | A4-P11 (section 46.2); PA-1, PA-2 | Conditional direction **APPROVED** |
| 48A-6 | Explicit authority bootstrap: device-derived keys compared with the Register publication (TA1) before any anchor is trusted | C1-5 package, sections 6.7 and 6.8; package, section 7.1, step 1 | Requirement unchanged. Where the anchor is then kept is 48D-2 |
| 48A-7 | No self-authorization by runtime jobs: deployment scripts and any scheduler hold verification-only authority | Section 46.2 (A4-P11: trust); section 48.4 | Requirement unchanged. Its enforcement depends on 48D-1 and 48D-2 |
| 48A-8 | The pre-run work root: empty, reparse-safe, non-overlapping, never created or repaired by a procedure | Runbook section 27.13, items 2, 3, 5 and 6 | Unchanged |
| 48A-9 | Section 39.3, principles 1 to 8; drill 0 (PV-6), SL6 to SL8, and the D1 and V1 write-refusal evidence | Sections 33, 39 | Unchanged; mandatory |

**B. Inapplicable: the superseded two-account design.**

| # | Requirement | Status |
| --- | --- | --- |
| 48B-1 | Section 47.2, decisions 1 to 3 | **SUPERSEDED FOR V1**; historical |
| 48B-2 | Package AM-1 to AM-7; the runner's creation, verification and rollback (package sections 3.2 to 3.4); phase H1 | **SUPERSEDED — NOT APPLICABLE** |
| 48B-3 | Package option DK-1 and the sequential H2 (package section 4.6: MW-1 to MW-8, S1 to S11); phase H2 | **SUPERSEDED — NOT APPLICABLE**. Option DK-5 ("no second account") was refused as contrary to section 47; that verdict is superseded. Its stated reason, that PA-3 cannot then be met, is carried into 48D-1 |
| 48B-4 | The runner-actor checks HA-03 to HA-08, HA-11 to HA-16, HA-20, HA-21, HA-25 to HA-27 and HA-39 to HA-41 (20 checks) | **SUPERSEDED — NOT APPLICABLE.** Never executed; **none is PASS** (package section 12) |
| 48B-5 | Package RC-1 to RC-4: FS1 under two engines, a backup-root entry for the runner, the PV evidence and image in the runner's engine, the runner's create-only placement. Package decisions HD-1, HD-2, HD-5 to HD-8 and HD-11 to HD-13 | **NOT APPLICABLE.** V1 runs as `dhrub`: under the engine where the PV evidence was gathered, and as the account the backup root grants (section 28.2) |
| 48B-6 | C1-5 package option K3, a separate Windows signing account | **NOT APPLICABLE**. It was already not recommended |

**C. Alternative protection or additional evidence needed.** None of these exists, and none meets acceptance.

| # | Requirement | What changes | Status |
| --- | --- | --- | --- |
| 48C-1 | The entry sets (C1-4) and the directories D1 to D7 of the package | A principal set without a runner. Their purpose becomes drift and accident detection, never separation | HD-3, HD-4: **PENDING**. Affected checks **PENDING REASSESSMENT** (package section 12) |
| 48C-2 | A credential inventory of `dhrub`'s session: GitHub, `gh`, the Git credential manager, OneDrive, the Personal Vault state, Docker Hub. It replaces A4-V2A host evidence item 6, package HA-07 and PE-6 | It decides whether any off-host channel can be independent of the runtime | **NOT COLLECTED** |
| 48C-3 | Container bind scope | Under `dhrub`'s engine a container can reach whatever `dhrub` can. Protection rests on the runbook's bind gates (H-2 read-only flags, exact bind lists), not on account rights | A template-level gate review; **PENDING** |
| 48C-4 | Independent recovery custody (A4-P8; the Personal Vault) | The offline medium is independent only while detached. The vault is exposed whenever it is unlocked in `dhrub`'s session (section 39.4) | A4-P7 and A4-P8 methods **OPEN**; V12 **NOT IMPLEMENTED** |
| 48C-5 | Module and run-library integrity (package RC-5; the A1 hashes) | Hash pinning still detects change. A process running as `dhrub` can change a module and its pinned value together (T-4) | A residual, unless 48D-2's anchor binds them; **PENDING** |
| 48C-6 | The C1-10 host-preparation scope | Under one account the package reduces to its H3 to H6 content, revised. A new bounded phase is needed | **OPEN; NOT AUTHORIZED** |

**D. Blocked until a new owner decision.**

| # | Requirement | Why it is blocked | Status |
| --- | --- | --- | --- |
| 48D-1 | A protected, rollback-resistant high-water (A4-P11; PA-3: "writable only by a separate owner Windows account") | There is no separate account. A local store writable by `dhrub` does not resist rollback by a process running as `dhrub` | **BLOCKED — NEW OWNER DECISION REQUIRED** |
| 48D-2 | The production trust-anchor source, and independent authentication of the current authority and revision (section 41.2, decision 6; A4-P11; package section 7.1; HD-9) | The package's owner-protected local store (D6) relied on the runner being unable to write it. Under one account it is not independent | **BLOCKED — NEW OWNER DECISION REQUIRED** |
| 48D-3 | A4-V2A host protection evidence items 1 to 3; package PE-1 to PE-3 and PE-7 | Cannot be produced as written. Their replacement depends on 48D-1 and 48D-2 | **BLOCKED** |
| 48D-4 | Section 39.4, and section 39.7 items 3, 4 and 8: no uncontrolled modification by "the ordinary PARADOX deployment account"; the owner-only write model; access-control verification | The deployment account is now the owner account. ACL evidence alone cannot close them | **PENDING**; blocked on 48D-1 and 48D-2 |
| 48D-5 | Enabling `Resolve-NsA4ProductionAuthority` | Its prerequisites (package PE-1 to PE-10) assumed two accounts. A revised list follows 48D-1 and 48D-2 | **UNAVAILABLE**; blocked |

**Possible directions for 48D-1 and 48D-2.** None is evaluated, selected or built. Each would need its own design, review and host evidence:
- state held off PARADOX, writable only with a credential that is never present on PARADOX;
- freshness bound to owner presence, for example a hardware-key signature over a run-specific challenge, so that no older signature satisfies a new run. That has consequences for unattended scheduling (section 48.4);
- a separate device or host for authority management.

### 48.6 Effect on existing records

| Record | Effect |
| --- | --- |
| Section 47 | Decisions 1 to 3 **SUPERSEDED FOR V1**. Text not rewritten; dated notes added after its introduction and after section 47.9 |
| Host-preparation package | Its two-account execution plan is labelled **SUPERSEDED FOR V1**, with historical text kept. Its checks: 20 **SUPERSEDED — NOT APPLICABLE**, 19 **PENDING REASSESSMENT**, 2 **PLANNED**; 0 executed; 0 PASS (package section 12) |
| Runbook section 27.13 | A dated note: the work-root path stays **PROPOSED**; the package's runner entry set is superseded; owner and entry set **PENDING REASSESSMENT**. Code and templates unchanged |
| A4-V2A note, section 5 (PA-3; host evidence items 1 to 3 and 6); verifier record, D-9; C1-5 package, K3 | **Not edited.** Read with this section: 48D-1, 48D-3, 48C-2, 48B-6 |
| Section 39.7, items 1 to 8; section 39.8 | Still **PENDING**. Items 3, 4 and 8 depend on 48D-1 and 48D-2 |
| Section 37.7, C1-4 and C1-10 | Still **OPEN**; reassessed (48C-1, 48C-6) |
| OD-4 and OD-9 (section 36) | Conditional path selections unchanged |
| OD-7 (section 33); PV-1 to PV-10; the backup root (section 28) | **Unchanged.** Their evidence was gathered under `dhrub`'s engine and account, which the single-account model keeps. Their scopes are not extended |
| Criteria determinations (section 38) | Unchanged |

### 48.7 V1 readiness

| Area | State |
| --- | --- |
| **Completed synthetic engineering** | The EI-7C, EI-7D and EI-7F to EI-7H slices, and the EI-7E slices G, P1, P2, E1 and D1-A, merged (not the D1 activation or V1). EI-7H local engineering acceptance **CLOSED: PASS WITH DOCUMENTED LIMITATIONS** (section 19). The D05 templates mock-tested (section 32.3). A4-V1 verifier, A4-V2A test-only preflight, A4-V2B-1 epoch recovery, A4-V2B-2 runbook integration, A4-V3A authority verification (224 of 224 PASS, engineering machine). None of it is PARADOX evidence |
| **Actual PARADOX evidence** (operator- or owner-reported; not re-run) | H2-I2 and H2-B storage evidence, within the H2-X scope (sections 24 and 25). The UID 10001 access test and the backup root's ACL (section 28). PV-1 to PV-5 and PV-7 to PV-10 within their scopes; PV-6 **PARTIAL** (sections 30 and 33). The host facts of section 47.3. No template has run on PARADOX, and there is **no runtime acceptance** |
| **Pending A4 production authority** | 48D-1 to 48D-5. IC-1 to IC-15, IC-18 to IC-22, P4-2, AS-1 to AS-12. A4-P3, A4-P5, A4-P7, the A4-P8 method. V12 custody. A4-P12 purchase and enrollment, and HE-1 to HE-6. The resolver stays **UNAVAILABLE** |
| **Pending runtime preparation** | C1-4, C1-7, C1-8, C1-9 and C1-10 (C1-6 optional). Directories D1 to D7 and the work root: none created. A revised bounded host-preparation phase (48C-6). The first-use prerequisites of section 37.8 |
| **Pending operational acceptance** | Criterion 6 (**NOT MET**). The D05-R executable approval. D05-X, with drill 0, D05-01 to D05-18 and SL6 to SL8. The D1 and V1 write-refusal evidence. EI7E-D05 |
| **Pending scheduler** | No mechanism selected; the requirements of section 48.4 |

### 48.8 Shortest dependency path to the first authorized D05-R executable review

**Critical path.** Each step needs the one before it:
1. **An owner decision on 48D-1 and 48D-2:** a freshness and trust-anchor mechanism whose integrity does not rely on Windows-account separation. No A4 production requirement can close without it. This record proposes none, and relaxes nothing.
2. **The remaining A4 decisions C1-5 depends on:** IC-1 to IC-15, IC-18 to IC-22, P4-2, AS-1 to AS-12, A4-P5, A4-P7 and the A4-P8 method. Also a TEST security key (A4-P12; package HD-10) for HE-1 to HE-6.
3. **The reviewed implementation slice already required** to define the production source class and enable the resolver (package section 7.4; section 47.6). It is not a new phase: the resolver cannot become available without it.
4. **One revised, bounded single-account host-preparation phase** (C1-10, with C1-4), under its own authorization. It covers:
   - directories and entry sets;
   - the work root;
   - HE-1 to HE-6 with the TEST key;
   - the credential inventory (48C-2);
   - the host evidence of the revised resolver prerequisites.
5. **Criterion 6, Stage 6A, verified:** section 39.7, items 1 to 8 (section 39.8).
6. **The owner's D05-R executable approval.**

**In parallel, off the critical path:** C1-7, C1-8 and C1-9 (and the optional C1-6).

**Not needed for the D05-R review:** the scheduler; the D05-X decisions of section 37.7 (C2-1 to C2-5, and D-1 to D-4).

### 48.9 Status

| Item | Status |
| --- | --- |
| Single-account V1 architecture (`PARADOX\dhrub`) | **APPROVED — 2026-12-23** (architecture only) |
| `PARADOX\northstar-runner`; a second Docker Desktop | **NOT TO BE CREATED** |
| Section 47 two-account direction; sequential H2 methodology | **SUPERSEDED FOR V1**; preserved as history |
| Package H1 and H2 | **SUPERSEDED — NOT APPLICABLE**; never executed |
| Package H3 to H6 | **NOT AUTHORIZED**; **PENDING REASSESSMENT** under one account (48C-6) |
| Package checks HA-01 to HA-41 | 20 **SUPERSEDED — NOT APPLICABLE**; 19 **PENDING REASSESSMENT**; 2 **PLANNED**; **0 executed; 0 PASS** |
| Futures Docker configuration | No longer a mandatory preservation constraint. **No destructive operation authorized** (section 48.3) |
| Scheduler | **NOT SELECTED; NOT IMPLEMENTED**. Existing tasks unchanged |
| Owner-versus-runtime boundary on PARADOX | **NONE.** NTFS ACLs give no independent boundary (section 48.5) |
| Rollback-resistant high-water; production trust anchor (48D-1, 48D-2) | **BLOCKED — NEW OWNER DECISION REQUIRED** |
| A4-V3A | Merged; synthetic acceptance only |
| P4-1; IC-16; IC-17 | **APPROVED** |
| A4-P4; A4-P11 | Conditional architecture approvals; production controls **NOT ESTABLISHED** |
| Production authority | **NOT ESTABLISHED**; resolver **UNAVAILABLE** |
| C1-5 | Implementation acceptance **PENDING** |
| Criterion 6 | **NOT MET** |
| D05-R | **DRAFT — NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| EI7E-D05 | **NOT SATISFIED** |
| Runtime gates | **Preserved and mandatory:** drill 0 (PV-6 stays **PARTIAL**); SL6 to SL8; the D1 and V1 runtime write-refusal evidence |

## 49. A4-P11 single-account production authority: decision package (PROPOSED, 2026-12-23)

This section records a proposal, not a decision. It presents the owner with one A4-P11 production authority proposal compatible with the single-account model of section 48: private GitHub authority publication, with high-water and recovery rules.
- **PROPOSED — OWNER DECISION PENDING.** Nothing here is approved. No repository, path, credential, token or key is provisioned. No code is changed.
- **The package.** [EI7E-D05 A4-P11 Single-Account Production Authority Decision Package](Equity-Intraday-V1-EI7E-D05-A4-P11-Single-Account-Production-Authority-Decision-Package.md).
- **Earlier sections are not rewritten.** Sections 39 to 48 stand.
- **No governance identifier is added.** "AD-", "GA-", "HS-", "T1" to "T13", "MB-", "R-1" to "R-5", "F-", "CR", "G1" and "G2" are package labels only.

### 49.1 Record scope and sources

| Item | Value |
| --- | --- |
| Source | The owner's A4 single-account production authority instruction of 2026-12-23, which asks for this proposal. The governing owner decision is section 48 (48D-1, 48D-2 and 48.8, step 1) |
| Repository state read | northstar-docs `b7d5bbe` (`develop`, including section 48 as northstar-docs #107); every other repository read-only and unchanged |
| Code read | `NorthstarA4Verifier.psm1` (`a133c8ad…aa95b13`), `NorthstarA4Preflight.psm1` (`9bf4f6e3…c999f38d`), `NorthstarA4Authority.psm1` (`8fe5bef9…e525a0`): the actual interfaces, typed refusals and rollback checks (package section 1, F-1 to F-11) |

### 49.2 Proposed architecture (PROPOSED — OWNER DECISION PENDING)

- **Authenticity.** The owner-signed authority statement chain (`northstar-a4-authority@1`, A4-V3A contract unchanged), verified against the anchor's lines only.
- **Currency.** The head of that chain, read-only at one commit of a fixed ref of a private GitHub repository. Option G1 reuses `northstar-docs`, at the proposed path `authority/a4/equity-d05-sealed-synthetic/`; option G2 is a dedicated repository. The head is retrieved at each run's first A4 check (H-0).
- **The one format change.** The authority trust anchor is unsigned today, so over GitHub a writer could add a key and forge statements. The package proposes an SSHSIG over each anchor revision, in `northstar-a4-anchor@1`, and an anchor format 2 with `previous-anchor-sha256` (package section 2.3).
- **Not authority.** Git commits, commit signatures, branch protection and rulesets. Repository history is not treated as cryptographically immutable.
- **Separation of publication from verification.** The owner publishes from a device other than PARADOX, through a reviewed PR, before any local advance. PARADOX holds one read-only credential.

### 49.3 Proposed high-water rules (PROPOSED — OWNER DECISION PENDING)

- **Five kinds of state** are kept apart (package section 2.1): A, the current signed authority; B, the authenticated current-reference state on GitHub; C, the monotonic high-water; D, the local cached observation on PARADOX; E, the independent recovery evidence (Register publication and the offline medium).
- **The high-water is not one local file.** It is enforced as "B never below D". Its authoritative floor is the owner's published record. D is an observation:
  - lowering D lowers nothing;
  - raising D only STOPs;
  - deleting D STOPs, and never falls back to "no prior run".
- **A state machine,** HS-0 to HS-X with transitions T1 to T13. It covers bootstrap, the first head, advancement, exact prior-digest linkage, epoch and recovery transitions, retirement, revocation, withdrawal, cache drift, restart, an unavailable remote, an older remote and a conflicting remote. Each maps to an existing refusal code, or to the one proposed new code `TRUST_ANCHOR_UNAUTHENTICATED`.
- **RT-1.** Per-use local verification and delayed revocation within an open run are **unchanged**. The change in how currency enters a run is a separate decision, AD-4: automated read-only retrieval at run start, instead of owner-typed values. **Outage STOPs; no offline fallback is proposed.**

### 49.4 Security assumptions and limitations

- **No local boundary.** The single-account architecture **cannot** provide an independent local Windows permission boundary against `dhrub`.
- **No guarantee after full compromise.** **No verifier implementation can guarantee enforcement after a complete administrator compromise of the same host.**
- **What the candidate protects against:** any party controlling only one of `dhrub`'s session and the publication channel. That holds **only if** no GitHub write credential is reachable from `dhrub`'s session (the credential rule CR) **and** the anchor is signed.
- **The blocker.** The credential inventory is **UNKNOWN**. PARADOX holds an Indian source checkout cloned with an unrecorded credential. If CR cannot be shown, the candidate cannot meet 48D-1 or 48D-2. The one minimal alternative is G2 under a separate publication identity, subject to confirmation of GitHub's account terms (package section 2.4).
- **Residual risks R-1 to R-5:** full compromise; two-party compromise; touch confusion with a connected key; GitHub availability at run start; read scope under G1. **None is accepted by this record.**

### 49.5 Existing decisions preserved

- **P4-1, IC-16, IC-17:** **APPROVED**, unchanged. They are honoured by T4 to T7 and by AD-7: no new epoch authorizes itself.
- **RT-1 and delayed revocation** (section 41.2, decisions 5 and 7): unchanged; AD-4 is separate.
- **Signing direction:** hardware-backed SSHSIG, `ed25519-sk` preferred, two keys (section 41.2, decisions 1 to 3), unchanged. No key is purchased, enrolled or verified.
- **A4-P4, A4-P11:** conditional directions, unchanged. The A4-V3A statement contract is unchanged.
- **Personal Vault custody:** conditional (section 40), and not the currency channel. OD-9 covers evidence archives only (section 39.5). OD-4 and OD-7 are unchanged.

### 49.6 Unresolved owner choices

**AD-1 to AD-13** (package section 9). All are **PROPOSED — OWNER DECISION PENDING**:
- **Channel and location:** the channel and repository (G1 or G2); the exact path and ref.
- **Credentials:** CR, and the read-only credential type.
- **RT-1 and outage:** the RT-1 currency-acquisition change; the outage behaviour.
- **Anchor and recovery:** the signed anchor chain; the new-epoch authority, (a) a surviving key, (b) a distinct offline recovery-root key, or (c) a re-bootstrap.
- **High-water and integrity:** D and its monotonic advancement by the resolver; module binding.
- **Signing practice:** the signing device and byte review; key handling; AS-12.
- **Risk decisions:** R-1 to R-5.

**Still pending, unchanged:** IC-1 to IC-15, IC-18 to IC-22, P4-2, AS-1 to AS-12, A4-P3, A4-P5, A4-P7, the A4-P8 method, A4-P12, V12.

### 49.7 Prerequisites for production authority

1. AD-1 to AD-13 decided, with the pending items above.
2. A reviewed production-resolver implementation slice, within the package's boundary MB-1 to MB-8. It changes all three modules (F-9):
   - the anchor signature;
   - the production class and source;
   - read-only retrieval;
   - D's writer;
   - the provenance binding.

   It is not a new phase: section 48.8, step 3, already requires it.
3. TEST keys (A4-P12), and a disposable TEST repository.
4. Host evidence on PARADOX under the revised host-preparation phase (48C-6): GA-30 (CR) to GA-36.
5. C1-5 items 1 to 8 verified (section 39.7), then criterion 6, Stage 6A.

### 49.8 Acceptance tests required

All are **PLANNED — NOT EXECUTED** (package section 10):
- **GA-01 to GA-22:** synthetic. They cover outage, rollback, conflict, replay, anchor authentication, pin substitution, self-authorized epochs, recovery epochs, quarantine, re-approval, withdrawal, cache drift, untrusted sources, test-only inputs, module provenance, in-run substitution, and the monotonic D writer.
- **GA-30 to GA-36:** on PARADOX, separately authorized, with TEST keys. They cover the credential inventory, a refused push, HE-1 to HE-6, end-to-end rollback detection on a TEST repository, network outage, restart, and verification with no key connected.
- **STOP conditions,** including: a write-capable credential found (a BLOCKER), and any production class enabled before these decisions.

### 49.9 Status

| Item | Status |
| --- | --- |
| A4-P11 single-account production authority package | **PROPOSED — OWNER DECISION PENDING** |
| GitHub authority publication (G1 or G2) | **PROPOSED**; not provisioned |
| Signed anchor chain (AD-6) | **PROPOSED** |
| High-water rules (HS-0 to HS-X, T1 to T13) | **PROPOSED** |
| RT-1 currency-acquisition change (AD-4) | **PROPOSED — SEPARATE OWNER DECISION**; RT-1 itself unchanged |
| Credential rule CR | **NOT VERIFIED**; credential inventory **UNKNOWN** |
| 48D-1; 48D-2 | **BLOCKED — NEW OWNER DECISION REQUIRED** (this package proposes; it does not decide) |
| PowerShell modules | **Unchanged** |
| P4-1; IC-16; IC-17 | **APPROVED** |
| A4-P4; A4-P11 | Conditional directions; production controls **NOT ESTABLISHED** |
| Production authority | **NOT ESTABLISHED**; resolver **UNAVAILABLE** |
| C1-5 | Implementation acceptance **PENDING** |
| Criterion 6 | **NOT MET** |
| D05-R | **DRAFT — NOT AUTHORIZED FOR EXECUTION** |
| D05-X; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED** |
| EI7E-D05 | **NOT SATISFIED** |
| Runtime gates | **Preserved and mandatory:** drill 0 (PV-6 stays **PARTIAL**); SL6 to SL8; the D1 and V1 runtime write-refusal evidence |
