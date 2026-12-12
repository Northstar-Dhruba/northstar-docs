#Requires -Version 5.1
<#
.SYNOPSIS
    A4-V2A: the trust-authority boundary and the test-only A4 preflight.

.DESCRIPTION
    ENGINEERING SLICE A4-V2A -- NOT INTEGRATED, NOT AUTHORIZED FOR OPERATIONAL USE.

    Connects an explicit authority resolution to the merged A4-V1 verifier
    (NorthstarA4Verifier.psm1), without changing that verifier or its trust semantics.

    A4-V2B-1 (2026-12-13): the authority also carries the trust epoch, the epoch-transition evidence and
    an epoch-aware high-water (register section 43, P4-1 rules 4, 6 and 7). They are mandatory, and
    never taken from the request or the candidate.

    Authority classes:
      INDEPENDENTLY-AUTHENTICATED  produced only by the production resolver. In A4-V2A that
                                   resolver is UNAVAILABLE: A4-P11 is not approved and host
                                   protection is not demonstrated. Production preflight
                                   therefore always ends NOT_AUTHORIZED.
      TEST-ONLY-SIMULATED          disposable test fixtures; accepted only by the test-only
                                   entrypoint, whose best outcome is VERIFIED_TEST_ONLY.
      UNAUTHENTICATED              executor-supplied values (a settings block, a repository
                                   file, a command line). Always refused as authority.

    The preflight never signs, never derives an approved value from the candidate it checks,
    never modifies the manifest or database, and writes nothing except the verifier's own
    private work directory, which the verifier removes. Importing this module defines
    functions and constants and imports the A4-V1 verifier; it runs nothing else.
#>

Set-StrictMode -Version 2.0
Import-Module (Join-Path $PSScriptRoot 'NorthstarA4Verifier.psm1')

$script:ClassIndependent     = 'INDEPENDENTLY-AUTHENTICATED'
$script:ClassSimulated       = 'TEST-ONLY-SIMULATED'
$script:ClassUnauthenticated = 'UNAUTHENTICATED'
$script:Target               = 'equity-d05-sealed-synthetic'
$script:ProductionUnavailable = 'the A4-P11 production trust channel is not approved and its host protection is not demonstrated'

$script:PxHex   = '^[0-9a-f]{64}$'
$script:PxSeq   = '^[1-9][0-9]{0,8}$'
$script:PxAid   = '^a4-[0-9]{8}-[0-9]{3}$'
$script:PxRunId = '^northstar-od7-[a-z0-9]+-[0-9]{8}t[0-9]{6}z-[0-9a-f]{8}$'
$script:PxRev   = '^[1-9][0-9]{0,8}$'
$script:PxRev0  = '^(0|[1-9][0-9]{0,8})$'

# The fields an authority resolution carries (C1-5 package section 5.6; register section 41.2,
# decision 6). Every one is mandatory for a RESOLVED authority; none is ever derived from the request.
$script:AuthorityFields = @(
    'Target', 'AllowedSignersSha256', 'KeyStatesSha256', 'SignerLines', 'KeyStateLines',
    'ReferenceSequence', 'ReferenceSha256', 'CurrentApprovalId', 'CurrentRecordSha256',
    'HighWaterNoPriorRun', 'HighWaterSequence', 'HighWaterSha256',
    'ExpectedRunId', 'ExpectedA1Reference', 'ExpectedManifestSha256', 'ExpectedDatabaseSha256',
    'DecisionReference', 'AuthorityRevision', 'ResolvedBy',
    'TrustEpoch', 'EpochTransitionEvidence', 'HighWaterTrustEpoch', 'HighWaterAuthorityRevision', 'HighWaterKeyStatesSha256'
)

# --- Results ------------------------------------------------------------------------------------------

function New-NsA4PreflightResult {
    param([string]$Outcome, [string]$Code, [string]$Step, [string]$Reason, [bool]$TestOnly, [string]$AuthorityClass, $Verification)
    $o = New-Object psobject -Property ([ordered]@{
        Outcome = $Outcome; Code = $Code; Step = $Step; Reason = $Reason
        MayProceed = ($Outcome -ceq 'VERIFIED')
        TestOnly = $TestOnly; AuthorityClass = $AuthorityClass; Verification = $Verification
        CleanupComplete = $(if ($null -ne $Verification) { [bool]$Verification.CleanupComplete } else { $true })
    })
    $o.PSObject.TypeNames.Insert(0, 'Northstar.A4.PreflightResult')
    return $o
}

function Stop-NsA4Preflight {
    param([string]$Code, [string]$Step, [string]$Reason)
    $e = New-Object System.Exception ("A4 preflight $Code at ${Step}: $Reason")
    $e.Data['NsA4PreflightCode'] = $Code; $e.Data['NsA4PreflightStep'] = $Step; $e.Data['NsA4PreflightReason'] = $Reason
    throw $e
}

# --- Requests and authority resolutions -----------------------------------------------------------------

function New-NsA4PreflightRequest {
    <#
    .SYNOPSIS
        What the executor proposes to use: the candidate identities and the local runtime copies.
        Every value here is executor-supplied and untrusted; none of it is authority.
    #>
    param(
        [string]$RunId, [string]$ServedVolume, [string]$A1Reference, [string]$ServedVolumeAnchorPath,
        [string]$ManifestPath, [string]$ManifestDirectory, [string]$ManifestFileName, [string]$CandidateDatabaseSha256,
        [string]$ApprovalRecordPath, [string]$ApprovalSignaturePath, [string[]]$ChainRecordPaths, [string[]]$ChainSignaturePaths,
        [string]$CurrentReferencePath, [string]$CurrentReferenceSignaturePath, [string]$AllowedSignersPath, [string]$KeyStatesPath,
        [string]$SshKeygenPath, [string]$WorkRoot, [string[]]$PriorInventory
    )
    return [pscustomobject]@{
        PSTypeName = 'Northstar.A4.PreflightRequest'
        RunId = $RunId; ServedVolume = $ServedVolume; A1Reference = $A1Reference; ServedVolumeAnchorPath = $ServedVolumeAnchorPath
        ManifestPath = $ManifestPath; ManifestDirectory = $ManifestDirectory; ManifestFileName = $ManifestFileName
        CandidateDatabaseSha256 = $CandidateDatabaseSha256
        ApprovalRecordPath = $ApprovalRecordPath; ApprovalSignaturePath = $ApprovalSignaturePath
        ChainRecordPaths = $ChainRecordPaths; ChainSignaturePaths = $ChainSignaturePaths
        CurrentReferencePath = $CurrentReferencePath; CurrentReferenceSignaturePath = $CurrentReferenceSignaturePath
        AllowedSignersPath = $AllowedSignersPath; KeyStatesPath = $KeyStatesPath
        SshKeygenPath = $SshKeygenPath; WorkRoot = $WorkRoot; PriorInventory = $PriorInventory
    }
}

function New-NsA4AuthorityObject {
    # Internal. The only constructor of an authority resolution; the class is fixed by the caller
    # function, never by a parameter of a public function.
    param([string]$Class, [string]$Status, [string]$Reason, [hashtable]$Values)
    $p = [ordered]@{ Class = $Class; Status = $Status; Reason = $Reason }
    foreach ($f in $script:AuthorityFields) { $p[$f] = $(if ($null -ne $Values -and $Values.ContainsKey($f)) { $Values[$f] } else { $null }) }
    $o = New-Object psobject -Property $p
    $o.PSObject.TypeNames.Insert(0, 'Northstar.A4.AuthorityResolution')
    return $o
}

function Resolve-NsA4ProductionAuthority {
    <#
    .SYNOPSIS
        The production authority resolver (class INDEPENDENTLY-AUTHENTICATED).
    .DESCRIPTION
        UNAVAILABLE in A4-V2A. It reads no file, setting, environment variable, argument or request
        value, and never manufactures trust. Enabling it needs the owner's A4-P11 decision, a
        reviewed implementation of the owner-authenticated source contract (A4-V2A note, section 4)
        and demonstrated host protection. The request is accepted only so that the call shape is
        stable; it is not read.
    #>
    param($Request)
    return New-NsA4AuthorityObject -Class $script:ClassIndependent -Status 'UNAVAILABLE' -Reason $script:ProductionUnavailable -Values @{}
}

function New-NsA4UnauthenticatedAuthority {
    <#
    .SYNOPSIS
        Wraps executor-supplied values (for example a runbook settings block) as class
        UNAUTHENTICATED, so that they can be named and are always refused as authority.
    #>
    param([hashtable]$Values)
    return New-NsA4AuthorityObject -Class $script:ClassUnauthenticated -Status 'RESOLVED' -Reason 'executor-supplied values are not an authority' -Values $Values
}

function New-NsA4TestOnlySimulatedAuthority {
    <#
    .SYNOPSIS
        TEST-ONLY. A simulated authority for disposable synthetic fixtures, class TEST-ONLY-SIMULATED.
        Accepted only by Invoke-NsA4TestOnlyPreflight, whose best outcome is VERIFIED_TEST_ONLY.
    #>
    param([hashtable]$Values)
    return New-NsA4AuthorityObject -Class $script:ClassSimulated -Status 'RESOLVED' -Reason 'TEST-ONLY simulated authority' -Values $Values
}

# --- Checks ----------------------------------------------------------------------------------------------

function Assert-NsA4PreflightRequest {
    param($Request)
    if ($null -eq $Request) { Stop-NsA4Preflight 'REQUEST_INVALID' 'P1' 'no preflight request is supplied' }
    if (@($Request.PSObject.TypeNames) -notcontains 'Northstar.A4.PreflightRequest') { Stop-NsA4Preflight 'REQUEST_INVALID' 'P1' 'the request is not a Northstar.A4.PreflightRequest' }
    if ([string]$Request.RunId -cnotmatch $script:PxRunId) { Stop-NsA4Preflight 'REQUEST_INVALID' 'P1' 'the request RUN_ID is malformed' }
    if ([string]$Request.CandidateDatabaseSha256 -cnotmatch $script:PxHex) { Stop-NsA4Preflight 'REQUEST_INVALID' 'P1' 'the candidate database SHA-256 is missing or malformed' }
    if ([string]::IsNullOrWhiteSpace([string]$Request.A1Reference)) { Stop-NsA4Preflight 'REQUEST_INVALID' 'P1' 'the request A1 reference is missing' }
}

function Assert-NsA4Authority {
    # P2: the authority is present, typed, of the one class this entrypoint accepts, RESOLVED, and
    # complete. A missing value is refused; it is never filled from the request.
    param($Authority, [string]$AcceptedClass)
    if ($null -eq $Authority) { Stop-NsA4Preflight 'AUTHORITY_MISSING' 'P2' 'no authority resolution is supplied' }
    if (@($Authority.PSObject.TypeNames) -notcontains 'Northstar.A4.AuthorityResolution') { Stop-NsA4Preflight 'AUTHORITY_INVALID' 'P2' 'the authority is not a Northstar.A4.AuthorityResolution' }
    foreach ($f in @('Class', 'Status') + $script:AuthorityFields) {
        if ($null -eq $Authority.PSObject.Properties[$f]) { Stop-NsA4Preflight 'AUTHORITY_INVALID' 'P2' "the authority has no '$f' field" }
    }
    if ($Authority.Class -ceq $script:ClassUnauthenticated) { Stop-NsA4Preflight 'AUTHORITY_UNAUTHENTICATED' 'P2' 'executor-supplied values are not an independently authenticated authority' }
    if ($Authority.Class -cne $AcceptedClass) { Stop-NsA4Preflight 'AUTHORITY_CLASS_INVALID' 'P2' "this entrypoint accepts only class $AcceptedClass" }
    if ($Authority.Status -cne 'RESOLVED') { Stop-NsA4Preflight 'AUTHORITY_UNAVAILABLE' 'P2' 'the authority is not resolved' }
    $a = $Authority
    $bad = @()
    if ($a.Target -cne $script:Target) { $bad += 'Target' }
    foreach ($f in @('AllowedSignersSha256', 'KeyStatesSha256', 'ReferenceSha256', 'CurrentRecordSha256', 'ExpectedManifestSha256', 'ExpectedDatabaseSha256')) {
        if ([string]$a.$f -cnotmatch $script:PxHex) { $bad += $f }
    }
    if ([string]$a.ReferenceSequence -cnotmatch $script:PxSeq) { $bad += 'ReferenceSequence' }
    if ([string]$a.CurrentApprovalId -cnotmatch $script:PxAid) { $bad += 'CurrentApprovalId' }
    if ([string]$a.ExpectedRunId -cnotmatch $script:PxRunId) { $bad += 'ExpectedRunId' }
    if ([string]::IsNullOrWhiteSpace([string]$a.ExpectedA1Reference)) { $bad += 'ExpectedA1Reference' }
    if ($null -eq $a.SignerLines -or @($a.SignerLines).Count -eq 0) { $bad += 'SignerLines' }
    if ($null -eq $a.KeyStateLines -or @($a.KeyStateLines).Count -eq 0) { $bad += 'KeyStateLines' }
    if ($a.HighWaterNoPriorRun -isnot [bool]) { $bad += 'HighWaterNoPriorRun' }
    elseif (-not $a.HighWaterNoPriorRun -and ([string]$a.HighWaterSequence -cnotmatch $script:PxSeq -or [string]$a.HighWaterSha256 -cnotmatch $script:PxHex)) { $bad += 'HighWater' }
    elseif (-not $a.HighWaterNoPriorRun -and ([string]$a.HighWaterTrustEpoch -cnotmatch $script:PxSeq -or [string]$a.HighWaterAuthorityRevision -cnotmatch $script:PxRev0 -or
            ([string]$a.HighWaterKeyStatesSha256 -cne 'none' -and [string]$a.HighWaterKeyStatesSha256 -cnotmatch $script:PxHex))) { $bad += 'HighWaterEpoch' }
    # P4-1 rules 4 and 6: an epoch after the first needs independently authenticated transition evidence.
    if ([string]$a.TrustEpoch -cnotmatch $script:PxSeq) { $bad += 'TrustEpoch' }
    elseif ($a.TrustEpoch -ceq '1') { if ([string]$a.EpochTransitionEvidence -cne 'none') { $bad += 'EpochTransitionEvidence' } }
    elseif ([string]::IsNullOrWhiteSpace([string]$a.EpochTransitionEvidence) -or $a.EpochTransitionEvidence -ceq 'none') { $bad += 'EpochTransitionEvidence' }
    if ([string]::IsNullOrWhiteSpace([string]$a.DecisionReference)) { $bad += 'DecisionReference' }
    if ([string]$a.AuthorityRevision -cnotmatch $script:PxRev) { $bad += 'AuthorityRevision' }
    if ([string]::IsNullOrWhiteSpace([string]$a.ResolvedBy)) { $bad += 'ResolvedBy' }
    if ($bad.Count -gt 0) { Stop-NsA4Preflight 'AUTHORITY_INVALID' 'P2' ("the authority is incomplete or malformed: " + ($bad -join ', ')) }
}

function Invoke-NsA4PreflightCore {
    # P1 to P5 for an already accepted authority. Internal; the policy is fixed by the entrypoint.
    param($Request, $Authority, [string]$AcceptedClass, [ValidateSet('TestOnly')][string]$KeyPolicy, [scriptblock]$ProcessRunner)
    $class = $null
    try {
        Assert-NsA4PreflightRequest -Request $Request
        Assert-NsA4Authority -Authority $Authority -AcceptedClass $AcceptedClass
        $class = $Authority.Class

        # P3: the authority must name this run and this candidate; nothing is taken from the request.
        if ($Request.RunId -cne $Authority.ExpectedRunId) { Stop-NsA4Preflight 'CANDIDATE_NOT_AUTHORIZED' 'P3' 'the authority does not authorize this RUN_ID' }
        if ($Request.A1Reference -cne $Authority.ExpectedA1Reference) { Stop-NsA4Preflight 'CANDIDATE_NOT_AUTHORIZED' 'P3' 'the authority does not authorize this A1 reference' }
        if ($Request.CandidateDatabaseSha256 -cne $Authority.ExpectedDatabaseSha256) { Stop-NsA4Preflight 'DATABASE_IDENTITY_MISMATCH' 'P3' 'the candidate database identity differs from the authorized one' }

        # P4: the A4-V1 verifier, with trust inputs taken only from the authority.
        $kind = 'TEST-MOCK'
        $anchor = New-NsA4TrustAnchor -AllowedSignersPath $Request.AllowedSignersPath -KeyStatesPath $Request.KeyStatesPath `
            -ExpectedAllowedSignersSha256 $Authority.AllowedSignersSha256 -ExpectedKeyStatesSha256 $Authority.KeyStatesSha256 `
            -ExpectedSignerLines ([string[]]@($Authority.SignerLines)) -ExpectedKeyStateLines ([string[]]@($Authority.KeyStateLines)) `
            -AuthorityKind $kind -AuthorityEvidence ("{0} revision {1} by {2}" -f $Authority.DecisionReference, $Authority.AuthorityRevision, $Authority.ResolvedBy) `
            -ExpectedTrustEpoch $Authority.TrustEpoch -ExpectedAuthorityRevision $Authority.AuthorityRevision
        $trusted = New-NsA4TrustedReference -ReferenceSequence $Authority.ReferenceSequence -ReferenceSha256 $Authority.ReferenceSha256 `
            -CurrentApprovalId $Authority.CurrentApprovalId -CurrentRecordSha256 $Authority.CurrentRecordSha256 `
            -AuthorityKind $kind -AuthorityEvidence $Authority.DecisionReference
        if ($Authority.HighWaterNoPriorRun) { $hw = New-NsA4HighWater -NoPriorRun }
        else {
            $hwStates = if ($Authority.HighWaterKeyStatesSha256 -ceq 'none') { '' } else { [string]$Authority.HighWaterKeyStatesSha256 }
            $hw = New-NsA4HighWater -ReferenceSequence $Authority.HighWaterSequence -ReferenceSha256 $Authority.HighWaterSha256 `
                -TrustEpoch $Authority.HighWaterTrustEpoch -AuthorityRevision $Authority.HighWaterAuthorityRevision -KeyStatesSha256 $hwStates
        }
        $cand = New-NsA4Candidate -RunId $Request.RunId -ServedVolume $Request.ServedVolume -A1Reference $Request.A1Reference `
            -ServedVolumeAnchorPath $Request.ServedVolumeAnchorPath -ManifestPath $Request.ManifestPath -ManifestDirectory $Request.ManifestDirectory `
            -ManifestFileName $Request.ManifestFileName -SettingsManifestSha256 $Authority.ExpectedManifestSha256.ToUpperInvariant() `
            -SettingsDatabaseSha256 $Authority.ExpectedDatabaseSha256.ToUpperInvariant()
        $args4 = @{
            SshKeygenPath = $Request.SshKeygenPath; WorkRoot = $Request.WorkRoot
            ApprovalRecordPath = $Request.ApprovalRecordPath; ApprovalSignaturePath = $Request.ApprovalSignaturePath
            ChainRecordPaths = $Request.ChainRecordPaths; ChainSignaturePaths = $Request.ChainSignaturePaths
            CurrentReferencePath = $Request.CurrentReferencePath; CurrentReferenceSignaturePath = $Request.CurrentReferenceSignaturePath
            TrustedReference = $trusted; TrustAnchor = $anchor; Candidate = $cand; HighWater = $hw; KeyPolicy = $KeyPolicy
        }
        if ($null -ne $Request.PriorInventory) { $args4.PriorInventory = [string[]]@($Request.PriorInventory) }
        if ($null -ne $ProcessRunner) { $args4.ProcessRunner = $ProcessRunner }
        $v = Invoke-NsA4Verification @args4

        # P5: map the verifier result; a test-only success stays test-only.
        if ($v.Outcome -ceq 'REFUSED') { return New-NsA4PreflightResult 'STOP' $v.Code ('P4/' + $v.Step) $v.Detail $true $class $v }
        if ($v.Outcome -ceq 'NOT_AUTHORIZED') { return New-NsA4PreflightResult 'NOT_AUTHORIZED' $v.Code ('P4/' + $v.Step) $v.Detail $true $class $v }
        if ($v.Outcome -cne 'VERIFIED_TEST_ONLY') { return New-NsA4PreflightResult 'STOP' 'UNEXPECTED_VERIFIER_OUTCOME' 'P5' 'the verifier returned an outcome this entrypoint cannot accept' $true $class $v }
        if ($v.DatabaseSha256 -cne $Request.CandidateDatabaseSha256 -or $v.ManifestSha256 -cne $Authority.ExpectedManifestSha256 -or $v.ApprovalId -cne $Authority.CurrentApprovalId) {
            return New-NsA4PreflightResult 'STOP' 'CANDIDATE_NOT_AUTHORIZED' 'P5' 'the verified approval does not match the authorized candidate' $true $class $v
        }
        return New-NsA4PreflightResult 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P5' 'every check passed against a TEST-ONLY simulated authority; this is not an authorization' $true $class $v
    } catch {
        $x = $_.Exception
        if ($x.Data.Contains('NsA4PreflightCode')) { return New-NsA4PreflightResult 'STOP' $x.Data['NsA4PreflightCode'] $x.Data['NsA4PreflightStep'] $x.Data['NsA4PreflightReason'] $true $class $null }
        return New-NsA4PreflightResult 'STOP' 'INTERNAL_ERROR' 'P0' ("unexpected failure ($($x.GetType().Name))") $true $class $null
    }
}

# --- Entrypoints -------------------------------------------------------------------------------------------

function Invoke-NsA4Preflight {
    <#
    .SYNOPSIS
        The production preflight. It takes only the request: no authority, policy, resolver,
        process runner or switch. It resolves the production authority itself, which is UNAVAILABLE in
        A4-V2A, and therefore always returns NOT_AUTHORIZED with MayProceed = $false.
    #>
    param($Request)
    try { Assert-NsA4PreflightRequest -Request $Request }
    catch {
        $x = $_.Exception
        if ($x.Data.Contains('NsA4PreflightCode')) { return New-NsA4PreflightResult 'STOP' $x.Data['NsA4PreflightCode'] $x.Data['NsA4PreflightStep'] $x.Data['NsA4PreflightReason'] $false $null $null }
        return New-NsA4PreflightResult 'STOP' 'INTERNAL_ERROR' 'P0' ("unexpected failure ($($x.GetType().Name))") $false $null $null
    }
    $auth = Resolve-NsA4ProductionAuthority -Request $Request
    if ($auth.Class -cne $script:ClassIndependent -or $auth.Status -cne 'RESOLVED') {
        return New-NsA4PreflightResult 'NOT_AUTHORIZED' 'PRODUCTION_AUTHORITY_UNAVAILABLE' 'P2' $auth.Reason $false $auth.Class $null
    }
    # A resolved production authority cannot occur in A4-V2A; production verification is not enabled.
    return New-NsA4PreflightResult 'NOT_AUTHORIZED' 'PRODUCTION_AUTHORITY_NOT_ENABLED' 'P2' 'production verification is not enabled in A4-V2A' $false $auth.Class $null
}

function Assert-NsA4Preflight {
    <#
    .SYNOPSIS
        The gate a later operational step would call. Runs the production preflight and throws
        'STOP: A4 preflight <Code> at <Step>: <Reason>' unless it is VERIFIED and MayProceed.
        It accepts no result object, so a test-only success can never be presented to it.
        In A4-V2A it always STOPs.
    #>
    param($Request)
    $r = Invoke-NsA4Preflight -Request $Request
    if (-not ($r.Outcome -ceq 'VERIFIED' -and $r.MayProceed -eq $true)) { throw ("STOP: A4 preflight {0} at {1}: {2}" -f $r.Code, $r.Step, $r.Reason) }
    return $r
}

function Invoke-NsA4TestOnlyPreflight {
    <#
    .SYNOPSIS
        TEST-ONLY entrypoint for disposable synthetic fixtures. Accepts only a TEST-ONLY-SIMULATED
        authority and always uses the A4-V1 TestOnly policy, so its best outcome is VERIFIED_TEST_ONLY
        with MayProceed = $false.
    #>
    param($Request, $Authority, [scriptblock]$ProcessRunner)
    return Invoke-NsA4PreflightCore -Request $Request -Authority $Authority -AcceptedClass $script:ClassSimulated -KeyPolicy 'TestOnly' -ProcessRunner $ProcessRunner
}

Export-ModuleMember -Function @(
    'New-NsA4PreflightRequest', 'Resolve-NsA4ProductionAuthority', 'New-NsA4UnauthenticatedAuthority',
    'New-NsA4TestOnlySimulatedAuthority', 'Invoke-NsA4Preflight', 'Assert-NsA4Preflight', 'Invoke-NsA4TestOnlyPreflight'
)
