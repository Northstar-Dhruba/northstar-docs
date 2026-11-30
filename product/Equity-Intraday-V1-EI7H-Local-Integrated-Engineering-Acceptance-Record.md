# Equity Intraday V1 — EI-7H Local Integrated Engineering Acceptance Record

## Status

**Engineering acceptance record, 2026-11-30 (EI-7H H2).** Prepared under the owner's EI-7H H2 authorization of 2026-11-30, against the governance of the [EI-7 Decision Register, section 17](Equity-Intraday-V1-EI7-Decision-Register.md#17-approved-ei7-cf7-synthetic-operator-decisions-2026-11-29). The record of this acceptance in the register is [section 18](Equity-Intraday-V1-EI7-Decision-Register.md#18-ei-7h-local-integrated-acceptance-and-owner-decision-ei7h-d01-2026-11-30).

**EI-7H LOCAL ENGINEERING ACCEPTANCE — CLOSED: PASS WITH DOCUMENTED LIMITATIONS (owner, 2026-11-30: EI7H-FINAL-ACCEPTANCE, made effective by EI7H-D02). EI7H-CI — SATISFIED WITH APPROVED PROVENANCE EXCEPTION (EI7H-D02).** See [section 26.12](#2612-ei7h-d02-and-effective-closure).

> **Note, 2026-11-30 (closure amendment).** The verdict and bullets below record the state when this record was merged (northstar-docs #77, `81a4eff`) and are not rewritten. Since then:
>
> - **Linux CI evidence.** The owner supplied GitHub Actions evidence for northstar-web #10, #11 and #12, and for northstar-api #48 and #49: checkout revisions, sibling revisions and test summaries. It is recorded with its provenance and the engineering cross-checks in [section 26](#26-closure-amendment-2026-11-30-ci-evidence-and-ei7h-final-acceptance).
> - **Gate EI7H-CI, before EI7H-D02: PARTIALLY SATISFIED.**
>   - **Satisfied:** the CI conclusions; the Web CI evidence; the G2 and H1 sibling provenance.
>   - **Open:** design section 17's per-PR sibling-checkout provenance for ten other backend implementation PRs. That is an outstanding governance exception, and it needs an owner authorization ([section 26.8](#268-outstanding-governance-exception-design-section-17-sibling-provenance)).
> - **Owner decision.** The owner approved the acceptance and the intent to close (**EI7H-FINAL-ACCEPTANCE**). That approval is not taken to waive the unverified provenance requirement.
> - **EI7H-D02.** The owner then approved **EI7H-D02** (2026-11-30): a one-time historical backend CI provenance exception for those ten PRs. Gate EI7H-CI is now **SATISFIED WITH APPROVED PROVENANCE EXCEPTION (EI7H-D02)**, and EI-7H is **CLOSED: PASS WITH DOCUMENTED LIMITATIONS** ([section 26.12](#2612-ei7h-d02-and-effective-closure)).
> - **Unchanged.** The scenario classification stays **15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL**, and every accepted limitation and A11Y finding stays in force.

**EI-7H LOCAL INTEGRATED ENGINEERING ACCEPTANCE: PASS WITH DOCUMENTED LIMITATIONS — CONDITIONAL. Formal closure is pending independent CI verification: gate EI7H-CI is OPEN ([section 18](#18-linux-ci-and-gate-ei7h-ci)).**

- **What it covers.** The private, read-only, SYNTHETIC, MODELED Equity Intraday V1 inspection experience, exercised end to end on a development machine through real processes:
  - the EI-7G operator writes a disposable SQLite file;
  - a separately started dedicated E1 process reads it;
  - real loopback HTTP carries the reads;
  - the merged Equity Web renders them in Chrome.
- **Acceptance matrix (24 scenarios):**
  - **15 VERIFIED;**
  - **5 VERIFIED WITH LIMITATION** (N11, N12, N13, N17, N20);
  - **4 PARTIAL** (N03, N08, N18, N19).

  None is FAIL, NOT TESTED or BLOCKED ([section 16](#16-acceptance-matrix-ei7-n01-to-ei7-n24)). Not every scenario is verified.
- **Screen readers.** Narrator and NVDA were **not executed**. The owner deferred that verification for the present private V1 acceptance (**EI7H-D01**, 2026-11-30). That decision is an accepted limitation, not a successful verification ([section 15](#15-accessibility-evidence-and-owner-decision-ei7h-d01)).
- **Linux CI.**
  - **Verified:** every EI-7 backend implementation PR merged into `develop` ran Linux CI (`python-ci.yml` on `ubuntu-latest`), and each post-merge run's job concluded **SUCCESS**, as shown by GitHub job metadata read without authentication.
  - **Not verified:** the northstar-web PRs #10, #11 and #12 cannot be read here (**LINUX_CI_NOT_INDEPENDENTLY_VERIFIED**). For the backend runs, the pytest counts and the checked-out sibling commits were not observable ([section 18](#18-linux-ci-and-gate-ei7h-ci)).
- **WEB-H1-01:** resolved by northstar-web #12 (`1800537`) and revalidated against the merged Web ([section 14](#14-web-h1-01-closure)).
- **Not accepted here:**
  - operational or deployment acceptance (EI7E-D05, the D1 activation, V1);
  - real-market data;
  - broker integration, orders or fills;
  - any trading authority ([section 24](#24-non-authorizations)).

## 1. Acceptance identity

| Item | Value |
| --- | --- |
| Milestone | EI-7H — local integrated synthetic acceptance of EI-7 (H1 harness and evidence; H2 this record) |
| Record | EI-7H H2: engineering acceptance record and development handoff |
| Date | 2026-11-30 (dates are IST unless marked UTC) |
| Governance | [EI-7 Decision Register](Equity-Intraday-V1-EI7-Decision-Register.md), sections 4 and 13 to 17; EI7-CF7-9 ([section 17.10](Equity-Intraday-V1-EI7-Decision-Register.md#1710-ei7-cf7-9-ei-7h-http-and-browser-evidence)) |
| Design | [EI-7 Private API and Web Design v1.0](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md), sections 16, 17, 18, 23.8, 24.14, 25.12, 26.9, 26.15 and 27.9 to 27.11 |
| Data | Synthetic evidence only; MODELED issuances only; disposable files only |
| Platform | Windows 11 development machine (Python 3.13.15; Node with the repository's existing `node_modules`; Google Chrome 158.0.8127.37 `--headless=new`); Linux CI job metadata ([section 18](#18-linux-ci-and-gate-ei7h-ci)) |
| Evidence provenance | H1 tests and checklist merged in northstar-api #49. Engineering runs on 2026-11-29 and 2026-11-30, whose results this record states; the browser-driving scripts and run logs were scratch artifacts, not committed to any repository. No step was performed on the deployment machine |

## 2. Scope

**In scope:**
- **The path:** `northstar-equity-operator journey build` (EI-7G G2) → disposable SQLite → `northstar-equity-api` (EI-7E E1) on 127.0.0.1 → real HTTP → the Equity Web (EI-7F F1 to F4, with WEB-H1-01) → Chrome.
- **The disposable test-built worlds of EI7F-D13:** E1's worlds, T1's persisted REJECTED world, and the N21 and N11 worlds of H1.
- **The real-browser checklist of EI7-CF7-9:**
  - desktop and mobile widths;
  - deep links and history;
  - errors and Retry;
  - the modeled lifecycle and research;
  - historical watermarks;
  - the Futures and legacy regressions.
- **The accessibility review** of 2026-11-30.

**Out of scope:**
- Caddy, basic authentication, gateway routing and network isolation;
- read-only container mounts;
- operational provisioning;
- deployment restart, rollback and recovery (EI7E-D05, D1, V1; design section 27.9);
- real or provider market data;
- ACTUAL issuance, broker integration, orders, fills and positions;
- EI-8 performance claims;
- any Core, Application, Infrastructure, API or Web change (none was made by H2).

## 3. Governing owner decisions

No decision is created by this record except as recorded in the register. Each item is stated with its source.

| Decision | Source |
| --- | --- |
| R-1 to R-12 (2026-11-15); EI7-CF1, CF2, CF4 (2026-11-20); EI7-P1 to P8, EI7-EC1, EI7-FC1 to FC6 (2026-11-21) | Register sections 4 and 13 |
| EI7-CF3, CF5, SI1, SI2; EI7E-D01 to EI7E-D07B (2026-11-28) | Register sections 14 and 15 |
| EI7-CF6-1 to CF6-12; EI7F-D13 to D15 (2026-11-29) | Register section 16 |
| EI7-CF7-1 to CF7-10 (2026-11-29), including N22 local scope (CF7-8) and the EI-7H HTTP-and-browser strategy (CF7-9) | Register section 17 |
| **EI7H-D01** (2026-11-30): screen-reader verification deferred for the present private V1 acceptance | Register [section 18.2](Equity-Intraday-V1-EI7-Decision-Register.md#182-ei7h-d01-screen-reader-verification-deferred); summarized in [section 15.2](#152-owner-decision-ei7h-d01) |

## 4. Repository manifest and merge history

**Baseline.** All six repositories were verified on 2026-11-30 before this record was prepared. Each was on `develop`, with local `develop` equal to `origin/develop` and a clean working tree.

| Repository | `develop` HEAD |
| --- | --- |
| northstar-core | `29bd34a` |
| northstar-application | `1d17499` |
| northstar-infrastructure | `e9b8f28` |
| northstar-api | `a15a631` |
| northstar-web | `1800537` |
| northstar-docs | `94e9884` (this record branches from it) |

**Merges verified on `develop` since register section 17.11** (from the merge commits):

| Slice | Repository | PR | Merge | Feature commit(s) | Merged (UTC) | Date (IST) |
| --- | --- | --- | --- | --- | --- | --- |
| EI-7G G0 | northstar-docs | #76 | `94e9884` | `827e7dc` | 2026-11-29 06:31 | 2026-11-29 |
| EI-7G G1 | northstar-infrastructure | #73 | `e9b8f28` | `b1d95c3` | 2026-11-29 09:22 | 2026-11-29 |
| EI-7G G2 (with the POSIX permission-refusal fix) | northstar-api | #48 | `dcb07a0` | `0f7b56b`, `ab2504b` | 2026-11-29 19:13 | 2026-11-30 |
| WEB-H1-01 | northstar-web | #12 | `1800537` | `0f8387a` | 2026-11-29 21:46 | 2026-11-30 |
| EI-7H H1 | northstar-api | #49 | `a15a631` | `f837f9b` | 2026-11-29 23:27 | 2026-11-30 |

Earlier EI-7 merges are recorded in [register sections 16.16 and 17.11](Equity-Intraday-V1-EI7-Decision-Register.md#1711-ei7-cf7-10-status-reconciliation):
- EI-7C #100;
- EI-7D #70;
- SI-A #101 and SI-B #71;
- EI-7E G #74, P1 #102, P2 #72, E1 #45 and D1-A #46;
- EI-7F F0 #75, F1 #10 and F2 to F4 #11;
- T1 #47.

**Tested tree.** The H1 files merged in `f837f9b` (205, 401 and 714 lines) are the files tested locally on 2026-11-30, on `dcb07a0` with those three files added.

## 5. Approved architecture under test

- **Operator.** `northstar-equity-operator journey build --database PATH`: the only writer, with an explicit absolute development target. It refuses a database that a configured E1 serves, the Futures database, and foreign content (EI7-CF7-2, CF7-3).
- **E1.** The dedicated read-only Equity application (EI7E-D01):
  - its only setting is `NORTHSTAR_EQUITY_SQLITE_PATH`, and it binds to loopback;
  - it serves five GET route families (`/equity/health`, the declared and recorded session views, the detail, research);
  - it never writes (R-4, EI7-CF5).
- **Web.** Hash routes, the session, detail and research views, the persistent caution banner, Retry only for `retryable: true`, and **Load latest** (EI7-CF6).
- **Read consistency.** Lists are pinned to W; the detail is one transaction for issuance and lifecycle. No cross-endpoint atomicity is claimed (EI7-CF4; register section 13.9).

## 6. Evidence sources

| Source | Content |
| --- | --- |
| northstar-api `tests/test_ei7h_local_integrated_acceptance.py` | The 19 H1 tests (P, J, R and N families) |
| northstar-api `tests/equity_h1_fixtures.py` | Process helpers: installed console scripts as separate OS processes, real loopback HTTP without a proxy, bounded waits, the N21 barrier-driven writer and the N11 world builder |
| northstar-api `tests/EI7H_H1_LOCAL_ACCEPTANCE.md` | The browser procedure and checklist W01 to W18 with results, and the resolved defect WEB-H1-01 |
| northstar-api `tests/equity_api_fixtures.py` (`build_worlds`); `tests/equity_t1_fixtures.py` (`build_rejected_world`) | Test-built worlds via the accepted Infrastructure chain (EI7F-D13) |
| northstar-api `tests/test_ei7g_*.py` | G2 operator, cross-process, target-safety and architecture tests |
| northstar-web `src/equity/ui/*.test.tsx`; `src/equity/ui/layout.test.tsx` | Web component (WC) layer evidence; WEB-H1-01 structure tests |
| Engineering runs, 2026-11-29 and 2026-11-30 | Viewport measurements, CDP-driven interactions and the accessibility review. Results are stated here; the artifacts were not committed |
| GitHub REST API (unauthenticated), read 2026-11-30 | CI check-run, job, step and run metadata ([section 18](#18-linux-ci-and-gate-ei7h-ci)) |

## 7. H1 real-process architecture

**Processes.**
- **Operator:** the installed `northstar-equity-operator` runs as its own OS process, in an environment with no `NORTHSTAR_*` setting.
- **E1:** each E1 is a separately started `northstar-equity-api` whose only Northstar setting is `NORTHSTAR_EQUITY_SQLITE_PATH`. It runs on a free 127.0.0.1 port.
- **HTTP:** every request crosses the OS TCP stack with `urllib` and no proxy.

**Bounded lifecycle.**
- Readiness and shutdown waits use the monotonic clock.
- A process that does not stop is killed, and only processes started by the test are signalled.
- No test process outlives its test (`test_h1_r09_…`).

**Worlds.**
- the operator-built journey (twice, in two processes);
- E1's test-built worlds;
- T1's REJECTED world;
- the N21 live-writer world;
- the N11 world.

All are disposable files under pytest temporary directories.

**What H1 does not prove** (design section 27.9; checklist section 1): rendering. That is the browser checklist's job, and jsdom tests are not real-browser evidence. Nor does it prove Caddy, authentication, read-only mounts or deployment restart.

## 8. Operator journey evidence (EI7-N22)

| Claim | Evidence | Result |
| --- | --- | --- |
| An explicit CLI builds the fixed journey, all nine stages recording new facts | `test_h1_p01_the_operator_process_builds_and_an_independent_process_adds_nothing` | PASS. Output includes "SYNTHETIC evidence; MODELED issuance (not an order or fill)" |
| A second, independent process adds nothing; authoritative logical state and row counts are unchanged | `test_h1_p01_…` | PASS (EQUIVALENT or no-new-events outcomes, per EI7-CF7-8) |
| The journey holds legitimate research (NO_SIGNAL, CANDIDATE, REPEAT_QUALIFYING), a recorded version-2 generation (`PROPOSED`), one MODELED, not actionable issuance, and post-issuance lifecycle events (ENTRY_WINDOW_OPENED, ENTRY_ACTIVATED; ACTIVE) | `test_h1_p03_every_get_family_answers_the_journey_exactly`; `test_h1_j01_identities_agree_across_endpoints_and_with_the_operator` | PASS. Identities agree across endpoints and with the operator's reported facts |
| The operator refuses the database that a configured E1 serves; the protection is exercised, never disabled | `test_h1_j03_the_operator_refuses_the_database_a_configured_e1_serves` | PASS |
| G2 layer evidence: target safety, cross-process lock, EI4-D11 architecture | `tests/test_ei7g_synthetic_journey_operator.py`, `test_ei7g_operator_cross_process.py`, `test_ei7g_operator_target_safety.py`, `test_ei7g_operator_architecture.py` | 85 passed, 3 skipped (Windows platform-conditional: case-alias, link-privilege and POSIX-directory-permission cases) |

Fixed identities:

| Item | Value |
| --- | --- |
| Issuance | `eiris1-sha256:450d39807bbc6075f5bf9803c97c9e9524aa5fd6946b33d1b571b7e208cdb2b7` |
| Strategy | `ei7g-synthetic-journey-orb-vwap-volume` |
| Listing | TCS · NSE |
| Trading date | 2026-08-19 |

## 9. E1 HTTP evidence

| Claim | Evidence |
| --- | --- |
| E1 runs as its own loopback process over the built database | `test_h1_p02_e1_runs_as_its_own_loopback_process_over_the_built_database` |
| Every GET family answers the journey exactly: N=W=3; declared complete through 09:44 IST; one MODELED, not actionable issuance with `covered_by_declaration: true` | `test_h1_p03_…` |
| Forbidden performance and execution keys are absent from every 200 response; every body carries the contract id and SYNTHETIC evidence class | The `_ok` helper, applied to every successful read |
| Non-GET methods give 405; `/docs`, `/redoc`, `/openapi.json`, `/analyze`, `/futures/dashboard` and `/health` give 404 | `test_h1_r08_no_write_method_no_documentation_and_no_futures_route_on_e1` |
| A startup failure is bounded; an unconfigured runtime answers `EQUITY_NOT_CONFIGURED` (503, not retryable) on every route | `test_h1_p05_startup_failure_is_bounded_and_the_unconfigured_runtime_is_explicit` |
| Typed not-found and unsupported scope, with nothing invented | `test_h1_r04_unsupported_scope_and_unknown_identities` |

## 10. SQLite non-mutation, idempotency and restart

- **No byte changes, no sidecars.** GETs over the built database change no byte and create no file. The served module fixture compares the folder manifest from startup to shutdown (`test_h1_r01_…`; the `served` fixture).
- **Read-only files.** E1 serves a read-only file (`test_h1_r02_e1_serves_a_read_only_file`).
- **Failures are classified, never repaired:**
  - an absent file, missing table, WAL-mode file and crash image each give `DEPENDENCY_UNAVAILABLE` (503, retryable);
  - foreign bytes give `PERSISTED_AUTHORITY_INVALID` (500);
  - each directory's manifest is unchanged afterwards (`test_h1_r03_storage_failures_are_classified_and_never_repaired`).
- **Idempotency** is shown on authoritative logical state (`test_h1_p01_…`).
- **Restart stability:**
  - a fresh E1 returns identical bytes (`test_h1_p04_a_fresh_e1_process_answers_byte_identically`);
  - again after the N21 writer exits (`test_h1_n21_…`, step 4).

## 11. Research and lifecycle evidence

These distinctions are kept throughout:
- research outcome versus generation disposition;
- generation versus MODELED issuance;
- recorded versus declared;
- lifecycle state versus a trade.

No actual trade, order or fill exists in any world.

| Claim | Evidence |
| --- | --- |
| Persisted REJECTED with stored reasons; generation `NOT_QUERYABLE` (`NO_CANDIDATE_ENTRY`); issuance `NOT_RECORDED`; an unknown strategy's timeline `UNKNOWN`, never NO_SIGNAL | `test_h1_r06_rejected_unknown_and_no_signal_stay_distinct` (T1 world) |
| CLOSED_TARGET (terminal); ACTIVE; RECORDED with an empty timeline and position "0"; INCOMPLETE_EVIDENCE/UNRESOLVED with deficiencies; missing and corrupt cited snapshots as panel statuses while the timeline stays visible; non-SYNTHETIC evidence refused with 409 | `test_h1_r07_lifecycle_and_evidence_states_over_real_processes` |
| Before the covering declaration the issuance is recorded, not declared; N and W stay distinct at W=0 to 3; `WATERMARK_AHEAD` (409) above N and above 2^63−1; malformed W gives 422 | `test_h1_j02_historical_watermarks_over_the_journey_keep_n_and_w_distinct` |
| Session world at W=4: three recorded, none covered, declared view empty; declared order `(issued_at, issuance_id)`; 51 issuances refused with `DISCOVERY_LIMIT_EXCEEDED` in both views; 50 returned at W=51 | `test_h1_r05_session_world_coverage_watermarks_and_discovery_bound` |

## 12. EI7-N11 and EI7-N21

### 12.1 EI7-N11

**Requirement.**
- **Design section 16 and register section 13.4:** `PERSISTED_AUTHORITY_INVALID` or `LIFECYCLE_HISTORY_INVALID`; the whole response fails closed; never an empty list.
- **Revised behaviour (design section 23.8):** covers comparisons 1 to 10 and an unverifiable research timeline, each with HTTP 500.

**Evidence over real processes:**
- `test_h1_r03_…`: foreign bytes give `PERSISTED_AUTHORITY_INVALID` (500, not retryable) on every route, and nothing is written.
- `test_h1_n11_an_invalid_lifecycle_history_fails_the_detail_closed_and_is_never_repaired`:
  - **Construction:** the world is the accepted Infrastructure N11 lifecycle construction, verbatim (northstar-infrastructure `test_n11_corrupt_required_authority_fails_the_whole_detail[lifecycle]`).
  - **Result:** the detail gives 500 `LIFECYCLE_HISTORY_INVALID`, not retryable, with three identical reads. The body is only `contract_id` and `error`, with no lifecycle, issuance or state.
  - **Scope:** another issuance's detail, both lists and the research view still answer 200.
  - **No repair:** the folder manifest is unchanged.

**Layer evidence for the per-comparison coverage:**
- northstar-infrastructure `tests/test_equity_read_only_application_integration.py` (`test_n11_…` cases);
- northstar-application `tests/application_services/test_read_equity_recommendation_detail.py` (`test_d11_a_corrupt_lifecycle_history_fails_the_detail_distinctly`) and `test_equity_read_storage_integrity.py`.

**Browser:** `PERSISTED_AUTHORITY_INVALID` only (checklist W10).

**Status:** VERIFIED WITH LIMITATION ([section 16](#16-acceptance-matrix-ei7-n01-to-ei7-n24)).

### 12.2 EI7-N21

**Requirement** (design section 16; register sections 8.4 and 13.9): "Detail is one transaction for issuance and lifecycle; list then detail may differ by appended events; tests assert prefix stability, not atomicity."

**Evidence:** `test_h1_n21_a_live_writer_appends_and_every_earlier_watermark_keeps_its_prefix`.

**Setup:**
- **Writer:** a live writer process uses the accepted Infrastructure chain (the base world, the real issuer, the declaration recorder, the EI-6B append). It commits each step only when the test releases it through stdin/stdout barriers; nothing depends on timing.
- **Reader:** one E1 process, never restarted between steps.

| Step | What E1 shows |
| --- | --- |
| 1 | N=W=2: TCS recorded and not covered; ACTIVE |
| 2: the writer records a second issuance (sequence 3) | N=W=3; the prefix row is identical; the W=2 views are unchanged except that N is now "3" |
| 3: the writer records a declaration (sequence 4) and appends TCS's target event | N=W=4, both rows covered and declared; the W=2 and W=3 views are unchanged except that N is "4"; the detail read after the list has exactly one more event, with the earlier events unchanged (CLOSED_TARGET) |
| 4: after the writer exits | A fresh E1 gives identical bytes |

Throughout, E1 never changed the file between writer steps.

**Layer evidence:**
- northstar-infrastructure `test_n21_a_list_then_a_detail_may_differ_by_appended_events_and_the_prefix_is_stable`;
- northstar-api `test_p04_repeated_reads_at_one_watermark_are_identical_n21`;
- `test_h1_j02_…` (repeatable at one W).

**Status:** VERIFIED. No atomic cross-endpoint snapshot is claimed.

## 13. Real Web and browser evidence

**Method.**
- **Browser:** Google Chrome 158.0.8127.37 `--headless=new`, against the existing Vite server (unchanged proxy) and a real E1 reading an operator-built disposable database.
- **W01 to W13** (H1 run, 2026-11-30): deep links loaded fresh, with screenshots and rendered DOM.
- **W14 to W18** (continuation run, Web `1800537`): trusted input events dispatched over the Chrome DevTools Protocol by a standard-library client. Nothing was installed: no Playwright, no Cypress. These events are trusted browser input, but **not a person, not a physical device and not a screen reader**.

| Check | Result | Notes |
| --- | --- | --- |
| W01 HTTP through the Vite proxy | PASS | Byte-identical to E1 |
| W02 to W13: chooser, session, W=2, detail, research, T1 REJECTED, unknown strategy, not-found, `WATERMARK_AHEAD`, unmatched link, test-built worlds, E1 stopped, no action controls, legacy and Futures | PASS | Checklist section 3 |
| W14 Click session row → detail → research; Back, Back, Forward, Forward; reload each | PASS | Back restores `?watermark=2` ("at watermark 2"); each reload keeps its URL and content |
| N15 `?watermark=9`, then **Load latest** | PASS | `WATERMARK_AHEAD` with no Retry; the click loads the latest session |
| W15 Typed lookup `tcs`, then corrected `TCS` | PASS | Sent as typed and answered 422 `UNSUPPORTED_SCOPE`; input not echoed; no Retry. `TCS` gives 200 and a canonical shareable link. A keyboard-only repetition also passed (2026-11-30) |
| W16 Retry on `DEPENDENCY_UNAVAILABLE` | PASS | Clicked, and again activated with Enter: both reads re-requested with `?watermark=2` and answered 200; the absent folder was not created by E1 |
| W17 Keyboard | PASS (keyboard) | Every control reached (chooser 10/10, session 10/10, detail 22/22, research 7/7); no keyboard trap; Shift+Tab gives the exact reverse order; visible focus on every stop; Enter and Space activate controls |
| W17 Screen reader | **NOT EXECUTED** | EI7H-D01 ([section 15](#15-accessibility-evidence-and-owner-decision-ei7h-d01)) |
| W18 Device-metrics emulation, 390 × 844, DPR 3, mobile, touch | PASS (emulation) | `innerWidth` 390, no page overflow, banner and key facts visible; touch swipes scroll tables 257–260 px inside their wrappers while the page `scrollX` stays 0 |
| W18 Physical phone | **NOT EXECUTED** | — |

- **Health line (by design).** The health line keeps the result of its one request per opening, and is never polled (EI7-CF6-9). After E1 was swapped underneath a running page it still read "readable"; this is not a defect.
- **N19 time presentation.** On every page examined, each `<time>` element carries a UTC `datetime`, and each IST time has visible UTC text.

## 14. WEB-H1-01 closure

**WEB-H1-01: narrow Equity session and research view overflow.**
- **Found:** by H1 on Web `d9773b3`, at 504 CSS px.
- **Before the fix** (page `scrollWidth` versus viewport):

| View | At 504 and 390 px | At 768 px |
| --- | --- | --- |
| Session | 702 | fits |
| Research | 975 | 983 |
| REJECTED research | 790 | 798 |

  The table wrappers never scrolled.
- **Cause.** `.equity-view` is a grid whose items keep `min-width: auto`, so the `min-width: 640px` tables widened the grid track instead of scrolling.
- **Fix.** `grid-template-columns: minmax(0, 1fr)` on `.equity-view` in `src/equity/ui/equity.css`, with structural tests in `src/equity/ui/layout.test.tsx`. Merged as northstar-web #12 (`1800537`, feature `0f8387a`).
- **Revalidation against the merged Web:**
  - **Coverage:** 15 views at 1348, 768, 504 and 390 CSS px (60 measurements), in same-origin iframes of exact width.
  - **Page:** every measurement has `scrollWidth` equal to `clientWidth` and no element past the viewport.
  - **Tables:** wide tables scroll inside `.equity-table-wrap` (for example, research 312 of 913 px at 390) with every column present.
  - **Facts:** W, "Declaration at W" and the evidence class stay visible.
  - **Desktop:** geometry is unchanged; Futures and legacy are unchanged.
  - **Emulation:** device emulation at 390 × 844 also passed (W18).
- **Status: RESOLVED** at the implementation and local-verification level. No physical phone was tested.

## 15. Accessibility evidence and owner decision EI7H-D01

### 15.1 Evidence actually obtained

**Accessibility review**, 2026-11-30:
- **Method:** the Chrome accessibility tree, DOM semantics and trusted keyboard input over CDP.
- **Pages:** session, detail, research (journey and T1 REJECTED), chooser, the `DEPENDENCY_UNAVAILABLE` state, and the 390 × 844 emulation.
- **Topology deviation:** E1 ran on 127.0.0.1:8011 behind a scratch reverse proxy, because the owner's own E1 occupied 8001. The Web's API base is same-origin, so it read only the disposable database.

| Area | Result |
| --- | --- |
| Design section 26.9 structure: a heading per screen; real hash links; `section` with `aria-labelledby`; `dl` facts; `th scope="col"` on every column; `role="status"` while loading; `role="alert"` for refusals; named controls; visible focus | PASS. One unlabelled `section` exists only in the hidden legacy view |
| Landmarks, names, tables | PASS. Banner, main, two named navigations, named regions and named tables; no unnamed link, button, text box or table; `html lang="en"` |
| Caution banner | PASS. Visible, exact text, role `note`, present in the accessibility tree on every Equity page |
| Error semantics | PASS. "Loading the session…" status first; the refusal is an alert inserted after the load; Retry is a button named "Retry" |
| Keyboard | PASS (see W17) |
| Mobile emulation | PASS. Accessible names identical to desktop; no control obscured |
| **Narrator / NVDA speech** | **NOT EXECUTED.** NVDA is not installed. Narrator exposes no speech log that a program can read, and driving it would mean injecting OS-level keystrokes on the owner's live desktop |
| Actual spoken announcements | **UNVERIFIED** |

The accessibility-tree results are supporting evidence. They are not screen-reader speech verification.

### 15.2 Owner decision EI7H-D01

**OWNER APPROVED — 2026-11-30.**

| Item | Value |
| --- | --- |
| Decision ID | **EI7H-D01** |
| Decision | Skip Windows Narrator and NVDA testing for the current private-use Equity V1 local acceptance |
| Reason (the owner's) | Northstar is currently a private, personal-use platform. The owner does not consider actual screen-reader verification a release-blocking requirement for the present local synthetic V1 acceptance |
| Effect | The acceptance continues with the limitation documented. EI7-N19's screen-reader component is **PARTIAL — OWNER-ACCEPTED LIMITATION** |
| Does not | Establish that screen-reader accessibility passed; cancel accessibility support; certify accessibility; change EI7-N19's wording; waive any other requirement |
| Record | [Register section 18.2](Equity-Intraday-V1-EI7-Decision-Register.md#182-ei7h-d01-screen-reader-verification-deferred) |

### 15.3 Accessibility findings A11Y-01 to A11Y-04

None is a confirmed screen-reader failure. None is resolved, and none is authorized for repair by this record.

| ID | Finding | Evidence level | Severity | Status | Possible future fix |
| --- | --- | --- | --- | --- | --- |
| A11Y-01 | After a view change (link activation, Back/Forward, Retry), focus falls to the document body and the new view is not announced. Keyboard navigation stays usable: the next Tab lands on the new content | Observed in Chrome over CDP; speech impact **unconfirmed** | Moderate | **OPEN — OWNER-ACCEPTED DEFERRAL FOR PRIVATE V1** | Manage focus at view transitions, likely by focusing the new view's heading |
| A11Y-02 | `document.title` stays `northstar-web` on every Equity view | Observed | Low | **OPEN — DEFERRED** | A meaningful title per Equity view |
| A11Y-03 | Repeated accessible names: two "Detail" and two "Research" links per issuance (one per table); three detail tables named "Interval outcomes" | Observed; usability impact unverified | Low | **OBSERVATION — USABILITY IMPACT UNVERIFIED** | Context-specific link and table names, if confirmed necessary |
| A11Y-04 | At narrow widths the research table's scroll box is keyboard-reachable only through Chrome's native focusable scroll containers (generic role, no label of its own); arrow keys scrolled it 320 px | Observed in Chrome; Narrator table navigation untested | Low | **OBSERVATION — DEFERRED PENDING FUTURE ACCESSIBILITY REVIEW** | A labelled, focusable scroll region, if a future review requires it |

## 16. Acceptance matrix EI7-N01 to EI7-N24

**Statuses** (the established acceptance vocabulary):
- **VERIFIED:** local integrated evidence meets the scenario's approved wording for the local scope. That means real processes, plus the real browser where the scenario concerns the Web.
- **VERIFIED WITH LIMITATION:** met locally, with a named part evidenced at layer level only, or owed by a deployment stage.
- **PARTIAL:** part of the approved wording lacks evidence at the integrated layer.

**Evidence references.** "H1" names tests in `tests/test_ei7h_local_integrated_acceptance.py`, by their prefix (`p01` stands for `test_h1_p01_…`). "W" names checklist rows. Layer names follow design section 17.

**Platform.** Unless stated otherwise: Windows 11 local, with Chrome 158 for W rows. The API suite's Linux CI job succeeded, but per-test Linux results were not observable ([section 18](#18-linux-ci-and-gate-ei7h-ci)).

| ID | Approved requirement (source) | Layers | Evidence | Observed | Status | Remaining limitation | Deployment obligation |
| --- | --- | --- | --- | --- | --- | --- | --- |
| EI7-N01 | Persisted NO_SIGNAL shown with its reason; never a rejection, candidate or recommendation (§16; §26.15) | AS, XP, WC, browser | H1 p03; W06 | NO_SIGNAL with `NO_POST_OPENING_RANGE_INTERVAL` | **VERIFIED** | — | — |
| EI7-N02 | Persisted REJECTED and its reasons shown, distinct from NO_SIGNAL (§16; §27.11) | AS, XP, browser | H1 r06 (T1 world); W07 | Two REJECTED entries with stored reasons | **VERIFIED** | — | — |
| EI7-N03 | NOT_ELIGIBLE and UNRESOLVED never inferred; without an exact key, `NOT_QUERYABLE` with reason; never issued; the dispositions distinct in Application types (§23.8); the Web shows only `PROPOSED` or `NOT_QUERYABLE` (§26.15) | AU, PC, IS, AS, WC | H1 p03 (`PROPOSED`), r06 (`NOT_QUERYABLE`, `NO_CANDIDATE_ENTRY`); W06, W07 | Both statuses that E1 can present were exercised | **PARTIAL** | The NOT_ELIGIBLE versus UNRESOLVED distinction rests on Application-type layer evidence, not re-verified by H1; not every disposition was browser-tested | — |
| EI7-N04 | No stored timeline gives UNKNOWN; never "none" or zero; distinct from `NOT_QUERYABLE` (§23.8) | AS, XP, browser | H1 r06; W08 | Timeline `UNKNOWN`; "This is not a no-signal result" | **VERIFIED** | — | — |
| EI7-N05 | Unknown issuance gives a typed not-found; nothing invented (§16) | AS, XP, browser | H1 r04; W09 | 404 `ISSUANCE_NOT_FOUND`; the Web's not-found view | **VERIFIED** | — | — |
| EI7-N06 | `RECORDED` with no events: empty timeline and explicit text; no last-check time (§16) | AS, XP, browser | H1 r07; W10 | `RECORDED`, position "0", `events: []` | **VERIFIED** | — | — |
| EI7-N07 | Recorded before declaration: recorded view `covered_by_declaration: false`, absent from the declared view; undeclared answers 200 with `NONE` (§23.8) | AS, XP, browser | H1 j02, r05; W03, W04 | Matches at W=0 to 3 and on the session world at W=4 | **VERIFIED** | — | — |
| EI7-N08 | Every open state and outcome class rendered with modeled wording; `ACTIVE` never executed or filled (§16) | AU, AS, WC, browser | H1 r07, p03; W05, W10; WC: northstar-web `src/equity/ui/detail.test.tsx` ("shows %s with modeled wording and its outcome class", ten states) | RECORDED, ACTIVE ("Entry activated (modeled)"), CLOSED_TARGET and INCOMPLETE_EVIDENCE/UNRESOLVED over real processes and the browser | **PARTIAL** | The other lifecycle states and outcome classes are WC layer evidence only, not integrated or real-browser evidence | — |
| EI7-N09 | Terminal `INCOMPLETE_EVIDENCE`, outcome class `UNRESOLVED`, deficiencies listed, no exit price (§16) | AS, XP, browser | H1 r07; W10 | As required | **VERIFIED** | — | — |
| EI7-N10 | A missing cited snapshot is an unavailable panel while the verified timeline stays visible (§23.8) | AS, XP, browser | H1 r07; W10 | `UNAVAILABLE`/`EVIDENCE_NOT_FOUND` and `INVALID`/`EVIDENCE_INVALID` panels; timeline CLOSED_TARGET | **VERIFIED** | — | — |
| EI7-N11 | Corrupt persisted authority: `PERSISTED_AUTHORITY_INVALID` or `LIFECYCLE_HISTORY_INVALID`; whole response fails closed; comparisons 1 to 10 (§16; §23.8) | AU, IS, AS, XP | H1 r03, n11; W10; layer tests ([section 12.1](#121-ei7-n11)) | Both public codes over real processes; no partial detail; repeatable; never repaired | **VERIFIED WITH LIMITATION** | Per-comparison coverage is layer evidence; the browser saw only `PERSISTED_AUTHORITY_INVALID` | — |
| EI7-N12 | `DEPENDENCY_UNAVAILABLE`, retryable; the Web offers Retry (§16; §26.15) | AS, XP, browser | H1 r03, p05; W10, W11, W16 | 503 retryable; Retry clicked and Enter-activated, keeping the scope; `EQUITY_NOT_CONFIGURED` without Retry | **VERIFIED WITH LIMITATION** | — | Deployed health (V1) |
| EI7-N13 | `UNSUPPORTED_SCOPE`; never reported as closed or empty; canonical segments (§16; §26.15) | AS, XP, browser | H1 r04, j02; W09, W15 | 422 for BSE, malformed identities, non-canonical strategy encodings and lowercase `tcs`; typed lookup sent as typed and not echoed | **VERIFIED WITH LIMITATION** | — | The D1 gateway admits only canonical symbol characters, so a manual `tcs` would be refused before E1; plus dot-only symbols (D1 activation review; design §27.10) |
| EI7-N14 | Non-SYNTHETIC evidence refuses the whole affected response with 409 `EVIDENCE_CLASS_UNSUPPORTED`; never relabelled (§23.8) | AS, XP, browser | H1 r07; W10 | 409 for the detail and research worlds; content not exposed | **VERIFIED** | — | — |
| EI7-N15 | W > N gives 409; above 2^63−1 gives 409; malformed gives 422; W kept across refresh, navigation and Retry; **Load latest** (§23.8; §26.15) | AS, XP, browser | H1 j02, r05; W04, W14, W16; N15 browser rows | As required | **VERIFIED** | — | — |
| EI7-N16 | Recorded view in sequence order, declared in `(issued_at, issuance_id)`; 50 succeed, 51 refused with 409 and no partial list (§23.8) | AS, XP, browser | H1 r05, p03; W10 | 409 in both views at 51; 50 returned at W=51; declared order checked | **VERIFIED** | — | — |
| EI7-N17 | GET and startup do not write; works on a read-only file; Futures schema never written (§16) | IS, AS, AR, XP | H1 r01, r02, r03, r08, n21 (no E1 write between steps) | No byte, no sidecar | **VERIFIED WITH LIMITATION** | — | Read-only container mount (V1) |
| EI7-N18 | Private access: allow-list equals the OpenAPI templates; unauthenticated and non-GET refused; documentation unreachable; no public bind (§16) | AS, AR | H1 r08, p02 (loopback); E1 layer `api` r01 to r06, i01 to i03 | Local part only: GET only (405), docs and other routes 404, loopback bind | **PARTIAL** | Unauthenticated refusal, the gateway allow-list and isolation are deployment-stage | Caddy, basic auth, `Authorization` stripping, allow-list, namespace isolation (D1, V1) |
| EI7-N19 | URLs survive refresh and back and forward; keyboard and screen-reader access; IST with visible UTC (§16; §26.9) | WC, browser | W14, W17 (keyboard), W18; accessibility review ([section 15](#15-accessibility-evidence-and-owner-decision-ei7h-d01)) | Deep links, history, keyboard and time presentation PASS; accessibility tree PASS | **PARTIAL — OWNER-ACCEPTED LIMITATION (EI7H-D01)** | Narrator and NVDA speech NOT EXECUTED; A11Y-01 to A11Y-04 open | — |
| EI7-N20 | A fresh process returns the same identities, events, order and responses (§16; §27.11) | IS, AS, XP | H1 p04, n21 (step 4); G2 rerun (p01) | Byte-identical | **VERIFIED WITH LIMITATION** | — | Deployment restart (V1) |
| EI7-N21 | Detail one transaction; list then detail may differ by appended events; prefix stability, not atomicity (§16) | PC, IS, XP | H1 n21, j02; layer tests ([section 12.2](#122-ei7-n21)) | Earlier W views unchanged; detail grows by the appended event only | **VERIFIED** | No atomic cross-endpoint snapshot (by contract) | — |
| EI7-N22 | Local synthetic operator acceptance: explicit CLI build; EQUIVALENT rerun with no duplicate writes; stable identities; independent-process repeatability; no HTTP trigger, scheduler or implicit clock; EI4-D11; E1 reads it (§17.9) | SJ, XP, AR | H1 p01, p03, j01, j03, p04; G2 tests | All met locally | **VERIFIED** (local scope, EI7-CF7-8) | — | Operational provisioning is EI7E-D05 and V1, not N22 |
| EI7-N23 | No win rate, P&L, returns, Sharpe or aggregate statistics in any response or page (§16) | AS, WC, browser | `_ok` on every response; H1 r08; W12; accessibility review (no positive claim words) | None found | **VERIFIED** | — | — |
| EI7-N24 | Candidate, proposal, issued recommendation, lifecycle state and trade distinct in types, responses and labels (§16) | AU, AS, WC, browser | H1 j01, p03; W06, W12 | "A candidate is a research result, not a recommendation"; MODELED, not actionable; no action control | **VERIFIED** | — | — |

**Counts:** 24 rows, each ID once.

| Status | Count | Scenarios |
| --- | --- | --- |
| VERIFIED | 15 | N01, N02, N04, N05, N06, N07, N09, N10, N14, N15, N16, N21, N22, N23, N24 |
| VERIFIED WITH LIMITATION | 5 | N11, N12, N13, N17, N20 |
| PARTIAL | 4 | N03, N08, N18, N19 |

## 17. Regression summary

All local results are Windows 11, executed on 2026-11-30. They are local results, not CI results.

| Suite | Revision | Result |
| --- | --- | --- |
| H1 (`test_ei7h_local_integrated_acceptance.py`) | API `dcb07a0` plus the H1 files (equal to `f837f9b`) | **19 passed** |
| Full API pytest | Same | **1,526 passed, 21 skipped**, 0 failed |
| G2 operator (four modules) | Same | 85 passed, 3 skipped |
| E1 (api, codec, SQLite integration, D1-A gateway) | Same | 332 passed |
| T1 | Same | 7 passed |
| CLI | Same | 67 passed |
| Futures (five modules) | Same | 140 passed |
| API Ruff check and format check | Same | Clean (87 files) |
| Infrastructure (read-only application integration, lifecycle, recorded-session reader) | `e9b8f28` | 162 passed |
| Application (detail, storage integrity) | `1d17499` | 110 passed |
| Web Vitest | `1800537` | 777 passed |
| Web ESLint; `tsc -b`; production build | `1800537` | Exit 0; exit 0; built |

## 18. Linux CI and gate EI7H-CI

**Requirement.** Design section 17: "Every implementation PR also needs independent Linux CI with the checked-out sibling commits recorded". Section 18, EI-7H gate: "every EI7-N row evidenced, including independent Linux CI". EI7-CF7-9 keeps this unchanged.

**Source.** Check-run, job, step and run metadata were read on 2026-11-30 from the GitHub REST API **without authentication**. Job logs returned HTTP 403, so the pytest counts and the dependency checkout SHAs could not be read. No credential was used, and no run was repeated.

**Backend post-merge runs.** Workflow `Python CI` (`.github/workflows/python-ci.yml`), job `test`, runner label `ubuntu-latest`. Every job concluded **SUCCESS**.

| Slice | Repository | Merge | Run / job |
| --- | --- | --- | --- |
| EI-7C | northstar-application | `16bb21a` | `44885737723` / `136790494629` |
| SI-A | northstar-application | `090bb54` | `46073735909` / `140756510363` |
| EI-7E P1 | northstar-application | `1d17499` | `46085372309` / `140793599711` |
| EI-7D | northstar-infrastructure | `caa2c46` | `46052566553` / `140687227284` |
| SI-B | northstar-infrastructure | `f65e66a` | `46079325924` / `140774364562` |
| EI-7E P2 | northstar-infrastructure | `8c3090c` | `46167854006` / `141049297689` |
| EI-7G G1 | northstar-infrastructure | `e9b8f28` | `46247074848` / `141296509561` |
| EI-7E E1 | northstar-api | `5dcfe63` | `46178427255` / `141082299226` |
| EI-7E D1-A | northstar-api | `fa02976` | `46189670494` / `141117362796` |
| T1 | northstar-api | `a86dd23` | `46231960380` / `141249513071` |
| EI-7G G2 | northstar-api | `dcb07a0` | `46299660010` / `141461407477` |
| EI-7H H1 | northstar-api | `a15a631` | `46323397915` / `141536506384` |

**PR runs.** These also concluded SUCCESS:
- G1 feature `b1d95c3` (run `46245386157`);
- G2 fix `ab2504b` (run `46299376005`);
- H1 feature `f837f9b` (run `46317339664`, event `pull_request`, job `141517147374`).

**H1 runs in detail** (`f837f9b` PR; `a15a631` post-merge, event `push` on `develop`):
- **Steps:** every step SUCCESS: three sibling checkouts, `uv` sync, Ruff, Ruff format check, **Run Tests** (2 min 44 s and 2 min 14 s).
- **No skips or deselection:** the H1 module contains no skip, `xfail` or `pytestmark`. northstar-api has no pytest configuration or `conftest.py`, and CI runs plain `uv run pytest`. So a successful Run Tests step means every collected H1 test passed on Linux. The count was not observed.

**Not established:**
- **Sibling checkouts.** CI checks out the siblings at `develop`. By timing, the H1 runs (from 22:21 UTC) checked out core `29bd34a`, application `1d17499` (2026-11-27 23:58 UTC) and infrastructure `e9b8f28` (2026-11-29 09:22 UTC): no later commit exists on those branches. **Inferred, not observed.**
- **Pytest summaries** (collected, passed, skipped) of any backend run.
- **northstar-web CI: LINUX_CI_NOT_INDEPENDENTLY_VERIFIED.**
  - The repository has `.github/workflows/frontend-ci.yml` (`ubuntu-latest`; `npm ci`, lint, test), but its GitHub resources answer 404 to unauthenticated reads.
  - So no CI result is verified for #10 (`a68b9fc`), #11 (`d9773b3`) or #12 (`1800537`). Local results are not CI results.

**Gate EI7H-CI: OPEN.**

| Closing condition | Status |
| --- | --- |
| 1. Linux CI SUCCESS recorded for the EI-7 backend implementation merges | **Met** for job conclusions (table above) |
| 2. Linux CI recorded for northstar-web #10, #11 and #12 (PR or post-merge runs of `frontend-ci.yml`): run identifier, tested SHA, conclusion, and the test step's outcome | **Not met.** Requires owner-supplied evidence (run links or log excerpts), or readable access |
| 3. The checked-out sibling commits of the H1 and G2 runs recorded (design section 17), with their pytest summaries | **Not met.** Requires owner-supplied log excerpts. Alternatively, an owner decision accepting the timing inference as a provenance limitation, as EI-6C did (EI-6C record, section 7.3, condition 4) |
| 4. A dated owner decision closing EI-7H | **Pending** |

A run that failed, was skipped or cannot be identified is not closure evidence. Nothing here is inferred from local results.

> **Note, 2026-11-30 (closure amendment).** The table above records the gate as it stood when this record was merged.
> - **Met:** conditions 2 and 3, on owner-supplied evidence.
> - **Met for intent:** condition 4 (EI7H-FINAL-ACCEPTANCE).
> - **Still open:** design section 17's per-PR sibling provenance for ten other backend PRs. Gate EI7H-CI is therefore **PARTIALLY SATISFIED** ([section 26.9](#269-gate-ei7h-ci-disposition)).
> - **After EI7H-D02:** the gate is **SATISFIED WITH APPROVED PROVENANCE EXCEPTION** ([section 26.12](#2612-ei7h-d02-and-effective-closure)).

## 19. Accepted and documented limitations

**Engineering limitations:**

| ID | Limitation | Basis |
| --- | --- | --- |
| H-L1 | Narrator and NVDA speech not executed; spoken announcements unverified | **Owner-accepted** (EI7H-D01) |
| H-L2 | A11Y-01 to A11Y-04 open at their stated evidence levels ([section 15.3](#153-accessibility-findings-a11y-01-to-a11y-04)) | A11Y-01 owner-accepted deferral; the others deferred or observations |
| H-L3 | N03: the NOT_ELIGIBLE versus UNRESOLVED distinction is layer evidence only | Documented here |
| H-L4 | N08: lifecycle states beyond the four integrated ones are WC layer evidence only | Documented here |
| H-L5 | N11: per-comparison coverage is layer evidence; the browser saw only `PERSISTED_AUTHORITY_INVALID` | Documented here |
| H-L6 | No physical phone; 390 px evidence is iframe layout plus device-metrics emulation | Documented here |
| H-L7 | Browser evidence from headless Chrome 158 only (no other browser engine); the browser-driving scripts are not committed | Documented here |
| H-L8 | Gate EI7H-CI open ([section 18](#18-linux-ci-and-gate-ei7h-ci)) | **Blocks formal closure** |
| H-L9 | Local results are Windows only; Linux per-test results are not observed | Documented here |

**Carried forward:** EI-6B E1 to E9 and EI-6C L1 to L13 stay in force. So do the boundaries of register section 17.16: single host; synthetic only; MODELED only; no cross-connection atomicity; no durable monitoring-run provenance.

## 20. Outstanding engineering risks and follow-ups

None of these is authorized by this record.

| ID | Item |
| --- | --- |
| H-F1 | Screen-reader verification (procedure prepared during the 2026-11-30 review; not executed), if the owner later requires it |
| H-F2 | Repairs for A11Y-01 and A11Y-02, which would need a separately authorized northstar-web slice |
| H-F3 | Integrated or browser evidence for the remaining lifecycle states (N08) and dispositions (N03), if required |
| H-F4 | Web CI evidence (gate EI7H-CI, condition 2) |
| H-F5 | Recording the CI dependency provenance (design section 17; EI-6C L12) |

## 21. Deployment-stage obligations

Open; none is closed by EI-7H. From design section 27.10 and register sections 15.4, 15.6, 15.10 and 16.17:
- **EI7E-D05:** the operational Equity database source, provisioning ownership, recovery, and the rollback-journal controls.
- **EI-7E D1:** activating the staged overlay; pinning the Caddy image; basic authentication; removing the `Authorization` header upstream; the route allow-list; the gateway's decoding and 404 shape; dot-only symbols; manual non-canonical lookups refused at the gateway; namespace isolation.
- **EI-7E V1:** the read-only mount; restart coupling; SSH-tunnel reachability; health; rollback; the Futures regression; operational access restrictions.

**Operational Equity exposure stays prohibited until EI7E-D05 is satisfied.**

## 22. Engineering verdict and milestone status

**EI-7H LOCAL INTEGRATED ENGINEERING ACCEPTANCE: PASS WITH DOCUMENTED LIMITATIONS — CONDITIONAL: ENGINEERING ACCEPTANCE EVIDENCE COMPLETE EXCEPT REQUIRED CI VERIFICATION (gate EI7H-CI OPEN).**

| Layer | Status |
| --- | --- |
| A. Implemented and locally tested | **DONE.** Operator, persistence, E1 and Web integrated over real processes; N11 and N21 real-process evidence; the local suites pass; WEB-H1-01 resolved; history, Retry, keyboard and mobile emulation pass |
| B. Accepted and documented limitations | **RECORDED.** H-L1 to H-L9 ([section 19](#19-accepted-and-documented-limitations)); EI7H-D01 |
| C. Operational acceptance (EI7E-D05, D1, V1) | **NOT AUTHORIZED; NOT COMPLETED** |

| Milestone | Status |
| --- | --- |
| EI-7G G0, G1, G2 | Merged (#76, #73, #48) |
| WEB-H1-01 | Merged (#12); resolved |
| EI-7H H1 | Merged (#49) |
| EI-7H H2 | This record: **READY FOR OWNER REVIEW**, uncommitted |
| Gate EI7H-CI | **OPEN** |
| Formal EI-7H closure (owner decision) | **PENDING** on gate EI7H-CI |

**Engineering recommendation:** supply the Web CI evidence and the H1 and G2 log excerpts (or decide on the provenance limitation), then record a dated owner closure decision. Until then, EI-7H is not formally closed.

> **Note, 2026-11-30 (closure amendment).** The recommendation above was followed for the Web, G2 and H1 evidence, and the owner approved the acceptance (EI7H-FINAL-ACCEPTANCE). The CONDITIONAL verdict above is kept as the historical H2 status. [Section 26.11](#2611-verdict-milestone-status-and-boundaries) records the state before EI7H-D02 (approved, closure pending). The current status, **CLOSED: PASS WITH DOCUMENTED LIMITATIONS**, is in [section 26.12](#2612-ei7h-d02-and-effective-closure).

## 23. Handoff and next gates

**Where Northstar stands**, subject to the limitations above and gate EI7H-CI.

**Complete for the approved local synthetic V1 scope:**
- synthetic Equity recommendation generation;
- immutable research and recommendation evidence;
- MODELED issuance and lifecycle;
- the deterministic operator-built demonstration journey;
- the dedicated read-only Equity API;
- the Equity Web for the approved V1 scope;
- local process-level integration;
- local browser and responsive verification;
- the H1 harness, with N11 and N21 real-process acceptance.

**Not complete:**
- real-market Equity data (EI-9);
- broker execution, order or fill reconciliation;
- operational database provisioning (EI7E-D05);
- D1 gateway activation;
- private deployment acceptance (V1);
- deployment read-only mounts, recovery and rollback;
- historical performance evaluation (EI-8);
- forward observation and operational acceptance (EI-10);
- screen-reader verification.

**This is not a trading-ready platform.**

**Next decision points**, each needing a separate owner decision; none is authorized here:
1. Close gate EI7H-CI, and record the EI-7H closure decision.
2. EI7E-D05: operational database authority.
3. EI-7E D1 activation (after EI7E-D05).
4. EI-7E V1, on the deployment machine.
5. Later Equity milestones, per the product specification roadmap: EI-8, EI-9 (data-rights gate D16) and EI-10.

**The development machine and the deployment machine stay separate.**

## 24. Non-authorizations

This record authorizes nothing beyond its documentation, and no reading of it may extend that. In particular, it does not authorize:
- any code, test, Web, infrastructure, configuration or deployment change;
- EI7E-D05, the D1 activation or V1;
- operator use on a deployment or operational database;
- real or provider market data;
- ACTUAL issuance, broker integration, orders, fills, positions or trading;
- a scheduler;
- HTTP writes;
- EI-8 metrics;
- A11Y repairs;
- new browser-automation dependencies.

It does not change EI7-N19 or any other scenario's wording, and does not waive any requirement other than through EI7H-D01's stated scope.

## 25. Related documents and source references

- [EI-7 Decision Register](Equity-Intraday-V1-EI7-Decision-Register.md), sections 13 to 18
- [EI-7 Private API and Web Design v1.0](../architecture/Equity-Intraday-V1-EI7-Private-API-and-Web-Design-v1.0.md), sections 16 to 18, 23.8, 24.14, 25.12, 26.9, 26.15, 27.9 to 27.11 and 28
- [Equity Intraday V1 Product Specification](Equity-Intraday-V1-Product-Specification.md), section 12.1 (refined milestone sequence, EI-0 to EI-10)
- [EI-6C Engineering Acceptance Record](Equity-Intraday-V1-EI6C-Lifecycle-Monitoring-and-Snapshot-Selection-Engineering-Acceptance-Record.md), section 7 (the CI-evidence pattern)
- [EI-4 Decision Register, section 15](Equity-Intraday-V1-EI4-Decision-Register.md#15-ei-4-closure-dispositions-2026-11-12) (the pending-CI closure pattern)
- northstar-api `tests/test_ei7h_local_integrated_acceptance.py`, `tests/equity_h1_fixtures.py`, `tests/EI7H_H1_LOCAL_ACCEPTANCE.md` (merged in #49, `a15a631`)
- northstar-web `src/equity/ui/equity.css`, `src/equity/ui/layout.test.tsx` (merged in #12, `1800537`)

## 26. Closure amendment (2026-11-30): CI evidence and EI7H-FINAL-ACCEPTANCE

- **Relation to sections 1 to 25.** Those sections record the state when this record was merged (northstar-docs #77, `81a4eff`) and are not rewritten. Their CONDITIONAL verdict stays as historical status.
- **Scope.** This section records only:
  - the owner-supplied CI evidence;
  - the engineering cross-checks of that evidence;
  - the disposition of gate EI7H-CI;
  - the owner's acceptance decision;
  - the one governance exception that still needs an owner authorization.

  It repeats no acceptance evidence, and it changes no scenario classification.

### 26.1 Owner decision EI7H-FINAL-ACCEPTANCE

**OWNER APPROVED — 2026-11-30.**

**EI-7H — APPROVED: PASS WITH DOCUMENTED LIMITATIONS.**

| Item | Value |
| --- | --- |
| Decision ID | **EI7H-FINAL-ACCEPTANCE** (the milestone final-acceptance pattern of EI6C-FINAL-ACCEPTANCE; distinct from EI7H-D01, which is unchanged) |
| Date | 2026-11-30 |
| Status | **APPROVED** |
| Verdict | **PASS WITH DOCUMENTED LIMITATIONS** |
| Source | The owner's EI-7H final CI reconciliation and formal closure instruction, 2026-11-30 |
| Scope accepted | The local integrated engineering acceptance of the private, synthetic Equity V1 experience, based on the merged implementation, the H1 and H2 evidence, the owner-supplied Linux CI results and the explicitly accepted limitations |
| Accepted limitations | N03 partial integrated generation-state coverage; N08 partial integrated lifecycle-state coverage; N18 deferred deployment-specific access verification; N19 deferred actual screen-reader verification (EI7H-D01); A11Y-01 to A11Y-04 as findings and observations; the documented lower-layer, browser-platform and evidence-provenance limitations ([section 26.10](#2610-limitations-retained)) |
| Scenario classification | Unchanged: **15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL** ([section 16](#16-acceptance-matrix-ei7-n01-to-ei7-n24)). The approval does not claim that every EI7-N scenario is fully VERIFIED |
| Closure intent | The owner authorizes formal EI-7H local engineering closure |
| Effect as recorded | The approval is **not presumed** to waive the unverified design section 17 requirement: per-PR Linux CI with the checked-out sibling commits recorded. That requirement stays open for ten backend implementation PRs ([section 26.8](#268-outstanding-governance-exception-design-section-17-sibling-provenance)). Formal closure takes effect when that exception is closed |
| Does not authorize | Operational Equity database provisioning (EI7E-D05); D1 private-gateway activation; V1 deployment acceptance; real-market data or trading; broker execution; real orders or fills; any code or deployment change |
| Platform | Private use; synthetic only; MODELED only, for the accepted scope |

### 26.2 Evidence provenance

- **Owner-supplied.** The owner reviewed the GitHub Actions jobs, whose logs need a signed-in account, and supplied:
  - the run identifiers;
  - the checkout revisions;
  - the sibling revisions (API);
  - the test summaries;
  - the job conclusions;
  - the runner operating system, **Ubuntu 26.04.1 LTS**, confirmed by the owner. The job metadata label is `ubuntu-latest`.

  Engineering did not read any job log.
- **Engineering cross-checks, 2026-11-30.** Read-only, without credentials:
  - **GitHub REST API (northstar-api):** each run's event, head SHA and creation time; each job's step timings; the parents and tree of each supplied checkout commit.
  - **Local clones:** the sibling `develop` commits, and the number of Web test files at each merged commit.
  - **northstar-web:** its GitHub resources answer 404 without authentication, so the Web runs could not be cross-checked there.

### 26.3 Web CI evidence

Workflow `Frontend CI` (`.github/workflows/frontend-ci.yml`), job `build`: `npm ci`, lint, test, production build. It checks out no sibling repository, so the design section 17 sibling-commit requirement does not apply to it.

| PR | Merge (feature) | Run (owner-supplied) | Checkout SHA (owner-supplied) | Test summary (owner-supplied) | Conclusion |
| --- | --- | --- | --- | --- | --- |
| #10 Equity transport (EI-7F F1) | `a68b9fc59b8b00853de1731cc2e2b8392c9eb137` (`d3027f8d6e59e6dab52e37e79513facb7731fb41`) | `46198288802` | `356d186979a3e0758a561a573005ef41b84ca016` | 10 files, 560 tests passed, 14.03 s | **SUCCESS** (tests, lint, build) |
| #11 Equity inspection Web (EI-7F F2 to F4) | `d9773b31963865a15e297e5033bc666baa578241` (`7dcd3190c5adf9f0df82c04286f394d98b7d0c27`) | `46200727354` | `654fe0b037efa414b11b2ae0622d48407a0d6af2` | 16 files, 774 tests passed, 19.99 s | **SUCCESS** (tests, lint, build) |
| #12 WEB-H1-01 | `1800537d3556831f46b6a5ce459fc8b45e545995` (`0f8387a43514f2d382565d7eb67eabad603fe344`) | `46313861492` | `0381dc6e641bcb2257fbd25f57d2d48f13f7cb43` | 17 files, 777 tests passed, 34.75 s | **SUCCESS** (tests, lint, build) |

**Cross-checks:**
- **Checkout SHAs.** None equals its merge or feature commit, and none exists in the local clone. That is consistent with `pull_request` runs, which check out GitHub's synthetic merge commit (`refs/pull/N/merge`). Neither the event nor the synthetic commit could be verified for the Web.
- **Test files.** The test-file counts at the merged commits are 10, 16 and 17, equal to the supplied summaries.
- **Local totals.** The 774 and 777 totals equal the local Windows Vitest totals: 774 as reported by the H1 run before WEB-H1-01, and 777 after it (section 17).

### 26.4 Backend CI evidence: EI-7G G2 (#48) and EI-7H H1 (#49)

Workflow `Python CI` (`.github/workflows/python-ci.yml`), job `test`. Run events, heads, jobs and step timings are from GitHub metadata. The checkouts and pytest summaries are owner-supplied.

| Item | EI-7G G2 (#48) | EI-7H H1 (#49) |
| --- | --- | --- |
| PR run | `46299376005` (job `141460532664`): `pull_request`, head `ab2504b0787d004bd76ef00db7cc30612dd53cbd`, created 19:10:23 UTC; Run Tests step 107 s; **SUCCESS** | `46317339664` (job `141517147374`): `pull_request`, head `f837f9bd603ade6ddee021761c6b3f8262887eb4`, created 22:21:35 UTC; Run Tests step 164 s; **SUCCESS** |
| Post-merge push run | `46299660010` (job `141461407477`): `push` on `develop`, head `dcb07a0b1525109c573ce66b180fec7a0e2fd499`; Run Tests step 96 s; **SUCCESS**. No pytest summary observed or supplied for it | `46323397915` (job `141536506384`): `push` on `develop`, head `a15a6319cde7a8242d4b574c2c479f63e6264c1d`; Run Tests step 134 s; **SUCCESS**. No pytest summary observed or supplied for it |
| API checkout (owner-supplied) | `d06dbcae3de840cf100075cfbf0eb84877e4a061`: GitHub's synthetic merge of `ab2504b` into `a86dd23`, created 19:10:22 UTC | `860d12d1b39886ff538c4225f0e502774e126547`: GitHub's synthetic merge of `f837f9b` into `dcb07a0`, created 22:21:33 UTC |
| Tree of the checkout versus the merge commit | Identical to `dcb07a0` (tree `10838845bff1…`) | Identical to `a15a631` (tree `6ead91246deb…`) |
| Core checkout (owner-supplied) | `29bd34ac97810e6b471ed6c2ba4618ebaa57d9c6` | `29bd34ac97810e6b471ed6c2ba4618ebaa57d9c6` |
| Application checkout (owner-supplied) | `1d17499d0fdf7b70207a7786bc71f6dbac452858` | `1d17499d0fdf7b70207a7786bc71f6dbac452858` |
| Infrastructure checkout (owner-supplied) | `e9b8f2863659f8583d7b539d22f7188ff77662b2` | `e9b8f2863659f8583d7b539d22f7188ff77662b2` |
| Pytest (owner-supplied) | **1,388 passed, 140 skipped** in 105.11 s, attributed to the PR run (**inferred**, section 26.5) | **1,407 passed, 140 skipped** in 162.17 s, attributed to the PR run (**inferred**, section 26.5) |

### 26.5 Pytest attribution to the PR runs (inferred)

The supplied checkouts and pytest summaries are attributed to the **PR runs**. The attribution is inferred, and stays inferred until the PR-run logs are read.

**Basis**, from GitHub metadata:
- **Checkouts.** Each supplied API checkout is a synthetic PR merge commit. It was created one second (G2) and two seconds (H1) before its PR run, and a `push` run checks out its own head commit instead.
- **Durations.** The supplied pytest durations (105.11 s; 162.17 s) are longer than the push runs' entire Run Tests steps (96 s; 134 s), so they cannot come from those runs. They fit the PR runs' Run Tests steps (107 s; 164 s).

**Push runs.** The post-merge push runs are recorded separately, as job-level **SUCCESS** only. No pytest summary is attributed to them.

**History.** The first closure instruction gave the push-run identifiers alongside the PR-run data. The owner corrected the run mapping on review (2026-11-30).

**What was tested.** Each synthetic merge has exactly the tree of the corresponding merge commit on `develop`. So the PR runs tested the merged code.

### 26.6 Sibling checkout provenance

- **Same in both runs.** The core, application and infrastructure revisions are identical in the G2 and H1 runs.
- **Same as the baseline.** They equal each repository's `develop` HEAD at both run times and on 2026-11-30, and they equal the H2 baseline (section 4).
- **What changes.** For **#48 and #49**, design section 17's sibling-commit recording is now supported by owner-supplied checkout revisions, from runs attributed by inference (section 26.5).

### 26.7 Linux versus local test counts

| Execution | Tree | Passed | Skipped | Total |
| --- | --- | --- | --- | --- |
| Local Windows 11, full API suite (section 17) | `dcb07a0` plus the H1 files (the tree of `a15a631`) | 1,526 | 21 | 1,547 |
| Linux, H1 PR run (owner-supplied; attribution inferred) | `860d12d` (tree of `a15a631`) | 1,407 | 140 | 1,547 |
| Linux, G2 PR run (owner-supplied; attribution inferred) | `d06dbca` (tree of `dcb07a0`) | 1,388 | 140 | 1,528 |

- **H1 adds 19.** The H1 run has 19 more passed tests and 19 more collected tests than the G2 run, with the same 140 skips. That is consistent with the 19-test H1 module, which has no skip mechanism, passing on Linux. The per-test results were not observed.
- **Unexplained skip difference.** On the same tree, Linux skips **119 more tests** than Windows (140 against 21). Its cause has not been independently established, and no skip reason is assumed. **Not all 1,547 tests executed on Linux.** The 119 tests skipped there ran only on Windows.

### 26.8 Outstanding governance exception: design section 17 sibling provenance

**Requirement.**
- **Design section 17:** "Every implementation PR also needs independent Linux CI with the checked-out sibling commits recorded".
- **Design section 18** (EI-7H gate): "every EI7-N row evidenced, including independent Linux CI".

**Two parts, kept distinct:**

| Part | EI-7 backend implementation PRs | Status |
| --- | --- | --- |
| Successful Linux CI conclusion | All twelve: the post-merge push runs of northstar-application #100, #101, #102; northstar-infrastructure #70, #71, #72, #73; northstar-api #45, #46, #47, #48, #49 (section 18) | **Met** (job metadata) |
| Checked-out sibling commits recorded | #48 and #49 | **Met** on owner-supplied evidence (section 26.6) |
| Checked-out sibling commits recorded | The other ten: #100 (`16bb21a`), #101 (`090bb54`), #102 (`1d17499`), #70 (`caa2c46`), #71 (`f65e66a`), #72 (`8c3090c`), #73 (`e9b8f28`), #45 (`5dcfe63`), #46 (`fa02976`), #47 (`a86dd23`) | **NOT MET.** Neither supplied nor observed; their workflows check out siblings at `develop` at run time. Their pytest summaries are likewise not recorded |

> **Note, 2026-11-30 (EI7H-D02).** The status below records the state before the owner's decision. The exception was then authorized as **EI7H-D02**, by way 2 below ([section 26.12](#2612-ei7h-d02-and-effective-closure)). The missing sibling commits and pytest summaries stay unverified.

**Status: OUTSTANDING GOVERNANCE EXCEPTION — owner authorization required.**
- EI7H-FINAL-ACCEPTANCE is not presumed to waive this mandatory requirement.
- Engineering does not record it as satisfied.

**Ways to close it** (either one):
1. **Evidence.** Owner-supplied job-log excerpts of the checkout steps, with the pytest summaries, for each of the ten PRs (PR or post-merge runs). These would be recorded as for #48 and #49.
2. **Decision.** A dated owner decision that explicitly authorizes the exception: it accepts that design section 17's sibling-commit recording is not met for these ten PRs, and states its basis. The basis would be job-level SUCCESS, and sibling checkouts of `develop`, inferable by timing but not observed. The proposed identifier is **EI7H-D02**. This is a proposal only; it is not approved.

### 26.9 Gate EI7H-CI disposition

| Closing condition (section 18) | Disposition |
| --- | --- |
| 1. Linux CI SUCCESS for the EI-7 backend implementation merges | **Met** (job conclusions; section 18) |
| 2. Linux CI for northstar-web #10, #11 and #12 | **Met on owner-supplied evidence** (section 26.3) |
| 3. The checked-out sibling commits of the H1 and G2 runs, with pytest summaries | **Met on owner-supplied evidence** (sections 26.4 to 26.6). Attribution to the PR runs is inferred |
| 4. A dated owner decision closing EI-7H | **Approved** (EI7H-FINAL-ACCEPTANCE); takes effect when the exception below is closed |
| Design section 17: sibling commits recorded for every implementation PR | **Open** for ten backend PRs: the outstanding governance exception (section 26.8) |

**EI7H-CI — PARTIALLY SATISFIED.**
- **Satisfied:** the CI conclusions, the Web evidence, and the G2 and H1 provenance.
- **Open:** the design section 17 per-PR sibling provenance of the ten other backend PRs, which needs an owner authorization.

### 26.10 Limitations retained

- **H-L1 to H-L7 and H-L9 (section 19)** stay in force: the screen reader, the A11Y findings, the N03, N08 and N11 layer-only parts, no physical phone, Chrome only and uncommitted browser scripts, and Windows-only local results.
- **H-L8 (gate EI7H-CI open)** is narrowed to the exception of section 26.8.
- **New limitations:**

| ID | Limitation |
| --- | --- |
| H-L10 | Linux skips 119 more API tests than Windows on the same tree (140 against 21); the cause is not established, and those tests ran only on Windows |
| H-L11 | The CI test summaries and checkout revisions are owner-supplied, not engineering-observed. The attribution of the G2 and H1 pytest summaries to the PR runs is inferred (section 26.5). The Web runs could not be cross-checked on GitHub |
| H-L12 | The ten other backend implementation PRs have no recorded sibling checkouts or pytest summaries. This is **not an accepted limitation**: it is the outstanding governance exception of section 26.8 |

- **Accessibility and scenario-level limitations** are unchanged:
  - A11Y-01 is an open, owner-accepted deferral for private V1;
  - A11Y-02 is open and deferred;
  - A11Y-03 and A11Y-04 are observations;
  - N03, N08, N18 and N19 stay PARTIAL and are accepted by EI7H-FINAL-ACCEPTANCE.

### 26.11 Verdict, milestone status and boundaries

> **Note, 2026-11-30 (EI7H-D02).** This subsection, with sections 26.9 and 26.10, records the state before EI7H-D02 and is kept as dated history. Where they differ, [section 26.12](#2612-ei7h-d02-and-effective-closure) supersedes them.

**EI-7H LOCAL ENGINEERING ACCEPTANCE: PASS WITH DOCUMENTED LIMITATIONS — APPROVED BY THE OWNER (EI7H-FINAL-ACCEPTANCE, 2026-11-30).**

**Formal closure: PENDING** one further owner authorization, of the design section 17 sibling-provenance exception (section 26.8). When that exception is closed, the status becomes **EI-7H LOCAL ENGINEERING ACCEPTANCE — CLOSED: PASS WITH DOCUMENTED LIMITATIONS**.

| Milestone | Status |
| --- | --- |
| EI-7G G0, G1, G2; WEB-H1-01; EI-7H H1 | Merged (#76, #73, #48, #12, #49) |
| EI-7H H2 | Merged (northstar-docs #77, `81a4eff`) |
| EI7H-FINAL-ACCEPTANCE | **APPROVED — 2026-11-30** |
| Gate EI7H-CI | **PARTIALLY SATISFIED** (section 26.9) |
| Design section 17 sibling provenance, ten backend PRs | **OUTSTANDING GOVERNANCE EXCEPTION — owner authorization required** |
| Formal EI-7H local engineering closure | **PENDING** that authorization |
| EI7-N01 to EI7-N24 | 15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL (unchanged) |
| EI7E-D05; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED; NOT COMPLETED** |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |

**Boundaries.**
- This is a local engineering acceptance of a private, synthetic, MODELED experience on a development machine.
- It authorizes nothing in [section 24](#24-non-authorizations), and the deployment-stage obligations of [section 21](#21-deployment-stage-obligations) stay open.
- The development and deployment machines stay separate.

**Handoff.**
1. Close the section 17 exception, by evidence or by an owner decision.
2. Record the closure as effective.
3. Then, each by its own owner decision: EI7E-D05, the EI-7E D1 activation, and EI-7E V1.

### 26.12 EI7H-D02 and effective closure

**EI7H-D02.** On **2026-11-30** the owner approved **EI7H-D02: Historical Backend CI Provenance Exception**. Its authoritative entry is [register section 19.5](Equity-Intraday-V1-EI7-Decision-Register.md#195-ei7h-d02-historical-backend-ci-provenance-exception), summarized here:

- **Scope.** A one-time, historically scoped exception for exactly ten merged backend implementation PRs:
  - northstar-application #100, #101, #102;
  - northstar-infrastructure #70, #71, #72, #73;
  - northstar-api #45, #46, #47.
- **What is accepted.** Their previously established successful independent Linux CI workflow conclusions (section 18), despite incomplete historical per-PR sibling-checkout SHA records and detailed pytest summaries.
- **What is not claimed.** Their sibling commits and pytest summaries stay **unverified**. They are not newly verified, observed or inferred here.
- **What is not changed.** Design section 17 is unchanged, and future implementation PRs must still meet it. EI7H-D02 is not a general or recurring waiver, and it authorizes nothing operational.

**EI7H-CI final disposition: SATISFIED WITH APPROVED PROVENANCE EXCEPTION (EI7H-D02).**

| Part | Basis | Status |
| --- | --- | --- |
| Successful Linux CI execution | Job conclusions for all twelve EI-7 backend implementation merges (section 18); Web #10 to #12, owner-supplied (section 26.3) | **Met** |
| Complete provenance, owner-supplied | Web #10 to #12: runs, checkouts, test summaries (section 26.3). API #48 and #49: PR-run checkouts, identical sibling checkouts, pytest summaries (sections 26.4 to 26.6), with the attribution to the PR runs **inferred** (section 26.5). Post-merge push runs `46299660010` and `46323397915` are recorded as SUCCESS only | **Met on owner-supplied evidence** |
| Historical provenance accepted by exception | The ten PRs above: job-level SUCCESS only; sibling commits and pytest summaries not recorded (section 26.8) | **Accepted by EI7H-D02, not verified** |
| Dated owner closure decision | EI7H-FINAL-ACCEPTANCE (2026-11-30), made effective by EI7H-D02 (2026-11-30) | **Met** |

Retained qualifications: H-L10 (Linux skips 119 more tests than Windows, cause not established) and H-L11 (owner-supplied evidence; inferred attribution). H-L12 is now the documented subject of EI7H-D02. It is not resolved by verification.

**EI-7H LOCAL ENGINEERING ACCEPTANCE — CLOSED: PASS WITH DOCUMENTED LIMITATIONS.**

| Item | Status |
| --- | --- |
| EI7H-FINAL-ACCEPTANCE | **APPROVED — 2026-11-30**; effective |
| EI7H-D02 | **APPROVED — 2026-11-30** |
| Gate EI7H-CI | **SATISFIED WITH APPROVED PROVENANCE EXCEPTION (EI7H-D02)** |
| EI-7H local engineering closure | **CLOSED: PASS WITH DOCUMENTED LIMITATIONS** (2026-11-30) |
| Historical statuses | The H2 CONDITIONAL verdict (sections 18 and 22) and the pre-EI7H-D02 PARTIALLY SATISFIED and closure-pending states (sections 26.8 to 26.11) are kept as dated records |
| EI7-N01 to EI7-N24 | Unchanged: 15 VERIFIED, 5 VERIFIED WITH LIMITATION, 4 PARTIAL, 0 failed. N03, N08, N18 and N19 stay PARTIAL; N19's screen-reader verification is owner-deferred (EI7H-D01), and Narrator and NVDA were not executed |
| A11Y-01 to A11Y-04 | Unchanged, at their recorded evidence levels (section 15.3); repairs not authorized |
| EI7E-D05; EI-7E D1 activation; EI-7E V1 | **NOT AUTHORIZED**; separately gated |
| Operational Equity exposure | **Prohibited** until EI7E-D05 is satisfied |

**Scope.** Local synthetic engineering acceptance of the private, MODELED Equity V1 experience on a development machine.

**Not authorized:**
- operational database provisioning (EI7E-D05);
- D1 private-gateway activation;
- V1 deployment acceptance;
- broker integration or execution;
- real trading, orders or fills;
- production market-data acceptance.

The development and deployment machines stay separate.

**Handoff.** The next decision point is **EI7E-D05**, the operational Equity database authority. It is followed by the EI-7E D1 activation and EI-7E V1. Each needs its own owner decision.
