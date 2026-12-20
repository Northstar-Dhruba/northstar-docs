#Requires -Version 5.1
<#
.SYNOPSIS
    A4-V3A: verification of an owner-signed A4 authority statement against an independent owner trust anchor.

.DESCRIPTION
    ENGINEERING SLICE A4-V3A -- SYNTHETIC ONLY. NOT INTEGRATED. NOT AUTHORIZED FOR OPERATIONAL USE.

    Implements the A4-P11 design direction the owner approved, conditionally, on 2026-12-20 (EI-7 Decision
    Register section 46): an owner-signed authority statement, 'northstar-a4-authority 1', signed in its own
    SSHSIG namespace 'northstar-a4-authority@1', verified against an owner trust anchor that the statement can
    never supply, and made current only by independently authenticated current-revision and high-water evidence.

    Trust boundary:
      - The authority trust anchor (the owner keys that may sign statements, their types, states and epochs,
        and the anchor revision) is a separate typed input. No production source for it is established, so
        only a TEST-ONLY-SIMULATED anchor is accepted, and only under the TestOnly policy.
      - A statement never names, adds or re-states an authority key; the per-run allowed_signers file for
        'ssh-keygen -Y verify' is built from the anchor's own lines.
      - A valid signature never makes a statement current: the chain head must equal the independently
        authenticated current revision and SHA-256, and must not fall below the protected high-water.

    Outcomes: AUTHORITY_VERIFIED_TEST_ONLY (TestOnly policy only), AUTHORITY_INVALID, AUTHORITY_STALE,
    AUTHORITY_UNTRUSTED, AUTHORITY_UNAVAILABLE. No outcome is an authorization: Authorized is always $false.
    The production policy can end at most AUTHORITY_UNAVAILABLE. The production resolver of the A4-V2A
    preflight, the production preflight and the runbook gate are not changed and do not call this module.

    The byte-exact helpers of the merged verifier (NorthstarA4Verifier.psm1: one-read input bytes, canonical
    line rules, SSHSIG armour, key-blob fingerprints, held per-run copies, the binary-safe ssh-keygen call
    and its output checks) are reused unchanged, by invoking them in the verifier's own module scope.

    Importing this module defines functions and constants, and imports the verifier and preflight modules.
    It starts no process and reads or writes no file.
#>

Set-StrictMode -Version 2.0
$script:Verifier  = Import-Module (Join-Path $PSScriptRoot 'NorthstarA4Verifier.psm1') -PassThru
$script:Preflight = Import-Module (Join-Path $PSScriptRoot 'NorthstarA4Preflight.psm1') -PassThru

# --- Constants (A4-V3A contract, PROPOSED; verifier record section 15) ----------------------------------

$script:NsAuthority        = 'northstar-a4-authority@1'
$script:StatementFormat    = 'northstar-a4-authority'
$script:AnchorFormat       = 'northstar-a4-authority-anchor'
$script:TestClass          = 'TEST-ONLY-SIMULATED'
$script:TestSource         = 'TEST-FIXTURE'
$script:ProductionClasses  = @()    # no production trust-anchor or evidence provenance is established in A4-V3A
$script:ProductionSources  = @()
$script:MaxChain           = 256
$script:MaxAnchorKeys      = 16
$script:RxStatementId      = '^a4s-[0-9]{8}-[0-9]{3}$'
$script:RxBoundary         = '[1-9][0-9]{0,8}'
$script:Const              = $null

# Sources from which the public trust anchor can never originate (A4-V3A instruction, section 6).
$script:ForbiddenSources = [ordered]@{
    'CANDIDATE'           = 'the candidate'
    'AUTHORITY-STATEMENT' = 'the authority statement being checked'
    'EXECUTOR-SETTINGS'   = 'an executor-controlled settings block'
    'WRITABLE-FILE'       = 'an ordinary writable file'
    'GIT-CHECKOUT'        = 'a local Git checkout'
    'ONEDRIVE-SYNC'       = 'a synced OneDrive directory'
}

# --- Refusals and outcome classes ------------------------------------------------------------------------

function Stop-NsA4Authority {
    # The same refusal shape as the verifier's Stop-NsA4: an exception carrying a code, a step and a safe detail.
    param([string]$Code, [string]$Step, [string]$Detail)
    $e = New-Object System.Exception ("A4 authority refusal $Code at ${Step}: $Detail")
    $e.Data['NsA4Code'] = $Code; $e.Data['NsA4Step'] = $Step; $e.Data['NsA4Detail'] = $Detail
    throw $e
}

function Get-NsA4AuthorityOutcome {
    # The outcome class of a refusal code. An unknown code is AUTHORITY_INVALID (fail closed).
    param([string]$Code)
    switch -CaseSensitive ($Code) {
        { @('PRODUCTION_AUTHORITY_UNAVAILABLE', 'TRUST_ANCHOR_MISSING', 'CURRENT_EVIDENCE_MISSING', 'HIGH_WATER_MISSING',
            'INPUT_MISSING', 'TOOL_UNAVAILABLE', 'VERIFIER_PROCESS_FAILED') -ccontains $_ } { return 'AUTHORITY_UNAVAILABLE' }
        { @('TRUST_ANCHOR_UNTRUSTED', 'TEST_ONLY_TRUST_REFUSED', 'TRUST_ANCHOR_INVALID', 'TRUST_ANCHOR_SUBSTITUTED', 'EVIDENCE_UNTRUSTED',
            'KEY_TYPE_NOT_PERMITTED', 'SIGNER_UNTRUSTED', 'SIGNER_MISMATCH', 'KEY_TYPE_MISMATCH', 'KEY_STATE_REFUSED',
            'KEY_EPOCH_MISMATCH', 'AUTHORITY_QUARANTINED', 'EPOCH_UNAUTHORIZED') -ccontains $_ } { return 'AUTHORITY_UNTRUSTED' }
        { @('AUTHORITY_STALE', 'ROLLBACK_DETECTED') -ccontains $_ } { return 'AUTHORITY_STALE' }
    }
    return 'AUTHORITY_INVALID'
}

# --- Reuse of the merged verifier's internals ------------------------------------------------------------

function Invoke-NsA4Internal {
    # Runs one helper of the merged verifier, unchanged, in the verifier's own module scope.
    param([string]$Name, [hashtable]$Arguments)
    return ,(& $script:Verifier { param($n, $a) & $n @a } $Name $Arguments)
}

function Get-NsA4AuthorityConstants {
    # The verifier's own definitions, read once, so that overlapping fields use exactly its identities.
    if ($null -ne $script:Const) { return $script:Const }
    $c = & $script:Verifier {
        @{
            Principal = $script:A4Principal; ProductionKeyTypes = $script:ProductionKeyTypes; TestOnlyKeyTypes = $script:TestOnlyKeyTypes
            LabelOfType = $script:LabelOfType; MaxRecordBytes = $script:MaxRecordBytes; MaxSignatureBytes = $script:MaxSignatureBytes
            MaxAnchorBytes = $script:MaxAnchorBytes; MaxInputBytes = $script:MaxInputBytes
            RxHex = $script:RxHex; RxHexNone = $script:RxHexNone; RxAidNone = $script:RxAidNone; RxSeq = $script:RxSeq
            RxFp = $script:RxFp; RxUtc = $script:RxUtc; RxRunId = $script:RxRunId; RxAny = $script:RxAny; RxEpoch = $script:RxEpoch
            Runner = ${function:Invoke-NsA4ExternalProcess}
        }
    }
    # The statement schema, in canonical order. '=<text>' is a fixed literal; otherwise a case-sensitive pattern.
    $c.Schema = @(
        @('statement-id', $script:RxStatementId), @('authority-revision', $c.RxSeq), @('previous-statement-sha256', $c.RxHexNone),
        @('status', '^(AUTHORIZED|WITHDRAWN)$'), @('target', '=equity-d05-sealed-synthetic'), @('environment', '=PARADOX'),
        @('scope', '=SYNTHETIC'), @('approver-principal', '=northstar-owner'), @('signing-key-fingerprint', $c.RxFp),
        @('issued-utc', $c.RxUtc), @('decision-reference', $c.RxAny), @('a1-reference', $c.RxAny), @('trust-epoch', $c.RxEpoch),
        @('epoch-transition-record-sha256', $c.RxHexNone), @('allowed-signers-sha256', $c.RxHex), @('key-states-sha256', $c.RxHex),
        @('current-reference-sequence', $c.RxSeq), @('current-reference-sha256', $c.RxHex), @('current-approval-id', $c.RxAidNone),
        @('current-record-sha256', $c.RxHexNone), @('s1-run-id', $c.RxRunId), @('manifest-sha256', $c.RxHex),
        @('database-sha256', $c.RxHex), @('verifier-module-sha256', $c.RxHex), @('preflight-module-sha256', $c.RxHex)
    )
    $script:Const = $c
    return $c
}

function Get-NsA4AuthoritySha256 { param([byte[]]$Bytes) return (Invoke-NsA4Internal 'Get-NsA4Sha256Hex' @{ Bytes = $Bytes }) }

# --- Statement contract ------------------------------------------------------------------------------------

function ConvertFrom-NsA4AuthorityStatement {
    # The format line 'northstar-a4-authority 1', then exactly the schema's fields in order, under the verifier's
    # canonical byte and line rules. Returns an ordered dictionary. Never normalizes, never fills a default.
    param([byte[]]$Bytes, [string]$What, [string]$Step)
    $c = Get-NsA4AuthorityConstants
    $lines = Invoke-NsA4Internal 'Get-NsA4CanonicalLines' @{ Bytes = $Bytes; MaxBytes = $c.MaxRecordBytes; What = $What; Step = $Step }
    $pairs = @(foreach ($l in @($lines)) { ,(Invoke-NsA4Internal 'Split-NsA4Line' @{ Line = $l; What = $What; Step = $Step }) })
    if ($pairs[0][0] -cne $script:StatementFormat) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "$What does not begin with the '$($script:StatementFormat)' format line" }
    if ($pairs[0][1] -cne '1') { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "$What has an unsupported format version" }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    for ($i = 1; $i -lt $pairs.Count; $i++) { if (-not $seen.Add($pairs[$i][0])) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "$What repeats the field '$($pairs[$i][0])'" } }
    $schema = $c.Schema
    if (($pairs.Count - 1) -ne $schema.Count) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "$What has $($pairs.Count - 1) fields; the schema has $($schema.Count)" }
    $f = [ordered]@{}
    for ($i = 0; $i -lt $schema.Count; $i++) {
        $key = $schema[$i][0]; $rule = $schema[$i][1]; $pair = $pairs[$i + 1]
        if ($pair[0] -cne $key) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "$What field $($i + 1) is '$($pair[0])'; expected '$key'" }
        if ($rule.StartsWith('=')) { if ($pair[1] -cne $rule.Substring(1)) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "$What field '$key' has an unexpected value" } }
        elseif ($pair[1] -cnotmatch $rule) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "$What field '$key' is malformed" }
        $f[$key] = $pair[1]
    }
    # issued-utc is checked for validity only. No time is ever compared: freshness comes from evidence, not clocks.
    if (-not (Invoke-NsA4Internal 'Test-NsA4Utc' @{ Value = $f['issued-utc'] })) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "$What field 'issued-utc' is not a valid UTC time" }
    if (($f['authority-revision'] -ceq '1') -ne ($f['previous-statement-sha256'] -ceq 'none')) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "${What}: previous-statement-sha256 must be 'none' exactly when authority-revision is 1" }
    if (($f['trust-epoch'] -ceq '1') -ne ($f['epoch-transition-record-sha256'] -ceq 'none')) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "${What}: epoch-transition-record-sha256 must be 'none' exactly when trust-epoch is 1" }
    if (($f['current-approval-id'] -ceq 'none') -ne ($f['current-record-sha256'] -ceq 'none')) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "${What}: current-approval-id and current-record-sha256 must both be 'none' or both be set" }
    if (($f['status'] -ceq 'AUTHORIZED') -eq ($f['current-approval-id'] -ceq 'none')) { Stop-NsA4Authority 'SCHEMA_INVALID' $Step "${What}: status AUTHORIZED needs a current approval, and status WITHDRAWN must name none" }
    return $f
}

# --- Trust anchor ------------------------------------------------------------------------------------------

function Assert-NsA4Provenance {
    # The class and source of an independently supplied input. TestOnly accepts only the TEST-ONLY-SIMULATED class
    # and the TEST-FIXTURE source. Production accepts only an established production class and source: none exists.
    param($Object, [string]$Policy, [string]$What, [string]$UntrustedCode, [string]$Step)
    $class = [string]$Object.Class; $source = [string]$Object.Source
    if ($script:ForbiddenSources.Contains($source)) { Stop-NsA4Authority $UntrustedCode $Step "$What cannot originate from $($script:ForbiddenSources[$source])" }
    if ([string]::IsNullOrWhiteSpace([string]$Object.Evidence)) { Stop-NsA4Authority $UntrustedCode $Step "$What states no provenance evidence" }
    if ($Policy -ceq 'TestOnly') {
        if ($class -cne $script:TestClass -or $source -cne $script:TestSource) { Stop-NsA4Authority $UntrustedCode $Step "the TestOnly policy accepts only a TEST-ONLY-SIMULATED $What from a TEST-FIXTURE source" }
        return
    }
    if ($class -ceq $script:TestClass -or $source -ceq $script:TestSource) { Stop-NsA4Authority 'TEST_ONLY_TRUST_REFUSED' $Step "a test-only $What is never production authority" }
    if ($script:ProductionClasses -cnotcontains $class -or $script:ProductionSources -cnotcontains $source) {
        Stop-NsA4Authority $UntrustedCode $Step "no production provenance is established for the $What (A4-P11 host custody is not approved)"
    }
}

function Read-NsA4AuthorityAnchor {
    # AS2: the authority trust anchor. Returns its keys, the per-run allowed_signers bytes built from its own
    # lines, and the SHA-256 of its canonical serialization (its authenticated identity).
    param($Anchor, [string]$Policy)
    $c = Get-NsA4AuthorityConstants; $step = 'AS2'
    if (@($Anchor.PSObject.TypeNames) -notcontains 'Northstar.A4.AuthorityTrustAnchor') { Stop-NsA4Authority 'TRUST_ANCHOR_UNTRUSTED' $step 'the trust anchor is not a Northstar.A4.AuthorityTrustAnchor' }
    foreach ($p in @('Class', 'Source', 'Evidence', 'OwnerPrincipal', 'AnchorRevision', 'TrustEpoch', 'EpochOpenedAtRevision', 'EpochTransitionRecordSha256', 'SignerLines', 'KeyStateLines')) {
        if ($null -eq $Anchor.PSObject.Properties[$p]) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step "the trust anchor has no '$p' field" }
    }
    Assert-NsA4Provenance -Object $Anchor -Policy $Policy -What 'trust anchor' -UntrustedCode 'TRUST_ANCHOR_UNTRUSTED' -Step $step
    if ([string]$Anchor.OwnerPrincipal -cne $c.Principal) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'the trust anchor names another owner principal' }
    $rev = [string]$Anchor.AnchorRevision; $ep = [string]$Anchor.TrustEpoch; $opened = [string]$Anchor.EpochOpenedAtRevision; $trans = [string]$Anchor.EpochTransitionRecordSha256
    if ($rev -cnotmatch $c.RxSeq -or $ep -cnotmatch $c.RxEpoch -or $opened -cnotmatch $c.RxSeq -or $trans -cnotmatch $c.RxHexNone) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'the trust anchor revision, epoch or epoch boundary is missing or malformed' }
    if (($ep -ceq '1') -ne ($opened -ceq '1') -or ($ep -ceq '1') -ne ($trans -ceq 'none')) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'trust epoch 1 opens at revision 1 with no transition record, and only epoch 1 does' }

    $permitted = if ($Policy -ceq 'Production') { $c.ProductionKeyTypes } else { $c.ProductionKeyTypes + $c.TestOnlyKeyTypes }
    $signerLines = @($Anchor.SignerLines); $stateLines = @($Anchor.KeyStateLines)
    if ($signerLines.Count -eq 0 -or $signerLines.Count -gt $script:MaxAnchorKeys) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step "the trust anchor must hold 1 to $($script:MaxAnchorKeys) keys" }
    $rxLine = '^' + [regex]::Escape($c.Principal) + ' namespaces="' + [regex]::Escape($script:NsAuthority) + '" ([a-z0-9@.-]+) ([A-Za-z0-9+/]+={0,2})$'
    $keys = New-Object 'System.Collections.Generic.Dictionary[string,hashtable]' ([System.StringComparer]::Ordinal)
    foreach ($line in $signerLines) {
        if ([string]$line -cnotmatch $rxLine) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'an authority allowed-signers line is not in the exact required form (principal, the authority namespace only, no other option)' }
        $type = $Matches[1]; $blob = $Matches[2]
        if ($permitted -cnotcontains $type) { Stop-NsA4Authority 'KEY_TYPE_NOT_PERMITTED' $step "key type '$type' is not permitted under the $Policy policy" }
        $fp = Invoke-NsA4Internal 'Get-NsA4KeyBlobFingerprint' @{ Blob = $blob; Step = $step }
        if ($fp.Type -cne $type) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'an authority key blob does not carry its stated key type' }
        if ($keys.ContainsKey($fp.Fingerprint)) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'an authority key is listed twice' }
        $keys.Add($fp.Fingerprint, @{ Type = $type; Label = $c.LabelOfType[$type]; State = $null; Boundary = -1; Epoch = 0 })
    }
    $rxState = '^key (SHA256:[A-Za-z0-9+/]{43}) epoch (' + $script:RxBoundary + ') type ([a-z0-9@.-]+) (ACTIVE|RETIRED (' + $script:RxBoundary + ')|REVOKED (' + $script:RxBoundary + ')|COMPROMISED (none|' + $script:RxBoundary + '))$'
    $stated = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($line in $stateLines) {
        if ([string]$line -cnotmatch $rxState) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'an authority key-state line is malformed, or names an unknown state or a state with no boundary' }
        $fp = $Matches[1]; $ke = [int]$Matches[2]; $type = $Matches[3]; $parts = $Matches[4].Split(' ')
        if (-not $keys.ContainsKey($fp)) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'an authority key state names a fingerprint that no anchor key has' }
        if (-not $stated.Add($fp)) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'an authority key has two states' }
        if ($type -cne $keys[$fp].Type) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'an authority key state pins a key type other than its line (algorithm substitution)' }
        if ($ke -gt [int]$ep) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'an authority key is placed in an epoch after the anchor epoch' }
        $k = $keys[$fp]; $k.Epoch = $ke; $k.State = $parts[0]
        if ($parts.Count -gt 1 -and $parts[1] -cne 'none') { $k.Boundary = [int]$parts[1] }
        if ($ke -eq [int]$ep -and [int]$ep -gt 1 -and $k.State -cne 'ACTIVE' -and $k.Boundary -ne -1 -and $k.Boundary -lt [int]$opened) {
            Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'a current-epoch authority key has a boundary before its epoch opened'
        }
    }
    if ($stated.Count -ne $keys.Count) { Stop-NsA4Authority 'TRUST_ANCHOR_INVALID' $step 'an authority key has no state' }

    $text = New-Object System.Text.StringBuilder
    foreach ($l in @("$($script:AnchorFormat) 1", "anchor-revision $rev", "owner-principal $($c.Principal)", "trust-epoch $ep", "epoch-opened-at-revision $opened", "epoch-transition-record-sha256 $trans") + $signerLines + $stateLines) {
        [void]$text.Append([string]$l); [void]$text.Append("`n")
    }
    $anchorBytes = [System.Text.Encoding]::ASCII.GetBytes($text.ToString())
    [void](Invoke-NsA4Internal 'Get-NsA4CanonicalLines' @{ Bytes = $anchorBytes; MaxBytes = $c.MaxAnchorBytes; What = 'the trust anchor'; Step = $step })
    $signers = New-Object System.Text.StringBuilder
    foreach ($l in $signerLines) { [void]$signers.Append([string]$l); [void]$signers.Append("`n") }
    return @{
        Keys = $keys; Revision = [int]$rev; Epoch = [int]$ep; Opened = [int]$opened; Transition = $trans
        Sha256 = (Get-NsA4AuthoritySha256 $anchorBytes); Length = $anchorBytes.Length
        SignersBytes = [System.Text.Encoding]::ASCII.GetBytes($signers.ToString())
    }
}

# --- Public: input objects (TEST-ONLY constructors) ----------------------------------------------------------

function New-NsA4TestOnlyAuthorityTrustAnchor {
    <#
    .SYNOPSIS
        TEST-ONLY. An authority trust anchor of class TEST-ONLY-SIMULATED, for disposable synthetic fixtures.
    .DESCRIPTION
        SignerLines: 'northstar-owner namespaces="northstar-a4-authority@1" <type> <blob>'.
        KeyStateLines: 'key <fingerprint> epoch <e> type <type> <ACTIVE | RETIRED <r> | REVOKED <r> | COMPROMISED <r|none>>',
        where every boundary is an authority revision. No production trust-anchor constructor exists in A4-V3A.
        Source is recorded as given, so that a forbidden source can be shown to be refused.
    #>
    param([string]$AnchorRevision, [string]$TrustEpoch, [string]$EpochOpenedAtRevision, [string]$EpochTransitionRecordSha256,
          [string[]]$SignerLines, [string[]]$KeyStateLines, [string]$OwnerPrincipal, [string]$Source, [string]$Evidence)
    return [pscustomobject]@{
        PSTypeName = 'Northstar.A4.AuthorityTrustAnchor'; Class = $script:TestClass; Source = $Source; Evidence = $Evidence
        OwnerPrincipal = $OwnerPrincipal; AnchorRevision = $AnchorRevision; TrustEpoch = $TrustEpoch
        EpochOpenedAtRevision = $EpochOpenedAtRevision; EpochTransitionRecordSha256 = $EpochTransitionRecordSha256
        SignerLines = $SignerLines; KeyStateLines = $KeyStateLines
    }
}

function New-NsA4TestOnlyAuthorityCurrentEvidence {
    <#
    .SYNOPSIS
        TEST-ONLY. Simulated independently authenticated evidence of the current authority revision and the exact
        SHA-256 of the current statement. No production source for this evidence is established in A4-V3A.
    #>
    param([string]$AuthorityRevision, [string]$StatementSha256, [string]$Source, [string]$Evidence)
    return [pscustomobject]@{
        PSTypeName = 'Northstar.A4.AuthorityCurrentEvidence'; Class = $script:TestClass; Source = $Source; Evidence = $Evidence
        AuthorityRevision = $AuthorityRevision; StatementSha256 = $StatementSha256
    }
}

function New-NsA4TestOnlyAuthorityHighWater {
    <#
    .SYNOPSIS
        TEST-ONLY. A simulated protected high-water: the authority statement, trust anchor, trust epoch and current
        reference recorded by the latest closed run. -NoPriorRun must be stated explicitly.
    #>
    param([switch]$NoPriorRun, [string]$AuthorityRevision, [string]$StatementSha256, [string]$TrustEpoch, [string]$AnchorRevision,
          [string]$AnchorSha256, [string]$ReferenceSequence, [string]$ReferenceSha256, [string]$KeyStatesSha256, [string]$Source, [string]$Evidence)
    return [pscustomobject]@{
        PSTypeName = 'Northstar.A4.AuthorityHighWater'; Class = $script:TestClass; Source = $Source; Evidence = $Evidence
        NoPriorRun = [bool]$NoPriorRun; AuthorityRevision = $AuthorityRevision; StatementSha256 = $StatementSha256; TrustEpoch = $TrustEpoch
        AnchorRevision = $AnchorRevision; AnchorSha256 = $AnchorSha256; ReferenceSequence = $ReferenceSequence
        ReferenceSha256 = $ReferenceSha256; KeyStatesSha256 = $KeyStatesSha256
    }
}

# --- Public: verification -----------------------------------------------------------------------------------

function Invoke-NsA4AuthorityStatementVerification {
    <#
    .SYNOPSIS
        Verifies one owner-signed A4 authority statement chain for one preflight request. Always returns a typed
        result; never throws; never authorizes.
    .DESCRIPTION
        Steps, in this fixed order: AS1 inputs; AS2 the authority trust anchor; AS3 the current evidence, the
        protected high-water and trust-anchor continuity; AS4 the one-read bytes, canonical form and schema of every
        statement; AS5 every statement signature (namespace northstar-a4-authority@1, principal northstar-owner,
        against a per-run allowed_signers built from the anchor only); AS6 authority key validity, epochs and
        quarantine; AS7 the statement chain; AS8 freshness against the high-water and the current evidence; AS9 the
        current statement's bindings to the request, the record trust anchor and the verifier provenance; AS10 the
        input inventory; then the gate.
    .PARAMETER StatementPaths
        The statement chain in ascending authority revision: from revision 1 when there is no prior run, otherwise
        from at or below the protected high-water revision. The last entry is the statement offered as current.
    .PARAMETER Policy
        'Production' (default): no production trust-anchor or evidence provenance is established, so this ends at
        most AUTHORITY_UNAVAILABLE. 'TestOnly': TEST-ONLY-SIMULATED inputs only; best outcome AUTHORITY_VERIFIED_TEST_ONLY.
    .PARAMETER ProcessRunner
        Test seam replacing the external ssh-keygen process.
    #>
    param(
        $Request,
        [string[]]$StatementPaths,
        [string[]]$StatementSignaturePaths,
        $TrustAnchor,
        $CurrentEvidence,
        $HighWater,
        [string[]]$PriorInventory,
        [ValidateSet('Production', 'TestOnly')][string]$Policy = 'Production',
        [scriptblock]$ProcessRunner
    )
    $held = New-Object System.Collections.ArrayList
    $workDir = $null; $step = 'AS1'
    $result = [ordered]@{
        Outcome = 'AUTHORITY_INVALID'; Code = 'INTERNAL_ERROR'; Step = 'AS1'; Detail = 'not started'; Authorized = $false
        TestOnly = ($Policy -ceq 'TestOnly'); Policy = $Policy; StatementId = $null; AuthorityRevision = $null; StatementSha256 = $null
        TrustEpoch = $null; AnchorRevision = $null; AnchorSha256 = $null; ChainLength = 0; StatementAudit = @(); Values = $null
        ProposedHighWater = $null; Inventory = @(); CleanupComplete = $true
    }
    try {
        $c = Get-NsA4AuthorityConstants
        # AS1: every required input, fail closed.
        if ($null -eq $TrustAnchor) {
            if ($Policy -ceq 'Production') { Stop-NsA4Authority 'PRODUCTION_AUTHORITY_UNAVAILABLE' $step 'no production authority trust anchor exists; production trust-anchor bootstrap is not approved' }
            Stop-NsA4Authority 'TRUST_ANCHOR_MISSING' $step 'no authority trust anchor is supplied'
        }
        if ($null -eq $CurrentEvidence) { Stop-NsA4Authority 'CURRENT_EVIDENCE_MISSING' $step 'no independently authenticated current-revision evidence is supplied' }
        if ($null -eq $HighWater) { Stop-NsA4Authority 'HIGH_WATER_MISSING' $step 'no protected high-water is supplied (use -NoPriorRun explicitly)' }
        if ($null -eq $Request -or @($Request.PSObject.TypeNames) -notcontains 'Northstar.A4.PreflightRequest') { Stop-NsA4Authority 'REQUEST_INVALID' $step 'the request is not a Northstar.A4.PreflightRequest' }
        if ([string]$Request.RunId -cnotmatch $c.RxRunId -or [string]$Request.CandidateDatabaseSha256 -cnotmatch $c.RxHex -or [string]::IsNullOrWhiteSpace([string]$Request.A1Reference)) {
            Stop-NsA4Authority 'REQUEST_INVALID' $step 'the request RUN_ID, A1 reference or database SHA-256 is missing or malformed'
        }
        foreach ($o in @(@($CurrentEvidence, 'Northstar.A4.AuthorityCurrentEvidence'), @($HighWater, 'Northstar.A4.AuthorityHighWater'))) {
            if (@($o[0].PSObject.TypeNames) -notcontains $o[1]) { Stop-NsA4Authority 'INPUT_INVALID' $step "an input is not a $($o[1]) object" }
        }
        $sp = @($StatementPaths); $ss = @($StatementSignaturePaths)
        if ($null -eq $StatementPaths -or $sp.Count -eq 0 -or $null -eq $StatementSignaturePaths -or $sp.Count -ne $ss.Count) { Stop-NsA4Authority 'INPUT_MISSING' $step 'the authority statements and their signatures are not supplied in pairs' }
        if ($sp.Count -gt $script:MaxChain) { Stop-NsA4Authority 'INPUT_INVALID' $step "the statement chain is longer than $($script:MaxChain)" }
        $mock = ($null -ne $ProcessRunner)
        $runner = if ($mock) { $ProcessRunner } else { $c.Runner }
        $kg = [string]$Request.SshKeygenPath
        if (-not $mock -and ([string]::IsNullOrWhiteSpace($kg) -or -not [System.IO.Path]::IsPathRooted($kg) -or -not [System.IO.File]::Exists($kg))) {
            Stop-NsA4Authority 'TOOL_UNAVAILABLE' $step 'ssh-keygen is not available at the supplied absolute path'
        }
        $wr = [string]$Request.WorkRoot
        if ([string]::IsNullOrWhiteSpace($wr) -or -not [System.IO.Path]::IsPathRooted($wr) -or -not [System.IO.Directory]::Exists($wr) -or
            (([System.IO.File]::GetAttributes($wr) -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)) {
            Stop-NsA4Authority 'INPUT_INVALID' $step 'the work root is not an existing, plain, absolute directory'
        }

        # AS2: the authority trust anchor. A statement can never supply the key that verifies it.
        $step = 'AS2'
        $anchor = Read-NsA4AuthorityAnchor -Anchor $TrustAnchor -Policy $Policy
        $result.AnchorRevision = $anchor.Revision; $result.AnchorSha256 = $anchor.Sha256

        # AS3: the current evidence and the protected high-water; trust-anchor continuity.
        $step = 'AS3'
        Assert-NsA4Provenance -Object $CurrentEvidence -Policy $Policy -What 'current-revision evidence' -UntrustedCode 'EVIDENCE_UNTRUSTED' -Step $step
        Assert-NsA4Provenance -Object $HighWater -Policy $Policy -What 'protected high-water' -UntrustedCode 'EVIDENCE_UNTRUSTED' -Step $step
        if ([string]$CurrentEvidence.AuthorityRevision -cnotmatch $c.RxSeq -or [string]$CurrentEvidence.StatementSha256 -cnotmatch $c.RxHex) { Stop-NsA4Authority 'INPUT_INVALID' $step 'the current-revision evidence is malformed' }
        $hw = $HighWater; $prior = -not [bool]$hw.NoPriorRun
        if ($prior) {
            if ([string]$hw.AuthorityRevision -cnotmatch $c.RxSeq -or [string]$hw.StatementSha256 -cnotmatch $c.RxHex -or [string]$hw.TrustEpoch -cnotmatch $c.RxEpoch -or
                [string]$hw.AnchorRevision -cnotmatch $c.RxSeq -or [string]$hw.AnchorSha256 -cnotmatch $c.RxHex -or [string]$hw.ReferenceSequence -cnotmatch $c.RxSeq -or
                [string]$hw.ReferenceSha256 -cnotmatch $c.RxHex -or [string]$hw.KeyStatesSha256 -cnotmatch $c.RxHexNone) {
                Stop-NsA4Authority 'INPUT_INVALID' $step 'the protected high-water is malformed'
            }
            $hwRev = [int]$hw.AuthorityRevision; $hwEpoch = [int]$hw.TrustEpoch
            if ($anchor.Epoch -lt $hwEpoch) { Stop-NsA4Authority 'ROLLBACK_DETECTED' $step 'the trust anchor epoch is below the high-water epoch' }
            if ($anchor.Revision -lt [int]$hw.AnchorRevision) { Stop-NsA4Authority 'ROLLBACK_DETECTED' $step 'the trust anchor revision is below the high-water anchor revision' }
            if ($anchor.Revision -eq [int]$hw.AnchorRevision -and $anchor.Sha256 -cne [string]$hw.AnchorSha256) {
                Stop-NsA4Authority 'TRUST_ANCHOR_SUBSTITUTED' $step 'the trust anchor differs from the one recorded at the same anchor revision (unauthenticated key change)'
            }
            if ($anchor.Epoch -gt $hwEpoch -and $anchor.Opened -le $hwRev) { Stop-NsA4Authority 'ROLLBACK_DETECTED' $step 'a recovery epoch cannot reopen authority revisions an earlier closed run already recorded' }
            if ([int]$CurrentEvidence.AuthorityRevision -lt $hwRev) { Stop-NsA4Authority 'ROLLBACK_DETECTED' $step 'the current-revision evidence is below the protected high-water' }
        }

        # AS4: one read of every input; the canonical form and schema of every statement.
        $step = 'AS4'
        $chain = New-Object System.Collections.ArrayList
        for ($i = 0; $i -lt $sp.Count; $i++) {
            $b = Invoke-NsA4Internal 'Read-NsA4InputBytes' @{ Path = $sp[$i]; What = "authority statement $($i + 1)"; MaxBytes = $c.MaxRecordBytes; Step = $step }
            $s = Invoke-NsA4Internal 'Read-NsA4InputBytes' @{ Path = $ss[$i]; What = "authority statement signature $($i + 1)"; MaxBytes = $c.MaxSignatureBytes; Step = $step }
            [void]$chain.Add(@{ Bytes = $b; SigBytes = $s; Sha256 = (Get-NsA4AuthoritySha256 $b); Fields = $null; Audit = $null })
        }
        $bSigners = Invoke-NsA4Internal 'Read-NsA4InputBytes' @{ Path = [string]$Request.AllowedSignersPath; What = 'the record allowed_signers'; MaxBytes = $c.MaxAnchorBytes; Step = $step }
        $bStates  = Invoke-NsA4Internal 'Read-NsA4InputBytes' @{ Path = [string]$Request.KeyStatesPath; What = 'the record key-states'; MaxBytes = $c.MaxAnchorBytes; Step = $step }
        $bRef     = Invoke-NsA4Internal 'Read-NsA4InputBytes' @{ Path = [string]$Request.CurrentReferencePath; What = 'the current-approval reference'; MaxBytes = $c.MaxRecordBytes; Step = $step }
        $bApp     = Invoke-NsA4Internal 'Read-NsA4InputBytes' @{ Path = [string]$Request.ApprovalRecordPath; What = 'the approval record'; MaxBytes = $c.MaxRecordBytes; Step = $step }
        $bVer     = Invoke-NsA4Internal 'Read-NsA4InputBytes' @{ Path = [string]$script:Verifier.Path; What = 'the loaded verifier module'; MaxBytes = $c.MaxInputBytes; Step = $step }
        $bPre     = Invoke-NsA4Internal 'Read-NsA4InputBytes' @{ Path = [string]$script:Preflight.Path; What = 'the loaded preflight module'; MaxBytes = $c.MaxInputBytes; Step = $step }
        for ($i = 0; $i -lt $chain.Count; $i++) {
            $chain[$i].Fields = ConvertFrom-NsA4AuthorityStatement -Bytes $chain[$i].Bytes -What "authority statement $($i + 1)" -Step $step
            Invoke-NsA4Internal 'Assert-NsA4SignatureBytes' @{ Bytes = $chain[$i].SigBytes; What = "authority statement signature $($i + 1)"; Step = $step } | Out-Null
        }

        # AS5: every statement signature, against a per-run allowed_signers built from the trust anchor only.
        $step = 'AS5'
        $workDir = [System.IO.Path]::Combine($wr, ('a4v3a-' + [guid]::NewGuid().ToString('N')))
        if ([System.IO.Directory]::Exists($workDir) -or [System.IO.File]::Exists($workDir)) { Stop-NsA4Authority 'INTERNAL_ERROR' $step 'the work directory name is not new' }
        [void][System.IO.Directory]::CreateDirectory($workDir)
        $signersCopy = Invoke-NsA4Internal 'New-NsA4HeldCopy' @{ Directory = $workDir; Name = 'authority_allowed_signers'; Bytes = $anchor.SignersBytes; Held = $held }
        for ($i = 0; $i -lt $chain.Count; $i++) {
            $f = $chain[$i].Fields; $fp = $f['signing-key-fingerprint']; $what = "authority statement revision $($f['authority-revision'])"
            if (-not $anchor.Keys.ContainsKey($fp)) { Stop-NsA4Authority 'SIGNER_UNTRUSTED' $step "$what names a signing key that the authority trust anchor does not hold" }
            $sigCopy = Invoke-NsA4Internal 'New-NsA4HeldCopy' @{ Directory = $workDir; Name = ("statement-$($i + 1).sig"); Bytes = $chain[$i].SigBytes; Held = $held }
            Invoke-NsA4Internal 'Assert-NsA4Signature' @{ Tool = $kg; Runner = $runner; SignersCopy = $signersCopy; SignatureCopy = $sigCopy; MessageBytes = $chain[$i].Bytes
                Namespace = $script:NsAuthority; ClaimedFingerprint = $fp; Keys = $anchor.Keys; Held = $held; What = $what; Step = $step } | Out-Null
        }

        # AS6: authority key validity per statement revision; epochs come only from the trust anchor; quarantine.
        $step = 'AS6'
        foreach ($k in $anchor.Keys.Values) {
            if ($k.Epoch -eq $anchor.Epoch -and $k.State -ceq 'COMPROMISED') { Stop-NsA4Authority 'AUTHORITY_QUARANTINED' $step 'the trust anchor epoch holds a compromised authority key; recovery needs an independently authenticated new anchor epoch' }
        }
        $audit = New-Object System.Collections.Generic.List[string]
        for ($i = 0; $i -lt $chain.Count; $i++) {
            $f = $chain[$i].Fields; $r = [int]$f['authority-revision']; $e = [int]$f['trust-epoch']; $what = "authority statement revision $r"
            if ($e -gt $anchor.Epoch) { Stop-NsA4Authority 'EPOCH_UNAUTHORIZED' $step "$what declares trust epoch $e, which the trust anchor does not authenticate (a statement cannot open an epoch)" }
            if ($anchor.Epoch -gt 1) {
                if (($r -ge $anchor.Opened) -ne ($e -eq $anchor.Epoch)) { Stop-NsA4Authority 'EPOCH_UNAUTHORIZED' $step "$what disagrees with the epoch boundary the trust anchor authenticates" }
                if ($e -eq $anchor.Epoch -and $f['epoch-transition-record-sha256'] -cne $anchor.Transition) { Stop-NsA4Authority 'EPOCH_UNAUTHORIZED' $step "$what names an epoch transition other than the one the trust anchor authenticates" }
            }
            $k = $anchor.Keys[$f['signing-key-fingerprint']]
            if ($k.Epoch -ne $e) { Stop-NsA4Authority 'KEY_EPOCH_MISMATCH' $step "$what lies in trust epoch $e but is signed by an authority key of epoch $($k.Epoch)" }
            $st = $k.State; $a = 'AUDITABLE'
            if ($st -ceq 'RETIRED' -and $r -gt $k.Boundary) { Stop-NsA4Authority 'KEY_STATE_REFUSED' $step "$what is signed by an authority key RETIRED before its revision" }
            if ($st -ceq 'REVOKED' -and $r -ge $k.Boundary) { Stop-NsA4Authority 'KEY_STATE_REFUSED' $step "$what is signed by an authority key REVOKED at or before its revision" }
            if ($st -ceq 'COMPROMISED' -and ($k.Boundary -eq -1 -or $r -ge $k.Boundary)) { $a = 'QUARANTINED' }
            if ($a -ceq 'QUARANTINED' -and $e -eq $anchor.Epoch) { Stop-NsA4Authority 'AUTHORITY_QUARANTINED' $step "$what is signed by quarantined authority in the current epoch" }
            $chain[$i].Audit = $a; $chain[$i].KeyState = $st
            $audit.Add(('statement-{0} {1} epoch-{2} key-{3} crypto-VALID audit-{4}' -f $r, $f['statement-id'], $e, $st, $a))
        }
        $head = $chain[$chain.Count - 1]; $hf = $head.Fields
        if ($anchor.Keys[$hf['signing-key-fingerprint']].State -cne 'ACTIVE') { Stop-NsA4Authority 'KEY_STATE_REFUSED' $step 'the current statement is not signed by an ACTIVE authority key' }
        $result.StatementAudit = $audit.ToArray()

        # AS7: one gapless statement chain, linked by exact SHA-256; epochs advance by at most one, with re-approval.
        $step = 'AS7'
        for ($i = 1; $i -lt $chain.Count; $i++) {
            $p = $chain[$i - 1].Fields; $f = $chain[$i].Fields; $r = [int]$f['authority-revision']
            if ($r -ne ([int]$p['authority-revision'] + 1)) { Stop-NsA4Authority 'CHAIN_INVALID' $step 'the statement chain has a gap, a fork or an order other than ascending revision' }
            if ($f['previous-statement-sha256'] -cne $chain[$i - 1].Sha256) { Stop-NsA4Authority 'CHAIN_INVALID' $step "authority statement revision $r does not link to its predecessor" }
            $pe = [int]$p['trust-epoch']; $fe = [int]$f['trust-epoch']
            if ($fe -lt $pe -or $fe -gt ($pe + 1)) { Stop-NsA4Authority 'CHAIN_INVALID' $step "authority statement revision $r moves the trust epoch other than forward by one" }
            if ($fe -eq $pe -and $f['epoch-transition-record-sha256'] -cne $p['epoch-transition-record-sha256']) { Stop-NsA4Authority 'CHAIN_INVALID' $step "authority statement revision $r changes the epoch transition within an epoch" }
            if ($fe -eq ($pe + 1)) {
                if ($f['epoch-transition-record-sha256'] -ceq $p['epoch-transition-record-sha256']) { Stop-NsA4Authority 'CHAIN_INVALID' $step "authority statement revision $r opens an epoch without a new transition record" }
                if ($f['status'] -ceq 'AUTHORIZED' -and $f['current-approval-id'] -ceq $p['current-approval-id']) {
                    Stop-NsA4Authority 'REAPPROVAL_REQUIRED' $step "authority statement revision $r opens trust epoch $fe but carries the previous epoch's approval forward (IC-17: every epoch change needs re-approval)"
                }
            }
        }

        # AS8: freshness. A valid signature is not currency: the protected high-water and the current evidence decide.
        $step = 'AS8'
        $headRev = [int]$hf['authority-revision']; $first = [int]$chain[0].Fields['authority-revision']
        if ($prior) {
            if ($headRev -lt $hwRev) { Stop-NsA4Authority 'ROLLBACK_DETECTED' $step 'the statement offered as current is below the protected high-water revision' }
            if ([int]$hf['trust-epoch'] -lt $hwEpoch) { Stop-NsA4Authority 'ROLLBACK_DETECTED' $step 'the statement offered as current is in a trust epoch below the high-water epoch' }
            if ($first -gt $hwRev) { Stop-NsA4Authority 'CHAIN_INVALID' $step 'the statement chain does not reach back to the protected high-water statement' }
            if ($chain[$hwRev - $first].Sha256 -cne [string]$hw.StatementSha256) { Stop-NsA4Authority 'AUTHORITY_STALE' $step 'the chain conflicts with the statement an earlier closed run recorded at the high-water revision' }
        } elseif ($first -ne 1) { Stop-NsA4Authority 'CHAIN_INVALID' $step 'with no prior run the statement chain must start at authority revision 1' }
        $evRev = [int]$CurrentEvidence.AuthorityRevision
        if ($headRev -lt $evRev) { Stop-NsA4Authority 'AUTHORITY_STALE' $step 'the statement offered as current is older than the authenticated current revision (replay)' }
        if ($headRev -gt $evRev) { Stop-NsA4Authority 'AUTHORITY_STALE' $step 'the statement offered as current is newer than the authenticated current revision' }
        if ($head.Sha256 -cne [string]$CurrentEvidence.StatementSha256) { Stop-NsA4Authority 'AUTHORITY_STALE' $step 'the statement offered as current conflicts with the authenticated current statement at the same revision' }

        # AS9: the current statement's explicit status and bindings, against the request's own values and files.
        $step = 'AS9'
        if ($hf['status'] -ceq 'WITHDRAWN') { Stop-NsA4Authority 'AUTHORITY_WITHDRAWN' $step 'the current authority statement withdraws authorization; nothing is authorized' }
        if ($hf['a1-reference'] -cne [string]$Request.A1Reference) { Stop-NsA4Authority 'BINDING_MISMATCH' $step 'the statement is bound to another A1 authorization' }
        if ($hf['s1-run-id'] -cne [string]$Request.RunId) { Stop-NsA4Authority 'BINDING_MISMATCH' $step 'the statement is bound to another RUN_ID' }
        if ($hf['database-sha256'] -cne [string]$Request.CandidateDatabaseSha256) { Stop-NsA4Authority 'BINDING_MISMATCH' $step 'the statement is bound to another database identity' }
        if ($hf['allowed-signers-sha256'] -cne (Get-NsA4AuthoritySha256 $bSigners)) { Stop-NsA4Authority 'BINDING_MISMATCH' $step 'the record allowed_signers differs from the one the statement binds' }
        if ($hf['key-states-sha256'] -cne (Get-NsA4AuthoritySha256 $bStates)) { Stop-NsA4Authority 'BINDING_MISMATCH' $step 'the record key-states differ from the ones the statement binds' }
        # Plain assignment keeps the returned string[] whole (an array subexpression would nest it).
        [string[]]$stateLines = Invoke-NsA4Internal 'Get-NsA4CanonicalLines' @{ Bytes = $bStates; MaxBytes = $c.MaxAnchorBytes; What = 'the record key-states'; Step = $step }
        [string[]]$signerLines = Invoke-NsA4Internal 'Get-NsA4CanonicalLines' @{ Bytes = $bSigners; MaxBytes = $c.MaxAnchorBytes; What = 'the record allowed_signers'; Step = $step }
        $e = $hf['trust-epoch']; $opened = if ($e -ceq '1') { 'none' } else { $hf['epoch-transition-record-sha256'] }
        $rxEpochLine = '^epoch ' + $e + ' first-sequence [1-9][0-9]{0,8} previous \S+ opened-by ' + [regex]::Escape($opened) + ' cause \S+ revision [1-9][0-9]{0,8}$'
        if ($stateLines.Count -lt 4 -or $stateLines[0] -cne 'northstar-a4-key-states 2' -or $stateLines[1] -cne "authority-revision $($hf['authority-revision'])" -or
            $stateLines[2] -cne "current-epoch $e" -or @($stateLines | Where-Object { $_ -cmatch $rxEpochLine }).Count -ne 1) {
            Stop-NsA4Authority 'BINDING_MISMATCH' $step 'the record key-states are not format 2 at the statement''s authority revision, trust epoch and epoch transition'
        }
        if ($hf['current-reference-sha256'] -cne (Get-NsA4AuthoritySha256 $bRef)) { Stop-NsA4Authority 'BINDING_MISMATCH' $step 'the current-approval reference differs from the one the statement binds' }
        if ($hf['current-record-sha256'] -cne (Get-NsA4AuthoritySha256 $bApp)) { Stop-NsA4Authority 'BINDING_MISMATCH' $step 'the presented approval is not the current approval the statement binds' }
        if ($hf['verifier-module-sha256'] -cne (Get-NsA4AuthoritySha256 $bVer)) { Stop-NsA4Authority 'PROVENANCE_MISMATCH' $step 'the loaded verifier module differs from the one the statement requires' }
        if ($hf['preflight-module-sha256'] -cne (Get-NsA4AuthoritySha256 $bPre)) { Stop-NsA4Authority 'PROVENANCE_MISMATCH' $step 'the loaded preflight module differs from the one the statement requires' }

        # AS10: the input inventory, and its equality with an earlier use in the same run.
        $step = 'AS10'
        $inv = New-Object System.Collections.Generic.List[string]
        $inv.Add(('authority-anchor {0} {1}' -f $anchor.Sha256, $anchor.Length))
        for ($i = 0; $i -lt $chain.Count; $i++) {
            $r = $chain[$i].Fields['authority-revision']
            $inv.Add(('statement-{0} {1} {2}' -f $r, $chain[$i].Sha256, $chain[$i].Bytes.Length))
            $inv.Add(('statement-{0}-signature {1} {2}' -f $r, (Get-NsA4AuthoritySha256 $chain[$i].SigBytes), $chain[$i].SigBytes.Length))
        }
        foreach ($pair in @(@('record-allowed-signers', $bSigners), @('record-key-states', $bStates), @('reference', $bRef), @('approval', $bApp),
                            @('verifier-module', $bVer), @('preflight-module', $bPre))) {
            $inv.Add(('{0} {1} {2}' -f $pair[0], (Get-NsA4AuthoritySha256 $pair[1]), $pair[1].Length))
        }
        $inventory = $inv.ToArray()
        if ($PSBoundParameters.ContainsKey('PriorInventory')) {
            $pi = @($PriorInventory)
            if ($pi.Count -ne $inventory.Length -or @(0..($inventory.Length - 1) | Where-Object { [string]$pi[$_] -cne $inventory[$_] }).Count -ne 0) {
                Stop-NsA4Authority 'SUBSTITUTION_DETECTED' $step 'an authority input differs from the earlier verification in this run'
            }
        }
        Invoke-NsA4Internal 'Assert-NsA4HeldCopies' @{ Held = $held; Step = $step } | Out-Null

        $result.StatementId = $hf['statement-id']; $result.AuthorityRevision = $headRev; $result.StatementSha256 = $head.Sha256
        $result.TrustEpoch = [int]$hf['trust-epoch']; $result.ChainLength = $chain.Count; $result.Inventory = $inventory
        $result.StatementAudit = @($result.StatementAudit | ForEach-Object { if ($_.StartsWith("statement-$headRev ")) { $_ + ' head-YES' } else { $_ + ' head-NO' } })
        # The values a closed run would record as its high-water. Never written here.
        $result.ProposedHighWater = [ordered]@{
            AuthorityRevision = [string]$headRev; StatementSha256 = $head.Sha256; TrustEpoch = $hf['trust-epoch']; AnchorRevision = [string]$anchor.Revision
            AnchorSha256 = $anchor.Sha256; ReferenceSequence = $hf['current-reference-sequence']; ReferenceSha256 = $hf['current-reference-sha256']; KeyStatesSha256 = $hf['key-states-sha256']
        }
        # The 24 fields of the A4-V2A authority resolution (verifier record section 14.4), from the verified statement and
        # the protected high-water only. Signer and key-state lines are the bytes whose SHA-256 the statement binds.
        $result.Values = @{
            Target = $hf['target']; AllowedSignersSha256 = $hf['allowed-signers-sha256']; KeyStatesSha256 = $hf['key-states-sha256']
            SignerLines = [string[]]$signerLines; KeyStateLines = [string[]]$stateLines
            ReferenceSequence = $hf['current-reference-sequence']; ReferenceSha256 = $hf['current-reference-sha256']
            CurrentApprovalId = $hf['current-approval-id']; CurrentRecordSha256 = $hf['current-record-sha256']
            HighWaterNoPriorRun = (-not $prior)
            HighWaterSequence = $(if ($prior) { [string]$hw.ReferenceSequence } else { $null }); HighWaterSha256 = $(if ($prior) { [string]$hw.ReferenceSha256 } else { $null })
            ExpectedRunId = $hf['s1-run-id']; ExpectedA1Reference = $hf['a1-reference']; ExpectedManifestSha256 = $hf['manifest-sha256']; ExpectedDatabaseSha256 = $hf['database-sha256']
            DecisionReference = $hf['decision-reference']; AuthorityRevision = $hf['authority-revision']
            ResolvedBy = ('TEST-ONLY authority statement {0} (revision {1}) against trust-anchor revision {2}' -f $hf['statement-id'], $headRev, $anchor.Revision)
            TrustEpoch = $hf['trust-epoch']; EpochTransitionEvidence = $hf['epoch-transition-record-sha256']
            HighWaterTrustEpoch = $(if ($prior) { [string]$hw.TrustEpoch } else { $null }); HighWaterAuthorityRevision = $(if ($prior) { [string]$hw.AuthorityRevision } else { $null })
            HighWaterKeyStatesSha256 = $(if ($prior) { [string]$hw.KeyStatesSha256 } else { $null })
        }

        # Gate. Only the TestOnly policy can succeed, and only as a test result. Production has no established provenance.
        $step = 'GATE'
        if ($Policy -ceq 'TestOnly') {
            $result.Outcome = 'AUTHORITY_VERIFIED_TEST_ONLY'; $result.Code = 'AUTHORITY_VERIFIED_TEST_ONLY'; $result.Step = 'GATE'
            $result.Detail = 'every authority check passed against TEST-ONLY trust inputs; this is not an authorization'
        } else {
            $result.Values = $null
            Stop-NsA4Authority 'PRODUCTION_AUTHORITY_UNAVAILABLE' $step 'production authority verification is not enabled in A4-V3A'
        }
    } catch {
        $x = $_.Exception
        $result.Authorized = $false; $result.Values = $null; $result.ProposedHighWater = $null
        if ($x.Data.Contains('NsA4Code')) {
            $result.Code = [string]$x.Data['NsA4Code']; $result.Detail = [string]$x.Data['NsA4Detail']
            $s = [string]$x.Data['NsA4Step']; $result.Step = $(if ($s.StartsWith('AS') -or $s -ceq 'GATE') { $s } else { $step })
        } else { $result.Code = 'INTERNAL_ERROR'; $result.Step = $step; $result.Detail = "unexpected failure ($($x.GetType().Name))" }
        $result.Outcome = Get-NsA4AuthorityOutcome $result.Code
    } finally {
        $result.CleanupComplete = Invoke-NsA4Internal 'Remove-NsA4WorkDirectory' @{ Directory = $workDir; Held = $held }
    }
    $o = New-Object psobject -Property $result
    $o.PSObject.TypeNames.Insert(0, 'Northstar.A4.AuthorityStatementResult')
    return $o
}

function Invoke-NsA4TestOnlyAuthorityPreflight {
    <#
    .SYNOPSIS
        TEST-ONLY. Verifies the authority statement chain, then passes its 24 values, as a TEST-ONLY-SIMULATED
        authority, to the unchanged A4-V2A test-only preflight and epoch-aware A4-V1 verifier.
    .DESCRIPTION
        The best outcome is VERIFIED_TEST_ONLY with MayProceed = $false. It is the shape a future production resolver
        would follow, exercised only with test inputs; it is not called by the production preflight or the runbook gate.
    #>
    param($Request, [string[]]$StatementPaths, [string[]]$StatementSignaturePaths, $TrustAnchor, $CurrentEvidence, $HighWater,
          [string[]]$PriorAuthorityInventory, [scriptblock]$ProcessRunner)
    $a = @{ Request = $Request; StatementPaths = $StatementPaths; StatementSignaturePaths = $StatementSignaturePaths; TrustAnchor = $TrustAnchor
            CurrentEvidence = $CurrentEvidence; HighWater = $HighWater; Policy = 'TestOnly' }
    if ($PSBoundParameters.ContainsKey('PriorAuthorityInventory')) { $a.PriorInventory = $PriorAuthorityInventory }
    if ($null -ne $ProcessRunner) { $a.ProcessRunner = $ProcessRunner }
    $sr = Invoke-NsA4AuthorityStatementVerification @a
    $pr = $null
    if ($sr.Outcome -ceq 'AUTHORITY_VERIFIED_TEST_ONLY') {
        $pa = @{ Request = $Request; Authority = (New-NsA4TestOnlySimulatedAuthority -Values $sr.Values) }
        if ($null -ne $ProcessRunner) { $pa.ProcessRunner = $ProcessRunner }
        $pr = Invoke-NsA4TestOnlyPreflight @pa
    }
    $ok = ($null -ne $pr -and $pr.Outcome -ceq 'VERIFIED_TEST_ONLY')
    $o = New-Object psobject -Property ([ordered]@{
        Outcome = $(if ($ok) { 'VERIFIED_TEST_ONLY' } else { 'STOP' })
        Code = $(if ($null -eq $pr) { $sr.Code } else { $pr.Code })
        Step = $(if ($null -eq $pr) { 'A/' + $sr.Step } else { 'P/' + $pr.Step })
        Reason = $(if ($null -eq $pr) { $sr.Detail } else { $pr.Reason })
        MayProceed = $false; TestOnly = $true; Authority = $sr; Preflight = $pr
        CleanupComplete = ([bool]$sr.CleanupComplete -and ($null -eq $pr -or [bool]$pr.CleanupComplete))
    })
    $o.PSObject.TypeNames.Insert(0, 'Northstar.A4.AuthorityPreflightResult')
    return $o
}

Export-ModuleMember -Function @(
    'New-NsA4TestOnlyAuthorityTrustAnchor', 'New-NsA4TestOnlyAuthorityCurrentEvidence', 'New-NsA4TestOnlyAuthorityHighWater',
    'Invoke-NsA4AuthorityStatementVerification', 'Invoke-NsA4TestOnlyAuthorityPreflight'
)
