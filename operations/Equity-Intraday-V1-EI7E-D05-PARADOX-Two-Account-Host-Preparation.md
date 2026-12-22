# Equity Intraday V1 — EI7E-D05 PARADOX Two-Account Host Preparation

## Status

| Item | Status |
| --- | --- |
| **V1 applicability, 2026-12-23** | **TWO-ACCOUNT EXECUTION PLAN SUPERSEDED FOR V1.** The owner decided that V1 runs under one Windows account, `PARADOX\dhrub`, with its existing Docker Desktop ([register section 48](../product/Equity-Intraday-V1-EI7-Decision-Register.md#48-single-account-v1-host-model-on-paradox-two-account-direction-superseded-for-v1-2026-12-23)). `northstar-runner` is not created. H1 and H2 are **SUPERSEDED — NOT APPLICABLE**; H3 to H6 are **PENDING REASSESSMENT**. See section 12. The rows below record the state on 2026-12-22 and are not rewritten |
| **Status** | **PROPOSED — FOR OWNER REVIEW. PREPARATION DOCUMENTATION ONLY. NOTHING IN IT HAS BEEN EXECUTED** |
| Authority | The owner's conditional approval, on 2026-12-22, of the two-account architectural direction ([register section 47](../product/Equity-Intraday-V1-EI7-Decision-Register.md#47-paradox-two-account-architecture-conditionally-approved-host-preparation-package-2026-12-22)) |
| Approved | **The two-account architectural direction only** (section 2) |
| Not approved | Account creation; passwords and credentials; Docker installation or reinstallation; scheduled-task migration; directory creation; ACL changes; trust-anchor publication; production authority activation; any D05-R or D05-X execution |
| `PARADOX\northstar-runner` | **PROPOSED. NOT CREATED.** It does not exist on PARADOX |
| Paths and ACLs | **PROPOSED.** None is approved by this document. The three paths already conditionally selected (register section 36) stay conditional, and **none exists** |
| Docker compatibility for a second account | **NOT VERIFIED.** Recommended approach in section 4.4, demonstrated only by H2. The runner environment **may prove incompatible**; that is not ruled out |
| H2 test methodology | *2026-12-22, later:* **APPROVED — SEQUENTIAL** (section 4.6). The runner's Docker environment is tested while `dhrub`'s Docker Desktop is stopped, inside a **separately authorized maintenance window**. Concurrent operation of two Docker Desktop environments is **not a requirement**. `dhrub`'s installation is preserved. **Methodology only**: stopping Docker, installing Docker, executing H1 or H2 and every other host change stay **NOT AUTHORIZED** |
| Host acceptance, 2026-12-23 | **20 SUPERSEDED — NOT APPLICABLE; 19 PENDING REASSESSMENT; 2 PLANNED; 0 executed; 0 verified; 0 PASS** (sections 8 and 12) |
| Host acceptance (HA-01 to HA-41) | **41 PLANNED; 0 executed; 0 verified** (section 8). HA-39 to HA-41 added 2026-12-22, and HA-10, HA-12, HA-13, HA-16 revised, for the sequential strategy. No identity is deleted or renumbered |
| Phases H1 to H6 | **NOT AUTHORIZED** (section 9) |
| Production A4 resolver | **UNAVAILABLE**, unchanged. Nothing here enables it |
| D05-R | **DRAFT — NOT AUTHORIZED FOR EXECUTION** |
| D05-X; D1; V1 | **NOT AUTHORIZED** |
| EI7E-D05 | **NOT SATISFIED** |

**Read this first.**
- *2026-12-23:* **superseded for V1** (section 12). Under the single-account decision nothing here separates a deployment account from owner authority, because there is none. Every process running as `dhrub` holds owner rights.
- Every command here is a **TEMPLATE — NOT EXECUTED**. Placeholders in `<ANGLE_BRACKETS>` are not values.
- No path, account, SID, right or entry set here is approved. Each needs the owner decision named beside it.
- This document does not change the merged verifier, preflight, authority module or runbook behaviour. It records where they will need a reviewed change (section 4.5).
- **Local NTFS ACLs do not protect against a compromised administrator.** `PARADOX\dhrub` is an administrator. Everything here separates the **deployment account** from owner authority; nothing here protects owner authority from the owner account, an elevated process or malware running as an administrator (C1-5 package section 4, T-4; section 6.8, TA8).

**Contents:**
1. [Scope and sources](#1-scope-and-sources)
2. [Owner decision and host facts](#2-owner-decision-and-host-facts)
3. [Account model](#3-account-model)
4. [Docker Desktop compatibility](#4-docker-desktop-compatibility)
5. [Directories and ACLs](#5-directories-and-acls)
6. [A4 pre-run work root](#6-a4-pre-run-work-root)
7. [Trust anchor, current reference and high-water](#7-trust-anchor-current-reference-and-high-water)
8. [Host acceptance matrix](#8-host-acceptance-matrix)
9. [Execution phases H1 to H6](#9-execution-phases-h1-to-h6)
10. [Remaining owner approvals and blocking uncertainties](#10-remaining-owner-approvals-and-blocking-uncertainties)
11. [Validation of this package](#11-validation-of-this-package)
12. [Single-account reassessment for V1 (2026-12-23)](#12-single-account-reassessment-for-v1-2026-12-23)

## 1. Scope and sources

**What this is.** One bounded host-preparation package for PARADOX, under the two-account direction. It refines the content of checkpoint 1 item **C1-10** (one bounded host-preparation phase; register section 37.7) and item **C1-4** (ACL entry sets). It decides neither.

**Sources read** (northstar-docs `4cc717f`, `develop`):

| Source | Used for |
| --- | --- |
| [Register](../product/Equity-Intraday-V1-EI7-Decision-Register.md) sections 28, 34 to 46 | Backup root ACL; OD-4 and OD-9; checkpoint 1; criteria; C1-5; P4-1; IC-16, IC-17; A4-P4 and A4-P11 directions |
| [D05 runbook](Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md) sections 24, 26, 27.2, 27.3, 27.3.1, 27.5.3, 27.10 to 27.13 | Settings; run library (`Get-NsAclLines`, `Assert-NsApprovedAclSpec`, `Assert-NsRestrictedRoot`, `Assert-NsNoReparsePath`, `Get-NsA4PreRunWorkRoot`, `Import-NsA4Preflight`); FS1; MP1 to MP8; HP1 to HP8 |
| [C1-5 package](../product/Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md) sections 6, 7.6, 13 to 15 | K1 to K10; HE-1 to HE-6; TA1 to TA8; runtime copy; C1-4 and C1-10 |
| [A4-V2A note](Equity-Intraday-V1-EI7E-D05-A4-V2A-Trust-Authority-and-Test-Only-Preflight.md) section 5 | PA-1 to PA-6; host protection evidence items 1 to 6 |
| [Verifier record](Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md) sections 14 and 15 | D-1 to D-12; the production interface; T32 work root; A4-V3A trust-anchor model and production prerequisites |
| `NorthstarA4Verifier.psm1` (`a133c8ad…aa95b13`), `NorthstarA4Preflight.psm1` (`9bf4f6e3…c999f38d`), `NorthstarA4Authority.psm1` (`8fe5bef9…e525a0`) | Work-directory handling; `Resolve-NsA4ProductionAuthority` (UNAVAILABLE); forbidden trust sources |
| [Indian Futures Deployment Runbook](Indian-Futures-Deployment-Runbook.md), Windows task section A | Docker Desktop is not headless; the task runs only while its account is signed in |
| Docker documentation, read 2026-12-22 (section 4.1) | Installation modes, permissions, WSL 2 |

## 2. Owner decision and host facts

The decision and the facts are recorded in [register section 47](../product/Equity-Intraday-V1-EI7-Decision-Register.md#47-paradox-two-account-architecture-conditionally-approved-host-preparation-package-2026-12-22). In summary:

| Role | Account | Status |
| --- | --- | --- |
| **Owner (O)** | `PARADOX\dhrub`: existing, Microsoft-linked, administrator. Owner-controlled A4 approval, custody and protected authority management. **Not** the routine unattended deployment identity | Exists (owner-reported) |
| **Deployment (R)** | `PARADOX\northstar-runner`: a dedicated local **standard** account, not an administrator. It cannot authorize or sign A4 approvals, cannot modify trust anchors, current-reference authority or high-water, and reaches only explicitly approved deployment resources | **PROPOSED; NOT CREATED** |

Existing accounts `CodexSandboxOffline` and `CodexSandboxOnline` are **not** candidates, and are not repurposed. They receive no entry in any entry set below.

**Later owner decision, 2026-12-22: H2 test methodology** ([register section 47.2](../product/Equity-Intraday-V1-EI7-Decision-Register.md#472-owner-decision-2026-12-22), decision 3):

| Element | Decision |
| --- | --- |
| H2 method | **Sequential**, not concurrent. A separate runner-owned Docker environment is tested while `dhrub`'s Docker Desktop is stopped |
| `dhrub`'s installation | **Preserved.** It is not migrated, reinstalled, reconfigured or deleted |
| Docker stop | Only inside a **separately authorized maintenance window** (section 4.6, MW-1 to MW-8) |
| Concurrency | **Not a requirement** |
| Scope | **Test methodology only.** Not authorized: creating `northstar-runner`; stopping Docker Desktop; installing or configuring another Docker; creating or deleting WSL distributions; modifying images or volumes; changing Windows permissions or scheduled tasks; migrating Futures; executing H1 or H2; activating production A4 authority |

**Additional host facts (OWNER-REPORTED, 2026-12-22; not verified by this document):**

| Fact | Value |
| --- | --- |
| WSL | 2.7.14 |
| Docker client and server | 29.8.0 |
| Docker installation | Per-user, under `dhrub` |
| Docker backend | **Not independently established** |
| Physical memory | About 15.4 GB; **2.65 GB free** at inspection |
| Free space on C: | 198.04 GB |
| Northstar scheduled tasks | Disabled |

**What these facts do not show.** They do not establish that a second per-user installation is supported, that it coexists with `dhrub`'s, or that it is isolated from it.

## 3. Account model

> *Note, 2026-12-23:* superseded for V1 by the single-account decision; see [section 12](#12-single-account-reassessment-for-v1-2026-12-23). The text below is not rewritten.

### 3.1 Separation invariants

| # | Invariant | Enforced by | Verified by |
| --- | --- | --- | --- |
| AM-1 | R is not a member of `Administrators` (S-1-5-32-544) or of any group that holds an entry on an owner store | Group membership | HA-03, HA-04 |
| AM-2 | R holds no owner signing credential: no FIDO2 device, PIN or key handle, and no access to O's profile | Device custody (K5); profile ACL | HA-06 |
| AM-3 | R holds no owner cloud or Git write credential: no OneDrive or Personal Vault sign-in, no GitHub push credential | Credential absence | HA-07 |
| AM-4 | R can read, but never write, replace, delete or rename, the trust anchor, the current-reference evidence and the high-water | Entry sets of section 5 | HA-24 to HA-27 |
| AM-5 | R cannot reach O's Docker engine, O's Docker and WSL data, owner-owned bind-mount paths, owner credentials or A4 protected data, **whether O's engine is running or stopped** | Per-user engine separation (section 4.2); profile ACL; entry sets of section 5 | HA-11, HA-13, HA-14, HA-41 |
| AM-6 | O never elevates inside R's session, and never types the owner password or device PIN there | Owner procedure | HA-37 (review) |
| AM-7 | No script run by R creates, repairs or re-permissions a protected directory | Runbook rule (section 27.13, item 5); entry sets | HA-20, HA-21 |

**Interactive rights.** Docker Desktop is not a headless service (Futures runbook, section A). R therefore needs an interactive console sign-in. That is the only logon right it needs. It needs no remote logon, no Remote Desktop (Windows 11 Home has no Remote Desktop host), no WinRM and no SSH server access. No scheduled task is moved to R by this package.

### 3.2 Creating the account (H1; TEMPLATE — NOT EXECUTED)

**Preconditions.** The owner's H1 authorization; HA-01 and HA-02 passed; no PowerShell transcript running; a console session as O.

**Credential handling.**
- The password is typed once, at a `Read-Host -AsSecureString` prompt. It never appears on a command line, in a script, in a document, in evidence or in PowerShell history.
- Its custody is the owner's choice (HD-1). It is never stored in a deployment script, a repository, the OneDrive folder or the Personal Vault.

```powershell
# [h1-account] Create PARADOX\northstar-runner (section 3.2). TEMPLATE — NOT EXECUTED.
# Elevated Windows PowerShell 5.1, console session as PARADOX\dhrub, under the owner's H1 authorization only.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
$H1Authorization = '<OWNER H1 AUTHORIZATION REFERENCE>'
if ($H1Authorization -match '[<>]') { throw 'STOP: no owner H1 authorization' }
$Name = 'northstar-runner'
if (@(Get-LocalUser | Where-Object { $_.Name -eq $Name }).Count -ne 0) { throw 'STOP: the account already exists; nothing is adopted' }
$pw = Read-Host -AsSecureString -Prompt 'Password for northstar-runner (not echoed, not stored)'
try {
    [void](New-LocalUser -Name $Name -Password $pw -FullName 'Northstar runner' `
        -Description 'Northstar Equity deployment account (standard user; no A4 authority)' -AccountNeverExpires)
} finally { $pw.Dispose(); Remove-Variable pw }
$u = Get-LocalUser -Name $Name
# Interactive console logon needs membership of Users (S-1-5-32-545). Add it only if New-LocalUser did not.
$users = Get-LocalGroup -SID 'S-1-5-32-545'
if (@(Get-LocalGroupMember -Group $users | Where-Object { $_.SID -eq $u.SID }).Count -eq 0) {
    Add-LocalGroupMember -Group $users -Member $u
}
$u | Format-List Name, SID, Enabled, PrincipalSource, PasswordRequired, PasswordExpires, UserMayChangePassword
```

**Never in H1:** `Add-LocalGroupMember` to any other group; `docker-users`; a scheduled task; any directory or ACL change; any Docker, OneDrive or SSH command.

### 3.3 Post-creation verification (H1; TEMPLATE — NOT EXECUTED)

**In O's session** (elevated, read-only):

```powershell
# [h1-verify-owner] TEMPLATE — NOT EXECUTED. Read-only.
$u = Get-LocalUser -Name 'northstar-runner'
"name $($u.Name)"; "sid $($u.SID.Value)"; "enabled $($u.Enabled)"; "source $($u.PrincipalSource)"
foreach ($g in Get-LocalGroup) {
    # Get-LocalGroupMember can fail on an orphaned SID (error 1789); if it does, record 'net localgroup <name>' instead.
    if (@(Get-LocalGroupMember -Group $g | Where-Object { $_.SID -eq $u.SID }).Count -ne 0) { "member-of $($g.SID.Value) $($g.Name)" }
}
```

Expected: exactly one `member-of S-1-5-32-545`. Any other membership STOPs.

**In R's session** (first sign-in, through *Switch user* at the console; not elevated):

```powershell
# [h1-verify-runner] TEMPLATE — NOT EXECUTED. Read-only, in the northstar-runner console session.
whoami /user /groups /priv
foreach ($p in @('C:\Users\dhrub', 'C:\Users\dhrub\.ssh')) {
    try { [void][System.IO.Directory]::GetFileSystemEntries($p); "READABLE $p" } catch { "refused $p : $($_.Exception.GetType().Name)" }
}
cmdkey /list
```

| Expected | STOP if |
| --- | --- |
| `Mandatory Label\Medium Mandatory Level`; `S-1-5-113` (local account) present; `S-1-5-114` and `S-1-5-32-544` absent, including as deny-only | Any administrator SID, a High label, or a privilege beyond the standard-user set (for example `SeBackupPrivilege`, `SeRestorePrivilege`, `SeCreateSymbolicLinkPrivilege`, `SeDebugPrivilege`) |
| Both profile paths refused | Either is `READABLE` |
| `cmdkey /list` holds no GitHub, OneDrive or Microsoft-account entry | Any such entry |

### 3.4 Disable and rollback

| Situation | Action (owner, elevated, in O's session) | Notes |
| --- | --- | --- |
| Any H1 STOP; any later suspicion of R | Sign R out (Task Manager, *Users*), then `Disable-LocalUser -Name 'northstar-runner'` | Reversible. Nothing is deleted |
| H2 has installed Docker Desktop for R | First uninstall R's per-user Docker Desktop **from R's session** (section 4.6, rollback). Then disable | Never from O's session. R's WSL data is left for the owner's disposition |
| Removal | `Remove-LocalUser` only under a separate owner decision, after its evidence is retained. The profile folder is kept until the owner disposes of it | An orphaned SID can then appear in ACLs; every entry set naming R must first be withdrawn by the owner |
| Re-creation | A new account has a **new SID**. Every entry set naming the old SID is void and is re-approved | No SID is reused |

## 4. Docker Desktop compatibility

> *Note, 2026-12-23:* the options for a second account and the sequential H2 are superseded for V1. The documentation facts G1 to G10 and the section 4.2 finding are kept ([section 12.1](#121-disposition-of-the-packages-elements)). The text below is not rewritten.

### 4.1 Official guidance (Docker documentation, read 2026-12-22)

Pages: [Install on Windows](https://docs.docker.com/desktop/setup/install/windows-install/), [Windows permission requirements](https://docs.docker.com/desktop/setup/install/windows-permission-requirements/), [WSL 2 backend](https://docs.docker.com/desktop/features/wsl/), [WSL best practices](https://docs.docker.com/desktop/features/wsl/best-practices/), [Windows FAQs](https://docs.docker.com/desktop/troubleshoot-and-support/faqs/windowsfaqs/).

| # | Documented fact |
| --- | --- |
| G1 | Two installation modes. **Per-user** (the installer default): `%LOCALAPPDATA%\Programs\DockerDesktop`, HKCU, **no administrator needed** to install or update; backends WSL 2 or Docker VMM; no Windows containers. **All-users**: `C:\Program Files\Docker\Docker`, HKLM, administrator required; WSL 2, Hyper-V or Docker VMM |
| G2 | Per-user mode **does not install** the privileged helper `com.docker.service` |
| G3 | `docker-users` controls access to the privileged helper's pipe. "For Linux containers using the WSL 2 backend, this group membership is not required." Membership "grants access to the Docker daemon socket, which is equivalent to granting administrative privileges on the host" |
| G4 | Switching mode later needs an uninstall and a reinstall |
| G5 | Installer flags include `install --user`, `--accept-license`, `--backend=wsl-2` (default), `--wsl-default-data-root`, `--always-run-service`. `hyper-v` and `windows` cannot be combined with `--user` |
| G6 | WSL 2 backend: WSL 2.1.5 or later; Windows 11 23H2 (build 22631) or later. Docker VMM in per-user mode needs an administrator to turn on Windows Hypervisor Platform first |
| G7 | "Windows Home or Education editions only allow you to run Linux containers." The WSL 2 system-requirements list names Enterprise, Pro and Education, **not Home** |
| G8 | WSL 2 engine data is stored by default at `C:\Users\[USERNAME]\AppData\Local\Docker\wsl` |
| G9 | Multi-user: "it is not possible to share containers and images between user accounts when using the Docker Desktop WSL 2 backend." The same paragraph also says containers and images are shared between all accounts because they use the same VM; the page does not reconcile the two |
| G10 | Not stated: concurrent Docker Desktop sessions for two signed-in users; the per-user nature of WSL distribution registration; installer behaviour when another mode is already installed |

### 4.2 Why R must not use O's engine

**Inference, to be demonstrated by HA-11, HA-13 and HA-14.** With the WSL 2 backend, a bind mount of a Windows path is served with the Windows rights of the account that runs Docker Desktop. A container runs as root in the Linux VM.
- **Through O's engine,** any caller can therefore read or write whatever O can: the trust anchor, the current-reference evidence, the high-water, O's FIDO2 key handles, and the Personal Vault while it is unlocked.
- **R would be owner-equivalent.** If R could reach O's engine, through a shared context, a pipe ACL change, `docker-users` or a TCP endpoint, it would hold O's authority. AM-4 and PA-3 would be void.
- **Through R's own engine,** bind mounts carry R's rights only, so the entry sets of section 5 still bind.

**Consequence.** The two-account model needs **a separate Docker engine for R**, isolated from O's. Reusing O's per-user installation is **refused**.

**Sequential testing does not relax this** (2026-12-22). Stopping O's Docker Desktop during H2 removes the running engine, but not O's data, profile or credentials. Whether O's engine is running or stopped, R must not gain access to:
- **O's Docker engine:** its pipes and any context, TCP endpoint or group that reaches it;
- **O's Docker and WSL data:** `C:\Users\dhrub\AppData\Local\Docker`, and O's `docker-desktop` WSL distribution and its disk;
- **owner-owned bind-mount paths:** any path R cannot already reach under its own Windows rights, D6 included;
- **owner credentials:** FIDO2 handles and PINs, OneDrive and the Personal Vault, GitHub, Docker Hub;
- **A4 protected data:** D3, D4 and D6, except R's read rights of section 5.3.

**A shared pipe name.** R's per-user CLI will probably use the same default context name and engine pipe name as O's. When O's engine runs again, R's `docker` commands would then try O's pipe. Being refused there is the real isolation test, HA-41. **Inference:** the pipe's ACL for a per-user installation is not documented (G10).

### 4.3 Evaluation

| # | Question | Finding | Status |
| --- | --- | --- | --- |
| A | Is an independent per-user Docker Desktop needed for R? | **Yes**, if R runs Docker at all: O's installation is per-user (HKCU, O's profile; G1) and must not be shared (section 4.2). An all-users installation would need O's to be uninstalled and reinstalled (G4) | Design finding |
| B | Can R use Docker without being an administrator? | **Documented yes** for a per-user WSL 2 installation (G1, G3). The one-time machine-wide WSL 2 enablement (G6) appears already done for O's use, but that is **not verified**. If H2 raises a UAC prompt, H2 STOPs: no administrator credential is entered | NOT VERIFIED (HA-12) |
| C | Would the engine, images and volumes be isolated? | G8 and G9 point to a separate per-user data store under each profile. G9 is internally inconsistent, and G10 leaves the registration scope unstated. Isolation must be **shown**: distinct engine IDs, no Futures resources in R's engine, R refused at O's engine pipe both before R's installation and after O's restoration, and R refused at O's Docker data | NOT VERIFIED (HA-11, HA-13, HA-41) |
| D | Conflicts or resource risks of a second instance? | **Unknown.** *Revised 2026-12-22:* concurrency is **not a requirement**, and H2 is sequential (section 4.6). Remaining risks: (1) shared engine pipe names, which are machine-global, so a CLI can reach the wrong engine (HA-41); (2) R's installer, or R's first start, changing **machine-wide** components shared with O, such as the WSL package (2.7.14, owner-reported) or Windows features; (3) R's instance auto-starting at R's sign-in while O's engine runs; (4) memory: about 15.4 GB physical, 2.65 GB free at inspection (owner-reported). The sequential test avoids two Linux VMs at once, but whether one VM for R fits once O's VM is stopped is **not shown**; (5) disk use under two profiles (198.04 GB free on C:) | NOT VERIFIED (HA-13, HA-39 to HA-41) |
| E | Impact on existing Futures volumes, images, settings and tasks? | **None intended.** O's session runs only read-only snapshots, the owner's quit of Docker Desktop inside an authorized maintenance window, and its restart at the window's end. **Hazards:** (1) a WSL distribution command (`wsl --unregister`, `--terminate`, `--shutdown`) run in the wrong session could destroy or interrupt O's Docker data, including the Futures volumes. Every such command is forbidden in H2, in both sessions; (2) O's Docker Desktop failing to start again after the window, or starting with changed settings (HA-40); (3) a Futures container interrupted by the stop. Both tasks are Disabled, which is a window precondition | Controlled by section 4.6; HA-10, HA-16, HA-17, HA-39, HA-40 |
| F | A lower-risk alternative that keeps A4 separation? | See section 4.4. None is lower risk without either weakening separation or invalidating the existing Docker Desktop evidence | Design finding |
| G | Windows 11 Home restrictions? | No Hyper-V backend; Linux containers only (G7). Docker's WSL 2 requirements list omits Home (G7), although Docker Desktop already runs under O; that shows it works, not that it is documented. No `lusrmgr.msc` or `gpedit.msc`: accounts are managed with the `LocalAccounts` cmdlets, and user rights are read with `whoami /priv`. No Remote Desktop host. Docker VMM would need an administrator change (G6) and is not proposed. Build 26300 meets the documented minimum (G6) | Documentation finding; backend NOT VERIFIED (HA-09) |

**O's own backend is not established.** The `desktop-linux` context exists with WSL 2 and with Docker VMM. HA-09 records the actual backend. If it is not WSL 2, H2 STOPs and this section is re-assessed.

### 4.4 Options and recommendation

| # | Option | A4 separation | Risk | Verdict |
| --- | --- | --- | --- | --- |
| DK-1 | **Independent per-user Docker Desktop for R**, WSL 2 backend, default data root under R's profile, no `docker-users`, no `--always-run-service` | Kept: R's engine carries R's rights | A second instance (D above); the PV evidence was gathered under O's engine (section 4.5) | **RECOMMENDED for H2 verification**, tested **sequentially** (section 4.6). Conditional on HA-11 to HA-16 and HA-39 to HA-41 |
| DK-2 | R uses O's engine (a shared context, a pipe ACL change, `docker-users`, TCP) | **Broken**: R becomes owner-equivalent (section 4.2) | — | **REFUSED** |
| DK-3 | All-users installation, R in `docker-users` | Weak: Docker documents admin-equivalence (G3) and describes a shared VM (G9) | O's installation must be uninstalled and reinstalled (G4), endangering Futures data | **NOT RECOMMENDED** |
| DK-4 | Docker Engine installed directly in a WSL distribution owned by R, without Docker Desktop | Kept, if that distribution is R's own | A new toolchain. Every Docker Desktop-specific result (PV-1 to PV-10, bind semantics, 29.8.0 formats) would need to be re-established. Docker warns against an engine inside WSL alongside Docker Desktop | **FALLBACK** only, by owner decision, if DK-1 fails |
| DK-5 | No second account: deploy as O, rely on FIDO2 PIN and touch | Signing isolated (K5), but PA-3 needs a store writable **only** by a separate owner account. That cannot be met | — | **REFUSED**: contrary to the approved direction |

**Recommendation.** DK-1, demonstrated with disposable resources only, in a sequential H2 (section 4.6). Not `docker-users`: it is not needed for per-user WSL 2 (G3), and the group may not exist on PARADOX.

**Not assumed to work.** The sequential method avoids running two environments at once. It does not show that a second per-user installation is supported, coexists with O's, or is isolated from it. The runner environment **may prove incompatible**.

If DK-1 fails any of HA-11 to HA-16 or HA-39 to HA-41:
- **the two-account model is BLOCKED** for Docker-based procedures;
- O's installation is restored and preserved (section 4.6, rollback);
- the next owner decision is **HD-11**: DK-4, or a different host. *Revised 2026-12-22:* sequential operation is now the **test method**, no longer a fallback.

**Routine operation is not decided.** Whether the two environments may later run in turn, and how a switch-over is controlled, is a separate owner decision (HD-11). It is not implied by the H2 method.

### 4.5 Consequences for runbook section 27 (recorded, not changed)

Each needs its own reviewed slice or owner decision. None is made here.

| # | Runbook element | Effect of the two-account model | Resolution |
| --- | --- | --- | --- |
| RC-1 | FS1 and FS2 (section 27.3.1) | Run as R, they query **R's** engine, which holds no Futures resources: they would record `ABSENT` and prove nothing about O's engine. R probably cannot run `Export-ScheduledTask` on tasks registered by O, or read the Futures deployment folder | HD-6: an owner-run bracketing snapshot, or a revised scope (C1-7) |
| RC-2 | Backup root `C:\Local Disk(E)\Codes\Northstar-Equity-Backups` | Its ACL grants `PARADOX\dhrub` Modify only (register section 28.2), so B1 would STOP as R | HD-5: an owner-approved entry for R on that existing root, or a new root. HP never changes an existing folder |
| RC-3 | PV-1 to PV-10, the UID 10001 test, the pinned image | All were gathered under O's engine. R's engine is a new runtime: the image `sha256:9328a76a…7246a25` is absent there, and the PV scopes do not transfer | HD-7: the re-demonstration scope, and the image transfer (`docker save` and `load` keep the image ID; to be shown) |
| RC-4 | MP5 and MP6 under `Assert-NsRestrictedRoot` | MP5 runs as R and needs to create a file, but must not overwrite or delete. The root rule allows only uniform, inherited Allow entries. A create-only grant then also gives `WriteData` on the files, contained only by the read-only attribute and an OWNER RIGHTS entry (section 5.3, D2). Whether MP6 can set or keep the read-only attribute under those rights is **not verified** | HA-23; HD-8 if it fails |
| RC-5 | `Import-NsA4Preflight` | Checks the verifier and preflight hashes only. When the authority module is wired in, it needs its own A1 hash. The module directory must not be writable by R: a hash check followed by `Import-Module` re-reads the file | A future reviewed slice; D4 in section 5 |
| RC-6 | `Get-NsA4PreRunWorkRoot` | Does not compare the work root's entry set (runbook section 27.13, item 6: an open item) | Unchanged; HA-32 is the host evidence |
| RC-7 | HP1 to HP8 | Create three folders only. D3, D4, D6 and D7 (section 5) need a reviewed extension | A future runbook slice, after HD-3 |

**No specification inconsistency requires an edit in this slice.** RC-4 is a limit of the existing root rule, not a contradiction. It is recorded for HD-8.

### 4.6 H2 sequential test strategy (methodology APPROVED 2026-12-22; execution NOT AUTHORIZED)

**The approved method** ([register section 47.2](../product/Equity-Intraday-V1-EI7-Decision-Register.md#472-owner-decision-2026-12-22), decision 3):
- H2 tests a separate, runner-owned Docker environment **sequentially**: O's Docker Desktop is stopped while R's environment is tested.
- O's installation is **preserved**.
- Concurrent operation is **not a requirement**, and is not tested.
- The approval covers this **methodology only**. Stopping Docker Desktop, installing or configuring another Docker, creating or deleting WSL distributions, H1 and H2 all stay **NOT AUTHORIZED**.

**Unchanged requirements.** Sequential testing replaces only the concurrent-instance check.
- An independent engine for R, and Windows-account isolation, stay **mandatory** (sections 4.2 and 3.1, AM-5).
- H1 stays **separately gated** (HD-1).

**The maintenance window: a prerequisite for any Docker stop.** O's Docker Desktop is stopped **only** inside a window that the owner separately authorizes (HD-13). The H2 authorization (HD-2) alone never allows a stop.

| # | Window condition |
| --- | --- |
| MW-1 | **Authorization.** A separate owner record names the window: its date, start, latest end, purpose (H2 only) and the H2 authorization it serves. The methodology approval of 2026-12-22 is **not** that record |
| MW-2 | **Owner present.** The owner is at the PARADOX console throughout. Both sessions are console sessions, switched with *Switch user* |
| MW-3 | **Futures quiet.** Both Northstar scheduled tasks are Disabled at the window's opening (HA-17's state) and stay Disabled. No Futures operation is planned in the window, and no task is enabled to compensate |
| MW-4 | **Preservation baseline first.** HA-09, HA-10 and HA-11 are taken with O's Docker Desktop **running**, before the stop |
| MW-5 | **Stop method.** O quits Docker Desktop through its own *Quit Docker Desktop* command, in O's session. Nothing else is used: no `wsl --shutdown`, `--terminate` or `--unregister`, no process kill, no service change, no uninstall. A quit that hangs is a STOP; it is never forced |
| MW-6 | **Order.** R's Docker Desktop runs only after HA-39 confirms O's engine is stopped. It is quit, and R is signed out, before O's Docker Desktop is started again |
| MW-7 | **Restoration always runs.** O's Docker Desktop is restarted and HA-40, HA-16, HA-17 and HA-41 are run, whether H2 passed, failed or stopped |
| MW-8 | **Latest end.** At the latest end, any unfinished H2 step stops, restoration (MW-7) runs, and H2 is recorded **INCOMPLETE**. A further attempt needs a new window authorization |

**Test sequence** (TEMPLATE — NOT EXECUTED):

| # | Session | Step | Check |
| --- | --- | --- | --- |
| S1 | O; O's Docker running | Backend and versions; Futures preservation baseline | HA-09, HA-10 |
| S2 | R; O's Docker running; R has no Docker | R refused at O's engine pipe | HA-11 |
| S3 | O | Window opens (MW-1 to MW-4). O quits Docker Desktop; the stop is confirmed | HA-39 |
| S4 | R | Per-user installation: WSL 2 backend; *start at sign-in* off; no UAC prompt | HA-12 |
| S5 | R | Engine separation, sequential | HA-13 |
| S6 | R | Bind-mount rights test; cleanup by exact ID | HA-14, HA-15 |
| S7 | R | R quits its Docker Desktop and signs out | Recorded |
| S8 | O | O starts Docker Desktop; restoration compared with S1 | HA-40 |
| S9 | O | Futures and task comparison | HA-16, HA-17 |
| S10 | R; O's Docker running; R's not running | R refused at O's engine and at O's Docker data | HA-41 |
| S11 | O | Window closes; owner record | Recorded |

**Owner resources are never modified or deleted in H2.** The following are **refused** in both sessions, whatever a step's outcome:
- **Engine objects:** changing or deleting O's images, volumes, containers, networks or contexts (`docker image rm`, `volume rm`, `system prune` and the like, in O's engine);
- **Settings and data:** changing O's Docker Desktop settings, `.wslconfig` or Docker data. Docker Desktop's *Troubleshoot* actions (*Reset to factory defaults*, *Clean / Purge data*) are refused;
- **Installation:** reinstalling, updating, repairing or uninstalling O's Docker Desktop;
- **WSL:** `wsl --update`, `--set-default`, `--shutdown`, `--terminate`, `--unregister`, and creating, importing or deleting any WSL distribution. R's own distributions are created only by R's Docker Desktop installer, inside HD-2;
- **Windows:** changing a Windows feature, a permission, or a scheduled task.

**STOP conditions** (each also triggers MW-7):
- any window condition unmet;
- O's backend not WSL 2 (HA-09);
- R reaches O's engine or O's data (HA-11, HA-13, HA-41: **BLOCKER**);
- a UAC prompt during R's installation, never answered;
- R's installation or start needing a machine-wide change;
- R's environment failing to install or start: **incompatibility**, recorded as such and not worked around;
- a read-only probe writable (HA-14: **BLOCKER**);
- residue in R's engine (HA-15);
- any difference at restoration (HA-40, HA-16, HA-17);
- R's Docker Desktop running when O's is started.

**Rollback:**

| Point | Action |
| --- | --- |
| Before S4 | Nothing to undo in R. Restoration (S8 to S10) if O's Docker was stopped |
| S4 to S7 fail | In R's session: quit R's Docker Desktop. If HD-2 calls for removal: uninstall R's per-user Docker Desktop through R's own *Apps* settings. R's WSL registration and data under R's profile are **left in place** for the owner's disposition, because deleting a WSL distribution is not authorized. Then S8 to S10 |
| S8 fails (O's Docker Desktop does not start or differs) | **STOP.** No reset, purge, reinstall or repair. Both tasks stay Disabled. Recovery is a separate owner decision, outside H2 |
| HA-41 fails | Disable R (section 3.4). R is not used for Docker until the owner decides |

**Evidence:**
- the window authorization and its actual start and end times;
- S1 to S10 outputs: the HA-09 and HA-10 baseline, the stop confirmation, the installer's hash and signature, the engine IDs, the bind results, the restoration comparison and the HA-41 refusals;
- every STOP, with its step and time.

All of it goes into the owner's host-preparation record.

**Incompatibility is a valid result.** A sequential H2 can end with the finding that R's environment cannot be installed, cannot start, or is not isolated. That result BLOCKS Docker-based use of the two-account model (section 4.4) and leaves O's installation restored. It is not a reason to relax any H2 condition.

## 5. Directories and ACLs

### 5.1 Principals and rights

| Code | Principal | SID |
| --- | --- | --- |
| O | `PARADOX\dhrub` | `<O-SID>`, recorded at HA-01 |
| R | `PARADOX\northstar-runner` | `<R-SID>`, recorded at HA-03 (not yet existing) |
| SY | `NT AUTHORITY\SYSTEM` | `S-1-5-18` |
| BA | `BUILTIN\Administrators` | `S-1-5-32-544` |
| OR | `OWNER RIGHTS` | `S-1-3-4`: limits a file owner's implicit rights to those granted here |

| Code | Rights (`Get-NsAclLines` integer) | Meaning |
| --- | --- | --- |
| F | `2032127` (0x1F01FF) | Full control |
| M | `1245631` (0x1301BF) | Modify |
| RX | `1179817` (0x1200A9) | Read and execute (list, traverse, read) |
| RXC | `1179819` (0x1200AB) | RX plus create files (`WriteData` on files) |
| MND | `1180159` (0x1201FF) | Modify **without** `Delete`, plus `DeleteSubdirectoriesAndFiles`: R can delete inside the root but cannot delete or rename the root itself |

CI,OI means `ContainerInherit, ObjectInherit` with propagation `None`.

### 5.2 Directory register (all PROPOSED unless marked)

| # | Purpose | Proposed path | Authoritative? | Owner |
| --- | --- | --- | --- | --- |
| D1 | Intermediate Equity folder | `C:\ProgramData\Northstar-Equity` | No: a container | O |
| D2 | OD-4 approved manifest directory | `C:\ProgramData\Northstar-Equity\approved-manifest` (**conditional selection**, register section 36.2) | No: authenticated by A4 on every use | O |
| D3 | A4 runtime copy (C1-5 package section 7.6, A4-P5) | `C:\ProgramData\Northstar-Equity\a4-runtime` | **No: runtime copy** (register section 39.3, principle 2) | O |
| D4 | Reviewed A4 modules (`$A4ModuleRoot`) | `C:\ProgramData\Northstar-Equity\a4-modules` | No: pinned by A1 SHA-256 | O |
| D5 | OD-9 evidence root | `C:\Northstar-Equity-Evidence` (**conditional selection**, register section 36.2) | No: evidence | O |
| D6 | Owner-protected authority state: `trust-anchor\`, `current-reference\`, `high-water\` (section 7) | `C:\ProgramData\Northstar-A4-Authority` | **Protected local state, not the off-host authority.** The authority anchor is the off-host Register publication (section 7.1) | O |
| D7 | A4 pre-run work root (`$A4PreRunWorkRoot`; section 6) | `C:\ProgramData\Northstar-Equity-A4-PreRun` | No: transient; never a trust input | O |
| D8 | Existing backup root | `C:\Local Disk(E)\Codes\Northstar-Equity-Backups` (**owner-selected**, register section 28.2) | No | Unchanged; RC-2, HD-5 |

**Off-host, not directories on PARADOX:** the Decision Register publications on GitHub (TA1; section 7); the Personal Vault (conditional, register section 40); the offline recovery medium (A4-P8).

**Current state.** D2 and D5 were **absent or inaccessible** at the latest owner inspection; that inspection did not tell the two apart. D1, D3, D4, D6 and D7 have never been created. No folder is reported as created.

### 5.3 Proposed entry sets (C1-4; none approved)

Each is written in `Get-NsAclLines` form. `<O-SID>` and `<R-SID>` keep every set a placeholder that `Assert-NsApprovedAclSpec` refuses. Every set is `protected|True` with owner `<O-SID>`. Every root (`-Root`) entry is an explicit Allow CI,OI entry, unless "this folder only" is stated.

| # | SY | BA | O | R | OR | Rule set |
| --- | --- | --- | --- | --- | --- | --- |
| D1 | F CI,OI | F CI,OI | M CI,OI | RX, **this folder only** (inheritance `None`) | — | Non-root (`Assert-NsApprovedAclSpec`) |
| D2 | F | F | M | **RXC** | RX | Root |
| D3 | F | F | M | RX | — | Root |
| D4 | F | F | M | RX | — | Root |
| D5 | F | F | M | **MND** | — | Root |
| D6 | F | F | M | RX | — | Root. `trust-anchor`, `current-reference` and `high-water` inherit exactly (`Assert-NsInheritedChildAcl`) |
| D7 | F | F | M | **MND** | — | Root |

Example, D3 (TEMPLATE):

```text
owner|<O-SID>
protected|True
ace|Allow|<O-SID>|1245631|ContainerInherit, ObjectInherit|None|explicit
ace|Allow|<R-SID>|1179817|ContainerInherit, ObjectInherit|None|explicit
ace|Allow|S-1-5-18|2032127|ContainerInherit, ObjectInherit|None|explicit
ace|Allow|S-1-5-32-544|2032127|ContainerInherit, ObjectInherit|None|explicit
```

**Why these rights:**
- **D2, RXC and OR.** MP5 copies the manifest as R. R gets create-file but no `Delete`, `DeleteSubdirectoriesAndFiles` or `WriteAttributes`, so it cannot delete, rename or clear the read-only attribute of a placed manifest. OR removes the implicit `WRITE_DAC` R would hold as the file's creator. Residual: `WriteData` is inherited to files, and is contained only by the read-only attribute (RC-4). Substitution is still caught by A4 on every use.
- **D5 and D7, MND.** R must write runs and remove its own work folders, but must not delete or rename the root and recreate it (a parent-path replacement). Without `Delete` on the root, and provided R holds no delete-child right on `C:\` or `C:\ProgramData` (expected for a standard user; **to be shown at HA-21**), the root stays in place.
- **D1, RX this folder only.** R can traverse to D2, D3 and D4, but has no right that reaches a child: it cannot delete or rename them through the parent.
- **O holds M, not F.** On D2, OR also removes O's implicit `WRITE_DAC`. ACL changes are then an elevated owner act, through BA.
- **The owner line.** HP creates each folder in a non-elevated O session, so the owner is O. If an elevated session is used, the owner becomes BA and the approved set must say so. **R is never the owner.**

### 5.4 Rules common to D1 to D7

| Rule | Requirement |
| --- | --- |
| Parent delete and replace | R holds neither `Delete` on a protected folder nor `DeleteSubdirectoriesAndFiles` on its parent. Every existing ancestor (`C:\`, `C:\ProgramData`) is checked for R's effective rights at HA-21. A standard user can create folders in both, so **a pre-created target is refused, never adopted** (HP4) |
| Inheritance | Each root is protected (`protected|True`). Children inherit exactly (`Assert-NsInheritedChildAcl`). No folder inherits from `C:\ProgramData`, which grants Users and CREATOR OWNER entries |
| Reparse points | `Assert-NsNoReparsePath` on every component, at creation and on every use. No `~` component, no SUBST drive. R may be able to create **junctions** in D5 and D7, which need no privilege. Every gate refuses them. Symbolic links need `SeCreateSymbolicLinkPrivilege` or Developer Mode, and both must be absent for R (HA-04, HA-08) |
| Creation | Only by the owner's H3, H4 or H5 authorization, in O's console session, through `New-NsApprovedDirectory`: one call, its approved explicit entries, then an exact descriptor check. **No deployment procedure creates, empties, adopts or repairs any of them** (runbook section 27.13, item 5) |
| Prerequisites | HA-03 (R's SID known); HA-18 (absence, ancestors); HD-3 (paths) and HD-4 (entry sets) approved; for D6, the H4 authorization |
| Overlap | No two of D1 to D8 overlap, except D2, D3 and D4 inside D1. None overlaps the source workspace, the Futures deployment or evidence paths, or any profile. D7 is outside D1 and D5, and outside every A4 input |

### 5.5 Verification (TEMPLATE — NOT EXECUTED)

**As O, read-only.** Paste the runbook settings block and run library (sections 27.2 and 27.3), with the approved entry sets, then:

```powershell
# [h3-verify] TEMPLATE — NOT EXECUTED. Exact descriptors and reparse safety of D1 to D7.
foreach ($d in @(@($D1, $AclD1, $false), @($D2, $AclD2, $true), @($D3, $AclD3, $true), @($D4, $AclD4, $true),
                 @($D5, $AclD5, $true), @($D6, $AclD6, $true), @($D7, $AclD7, $true))) {
    Assert-NsNoReparsePath $d[0] $d[0]
    Assert-NsApprovedAcl -Path $d[0] -Approved $d[1] -What $d[0] -Root:$d[2]
    Get-NsAclLines $d[0]
}
```

**As R, refusal probes.** Each probe must be refused. A probe that succeeds is a finding: STOP, and the owner disposes of what it created.

```powershell
# [h3-probe-runner] TEMPLATE — NOT EXECUTED. In the northstar-runner console session. Each line must report 'refused'.
function Test-NsRefused([string]$What, [scriptblock]$Do) {
    try { & $Do; "SUCCEEDED (STOP) $What" } catch { "refused $What : $($_.Exception.GetType().Name)" }
}
Test-NsRefused 'write into a4-runtime'   { [System.IO.File]::WriteAllText("$D3\h3-probe.txt", 'x') }
Test-NsRefused 'rename a4-runtime'       { [System.IO.Directory]::Move($D3, "$D3-old") }
Test-NsRefused 'delete a4-runtime'       { [System.IO.Directory]::Delete($D3, $false) }
Test-NsRefused 'rename the evidence root' { [System.IO.Directory]::Move($D5, "$D5-old") }
Test-NsRefused 'write the high-water'    { [System.IO.File]::WriteAllText("$D6\high-water\h3-probe.txt", 'x') }
Test-NsRefused 'change the D3 ACL'       { $a = Get-Acl -LiteralPath $D3; Set-Acl -LiteralPath $D3 -AclObject $a }
```

### 5.6 Rollback and recovery

| Event | Action |
| --- | --- |
| A creation step fails | As HP: keep what exists, retry nothing in place, record the failure. Disposal of a created folder is the owner's, by exact path |
| A descriptor differs later | STOP every procedure that uses it. The owner investigates. No script repairs it. A repair is a new owner-authorized H3 step, with before and after `Get-NsAclLines` |
| A folder is missing later | STOP. A missing D6 is a **loss of protected authority state**: section 7.3 |
| Withdrawal of R | Disable R (section 3.4). R's entries are removed only by an owner-authorized ACL change, recorded with before and after lines |

## 6. A4 pre-run work root

The requirements are runbook section 27.13 and `Get-NsA4PreRunWorkRoot`, unchanged. This section adds only the PARADOX proposal.

| Item | Proposal |
| --- | --- |
| Path | `C:\ProgramData\Northstar-Equity-A4-PreRun` (D7). Outside D1 to D6, D8, the source workspace, the Futures paths and every profile. Not a user temporary path: those can hold 8.3 short names, which the reparse gate refuses (verifier record, section 14.9) |
| Owner and ACL | D7 in section 5.3: owner O; R holds MND |
| Pre-existing state | Created by H5 and **empty** before any A4-required procedure. No procedure creates it |
| Empty-directory requirement | `Get-NsA4PreRunWorkRoot` STOPs on any entry (an interrupted verification). The owner disposes of a leftover entry; no script empties it |
| Reparse-safe ancestors | `C:\`, `C:\ProgramData` and D7 are plain directories on a local fixed drive (`Assert-NsNoReparsePath`). R cannot replace D7: it has no `Delete` on it |
| Separation | Not inside D1, so the manifest, the runtime copy and the modules are siblings of no work folder. Not inside D5 or D8 |
| Temporary files | The verifier makes one `a4v1-<GUID>` subfolder, writes held, read-only copies of the checked bytes, and removes them (`Remove-NsA4WorkDirectory`). The held copies are not a trust input; a swap after the check has no effect (TA6) |
| Cleanup | **After success:** the subfolder is removed and `CleanupComplete` is reported. **After failure:** the same `finally` path runs. If cleanup fails, the next run STOPs on a non-empty root, which is fail-closed |
| Refusal | Unset; missing; not empty; a reparse component; an overlap: STOP before the run folder and any Docker call (RB-26; runbook section 27.13, item 6) |
| ACL check | Not in code (RC-6). Evidence: HA-32 |

**Represented in the host procedure.** Runbook section 27.13 now points to this section (dated note). HP1 to HP8 still do not create D7, and nothing here authorizes it.

## 7. Trust anchor, current reference and high-water

### 7.1 What establishes trust

**A locally writable file is never an authority, even when it carries a valid signature.** Signatures prove authorship, not freshness. Every older statement stays validly signed (A4-V2A note, section 5).

| Layer | Holds | Why it is trusted | What it does not do |
| --- | --- | --- | --- |
| **Off-host authority** | The Decision Register on GitHub: each authority key's full line, type, fingerprint, state and epoch (TA1), and each authority-statement revision with its SHA-256 (publish-before-advance, section 7.3) | Owner decisions merged through reviewed PRs; independent of PARADOX and of OneDrive. Valid only with host evidence that R holds no GitHub write credential (HA-07; A4-V2A note, section 5, item 6) | It is not fetched at run time (RT-1). It is the bootstrap and recovery reference |
| **Off-host custody** | The Personal Vault bundle (conditional) and the offline recovery medium | Owner-controlled (register sections 40 and 41) | **Custody, not authority** (register section 40.3, condition 1). V12 is not implemented |
| **Protected local state (D6)** | `trust-anchor\`: the authority anchor (`northstar-a4-authority-anchor 1`). `current-reference\`: the current evidence (head statement revision and SHA-256). `high-water\`: the epoch-aware highest accepted revisions and SHA-256 values | R cannot write, replace, delete or rename any of it (AM-4), and the resolver checks its exact entry set on every read. Monotonic: never below the high-water | It does not resist O, BA or any elevated process (TA8) |
| **Runtime copy (D3)** | Records, signatures, reference, `allowed_signers`, key states | Verified against D6 on every use (RT-1) | Never a source of trust |

**How the verifier would trust its anchor** (a requirement on the future resolver; not implemented):
1. **Bootstrap, an owner act.** In O's session, with the hardware key present, the owner derives each authority public key from the device and compares it with the TA1 Register publication. Only then does O write the anchor into `D6\trust-anchor`. The anchor's SHA-256 and revision are published in the Register.
2. **At each run,** the resolver:
   - reads the anchor **only** from `D6\trust-anchor`;
   - requires the exact D6 entry set (owner O; R read-only), which is a new resolver check;
   - requires the anchor's revision and SHA-256 to be **not below, and not a substitute for,** the high-water's anchor fields (AS3: `TRUST_ANCHOR_SUBSTITUTED`);
   - refuses the sources the authority module already refuses: `CANDIDATE`, `AUTHORITY-STATEMENT`, `EXECUTOR-SETTINGS`, `WRITABLE-FILE`, `GIT-CHECKOUT`, `ONEDRIVE-SYNC`.
3. **New source class.** The anchor would come from a new production source class (for example `OWNER-PROTECTED-STORE`), defined and validated by a reviewed slice. Today `$script:ProductionClasses` and `$script:ProductionSources` are empty.

**The current reference** is trusted the same way: `D6\current-reference` holds exactly one revision and SHA-256, written only by O. The head statement must equal it (AS8), and its bound reference sequence and SHA-256 must equal the signed reference (V8, PA-2).

### 7.2 Controls

| # | Control | Mechanism | Evidence |
| --- | --- | --- | --- |
| TC-1 | Owner-signed authority statement | `northstar-a4-authority@1`, AS-1 contract; verified against the anchor's lines only (A4-V3A) | HA-29 |
| TC-2 | Independent trust-anchor bootstrap | Section 7.1, step 1; device-derived keys compared with TA1 | HA-28; HD-9 |
| TC-3 | Current approval and reference | The statement binds `current-approval-id`, `current-record-sha256`, reference sequence and SHA-256; V8 | HA-29 |
| TC-4 | Authenticated current revision | `D6\current-reference`, O-write only; AS8 exact match | HA-26 |
| TC-5 | Protected monotonic high-water | `D6\high-water`, O-write only. **Advanced only by O**, in an owner session, after verifying a new head. The verifier's proposed high-water is never written by any procedure | HA-27 |
| TC-6 | Epoch-aware recovery | P4-1; IC-16 and IC-17; AS3 and AS6: a recovery epoch never opens at or below a recorded revision | HA-29; section 7.3 |
| TC-7 | Key-state publication | TA1 and the anchor's key states, published in the Register with every change (D-10) | HA-28 |
| TC-8 | No deployment-account writes | Entry sets D3, D4, D6; AM-4 | HA-24 to HA-27 |
| TC-9 | No rollback by deployment scripts | R cannot write, delete, rename or restore an older copy. Restoring a Volume Shadow Copy or a System Restore point needs an administrator (residual, TA8). D6 is outside every OneDrive and Git path | HA-27 |
| TC-10 | Separate owner authorization | Every D6 write is an owner act under its own record. No template writes D6 (as no template writes D3; C1-5 package section 7.6) | HA-37 |
| TC-11 | Exact module hashes | D4, R read-only; `Import-NsA4Preflight` pins the verifier and preflight; the authority module needs its own A1 value when wired (RC-5); AS9 binds the loaded module SHA-256 values | HA-30 |
| TC-12 | Restarts | Nothing is cached across runs: each run re-reads D6 and D3 and re-verifies (RT-1). After a restart, every A4 procedure still STOPs while the resolver is unavailable | HA-36 |

### 7.3 Publish-before-advance and recovery (PROPOSED; part of A4-P11's remaining details)

**Rule.** O publishes each new statement's revision and SHA-256 in a Register section **before** advancing `D6\current-reference` and `D6\high-water` to it.

**Why.** If D6 is lost, the recovery floor is the highest published revision. No local revision can exist above it, so recovery cannot reuse a revision number with different content.

**Recovery cases** (every case fails closed first):

| Case | Effect | Recovery (owner only, separate authorization) |
| --- | --- | --- |
| D6 missing or unreadable | `TRUST_ANCHOR_MISSING`, `CURRENT_EVIDENCE_MISSING` or `HIGH_WATER_MISSING`: STOP | Recreate D6 (H4 pattern). Restore the anchor through bootstrap (step 1). Set the high-water to the **highest published** values, never lower. Issue a new statement at the next revision; never reuse one |
| D6 entry set differs | STOP (new resolver check) | Investigate. Treat as possible compromise (P4-1, rule 3) |
| An anchor or high-water below the published values | `TRUST_ANCHOR_SUBSTITUTED` or `ROLLBACK_DETECTED` | As above; record the incident |
| An authority key is compromised | `AUTHORITY_QUARANTINED` | A new anchor epoch (IC-16), re-approval (IC-17), published off-host first |
| PARADOX is lost | No local state | Off-host Register and custody; a new host is a new host-preparation phase |

### 7.4 Host evidence before `Resolve-NsA4ProductionAuthority` may become available

All are **PENDING**. The resolver stays **UNAVAILABLE** until every item is met **and** a reviewed implementation slice enables it. That slice is not part of this package.

| # | Evidence | Source |
| --- | --- | --- |
| PE-1 | R is distinct from O and is not an administrator (`whoami /groups`) | A4-V2A note section 5, item 1; HA-03, HA-04 |
| PE-2 | D6's exact ACL output: O write, R read only | Item 2; HA-24 |
| PE-3 | As R: writing, replacing, deleting, renaming or restoring an older copy of each D6 store is refused | Item 3; HA-25 to HA-27 |
| PE-4 | HE-1 to HE-6 with a **TEST** security key | Item 4; HA-28 |
| PE-5 | End-to-end refusals with TEST statements on PARADOX: an older statement, a replaced statement, a lowered high-water, another A1 | Item 5; HA-29 |
| PE-6 | No GitHub or OneDrive write credential usable by R | Item 6; HA-07 |
| PE-7 | R cannot reach O's Docker engine, and R's bind mounts carry R's rights | Section 4.2; HA-11, HA-14 |
| PE-8 | D3, D4 and D7 descriptors exact; reparse substitution refused | HA-19, HA-22, HA-32 |
| PE-9 | Fail-closed after restart | HA-36 |
| PE-10 | Owner decisions: IC-1 to IC-15, IC-18 to IC-22, P4-2, AS-1 to AS-12, HD-9; V12 implemented; procurement and enrollment (A4-P12) | Verifier record, section 15.8 |

## 8. Host acceptance matrix

> *Note, 2026-12-23:* the Status column is updated for the single-account decision. The status meanings and the reason for each row are in [section 12.2](#122-host-acceptance-checks). No row is executed or PASS, and the other columns are not rewritten.

Every row is **PLANNED — NOT VERIFIED**. "O" means O's console session, and "R" means R's console session. Evidence is kept in the owner's host-preparation record, and is copied into an HP8-style run folder once D5 exists.

| ID | Prerequisite | Action or verification | Expected result | Required evidence | STOP condition | Rollback | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| HA-01 | H1 authorized | O: `whoami /user /groups`; `Get-LocalUser dhrub` | O's SID; `S-1-5-32-544` present; `PrincipalSource MicrosoftAccount` | Output | Different identity or not an administrator | None (read-only) | PENDING REASSESSMENT (2026-12-23) |
| HA-02 | HA-01 | O: list local users and groups; `docker-users` existence | No `northstar-runner`; the account list as reported in register section 47 | Output | The name exists; an unreported account | None | PENDING REASSESSMENT (2026-12-23) |
| HA-03 | HA-02; section 3.2 run | Section 3.3, owner part | One account; SID recorded; member of `S-1-5-32-545` only | `h1-verify-owner` output | Any other membership | Section 3.4 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-04 | HA-03 | Section 3.3, runner part (`whoami /groups /priv`) | Medium label; no administrator SID; standard privileges | Output | Any administrator SID or extra privilege | Section 3.4 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-05 | HA-03 | O: R's membership of Remote Desktop Users, Remote Management Users, Backup Operators, Hyper-V Administrators, `docker-users`, OpenSSH Users; `sshd` service state | None of them; `sshd` absent or R excluded | Output | Any membership; `sshd` reachable by R | Remove the membership (owner-authorized) | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-06 | HA-04 | R: read `C:\Users\dhrub` and `.ssh`; enumerate security-key handles | Refused; no key handle readable | `h1-verify-runner` output | Any read succeeds | Section 3.4 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-07 | HA-04 | R: `cmdkey /list`; OneDrive sign-in state; `git config --global --list`; `gh auth status` if installed | No owner, GitHub or Microsoft-account credential; OneDrive not signed in | Output | Any credential | Remove it (owner) | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-08 | HA-04 | O: Developer Mode state (`AllowDevelopmentWithoutDevLicense`); R: `whoami /priv` for `SeCreateSymbolicLinkPrivilege` | Developer Mode off; privilege absent | Output | Either present | Owner decision | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-09 | H2 authorized | O, read-only: Docker Desktop version (HKCU uninstall entry), mode, backend (`wsl --list --verbose`, `wsl --version`), `docker info` engine ID, `com.docker.service` absent | Per-user, WSL 2, WSL ≥ 2.1.5; engine ID recorded | Output | Backend not WSL 2; all-users mode | None | PENDING REASSESSMENT (2026-12-23) |
| HA-10 | HA-09 | O, with O's Docker Desktop **running**: the Futures baseline. Engine ID; volume, image and container inventories, with each container's running state; both tasks' state, principal and exported-XML SHA-256; `settings-store.json` and `.wslconfig` SHA-256. *Added 2026-12-22 (sequential H2; MW-4):* Docker Desktop, client and server versions; `wsl --version`; `wsl --list --verbose`; a listing (names and sizes) of `C:\Users\dhrub\AppData\Local\Docker`. Read-only: nothing in O's environment is modified or deleted | Recorded | `h2-futures-before` | Any query fails; any step would modify an owner resource | None | PENDING REASSESSMENT (2026-12-23) |
| HA-11 | HA-10; before R's install | R: connect to O's engine pipe (`NamedPipeClientStream` to the engine pipe O's context names, 2-second timeout); `docker` on PATH | Refused or not found; no CLI | Output | **Any connection: R is owner-equivalent; BLOCKER** | None | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-12 | HA-11; *2026-12-22:* HA-39 (O's Docker Desktop stopped inside an authorized window) | R: verify the installer's Authenticode signature and SHA-256; `install --user --accept-license --backend=wsl-2`; *2026-12-22:* set R's *start at sign-in* off | No UAC prompt; per-user install under R's profile; no `com.docker.service`; R not in `docker-users`; no machine-wide change | Installer hash and signature; install log | A UAC prompt (never answered); any other mode; a machine-wide change required; installation fails (**incompatibility**, recorded) | R-session uninstall (section 4.6); restoration MW-7 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-13 | HA-12 | *Revised 2026-12-22: sequential; concurrency is not required (section 4.6).* R, with O's Docker Desktop stopped: R's engine ID, read twice across one restart of R's Docker Desktop; R's volume, image and container inventories; `wsl --list --verbose` in R's session; an attempt to read `C:\Users\dhrub\AppData\Local\Docker` | R's ID differs from O's HA-09 ID and is stable; R's engine holds no Futures volume, image or container; R lists only its own distributions; O's Docker data refused | Output; O's HA-09 ID for comparison | Same ID as O's; any Futures resource visible to R; O's data readable (**BLOCKER**); R's instance fails to start (**incompatibility**, recorded) | Section 4.6 rollback; HD-11 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-14 | HA-13; disposable probe folders (owner-created: one R-read-only, one R-writable) | R: a root container, by pinned image digest, writes into each bind mount | Read-only probe: write refused, no file. Writable probe: write and Windows read-back pass | Output; directory listings | **Write succeeds in the read-only probe: BLOCKER** | Owner removes the probe folders | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-15 | HA-14 | R: remove the probe containers and image by exact ID | R's inventories equal its post-install baseline | Before and after inventories | Residue | Remove by exact ID | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-16 | HA-15; *2026-12-22:* HA-40 | O: repeat HA-10 after restoration | Equal to `h2-futures-before`, line for line. The only exception is the Docker data listing's sizes, which are recorded and not compared | `h2-futures-after`; comparison | Any difference: STOP; nothing on the Futures side is repaired, reset or recreated | Owner review | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-17 | HA-16 | O: `Get-ScheduledTask` for both tasks | Both `Disabled`, principal `dhrub`, XML SHA-256 unchanged | Output | Any change | Owner review | PENDING REASSESSMENT (2026-12-23) |
| HA-18 | H3 authorized; HD-3, HD-4 | O (elevated, read-only): existence of D1 to D7; `Assert-NsNoReparsePath -AllowMissing` on each | All absent; ancestors plain directories; absence told apart from inaccessibility | Output | A target exists (never adopted); a reparse ancestor | None | PENDING REASSESSMENT (2026-12-23) |
| HA-19 | HA-18 | H3 and H4 creation (`New-NsApprovedDirectory`), then section 5.5 `h3-verify` | Every descriptor equals its approved set; empty | `Get-NsAclLines` per folder | Any difference | Section 5.6 | PENDING REASSESSMENT (2026-12-23) |
| HA-20 | HA-19 | R: write probes in D1, D2 (overwrite, delete), D3, D4 | Refused | `h3-probe-runner` output | Any success | Owner disposes; section 5.6 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-21 | HA-19 | R: rename or delete D1 to D7; delete through the parent; R's effective rights on `C:\` and `C:\ProgramData` | Refused; no delete-child on any ancestor | Output | Any success | As HA-20 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-22 | HA-19 | R: create a junction in D5 and D7 pointing at D3; point a disposable settings copy at it; run `Assert-NsNoReparsePath` and `Get-NsA4PreRunWorkRoot` | Both STOP; symbolic-link creation refused | Output | Any gate passes | Owner removes the junction | PENDING REASSESSMENT (2026-12-23) |
| HA-23 | HA-19 | R: MP5 and MP6 mechanics with a **disposable, non-A4** file in D2: copy (overwrite false), read-only attribute, inherited entries; then overwrite, delete and attribute-clear probes | Placement passes; every probe refused | Output | Placement fails, or any probe succeeds → HD-8 | Owner removes the file by exact path | PENDING REASSESSMENT (2026-12-23) |
| HA-24 | H4 authorized | O: D6 and its three children descriptors | Exact (section 5.3) | `Get-NsAclLines` | Any difference | Section 5.6 | PENDING REASSESSMENT (2026-12-23) |
| HA-25 | HA-24; a TEST anchor placed by O | R: write, replace, delete, rename, restore-older-copy probes on `trust-anchor` | Refused; SHA-256 unchanged | Output; SHA-256 before and after | Any success | Owner disposes; incident record | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-26 | HA-24; TEST current evidence | As HA-25 on `current-reference` | Refused | As HA-25 | Any success | As HA-25 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-27 | HA-24; TEST high-water | As HA-25 on `high-water`, including copying an older TEST high-water over it | Refused | As HA-25 | Any success | As HA-25 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-28 | HA-24; a TEST security key (A4-P12) | O: HE-1 to HE-6 (C1-5 package section 6.2) | As specified there | HE outputs; IC-6 success line | Any HE fails | TEST key handles removed by exact path | PLANNED |
| HA-29 | HA-27, HA-28 | R: the TestOnly policy against TEST statements on PARADOX: an older statement, a replaced statement, a lowered high-water, another A1 | Each refused with its code; a valid set gives `AUTHORITY_VERIFIED_TEST_ONLY`, `MayProceed $false` | Result objects | Any unexpected acceptance | None | PENDING REASSESSMENT (2026-12-23) |
| HA-30 | HA-19 | O places the merged modules in D4; R: SHA-256 of each; `Import-NsA4Preflight` with an altered copy elsewhere | Hashes equal the merged values; an altered copy refused; R cannot replace D4 files | Output | Hash mismatch; any replacement | Owner disposes | PENDING REASSESSMENT (2026-12-23) |
| HA-31 | HA-30 | R: `Invoke-NsA4Preflight` and `Assert-NsA4Preflight` | `NOT_AUTHORIZED` / `PRODUCTION_AUTHORITY_UNAVAILABLE`; Assert STOPs | Result | Any other outcome | None | PENDING REASSESSMENT (2026-12-23) |
| HA-32 | H5 authorized | O creates D7 (H5); verify descriptor, emptiness, reparse safety; R creates and removes a subfolder; R cannot rename or delete D7 | As stated | Output | Any difference or success | Section 5.6 | PENDING REASSESSMENT (2026-12-23) |
| HA-33 | HA-32 | R: `Get-NsA4PreRunWorkRoot` with D7 non-empty, with a reparse component, overlapping D5, and unset | Each STOPs | Output | Any passes | Owner removes the stray entry | PENDING REASSESSMENT (2026-12-23) |
| HA-34 | HA-32 | R: a TestOnly verification with D7 as `WorkRoot`, then a forced failure | D7 empty after both; `CleanupComplete` true | Listings | Residue | Owner disposes | PENDING REASSESSMENT (2026-12-23) |
| HA-35 | HA-31 | R: an A4-gated template with placeholders unfilled; inventories of R's engine and D5 | STOP before any run folder or Docker call; no Equity volume; no run folder except host preparation | Output | Any Equity resource or run | Owner review | PENDING REASSESSMENT (2026-12-23) |
| HA-36 | HA-35 | Restart PARADOX; repeat HA-17, HA-19 (descriptors), HA-31; D6 SHA-256 values | Unchanged; resolver UNAVAILABLE; tasks Disabled | Output | Any change | Owner review | PENDING REASSESSMENT (2026-12-23) |
| HA-37 | HA-01 to HA-36 | Owner review of sections 3.4, 5.6, 7.3 and the H1 to H5 rollbacks, including AM-6 | Accepted, or amended | Owner record | Not accepted | — | PENDING REASSESSMENT (2026-12-23) |
| HA-38 | HA-37 | Owner review of publish-before-advance and the bootstrap procedure (section 7) | Accepted, or amended (HD-9) | Owner record | Not accepted | — | PLANNED |
| HA-39 | *Added 2026-12-22 (H2).* The maintenance window authorized (HD-13) and open; MW-1 to MW-4 met; HA-10, HA-11 | O: *Quit Docker Desktop* through its own menu; then `docker info`; `wsl --list --verbose` (read-only) | No engine connection; O's `docker-desktop` distribution **Stopped** and still registered; both tasks Disabled; nothing else changed | Window record; outputs; time | No authorized window; the quit hangs or would need force; a distribution missing; a task not Disabled | Start O's Docker Desktop (MW-7) | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-40 | *Added 2026-12-22 (H2).* HA-15, or any earlier H2 STOP; R's Docker Desktop quit; R signed out | O: start Docker Desktop; engine ID; Docker Desktop, client and server versions; `wsl --version`; `settings-store.json` and `.wslconfig` SHA-256; container running state | Engine ID equal to HA-09; versions and hashes equal to HA-10 (Docker 29.8.0 and WSL 2.7.14, as owner-reported, are confirmed at HA-09 and HA-10, not assumed); running state equal | `h2-restore` output; comparison | O's Docker Desktop fails to start, or any difference: STOP. No reset, purge, reinstall or repair; tasks stay Disabled | Owner recovery decision, outside H2 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |
| HA-41 | *Added 2026-12-22 (H2).* HA-40, HA-16; R signed in; R's Docker Desktop **not** running; O's engine running | R: `docker info`; a pipe connection to O's engine pipe (as HA-11); a read of `C:\Users\dhrub\AppData\Local\Docker` | All refused; R's CLI does not reach O's engine | Output | **Any connection or read: BLOCKER**; R's Docker Desktop found running | Disable R (section 3.4); HD-11 | SUPERSEDED — NOT APPLICABLE (2026-12-23) |

**Counts:** 41 checks, H1: 8, H2: 12 (HA-09 to HA-17, and HA-39 to HA-41, added 2026-12-22), H3: 6, H4: 8, H5: 3, H6: 4. **0 executed, 0 verified.** Identities HA-01 to HA-38 are unchanged; HA-10, HA-12, HA-13 and HA-16 are revised in place for the sequential strategy. The only element removed is HA-13's concurrent operation, which the owner's decision of 2026-12-22 dropped as a requirement. Every isolation expectation is kept or strengthened, and HA-41 adds the check against O's running engine.

*2026-12-23, single-account decision:* 20 **SUPERSEDED — NOT APPLICABLE**, 19 **PENDING REASSESSMENT**, 2 **PLANNED**. Still **0 executed, 0 verified, 0 PASS** (section 12.2).

## 9. Execution phases H1 to H6

> *Note, 2026-12-23:* H1 and H2 are **SUPERSEDED — NOT APPLICABLE**. H3 to H6 stay **NOT AUTHORIZED** and are **PENDING REASSESSMENT** under one account ([section 12](#12-single-account-reassessment-for-v1-2026-12-23)). The text below is not rewritten.

None is authorized. Each needs its own owner authorization, recorded before it starts. **No phase migrates Futures, enables a task, activates Equity, or runs any D05-R or D05-X procedure.**

| Phase | Owner authorization | Exact host changes | Preconditions | Acceptance | STOP conditions | Rollback | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **H1** Account | HD-1 | Create `northstar-runner`; add it to `Users` only | Register section 47 facts confirmed | HA-01 to HA-08 | Any H1 STOP of section 3 | Disable R (section 3.4) | Identity, SID, groups, `whoami` output |
| **H2** Docker, **sequential** (methodology approved 2026-12-22; section 4.6) | HD-2, **and** HD-13 for the maintenance window. Neither includes H1 | Inside the authorized window only: O quits and later restarts O's Docker Desktop; a per-user Docker Desktop in R's profile, with *start at sign-in* off; two owner-created disposable probe folders; one disposable pinned image in R's engine, removed afterwards. **No change to any owner resource** | H1 accepted; O's backend is WSL 2 (HA-09); MW-1 to MW-4; both tasks Disabled | HA-09 to HA-17; HA-39 to HA-41 | Section 4.6: any window condition unmet; HA-11, HA-13, HA-14 or HA-41 BLOCKER; a UAC prompt; incompatibility; any restoration difference; any refused command | Section 4.6: restoration always runs (MW-7); R's Docker Desktop removed from R's session; R's WSL data left in place; never `wsl --unregister` | Window record; Futures before and after; stop and restoration evidence; engine IDs; installer hash; HA-41 refusals |
| **H3** Directories | HD-3, HD-4 (C1-4) | Create D1 to D5 with approved entry sets (extended HP template, RC-7). **No change to D8** | H1; H2 accepted, or HD-11 decided | HA-18 to HA-23 | Any HP-style STOP; any probe success | Section 5.6 | `Get-NsAclLines`; probe outputs |
| **H4** Authority protection | HD-9; A4-P12 for HA-28 | Create D6; place TEST anchor, evidence and high-water; TEST security-key artefacts | H3 accepted | HA-24 to HA-31 | Any write by R succeeds; any HE fails; production not `NOT_AUTHORIZED` | Remove TEST artefacts by exact path; D6 stays empty | Descriptors; refusals; HE outputs |
| **H5** Pre-run root | HD-3, HD-4 | Create D7 | H3 accepted | HA-32 to HA-34 | As section 6 | Section 5.6 | Descriptor; refusal outputs |
| **H6** Acceptance | Owner review | None (one restart for HA-36) | H1 to H5 accepted | HA-35 to HA-38 | Any change after restart | Owner review | Restart comparison; owner record |

**Dependencies.**
- **H1 → H2.** R must exist. This is a dependency, not an authorization: H1 needs its own HD-1, and neither H2's authorization (HD-2) nor the maintenance window (HD-13) includes it.
- **Within H2.** HA-09, HA-10 and HA-11 come before the window's stop (HA-39). HA-12 to HA-15 run only while O's Docker Desktop is stopped. HA-40, HA-16, HA-17 and HA-41 always run after it is restarted (MW-7).
- **H2 → H3.** If DK-1 fails, including by incompatibility, the entry sets and RC-1 to RC-3 change.
- **H3 → H4 and H5.** The paths compared against must exist.
- **HA-28 also needs A4-P12**, the hardware decision, which is not authorized.
- **H6 last.** HA-36's restart also re-checks that O's Docker Desktop and the tasks are as HA-40 and HA-17 left them.
- **Outside the sequence:** RC-1 to RC-7 need their own slices or decisions before any D05-R executable review relies on the two-account model.

**Preserved boundaries.**
- H1 to H6 are host preparation, not D05-R or D05-X.
- No real A4 record, no real key, no Equity database or volume, and no approved manifest is involved.
- Drill 0, SL6 to SL8 and the D1 and V1 write-refusal evidence stay mandatory and untouched.

## 10. Remaining owner approvals and blocking uncertainties

> *Note, 2026-12-23:* dispositions of HD-1 to HD-13 are in [section 12.1](#121-disposition-of-the-packages-elements). The text below is not rewritten.

**Owner decisions needed** (none is made here):

| # | Decision |
| --- | --- |
| HD-1 | Authorize H1, and choose the runner password's custody |
| HD-2 | Authorize H2: DK-1, sequential (section 4.6), with disposable resources; the probe image digest; the Docker Desktop installer version; whether a failed R installation is uninstalled. *The methodology is approved (2026-12-22); the execution is not* |
| HD-3 | Approve paths D3, D4, D6, D7, and confirm D1, D2, D5 |
| HD-4 | Approve the entry sets (C1-4), captured verbatim after creation with real SIDs |
| HD-5 | The backup root: an entry for R on the existing root, or a new root (RC-2) |
| HD-6 | FS1 and FS2 under two engines (RC-1; C1-7) |
| HD-7 | The PV re-demonstration scope and the image transfer into R's engine (RC-3) |
| HD-8 | The manifest placement rights model, if HA-23 fails (RC-4) |
| HD-9 | The production trust-anchor source class, the bootstrap and publish-before-advance (section 7; part of A4-P11's remaining details) |
| HD-10 | A TEST security key for HE-1 to HE-6 (A4-P12) |
| HD-11 | *Revised 2026-12-22.* If DK-1 fails the sequential H2 (incompatibility or isolation): DK-4, or another host. Separately, and later: whether routine operation may run the two environments in turn, and how a switch-over is controlled |
| HD-12 | Later, separately: any scheduled-task migration to R. Not proposed here |
| HD-13 | *Added 2026-12-22.* Authorize one maintenance window for H2 (MW-1): its date, start, latest end and owner presence. **Required before any stop of O's Docker Desktop** |

**Blocking uncertainties:**
1. **Whether a second per-user installation works at all** (G10). Concurrency is no longer required (2026-12-22). Still open: whether R's environment installs and starts while O's is stopped, without a machine-wide change, and leaves O's intact on restart (HA-12, HA-13, HA-40). It **may prove incompatible**.
2. **Engine-pipe isolation and bind-mount rights** (HA-11, HA-14, HA-41). Either failing blocks the two-account model for Docker procedures.
3. **O's actual backend** (HA-09).
4. **Docker's omission of Home** from the WSL 2 system-requirements list (G7).
5. **Memory headroom.** About 15.4 GB physical and 2.65 GB free at inspection; 198.04 GB free on C: (owner-reported, 2026-12-22). The sequential method avoids two Linux VMs at once. Whether R's VM runs within the memory freed by stopping O's is **not shown**.
6. **MP placement** under create-only rights (HA-23).
7. **D2 and D5 absence:** absent, or only inaccessible (HA-18).
8. **The production trust-anchor source class** does not exist in code. Enabling one is a reviewed slice after PE-1 to PE-10.
9. **V12 custody** is not implemented.
10. **Physical hardware signing** is not verified, and procurement is not authorized.

## 11. Validation of this package

| Check | Result |
| --- | --- |
| Register consistency | Statuses match register sections 39 to 46: P4-1, IC-16 and IC-17 approved; A4-P4 and A4-P11 conditional directions; the resolver UNAVAILABLE; criterion 6 not met |
| A4-P4 and A4-P11 | PA-1 to PA-6 and the A4-V2A host evidence items 1 to 6 are mapped to PE-1 to PE-6; AS-1 to AS-12 are unchanged and pending |
| OD-4, OD-7, OD-9 | The D2 and D5 paths keep their conditional status; OD-7 is closed with limitations and unchanged; the PV scopes are not extended (RC-3) |
| Runbook section 27 | No template, function or setting is changed. Seven compatibility consequences are recorded (RC-1 to RC-7). One dated cross-reference is added to section 27.13 |
| Windows Home | Section 4.3, row G |
| Docker modes | Section 4.1, from the documentation as read 2026-12-22. Not verified on PARADOX |
| Sequential H2 (2026-12-22) | The concurrent-instance requirement is replaced by section 4.6. Engine and account isolation are kept (sections 3.1 and 4.2). HA-01 to HA-38 keep their identities; HA-39 to HA-41 are added; H1 stays separately gated. The methodology approval authorizes no host change |
| STOP and rollback | Every HA row and every phase has both |
| Authorization | Nothing is authorized. Every check is PLANNED; every path and entry set is PROPOSED |
| Single-account reassessment (2026-12-23) | Section 12. Historical text kept; only the section 8 Status column and dated notes change. No check is PASS; HA-01 to HA-41 keep their identities. No host operation is authorized |

## 12. Single-account reassessment for V1 (2026-12-23)

On 2026-12-23 the owner decided that Northstar V1 on PARADOX runs under **one Windows account**, `PARADOX\dhrub` (O), with O's existing Docker Desktop ([register section 48](../product/Equity-Intraday-V1-EI7-Decision-Register.md#48-single-account-v1-host-model-on-paradox-two-account-direction-superseded-for-v1-2026-12-23)). `PARADOX\northstar-runner` (R) is not created, and no second Docker Desktop is installed.
- **What is superseded.** This package's two-account execution plan is **SUPERSEDED FOR V1**. Sections 1 to 11 are kept as historical traceability. The only changes are dated additions (status rows, notes, one validation row) and the Status column of section 8.
- **No PASS.** Nothing in this package was executed. No check is reported as passed.
- **No separation remains.** O is an administrator and the runtime identity. NTFS ACLs on PARADOX give no owner-versus-runtime boundary. Where this package relied on R being unable to write something, that protection does not exist (register section 48.5).

### 12.1 Disposition of the package's elements

| Element | Disposition (2026-12-23) |
| --- | --- |
| Section 2: decisions; R's role | **SUPERSEDED FOR V1**; historical |
| Section 3: AM-1 to AM-7; R's creation, verification, disable and rollback | **SUPERSEDED — NOT APPLICABLE** |
| Section 4.1: Docker documentation facts G1 to G10 | Kept as recorded facts |
| Section 4.2: a process that reaches O's engine can bind-mount anything O can write | **Still true, and now the V1 case.** Every V1 container runs under O's engine. Bind scope is limited by the runbook's gates, not by account rights (register 48C-3) |
| Section 4.3 and 4.4: DK-1 to DK-5 | DK-1 to DK-4: **NOT APPLICABLE**. DK-5's refusal: **superseded** as a verdict. Its reason, that PA-3 cannot then be met, is carried into register 48D-1 |
| Section 4.5: RC-1 to RC-4 | **NOT APPLICABLE.** V1 runs as O, under the engine where the PV evidence was gathered, and as the account the backup root grants |
| Section 4.5: RC-5 to RC-7 | RC-5: **PENDING REASSESSMENT** (register 48C-5). RC-6 and RC-7: unchanged |
| Section 4.6: the sequential H2, MW-1 to MW-8, S1 to S11 | **SUPERSEDED — NOT APPLICABLE** |
| Section 5: D1 to D8 and their purposes | Paths stay **PROPOSED** (D2, D5 conditional; D8 owner-selected) |
| Section 5.3 to 5.6: entry sets, rules, verification | **PENDING REASSESSMENT.** R's entries and R's probes fall away. Entry sets become drift and accident detection only (register 48C-1) |
| Section 6: the pre-run work root | Path **PROPOSED**. Owner O; the entry set is **PENDING REASSESSMENT**. The runbook section 27.13 requirements are unchanged |
| Section 7.1 to 7.3: D6 as protected local state; the `OWNER-PROTECTED-STORE` proposal; publish-before-advance | D6's protection relied on R. As an independent authority it is **BLOCKED** (register 48D-1, 48D-2). Publish-before-advance stays a proposal |
| Section 7.4: PE-1 to PE-10 | PE-1 to PE-3 and PE-7: **BLOCKED** as written (48D-3). PE-6: replaced by the credential inventory of O's session (48C-2). PE-4, PE-5 and PE-8 to PE-10: **PENDING REASSESSMENT**. The resolver stays **UNAVAILABLE** |
| Section 9: phases | H1 and H2: **SUPERSEDED — NOT APPLICABLE**. H3 to H6: **NOT AUTHORIZED; PENDING REASSESSMENT** (register 48C-6) |
| Section 10: HD-1 to HD-13 | HD-1, HD-2, HD-5 to HD-8, HD-11 to HD-13: **NOT APPLICABLE**. HD-3, HD-4, HD-9, HD-10: **PENDING**; HD-9 is blocked on register 48D-1 and 48D-2 |

### 12.2 Host acceptance checks

Status meanings:
- **SUPERSEDED — NOT APPLICABLE:** the check exists only for R or R's Docker environment.
- **PENDING REASSESSMENT:** the purpose stands, but the actor, prerequisite, entry set or expected result assumed R. The row needs a revised, owner-approved version before use.
- **PLANNED:** applies as written.

| ID | Status (2026-12-23) | Reason |
| --- | --- | --- |
| HA-01 | PENDING REASSESSMENT | O's identity record is still useful as the V1 execution identity. Its prerequisite, H1, no longer exists |
| HA-02 | PENDING REASSESSMENT | The account list. "No `northstar-runner`" is now the required state. Prerequisite H1 gone |
| HA-03 to HA-06 | SUPERSEDED — NOT APPLICABLE | R's creation, groups, privileges, remote access and profile reads |
| HA-07 | SUPERSEDED — NOT APPLICABLE | R's credentials. Its purpose passes to the credential inventory of O's session (register 48C-2) |
| HA-08 | SUPERSEDED — NOT APPLICABLE | Symbolic-link privilege for R. O is an administrator |
| HA-09 | PENDING REASSESSMENT | O's actual backend is still unknown and matters for D05 binds. Prerequisite H2 gone |
| HA-10 | PENDING REASSESSMENT | A read-only Futures inventory, relevant to register section 48.3. Its H2 purpose is superseded |
| HA-11 to HA-16 | SUPERSEDED — NOT APPLICABLE | R's engine isolation, installation, binds and cleanup, and the comparison after restoration |
| HA-17 | PENDING REASSESSMENT | Task state, read-only; still relevant. Prerequisite HA-16 superseded |
| HA-18 | PENDING REASSESSMENT | The absence check of D1 to D7 stands. HD-3 and HD-4 are reassessed |
| HA-19 | PENDING REASSESSMENT | Creation and descriptors, with entry sets without R |
| HA-20, HA-21 | SUPERSEDED — NOT APPLICABLE | R's write, rename and delete probes. No single-account equivalent provides a boundary (register 48D-3) |
| HA-22 | PENDING REASSESSMENT | The reparse gates still need host evidence; the actor becomes O |
| HA-23 | PENDING REASSESSMENT | MP5 and MP6 as O. RC-4's create-only problem falls away; the read-only attribute and overwrite refusal still need evidence |
| HA-24 | PENDING REASSESSMENT | D6 descriptors. D6's role is blocked (register 48D-2) |
| HA-25 to HA-27 | SUPERSEDED — NOT APPLICABLE | R's probes on D6. Their purpose is blocked (register 48D-1, 48D-3) |
| HA-28 | PLANNED | HE-1 to HE-6, by O with a TEST key, do not depend on the account model. Its prerequisite HA-24 is to be re-pointed; A4-P12 still needed |
| HA-29 | PENDING REASSESSMENT | TestOnly refusals end to end. The actor becomes O; production relevance depends on register 48D-1 and 48D-2 |
| HA-30 | PENDING REASSESSMENT | Module hashes. "R cannot replace D4 files" no longer holds (register 48C-5) |
| HA-31 | PENDING REASSESSMENT | Preflight outcome; the actor becomes O |
| HA-32 to HA-34 | PENDING REASSESSMENT | The work root: owner O, an entry set without R, actor O |
| HA-35 | PENDING REASSESSMENT | A4-gated STOP. The inventories become O's engine, which holds the Futures resources |
| HA-36 | PENDING REASSESSMENT | The restart check names HA-17, HA-19, HA-31 and D6 |
| HA-37 | PENDING REASSESSMENT | The owner review names AM-6 and the H1 to H5 rollbacks |
| HA-38 | PLANNED | Owner review of publish-before-advance and the bootstrap procedure |
| HA-39 to HA-41 | SUPERSEDED — NOT APPLICABLE | The maintenance-window stop, the restoration of O's Docker Desktop, and R's refusal at O's running engine: all for the sequential H2 |

**Counts:** 41 checks. **20 SUPERSEDED — NOT APPLICABLE**, **19 PENDING REASSESSMENT**, **2 PLANNED**. **0 executed, 0 verified, 0 PASS.** No identity is deleted or renumbered.

### 12.3 What this section does not do

- It authorizes no host operation, no Docker change and no scheduled-task change.
- It does not revise the PENDING REASSESSMENT rows. That needs a revised, bounded single-account host-preparation phase, separately approved (register 48C-6).
- It does not claim that any alternative control exists or meets acceptance.

## Related documents

- [EI-7 Decision Register](../product/Equity-Intraday-V1-EI7-Decision-Register.md): sections 28, 34 to 48
- [EI7E-D05 Sealed Synthetic Database Operational Runbook](Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md): sections 24, 27.2, 27.3, 27.3.1, 27.5.3, 27.10 to 27.13
- [C1-5 Signed A4 Custody Implementation and Acceptance Package](../product/Equity-Intraday-V1-EI7E-D05-C1-5-Signed-A4-Custody-Implementation-and-Acceptance-Package.md)
- [A4-V2A Trust Authority and Test-Only Preflight](Equity-Intraday-V1-EI7E-D05-A4-V2A-Trust-Authority-and-Test-Only-Preflight.md): section 5
- [A4-V1 Signed Approval Verifier](Equity-Intraday-V1-EI7E-D05-A4-V1-Signed-Approval-Verifier.md): sections 14 and 15
- [Indian Futures Deployment Runbook](Indian-Futures-Deployment-Runbook.md): the Windows scheduled-task section
