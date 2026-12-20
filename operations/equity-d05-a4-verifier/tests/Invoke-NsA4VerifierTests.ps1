#Requires -Version 5.1
<#
.SYNOPSIS
    A4-V1, A4-V2A, A4-V2B-1, A4-V2B-2 and A4-V3A synthetic acceptance tests for NorthstarA4Verifier.psm1,
    NorthstarA4Preflight.psm1, (A4-V2B-2) the D05 runbook's A4 gate and (A4-V3A) NorthstarA4Authority.psm1.
    TEST-ONLY.

.DESCRIPTION
    Every key, record, reference, manifest and signature used here is synthetic and TEST-ONLY.

    - Software test keys are generated with ssh-keygen in a new temporary directory, are accepted
      only under the verifier's TestOnly policy, and are deleted when the run ends. They are never
      written to the repository, never added to any SSH agent, and never printed.
    - Security-key (sk) behaviour cannot be produced without a physical device. It is simulated by
      synthetic sk public keys and a mocked process runner; no physical FIDO2 test is performed.
    - Nothing is written outside the temporary test directory.
    - A4-V2B-2 (A4V2B2-RB-*): the runbook's own PowerShell blocks are read from the runbook and composed
      with disposable fixture settings and mocks (Docker refused except inventory listing; ACL preparation;
      Futures) into scripts run in fresh Windows PowerShell 5.1 processes. Production authority stays
      UNAVAILABLE; cases that need a VERIFIED result use a HARNESS-ONLY double of Assert-NsA4Preflight
      that exists only in those composed test scripts.
    - A4-V3A (A4V3A-*): owner-signed authority statements (NorthstarA4Authority.psm1), signed in
      northstar-a4-authority@1 with separate TEST-ONLY authority keys, verified against TEST-ONLY trust
      anchors, current evidence and high-waters, and composed with the unchanged test-only preflight. No
      production trust anchor, evidence source or authority is created; production stays fail-closed.

    Exit code: 0 when every test ran and passed; 1 when any test failed; 2 when any test could not
    run (for example, ssh-keygen unavailable). A NOT RUN test is never counted as a pass.

.PARAMETER SshKeygenPath
    Absolute path of ssh-keygen.exe. Default: ssh-keygen.exe found on PATH, if any.

.PARAMETER TestRoot
    Existing directory under which the temporary test directory is created. Default: the user's
    temporary directory.

.PARAMETER Only
    Run only these test identifiers (for diagnosis). A filtered run never reports full coverage.
#>
param([string]$SshKeygenPath, [string]$TestRoot, [string[]]$Only)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0
if ($Only) { $Only = @($Only | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$modulePath = Join-Path (Split-Path -Parent $here) 'NorthstarA4Verifier.psm1'
Import-Module $modulePath -Force
$script:Mod = Get-Module NorthstarA4Verifier
$preflightPath = Join-Path (Split-Path -Parent $here) 'NorthstarA4Preflight.psm1'
Import-Module $preflightPath -Force
$authorityPath = Join-Path (Split-Path -Parent $here) 'NorthstarA4Authority.psm1'
Import-Module $authorityPath -Force
$script:AuthMod = Get-Module NorthstarA4Authority
$script:PreMod = Get-Module NorthstarA4Preflight

if (-not $SshKeygenPath) { $c = Get-Command ssh-keygen.exe -ErrorAction SilentlyContinue; if ($c) { $SshKeygenPath = $c.Source } }
$script:Kg = if ($SshKeygenPath -and [System.IO.File]::Exists($SshKeygenPath)) { $SshKeygenPath } else { $null }
if (-not $TestRoot) { $TestRoot = [System.IO.Path]::GetTempPath() }
$script:Root = Join-Path $TestRoot ('ns-a4v1-tests-' + [guid]::NewGuid().ToString('N'))
[void][System.IO.Directory]::CreateDirectory($script:Root)
$script:KeyDir = Join-Path $script:Root 'keys'
[void][System.IO.Directory]::CreateDirectory($script:KeyDir)
$script:Results = New-Object System.Collections.ArrayList
$script:WorldN = 0
$script:Ascii = [System.Text.Encoding]::ASCII
$script:Ns = 'northstar-a4-record@1,northstar-a4-receipt@1,northstar-a4-current@1'
$script:SyntheticSig = [System.Text.Encoding]::ASCII.GetBytes("-----BEGIN SSH SIGNATURE-----`nVEVTVC1PTkxZLU5PVC1BLVNJR05BVFVSRQ==`n-----END SSH SIGNATURE-----`n")   # not a signature
$script:InputPreamble = [Console]::InputEncoding.GetPreamble().Length   # reported; the verifier must be binary-safe either way

# --- Harness ------------------------------------------------------------------------------------------

function Invoke-Case {
    param([string]$Id, [string]$Scenarios, [string]$Name, [switch]$NeedsOpenSsh, [scriptblock]$Body)
    if ($Only -and ($Only -notcontains $Id)) { return }
    if ($NeedsOpenSsh -and -not $script:Kg) {
        [void]$script:Results.Add([pscustomobject]@{ Id = $Id; Scenarios = $Scenarios; Name = $Name; Status = 'NOT RUN'; Note = 'ssh-keygen unavailable' })
        return
    }
    try {
        & $Body
        [void]$script:Results.Add([pscustomobject]@{ Id = $Id; Scenarios = $Scenarios; Name = $Name; Status = 'PASS'; Note = '' })
    } catch {
        $msg = $_.Exception.Message
        if ($msg.StartsWith('NOTRUN:')) { [void]$script:Results.Add([pscustomobject]@{ Id = $Id; Scenarios = $Scenarios; Name = $Name; Status = 'NOT RUN'; Note = $msg.Substring(7).Trim() }); return }
        [void]$script:Results.Add([pscustomobject]@{ Id = $Id; Scenarios = $Scenarios; Name = $Name; Status = 'FAIL'; Note = $msg })
    }
}

function Assert-Result {
    param($R, [string]$Outcome, [string]$Code, [string]$Step)
    if ($R.Authorized) { throw 'a test result must never be Authorized' }
    if ($R.Outcome -cne $Outcome -or $R.Code -cne $Code -or ($Step -and $R.Step -cne $Step)) {
        throw "expected $Outcome/$Code/$Step; got $($R.Outcome)/$($R.Code)/$($R.Step): $($R.Detail)"
    }
    if (-not $R.CleanupComplete) { throw 'the verifier did not remove its work directory' }
}

function Assert-True { param([bool]$Condition, [string]$Message) if (-not $Condition) { throw $Message } }

function Get-Sha { param([byte[]]$Bytes) return (& $script:Mod { param($b) Get-NsA4Sha256Hex $b } $Bytes) }

function Invoke-TestKeygen {
    # Test-only ssh-keygen call for key generation and signing; never used by the verifier.
    param([string]$ArgumentString)
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $script:Kg; $psi.Arguments = $ArgumentString; $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
    $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    $p = [System.Diagnostics.Process]::Start($psi)
    try {
        $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync(); $p.StandardInput.Close()
        if (-not $p.WaitForExit(120000)) { $p.Kill(); throw 'ssh-keygen timed out (test helper)' }
        $p.WaitForExit()
        if ($p.ExitCode -ne 0) { throw "ssh-keygen test helper failed with exit $($p.ExitCode)" }
        return $o.Result
    } finally { $p.Dispose() }
}

# --- Test keys -----------------------------------------------------------------------------------------

function New-TestKey {
    param([string]$Name, [ValidateSet('ed25519', 'ecdsa', 'rsa')][string]$Type)
    $priv = Join-Path $script:KeyDir $Name
    $t = switch ($Type) { 'ed25519' { '-t ed25519' } 'ecdsa' { '-t ecdsa -b 256' } 'rsa' { '-t rsa -b 2048' } }
    [void](Invoke-TestKeygen ('-q ' + $t + ' -N "" -C northstar-a4-TEST-ONLY-NOT-TRUSTED -f "' + $priv + '"'))
    $pub = ([System.IO.File]::ReadAllText("$priv.pub")).Trim().Split(' ')
    $fp = & $script:Mod { param($b) (Get-NsA4KeyBlobFingerprint -Blob $b -Step 'TEST').Fingerprint } $pub[1]
    return [pscustomobject]@{ Name = $Name; Private = $priv; Type = $pub[0]; Blob = $pub[1]; Fingerprint = $fp; Synthetic = $false }
}

function Add-SshString { param([System.IO.MemoryStream]$Ms, [byte[]]$Data)
    $len = $Data.Length
    $Ms.WriteByte(($len -shr 24) -band 255); $Ms.WriteByte(($len -shr 16) -band 255); $Ms.WriteByte(($len -shr 8) -band 255); $Ms.WriteByte($len -band 255)
    $Ms.Write($Data, 0, $len)
}

function New-SyntheticKey {
    # A syntactically valid PUBLIC key blob. No private key exists for it, so nothing can sign with it:
    # worlds built from synthetic keys carry a synthetic armoured signature that only a mock runner sees.
    param([string]$Name, [ValidateSet('ed25519', 'ed25519-sk', 'ecdsa-sk')][string]$Type, [byte]$Seed)
    $ms = New-Object System.IO.MemoryStream
    if ($Type -eq 'ed25519') {
        $tn = 'ssh-ed25519'
        Add-SshString $ms $script:Ascii.GetBytes($tn)
        Add-SshString $ms ([byte[]](@($Seed) * 32))
        $blob = [System.Convert]::ToBase64String($ms.ToArray())
        $fp = & $script:Mod { param($b) (Get-NsA4KeyBlobFingerprint -Blob $b -Step 'TEST').Fingerprint } $blob
        return [pscustomobject]@{ Name = $Name; Private = $null; Type = $tn; Blob = $blob; Fingerprint = $fp; Synthetic = $true }
    }
    if ($Type -eq 'ed25519-sk') {
        $tn = 'sk-ssh-ed25519@openssh.com'
        Add-SshString $ms $script:Ascii.GetBytes($tn)
        Add-SshString $ms ([byte[]](@($Seed) * 32))
    } else {
        $tn = 'sk-ecdsa-sha2-nistp256@openssh.com'
        Add-SshString $ms $script:Ascii.GetBytes($tn)
        Add-SshString $ms $script:Ascii.GetBytes('nistp256')
        Add-SshString $ms ([byte[]](@(4) + @(@($Seed) * 64)))
    }
    Add-SshString $ms $script:Ascii.GetBytes('ssh:northstar-a4')
    $blob = [System.Convert]::ToBase64String($ms.ToArray())
    $fp = & $script:Mod { param($b) (Get-NsA4KeyBlobFingerprint -Blob $b -Step 'TEST').Fingerprint } $blob
    return [pscustomobject]@{ Name = $Name; Private = $null; Type = $tn; Blob = $blob; Fingerprint = $fp; Synthetic = $true }
}

# --- Synthetic constants and objects -------------------------------------------------------------------

$script:C = @{
    RunId = 'northstar-od7-s1-20261213t000000z-0a1b2c3d'
    Volume = 'equity-served-northstar-od7-s1-20261213t000000z-0a1b2c3d'
    A1 = 'TEST-ONLY-A1-0001'
    Dir = 'C:\TEST-ONLY\approved-manifest'
    File = 'approved-manifest-northstar-od7-s1-20261213t000000z-0a1b2c3d.json'
    DbSize = '4096'
}
$script:C.DbSha = Get-Sha ($script:Ascii.GetBytes('TEST-ONLY synthetic database'))
$script:C.SchemaSha = Get-Sha ($script:Ascii.GetBytes('TEST-ONLY synthetic schema'))
$script:C.Image = 'sha256:' + (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY image')))
$script:C.Rev = (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY t1 revision'))).Substring(0, 40)
$script:Nv8Bytes = $script:Ascii.GetBytes("TEST-ONLY nv8 anchor`n")
$script:C.Nv8Sha = Get-Sha $script:Nv8Bytes

function Get-ManifestBytes {
    param([string]$DbSha = $script:C.DbSha, [string]$Extra = '')
    $json = '{"database":{"file_name":"equity.sqlite3","sha256":"' + $DbSha + '","size_bytes":' + $script:C.DbSize +
        ',"sqlite_header":{"page_size":4096}},"domain":{"checked":{},"observed":{"note":"TEST-ONLY' + $Extra + '"}},' +
        '"manifest_format":"northstar.equity-sealed-database-manifest/1","schema":{"objects":1,"sha256":"' + $script:C.SchemaSha + '"},' +
        '"source_identity":"SYNTHETIC/ei7g-synthetic-journey","storage_checks":{"foreign_key_check":"ok","integrity_check":"ok",' +
        '"journal_mode":"delete","sidecars":"none"},"verification_profile":"northstar.equity-sealed-journey-profile/1"}' + "`n"
    return ,$script:Ascii.GetBytes($json)
}
$script:ManifestBytes = Get-ManifestBytes
$script:C.ManifestSha = Get-Sha $script:ManifestBytes

function Get-ApprovalPairs {
    param([string]$Id, [int]$Seq, [string]$Prev, [string]$Supersedes, [string]$Fp)
    return [ordered]@{
        'record-type' = 'APPROVAL'; 'approval-id' = $Id; 'sequence' = "$Seq"; 'previous-record-sha256' = $Prev; 'status' = 'APPROVED'
        'supersedes' = $Supersedes; 'approver-principal' = 'northstar-owner'; 'approved-utc' = '2026-12-13T00:00:00Z'
        'signing-key-fingerprint' = $Fp; 'scope' = 'SYNTHETIC'; 'content-profile' = 'northstar.equity-sealed-journey-profile/1'
        'manifest-format' = 'northstar.equity-sealed-database-manifest/1'; 'environment' = 'PARADOX'; 'target' = 'equity-d05-sealed-synthetic'
        'a1-reference' = $script:C.A1; 's1-run-id' = $script:C.RunId; 's1-capture-path' = ($script:C.RunId + '/s1-capture/candidate-manifest.json')
        's1-image-id' = $script:C.Image; 't1-source-revision' = $script:C.Rev; 'served-volume' = $script:C.Volume
        'served-volume-anchor-sha256' = $script:C.Nv8Sha; 'manifest-directory' = $script:C.Dir; 'manifest-file-name' = $script:C.File
        'manifest-sha256' = $script:C.ManifestSha; 'database-file-name' = 'equity.sqlite3'; 'database-size-bytes' = $script:C.DbSize
        'database-sha256' = $script:C.DbSha; 'schema-sha256' = $script:C.SchemaSha
    }
}

function Get-RevocationPairs {
    param([string]$Id, [int]$Seq, [string]$Prev, [string]$Revokes, [string]$Fp)
    return [ordered]@{
        'record-type' = 'REVOCATION'; 'approval-id' = $Id; 'sequence' = "$Seq"; 'previous-record-sha256' = $Prev; 'status' = 'REVOKED'
        'revokes' = $Revokes; 'approver-principal' = 'northstar-owner'; 'approved-utc' = '2026-12-13T00:00:00Z'
        'signing-key-fingerprint' = $Fp; 'reason-reference' = 'TEST-ONLY-REASON-0001'
    }
}

function Get-EpochPairs {
    # A4-V2B-1 (proposed contract): an EPOCH-TRANSITION record, format version 2.
    param([string]$Id, [int]$Seq, [string]$Prev, [int]$TrustEpoch, [int]$PreviousEpoch, [string]$Cause, [int]$Revision, [string]$Fp)
    return [ordered]@{
        'record-type' = 'EPOCH-TRANSITION'; 'transition-id' = $Id; 'sequence' = "$Seq"; 'previous-record-sha256' = $Prev; 'status' = 'OPENED'
        'trust-epoch' = "$TrustEpoch"; 'previous-epoch' = "$PreviousEpoch"; 'transition-cause' = $Cause; 'authority-revision' = "$Revision"
        'approver-principal' = 'northstar-owner'; 'approved-utc' = '2026-12-13T00:00:00Z'; 'signing-key-fingerprint' = $Fp
    }
}

function ConvertTo-ObjectBytes {
    param([string]$FormatKey, $Pairs, [scriptblock]$LineMutate, [string]$Version = '1')
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("$FormatKey $Version")
    foreach ($k in $Pairs.Keys) { $lines.Add("$k $($Pairs[$k])") }
    if ($LineMutate) { & $LineMutate $lines }
    return ,$script:Ascii.GetBytes((($lines.ToArray()) -join "`n") + "`n")
}

function Write-Signed {
    # Writes the bytes and signs them with a TEST-ONLY software key (ssh-keygen -Y sign).
    param([string]$Path, [byte[]]$Bytes, $Key, [string]$Namespace)
    [System.IO.File]::WriteAllBytes($Path, $Bytes)
    if ($Key.Synthetic) { [System.IO.File]::WriteAllBytes("$Path.sig", $script:SyntheticSig); return }
    if (Test-Path -LiteralPath "$Path.sig") { Remove-Item -LiteralPath "$Path.sig" -Force }
    [void](Invoke-TestKeygen ('-Y sign -f "' + $Key.Private + '" -n ' + $Namespace + ' "' + $Path + '"'))
}

function Get-Opt { param([hashtable]$H, [string]$K, $Default) if ($null -ne $H -and $H.ContainsKey($K)) { return $H[$K] } return $Default }

function New-World {
    <#
      Builds one synthetic world in a new directory. Spec keys (all optional):
        Records   : list of @{ Type='APPROVAL'|'REVOCATION'; Id; Key; ClaimKey; Supersedes; Revokes; Seq; Prev;
                    LineMutate; MutateBytes; PostSignBytes; PostSignSig; Namespace }
        Reference : @{ Key; ClaimKey; Seq; CurrentId ('none' allowed); LineMutate; Namespace; HeadFromRecords }
        Anchor    : list of @{ Key; State }        SignerLineMutate : scriptblock on the line list
        Present   : approval-id presented as the approval (default: the reference's current approval)
        Trusted   : hashtable overriding trusted reference values; AnchorKind / ReferenceKind
        HighWater : object from New-NsA4HighWater (default -NoPriorRun)
        Candidate : hashtable overriding New-NsA4Candidate arguments; ManifestBytes; Nv8Bytes
        TrustState: A4-V2B-1 key-states format 2: @{ Revision; Current; Epochs = list of @{ E; First; Cause; Rev;
                    OpenedBy; Previous }; Keys = list of @{ Key; E; State } }. AnchorEpoch / AnchorRevision override
                    the trusted values. Records may then include @{ Type = 'EPOCH'; Id; Key; TrustEpoch;
                    PreviousEpoch; Cause; Revision }.
    #>
    param([hashtable]$Spec = @{})
    $script:WorldN++
    $dir = Join-Path $script:Root ('w{0:D3}' -f $script:WorldN)
    [void][System.IO.Directory]::CreateDirectory($dir)
    $work = Join-Path $dir 'work'; [void][System.IO.Directory]::CreateDirectory($work)
    $w = @{ Dir = $dir; Work = $work }

    $manifestPath = Join-Path $dir 'candidate-manifest.json'
    [System.IO.File]::WriteAllBytes($manifestPath, (Get-Opt $Spec 'ManifestBytes' $script:ManifestBytes))
    $nv8Path = Join-Path $dir 'nv8-anchor.txt'
    [System.IO.File]::WriteAllBytes($nv8Path, (Get-Opt $Spec 'Nv8Bytes' $script:Nv8Bytes))

    # Trust anchor (TEST-MOCK authority). Version-1 key states, or (A4-V2B-1) format 2 when TrustState is given.
    $ts = Get-Opt $Spec 'TrustState' $null
    if ($ts) { $anchorSpec = @($ts.Keys | ForEach-Object { @{ Key = $_.Key; State = $_.State } }) }
    else { $anchorSpec = @(Get-Opt $Spec 'Anchor' @(@{ Key = $script:K['Owner']; State = 'ACTIVE' }, @{ Key = $script:K['Backup']; State = 'ACTIVE' })) }
    $signerLines = New-Object System.Collections.Generic.List[string]
    $stateLines = New-Object System.Collections.Generic.List[string]
    foreach ($a in $anchorSpec) {
        $signerLines.Add(('northstar-owner namespaces="{0}" {1} {2}' -f $script:Ns, $a.Key.Type, $a.Key.Blob))
        if (-not $ts) { $stateLines.Add(('{0} {1}' -f $a.Key.Fingerprint, $a.State)) }
    }
    $slm = Get-Opt $Spec 'SignerLineMutate' $null; if ($slm) { & $slm $signerLines }
    $signersBytes = $script:Ascii.GetBytes((($signerLines.ToArray()) -join "`n") + "`n")
    $w.SignersPath = Join-Path $dir 'allowed_signers'; [System.IO.File]::WriteAllBytes($w.SignersPath, $signersBytes)

    # Record chain.
    $recSpecs = @(Get-Opt $Spec 'Records' @(@{ Type = 'APPROVAL'; Id = 'a4-20261213-001' }))
    $w.Records = New-Object System.Collections.ArrayList
    $prevSha = 'none'
    for ($i = 0; $i -lt $recSpecs.Count; $i++) {
        $rs = $recSpecs[$i]
        $key = Get-Opt $rs 'Key' $script:K['Owner']
        $claim = Get-Opt $rs 'ClaimKey' $key
        $seq = Get-Opt $rs 'Seq' ($i + 1)
        $prev = Get-Opt $rs 'Prev' $prevSha
        $rtype = Get-Opt $rs 'Type' 'APPROVAL'; $fmt = '1'
        if ($rtype -eq 'APPROVAL') { $pairs = Get-ApprovalPairs $rs.Id $seq $prev (Get-Opt $rs 'Supersedes' 'none') $claim.Fingerprint }
        elseif ($rtype -eq 'EPOCH') { $pairs = Get-EpochPairs $rs.Id $seq $prev $rs.TrustEpoch $rs.PreviousEpoch $rs.Cause $rs.Revision $claim.Fingerprint; $fmt = '2' }
        else { $pairs = Get-RevocationPairs $rs.Id $seq $prev $rs.Revokes $claim.Fingerprint }
        $bytes = ConvertTo-ObjectBytes 'northstar-a4-record' $pairs (Get-Opt $rs 'LineMutate' $null) (Get-Opt $rs 'FormatVersion' $fmt)
        $mb = Get-Opt $rs 'MutateBytes' $null; if ($mb) { $bytes = & $mb $bytes }
        $path = Join-Path $dir ('{0}-{1}.a4.txt' -f ($i + 1), $rs.Id)
        Write-Signed $path $bytes (Get-Opt $rs 'SignKey' $key) (Get-Opt $rs 'Namespace' 'northstar-a4-record@1')
        $psb = Get-Opt $rs 'PostSignBytes' $null; if ($psb) { [System.IO.File]::WriteAllBytes($path, (& $psb $bytes)) }
        $pss = Get-Opt $rs 'PostSignSig' $null; if ($pss) { [System.IO.File]::WriteAllBytes("$path.sig", (& $pss ([System.IO.File]::ReadAllBytes("$path.sig")))) }
        $sha = Get-Sha $bytes
        [void]$w.Records.Add(@{ Id = $rs.Id; Path = $path; Sig = "$path.sig"; Sha = $sha; Seq = $seq; Bytes = $bytes })
        $prevSha = $sha
    }

    # Key states, written after the records so that format 2 can name each epoch's transition record.
    $w.TrustEpoch = '1'; $w.AuthorityRevision = '1'
    if ($ts) {
        $epochs = @($ts.Epochs)
        $stateLines.Add('northstar-a4-key-states 2')
        $stateLines.Add("authority-revision $($ts.Revision)")
        $stateLines.Add("current-epoch $(Get-Opt $ts 'Current' $epochs.Count)")
        foreach ($ep in $epochs) {
            $opened = 'none'
            if ($ep.E -gt 1) { $opened = Get-Sha ($script:Ascii.GetBytes('TEST-ONLY no transition record')); foreach ($r in $w.Records) { if ($r.Seq -eq $ep.First) { $opened = $r.Sha } } }
            $opened = Get-Opt $ep 'OpenedBy' $opened
            $previous = Get-Opt $ep 'Previous' $(if ($ep.E -gt 1) { "$($ep.E - 1)" } else { 'none' })
            $stateLines.Add(('epoch {0} first-sequence {1} previous {2} opened-by {3} cause {4} revision {5}' -f $ep.E, $ep.First, $previous, $opened, $ep.Cause, $ep.Rev))
        }
        foreach ($k in @($ts.Keys)) { $stateLines.Add(('key {0} epoch {1} {2}' -f $k.Key.Fingerprint, $k.E, $k.State)) }
        $w.TrustEpoch = [string](Get-Opt $ts 'Current' $epochs.Count); $w.AuthorityRevision = [string]$ts.Revision
    }
    $sgm = Get-Opt $Spec 'StateLineMutate' $null; if ($sgm) { & $sgm $stateLines }
    $statesBytes = $script:Ascii.GetBytes((($stateLines.ToArray()) -join "`n") + "`n")
    $w.StatesPath = Join-Path $dir 'key-states.txt'; [System.IO.File]::WriteAllBytes($w.StatesPath, $statesBytes)
    $w.StatesSha = Get-Sha $statesBytes

    # Current-approval reference.
    $refSpec = Get-Opt $Spec 'Reference' @{}
    $rkey = Get-Opt $refSpec 'Key' $script:K['Owner']
    $rclaim = Get-Opt $refSpec 'ClaimKey' $rkey
    $rseq = Get-Opt $refSpec 'Seq' 1
    $curId = Get-Opt $refSpec 'CurrentId' $w.Records[$w.Records.Count - 1].Id
    $cur = $null; foreach ($r in $w.Records) { if ($r.Id -ceq $curId) { $cur = $r } }
    $curSha = if ($curId -ceq 'none') { 'none' } elseif ($cur) { $cur.Sha } else { Get-Sha ($script:Ascii.GetBytes('TEST-ONLY unknown record')) }
    $head = $w.Records[$w.Records.Count - 1]
    $refPairs = [ordered]@{
        'reference-id' = ('a4c-20261213-{0:D3}' -f $rseq); 'reference-sequence' = "$rseq"
        'previous-reference-sha256' = $(if ($rseq -eq 1) { 'none' } else { Get-Sha ($script:Ascii.GetBytes("TEST-ONLY previous reference $rseq")) })
        'target' = 'equity-d05-sealed-synthetic'; 'current-approval-id' = $curId; 'current-record-sha256' = $curSha
        'chain-head-sequence' = (Get-Opt $refSpec 'HeadSeq' "$($head.Seq)"); 'chain-head-record-sha256' = (Get-Opt $refSpec 'HeadSha' $head.Sha)
        'approver-principal' = 'northstar-owner'; 'signing-key-fingerprint' = $rclaim.Fingerprint; 'issued-utc' = '2026-12-13T00:00:00Z'
    }
    $refBytes = ConvertTo-ObjectBytes 'northstar-a4-current' $refPairs (Get-Opt $refSpec 'LineMutate' $null)
    $w.RefPath = Join-Path $dir 'current.a4c.txt'
    Write-Signed $w.RefPath $refBytes (Get-Opt $refSpec 'SignKey' $rkey) (Get-Opt $refSpec 'Namespace' 'northstar-a4-current@1')
    $w.RefSha = Get-Sha $refBytes

    # Presented approval (default: the reference's current approval, else the first APPROVAL).
    $presentId = Get-Opt $Spec 'Present' $curId
    $pres = $null; foreach ($r in $w.Records) { if ($r.Id -ceq $presentId) { $pres = $r } }
    if (-not $pres) { $pres = $w.Records[0] }
    $w.Present = $pres

    # Independent (mock) authorities and the run's own candidate view.
    $t = Get-Opt $Spec 'Trusted' @{}
    $w.TrustedReference = New-NsA4TrustedReference -ReferenceSequence (Get-Opt $t 'ReferenceSequence' "$rseq") -ReferenceSha256 (Get-Opt $t 'ReferenceSha256' $w.RefSha) `
        -CurrentApprovalId (Get-Opt $t 'CurrentApprovalId' $curId) -CurrentRecordSha256 (Get-Opt $t 'CurrentRecordSha256' $curSha) `
        -AuthorityKind (Get-Opt $Spec 'ReferenceKind' 'TEST-MOCK') -AuthorityEvidence 'TEST-ONLY mock owner-authenticated publication'
    $expSigners = Get-Opt $Spec 'ExpectedSignerLines' ([string[]](@($signerLines.ToArray())))
    $expStates = Get-Opt $Spec 'ExpectedKeyStateLines' ([string[]](@($stateLines.ToArray())))
    $w.TrustAnchor = New-NsA4TrustAnchor -AllowedSignersPath $w.SignersPath -KeyStatesPath $w.StatesPath `
        -ExpectedAllowedSignersSha256 (Get-Opt $Spec 'ExpectedSignersSha' (Get-Sha $signersBytes)) -ExpectedKeyStatesSha256 (Get-Opt $Spec 'ExpectedStatesSha' (Get-Sha $statesBytes)) `
        -ExpectedSignerLines $expSigners -ExpectedKeyStateLines $expStates -AuthorityKind (Get-Opt $Spec 'AnchorKind' 'TEST-MOCK') -AuthorityEvidence 'TEST-ONLY mock trust-anchor publication' `
        -ExpectedTrustEpoch (Get-Opt $Spec 'AnchorEpoch' $(if ($ts) { $w.TrustEpoch } else { $null })) `
        -ExpectedAuthorityRevision (Get-Opt $Spec 'AnchorRevision' $(if ($ts) { $w.AuthorityRevision } else { $null }))
    $cs = Get-Opt $Spec 'Candidate' @{}
    $w.Candidate = New-NsA4Candidate -RunId (Get-Opt $cs 'RunId' $script:C.RunId) -ServedVolume (Get-Opt $cs 'ServedVolume' $script:C.Volume) `
        -A1Reference (Get-Opt $cs 'A1Reference' $script:C.A1) -ServedVolumeAnchorPath $nv8Path -ManifestPath $manifestPath `
        -ManifestDirectory (Get-Opt $cs 'ManifestDirectory' $script:C.Dir) -ManifestFileName (Get-Opt $cs 'ManifestFileName' $script:C.File) `
        -SettingsManifestSha256 (Get-Opt $cs 'SettingsManifestSha256' $script:C.ManifestSha.ToUpperInvariant()) `
        -SettingsDatabaseSha256 (Get-Opt $cs 'SettingsDatabaseSha256' $script:C.DbSha.ToUpperInvariant())
    $w.HighWater = Get-Opt $Spec 'HighWater' (New-NsA4HighWater -NoPriorRun)
    $w.Policy = Get-Opt $Spec 'Policy' 'TestOnly'
    return $w
}

function Get-Args {
    param($W, [hashtable]$Override = @{})
    $a = @{
        SshKeygenPath = $script:Kg; WorkRoot = $W.Work
        ApprovalRecordPath = $W.Present.Path; ApprovalSignaturePath = $W.Present.Sig
        ChainRecordPaths = [string[]]@($W.Records | ForEach-Object { $_.Path }); ChainSignaturePaths = [string[]]@($W.Records | ForEach-Object { $_.Sig })
        CurrentReferencePath = $W.RefPath; CurrentReferenceSignaturePath = "$($W.RefPath).sig"
        TrustedReference = $W.TrustedReference; TrustAnchor = $W.TrustAnchor; Candidate = $W.Candidate; HighWater = $W.HighWater
        KeyPolicy = $W.Policy
    }
    foreach ($k in $Override.Keys) { if ($null -eq $Override[$k]) { $a.Remove($k) } else { $a[$k] = $Override[$k] } }
    return $a
}

function Invoke-World {
    param($W, [hashtable]$Override = @{})
    $a = Get-Args $W $Override
    $r = Invoke-NsA4Verification @a
    $left = @(Get-ChildItem -LiteralPath $W.Work -Force)
    if ($left.Count -ne 0) { throw "the work root is not empty after verification ($($left.Count) entries)" }
    return $r
}

function Set-Line { param($Lines, [string]$Key, [string]$Value)
    for ($i = 0; $i -lt $Lines.Count; $i++) { if ($Lines[$i].StartsWith("$Key ")) { $Lines[$i] = "$Key $Value"; return } }
    throw "no line $Key"
}

# Mock runners (process seam). They never verify a signature: they simulate ssh-keygen's reply.
$script:MockLabel = 'ED25519-SK'
$script:MockGood = {
    param($File, $Argv, $Stdin)
    $text = [System.Text.Encoding]::ASCII.GetString($Stdin)
    $fp = ([regex]::Match($text, '(?m)^signing-key-fingerprint (SHA256:\S+)$')).Groups[1].Value
    [pscustomobject]@{ ExitCode = 0; StdOut = ('Good "{0}" signature for northstar-owner with {1} key {2}' -f $Argv[7], $script:MockLabel, $fp) + "`r`n"; StdErr = ''; TimedOut = $false }
}

function Get-SynSpec {
    # A world needing no OpenSSH: synthetic keys and synthetic signatures, for mock-runner tests only.
    param([string]$Policy = 'TestOnly', $Key = $script:K['Syn'], $Anchor = @(@{ Key = $script:K['Syn']; State = 'ACTIVE' }))
    return @{ Policy = $Policy; Anchor = $Anchor; Records = @(@{ Id = 'a4-20261213-001'; Key = $Key }); Reference = @{ Key = $Key } }
}

# --- A4-V2A preflight helpers ------------------------------------------------------------------------------

function Get-PreflightPair {
    # A request (executor-supplied, untrusted) and a TEST-ONLY simulated authority for one world.
    param($W, [hashtable]$Auth = @{}, [hashtable]$Req = @{})
    $values = @{
        Target = 'equity-d05-sealed-synthetic'
        AllowedSignersSha256 = (Get-Sha ([System.IO.File]::ReadAllBytes($W.SignersPath))); KeyStatesSha256 = (Get-Sha ([System.IO.File]::ReadAllBytes($W.StatesPath)))
        SignerLines = [string[]]@($W.TrustAnchor.ExpectedSignerLines); KeyStateLines = [string[]]@($W.TrustAnchor.ExpectedKeyStateLines)
        ReferenceSequence = $W.TrustedReference.ReferenceSequence; ReferenceSha256 = $W.TrustedReference.ReferenceSha256
        CurrentApprovalId = $W.TrustedReference.CurrentApprovalId; CurrentRecordSha256 = $W.TrustedReference.CurrentRecordSha256
        HighWaterNoPriorRun = $true; HighWaterSequence = $null; HighWaterSha256 = $null
        ExpectedRunId = $script:C.RunId; ExpectedA1Reference = $script:C.A1
        ExpectedManifestSha256 = $script:C.ManifestSha; ExpectedDatabaseSha256 = $script:C.DbSha
        DecisionReference = 'TEST-ONLY-AUTHORITY-DECISION-0001'; AuthorityRevision = $W.AuthorityRevision; ResolvedBy = 'TEST-ONLY simulated resolver'
        TrustEpoch = $W.TrustEpoch; EpochTransitionEvidence = $(if ($W.TrustEpoch -ceq '1') { 'none' } else { 'TEST-ONLY simulated owner recovery evidence 0001' })
        HighWaterTrustEpoch = $null; HighWaterAuthorityRevision = $null; HighWaterKeyStatesSha256 = $null
    }
    foreach ($k in $Auth.Keys) { $values[$k] = $Auth[$k] }
    $r = @{
        RunId = $script:C.RunId; ServedVolume = $script:C.Volume; A1Reference = $script:C.A1
        ServedVolumeAnchorPath = $W.Candidate.ServedVolumeAnchorPath; ManifestPath = $W.Candidate.ManifestPath
        ManifestDirectory = $script:C.Dir; ManifestFileName = $script:C.File; CandidateDatabaseSha256 = $script:C.DbSha
        ApprovalRecordPath = $W.Present.Path; ApprovalSignaturePath = $W.Present.Sig
        ChainRecordPaths = [string[]]@($W.Records | ForEach-Object { $_.Path }); ChainSignaturePaths = [string[]]@($W.Records | ForEach-Object { $_.Sig })
        CurrentReferencePath = $W.RefPath; CurrentReferenceSignaturePath = "$($W.RefPath).sig"
        AllowedSignersPath = $W.SignersPath; KeyStatesPath = $W.StatesPath; SshKeygenPath = $script:Kg; WorkRoot = $W.Work
    }
    foreach ($k in $Req.Keys) { $r[$k] = $Req[$k] }
    return @{ Request = (New-NsA4PreflightRequest @r); Authority = (New-NsA4TestOnlySimulatedAuthority -Values $values); Values = $values; RequestValues = $r }
}

function Invoke-Pre {
    param($W, $Pair, [scriptblock]$ProcessRunner)
    $a = @{ Request = $Pair.Request; Authority = $Pair.Authority }
    if ($ProcessRunner) { $a.ProcessRunner = $ProcessRunner }
    $r = Invoke-NsA4TestOnlyPreflight @a
    $left = @(Get-ChildItem -LiteralPath $W.Work -Force)
    if ($left.Count -ne 0) { throw "the work root is not empty after preflight ($($left.Count) entries)" }
    return $r
}

function Assert-Pre {
    param($R, [string]$Outcome, [string]$Code, [string]$Step)
    if ($R.MayProceed) { throw 'a preflight in this slice must never allow an operation to proceed' }
    if ($R.Outcome -ceq 'VERIFIED') { throw 'a production VERIFIED preflight must be impossible' }
    if ($R.Outcome -cne $Outcome -or $R.Code -cne $Code -or ($Step -and $R.Step -cne $Step)) {
        throw "expected $Outcome/$Code/$Step; got $($R.Outcome)/$($R.Code)/$($R.Step): $($R.Reason)"
    }
    if (-not $R.CleanupComplete) { throw 'the preflight did not remove its work directory' }
}

function Get-Snapshot {
    param([string]$Dir)
    $items = @(Get-ChildItem -LiteralPath $Dir -Recurse -Force | Sort-Object FullName | ForEach-Object {
        if ($_.PSIsContainer) { 'D ' + $_.FullName.Substring($Dir.Length) }
        else { 'F ' + $_.FullName.Substring($Dir.Length) + ' ' + (Get-Sha ([System.IO.File]::ReadAllBytes($_.FullName))) }
    })
    return ($items -join "`n")
}

# --- A4-V2B-1 epoch helpers ------------------------------------------------------------------------------

function Get-V2Spec {
    # One trust epoch, key-states format 2.
    param([string]$OwnerState = 'ACTIVE', [string]$BackupState = 'ACTIVE')
    return @{ TrustState = @{ Revision = 1; Epochs = @(@{ E = 1; First = 1; Cause = 'GENESIS'; Rev = 1 })
              Keys = @(@{ Key = $script:K['Owner']; E = 1; State = $OwnerState }, @{ Key = $script:K['Backup']; E = 1; State = $BackupState }) } }
}

function Get-RecoverySpec {
    # Epoch 1 (Owner, Backup) -> epoch 2 (R1, R2), opened at sequence 3 by an EPOCH-TRANSITION signed by R1.
    # Records: 1 approval by Owner; 2 approval by Owner (after a compromise boundary, quarantined);
    # 3 EPOCH-TRANSITION by R1; 4 re-approval by R1. Reference sequence 2, signed by R1.
    param([ValidateSet('COMPROMISE', 'LOSS', 'REVOCATION', 'ROTATION')][string]$Cause = 'COMPROMISE')
    $states = switch ($Cause) {
        'COMPROMISE' { @('COMPROMISED 2', 'COMPROMISED none') }
        'LOSS'       { @('REVOKED 3', 'REVOKED 3') }
        'REVOCATION' { @('REVOKED 3', 'RETIRED 2') }
        'ROTATION'   { @('RETIRED 2', 'RETIRED 2') }
    }
    return @{
        TrustState = @{ Revision = 2; Epochs = @(@{ E = 1; First = 1; Cause = 'GENESIS'; Rev = 1 }, @{ E = 2; First = 3; Cause = $Cause; Rev = 2 })
            Keys = @(@{ Key = $script:K['Owner']; E = 1; State = $states[0] }, @{ Key = $script:K['Backup']; E = 1; State = $states[1] },
                     @{ Key = $script:K['R1']; E = 2; State = 'ACTIVE' }, @{ Key = $script:K['R2']; E = 2; State = 'ACTIVE' }) }
        Records = @(
            @{ Id = 'a4-20261213-001'; Key = $script:K['Owner'] },
            @{ Id = 'a4-20261213-002'; Key = $script:K['Owner']; Supersedes = 'a4-20261213-001' },
            @{ Type = 'EPOCH'; Id = 'a4e-20261213-003'; Key = $script:K['R1']; TrustEpoch = 2; PreviousEpoch = 1; Cause = $Cause; Revision = 2 },
            @{ Id = 'a4-20261213-004'; Key = $script:K['R1']; Supersedes = 'a4-20261213-002' })
        Reference = @{ Key = $script:K['R1']; Seq = 2 }
    }
}

function Get-RotationSpec {
    # Epoch 1 (Owner, Backup) -> epoch 2 (R1) by ROTATION at sequence 2; records 1 (Owner) and 2 (transition).
    param([string]$OwnerState = 'RETIRED 1')
    return @{
        TrustState = @{ Revision = 2; Epochs = @(@{ E = 1; First = 1; Cause = 'GENESIS'; Rev = 1 }, @{ E = 2; First = 2; Cause = 'ROTATION'; Rev = 2 })
            Keys = @(@{ Key = $script:K['Owner']; E = 1; State = $OwnerState }, @{ Key = $script:K['Backup']; E = 1; State = 'RETIRED 1' }, @{ Key = $script:K['R1']; E = 2; State = 'ACTIVE' }) }
        Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Owner'] },
                    @{ Type = 'EPOCH'; Id = 'a4e-20261213-002'; Key = $script:K['R1']; TrustEpoch = 2; PreviousEpoch = 1; Cause = 'ROTATION'; Revision = 2 })
        Reference = @{ Key = $script:K['R1']; CurrentId = 'a4-20261213-001' }
    }
}

function Assert-Audit {
    param($R, [string]$Prefix, [string]$Contains)
    $line = @($R.RecordAudit | Where-Object { $_.StartsWith($Prefix) })
    if ($line.Count -ne 1 -or -not $line[0].Contains($Contains)) { throw "audit '$Prefix' should contain '$Contains'; got: $($R.RecordAudit -join ' | ')" }
}

# --- A4-V2B-2 runbook integration helpers ------------------------------------------------------------------
# The runbook's own PowerShell blocks are extracted from the runbook text and composed, with disposable fixture
# settings and mocks around every dangerous boundary (Docker, ACL preparation, Futures), into a saved script that
# runs in a fresh Windows PowerShell 5.1 process, as the runbook prescribes (section 27.3). Nothing reaches PARADOX,
# Docker, OneDrive or an operational resource: an unexpected Docker call is refused and logged.

$script:RunbookPath = Join-Path (Split-Path -Parent (Split-Path -Parent $here)) 'Equity-Intraday-V1-EI7E-D05-Sealed-Synthetic-Database-Operational-Runbook.md'
$script:ModuleDir = Split-Path -Parent $modulePath
$script:RbN = 0
$script:RbRun = 0

function Get-RunbookBlocks {
    $text = [System.IO.File]::ReadAllText($script:RunbookPath)
    return @([regex]::Matches($text, '(?ms)^```powershell\r?\n(.*?)^```') | ForEach-Object { $_.Groups[1].Value })
}

function Get-RunbookBlock {
    param([string]$Prefix)
    $m = @(Get-RunbookBlocks | Where-Object { $_.StartsWith($Prefix, [System.StringComparison]::Ordinal) })
    if ($m.Count -ne 1) { throw "runbook block '$Prefix' found $($m.Count) times" }
    return $m[0]
}

function ConvertTo-PsLiteral {
    param($V)
    if ($null -eq $V) { return '$null' }
    if ($V -is [bool]) { if ($V) { return '$true' } else { return '$false' } }
    if ($V -is [System.Array]) { return '@(' + ((@($V) | ForEach-Object { ConvertTo-PsLiteral $_ }) -join ', ') + ')' }
    return "'" + ([string]$V).Replace("'", "''") + "'"
}

function Get-ProcedureBody {
    # The procedure part of a tagged runbook script, with its own placeholder variables set to fixture values.
    param([string]$Tag, [hashtable]$Set = @{})
    $lines = @((Get-RunbookBlock "# [$Tag]") -split "\r?\n")
    $i = 0
    while ($i -lt $lines.Count -and ($lines[$i].StartsWith('#') -or $lines[$i].StartsWith('$ErrorActionPreference') -or $lines[$i].StartsWith('Set-StrictMode'))) { $i++ }
    $body = New-Object System.Collections.Generic.List[string]
    foreach ($l in $lines[$i..($lines.Count - 1)]) { $body.Add($l) }
    foreach ($k in $Set.Keys) {
        $hit = $false
        for ($j = 0; $j -lt $body.Count; $j++) {
            if ($body[$j] -match ('^\$' + [regex]::Escape($k) + '\s*=')) { $body[$j] = '$' + $k + ' = ' + (ConvertTo-PsLiteral $Set[$k]); $hit = $true; break }
        }
        if (-not $hit) { throw "procedure [$Tag] has no variable `$$k" }
    }
    return (($body.ToArray()) -join "`n")
}

function New-WorldIn {
    # A synthetic A4 world whose approval names the given approved-manifest directory.
    param([string]$ManifestDir, [hashtable]$Spec = @{})
    $saved = $script:C.Dir; $script:C.Dir = $ManifestDir
    try { return (New-World $Spec) } finally { $script:C.Dir = $saved }
}

function New-RbFixture {
    # A disposable runbook fixture: evidence, backup, source and Futures folders; an approved-manifest directory; a
    # synthetic A4 world (the A4 runtime copy) whose approval names that directory; the accepted S1 capture in a
    # closed S1 run folder; and the TEST-ONLY authority values for the harness double.
    param([hashtable]$Spec = @{}, [switch]$PlaceManifest, [hashtable]$Auth = @{})
    $script:RbN++
    $root = Join-Path $script:Root ('rb{0:D3}' -f $script:RbN)
    foreach ($d in @('evidence', 'backup', 'src', 'futdeploy', 'futev', 'pd\approved-manifest', 'a4work')) { [void][System.IO.Directory]::CreateDirectory((Join-Path $root $d)) }
    $mdir = Join-Path $root 'pd\approved-manifest'
    $w = New-WorldIn $mdir $Spec
    $s1 = Join-Path (Join-Path $root 'evidence') $script:C.RunId
    [void][System.IO.Directory]::CreateDirectory((Join-Path $s1 's1-capture'))
    [System.IO.File]::WriteAllBytes((Join-Path $s1 'run-complete.txt'), $script:Ascii.GetBytes("run $($script:C.RunId) complete`n"))
    $capture = Join-Path $s1 's1-capture\candidate-manifest.json'
    [System.IO.File]::Copy($w.Candidate.ManifestPath, $capture); (Get-Item -LiteralPath $capture).IsReadOnly = $true
    $manifest = Join-Path $mdir $script:C.File
    if ($PlaceManifest) { [System.IO.File]::Copy($capture, $manifest); (Get-Item -LiteralPath $manifest).IsReadOnly = $true }
    $pair = Get-PreflightPair $w $Auth
    return @{ Root = $root; World = $w; Capture = $capture; Manifest = $manifest; ManifestDir = $mdir; Authority = $pair.Values
              DockerLog = (Join-Path $root 'docker-calls.log'); GateLog = (Join-Path $root 'gate-calls.log'); Marker = (Join-Path $root 'marker.txt')
              WorkRoot = (Join-Path $root 'a4work') }
}

function Get-RbSettings {
    param($Fx, [string]$RunId, [hashtable]$Over = @{})
    $w = $Fx.World
    $v = [ordered]@{
        RunId = $RunId; EvidenceRoot = (Join-Path $Fx.Root 'evidence'); BackupRoot = (Join-Path $Fx.Root 'backup'); SourceWorkspace = (Join-Path $Fx.Root 'src')
        FuturesDeploy = (Join-Path $Fx.Root 'futdeploy'); FuturesEvidenceRoot = (Join-Path $Fx.Root 'futev'); Served = $script:C.Volume
        ServedAnchorPath = $w.Candidate.ServedVolumeAnchorPath; Manifest = $Fx.Manifest; ApprovedManifestDir = $Fx.ManifestDir
        A4Reference = $w.Present.Id; A4Source = 'TEST-ONLY simulated Personal Vault'; A4ApprovalIdentity = 'northstar-owner'; A4ManifestFileName = $script:C.File
        A4ManifestSha256 = (Get-Sha ([System.IO.File]::ReadAllBytes($Fx.Capture))).ToUpperInvariant(); A4DatabaseSha256 = $script:C.DbSha.ToUpperInvariant()
        A4ModuleRoot = $script:ModuleDir
        A4VerifierModuleSha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $script:ModuleDir 'NorthstarA4Verifier.psm1')).Hash
        A4PreflightModuleSha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $script:ModuleDir 'NorthstarA4Preflight.psm1')).Hash
        A4RuntimeDir = $w.Dir; A4ApprovalRecordFile = (Split-Path -Leaf $w.Present.Path)
        A4ChainRecordFiles = [string[]]@($w.Records | ForEach-Object { Split-Path -Leaf $_.Path }); A4ReferenceFile = (Split-Path -Leaf $w.RefPath)
        A4SshKeygenPath = $script:Kg; A4CandidateRunId = $script:C.RunId; A4A1Reference = $script:C.A1
        A4PreRunWorkRoot = $Fx.WorkRoot
    }
    foreach ($k in $Over.Keys) { $v[$k] = $Over[$k] }
    $lines = @('# --- HARNESS: disposable fixture settings (override the settings block) ---')
    foreach ($k in $v.Keys) { $lines += ('$' + $k + ' = ' + (ConvertTo-PsLiteral $v[$k])) }
    $lines += '$ManifestMount = "type=bind,source=$Manifest,target=/manifest/approved-manifest.json,readonly"'
    return ($lines -join "`n")
}

function Get-RbMocks {
    param($Fx)
    $log = $Fx.DockerLog.Replace("'", "''")
    return @"
# --- HARNESS: mocks around dangerous boundaries (Docker, ACL preparation, Futures). Not under test here. ---
function Invoke-NsDocker {
    param([string[]]`$Arguments)
    [System.IO.File]::AppendAllText('$log', ((`$Arguments -join ' ') + "``n"))
    if (`$Arguments.Count -ge 2 -and `$Arguments[0] -ceq 'container' -and `$Arguments[1] -ceq 'ls') { return ,[string[]]@() }
    if (`$Arguments.Count -ge 2 -and `$Arguments[0] -ceq 'volume' -and `$Arguments[1] -ceq 'ls') { return ,[string[]]@() }
    throw "STOP: HARNESS MOCK refused docker `$(`$Arguments -join ' ')"
}
function Initialize-NsRunRoot {
    # MOCK of H-0's root checks: the session, RUN_ID and the evidence root are checked; the Docker CLI presence and
    # the owner-approved ACL entry sets are OD-7 controls not under test here.
    Assert-NsSession
    `$script:NsImageEnv = `$null; `$script:NsCurrentStep = 'h0'
    if (`$RunId -cnotmatch '^northstar-od7-[a-z0-9]+-[0-9]{8}t[0-9]{6}z-[0-9a-f]{8}`$') { throw 'STOP: <RUN_ID> is malformed' }
    `$script:EvidenceRoot = Resolve-NsFullPath `$EvidenceRoot 'evidence root'
    if (-not [System.IO.Directory]::Exists(`$script:EvidenceRoot)) { throw 'STOP: the evidence root does not exist' }
    Assert-NsNoReparsePath `$script:EvidenceRoot 'evidence root'
}
function Assert-NsRestrictedRoot { param([string]`$Path) }
function Assert-NsApprovedAcl { param([string]`$Path, `$Approved, [string]`$What, [switch]`$Root) }
function Assert-NsInheritedChildAcl { param([string]`$Path, [string]`$Root) }
function Get-NsFuturesSnapshot { return ,[string[]]@('futures HARNESS-MOCK unchanged') }
"@
}

function Get-RbDouble {
    # HARNESS-ONLY double of the UNAVAILABLE production boundary. It exists only in composed test scripts, to exercise
    # the gate's handling of results the production preflight cannot produce today. Mode 'future': the real verifier
    # runs (test-only preflight) and a verified result is shaped as a future production VERIFIED would be.
    param($Fx, [string]$Mode)
    if (-not $Mode) { return '' }
    $gl = $Fx.GateLog.Replace("'", "''")
    $authLiteral = '@{ ' + (($Fx.Authority.Keys | Sort-Object | ForEach-Object { "$_ = $(ConvertTo-PsLiteral $Fx.Authority[$_])" }) -join '; ') + ' }'
    return @"
# --- HARNESS-ONLY double of Assert-NsA4Preflight (mode $Mode). Never present outside this test harness. ---
`$script:HarnessAuthority = $authLiteral
# The runbook imports the production module inside Import-NsA4Preflight; the double replaces its command afterwards.
`$script:HarnessRealImport = `${function:Import-NsA4Preflight}
function Import-NsA4Preflight {
    & `$script:HarnessRealImport
    Set-Item -Path function:script:Assert-NsA4Preflight -Value `$script:HarnessDouble
    Set-Item -Path function:global:Assert-NsA4Preflight -Value `$script:HarnessDouble
}
`$script:HarnessDouble = {
    param(`$Request)
    `$prior = if (`$null -ne `$Request.PriorInventory) { @(`$Request.PriorInventory).Count } else { 0 }
    [System.IO.File]::AppendAllText('$gl', ("gate prior=`$prior manifest=`$(Split-Path -Leaf `$Request.ManifestPath)``n"))
    if ('$Mode' -ceq 'not-authorized') { return (New-Object psobject -Property @{ Outcome = 'NOT_AUTHORIZED'; Code = 'HARNESS'; Step = 'P2'; Reason = 'HARNESS'; MayProceed = `$false; TestOnly = `$false; AuthorityClass = 'INDEPENDENTLY-AUTHENTICATED'; Verification = `$null }) }
    `$t = Invoke-NsA4TestOnlyPreflight -Request `$Request -Authority (New-NsA4TestOnlySimulatedAuthority -Values `$script:HarnessAuthority)
    if ('$Mode' -ceq 'testonly-raw') { return `$t }
    if (`$t.Outcome -cne 'VERIFIED_TEST_ONLY') { throw ("STOP: A4 preflight {0} at {1}: {2}" -f `$t.Code, `$t.Step, `$t.Reason) }
    `$v = `$t.Verification | Select-Object *
    `$v.Outcome = 'VERIFIED'; `$v.Authorized = `$true
    `$class = if ('$Mode' -ceq 'wrong-provenance') { 'TEST-ONLY-SIMULATED' } else { 'INDEPENDENTLY-AUTHENTICATED' }
    `$res = New-Object psobject -Property @{ Outcome = 'VERIFIED'; Code = 'VERIFIED'; Step = 'P5'; Reason = 'HARNESS future production shape'; MayProceed = `$true; TestOnly = `$false; AuthorityClass = `$class; Verification = `$v }
    # Isolating modes: one field of an otherwise production-shaped VERIFIED result is wrong.
    if ('$Mode' -ceq 'refused-outcome') { `$res.Outcome = 'NOT_AUTHORIZED' }
    if ('$Mode' -ceq 'refused-mayproceed') { `$res.MayProceed = `$false }
    if ('$Mode' -ceq 'refused-testonly') { `$res.TestOnly = `$true }
    if ('$Mode' -ceq 'refused-verification') { `$res.Verification.Outcome = 'VERIFIED_TEST_ONLY' }
    if ('$Mode' -ceq 'refused-authorized') { `$res.Verification.Authorized = `$false }
    return `$res
}
"@
}

function Invoke-RbScript {
    # Composes and runs one procedure in a fresh Windows PowerShell 5.1 process. Returns its exit code, output,
    # run folder and the Docker and gate call logs.
    param($Fx, [string]$Procedure, [string]$Body, [string]$Double = '', [hashtable]$Over = @{}, [string]$Prefix = '', [string]$RunId, [hashtable]$Env = @{})
    $script:RbRun++
    if (-not $RunId) { $RunId = 'northstar-od7-{0}-20261213t{1:D6}z-{2:x8}' -f $Procedure, $script:RbRun, (0x5a000000 + $script:RbRun) }
    $text = @("`$ErrorActionPreference = 'Stop'", 'Set-StrictMode -Version 2.0', (Get-RunbookBlock '# [od7-settings]'), (Get-RunbookBlock '# [od7-futures]'),
              (Get-RunbookBlock '# [od7-lib]'), (Get-RbSettings $Fx $RunId $Over), (Get-RbMocks $Fx), (Get-RbDouble $Fx $Double), $Prefix, $Body) -join "`n"
    $path = Join-Path $Fx.Root ("composed-{0:D3}.ps1" -f $script:RbRun)
    [System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($true)))
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = (Join-Path $PSHOME 'powershell.exe'); $psi.Arguments = '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + $path + '"'
    $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    foreach ($k in $Env.Keys) { $psi.EnvironmentVariables[$k] = $Env[$k] }
    $dockerBefore = @(if (Test-Path -LiteralPath $Fx.DockerLog) { [System.IO.File]::ReadAllLines($Fx.DockerLog) }).Count
    $evBefore = @(Get-ChildItem -LiteralPath (Join-Path $Fx.Root 'evidence') -Directory -Force | ForEach-Object Name)
    $p = [System.Diagnostics.Process]::Start($psi)
    $o = $p.StandardOutput.ReadToEndAsync(); $e = $p.StandardError.ReadToEndAsync()
    if (-not $p.WaitForExit(300000)) { $p.Kill(); throw 'composed runbook script timed out' }
    $p.WaitForExit()
    $runDir = Join-Path (Join-Path $Fx.Root 'evidence') $RunId
    $docker = @(if (Test-Path -LiteralPath $Fx.DockerLog) { [System.IO.File]::ReadAllLines($Fx.DockerLog) })
    $gate = @(if (Test-Path -LiteralPath $Fx.GateLog) { [System.IO.File]::ReadAllLines($Fx.GateLog) })
    $evNew = @(Get-ChildItem -LiteralPath (Join-Path $Fx.Root 'evidence') -Directory -Force | Where-Object { $evBefore -notcontains $_.Name } | ForEach-Object Name)
    return @{ ExitCode = $p.ExitCode; Output = ($o.Result + $e.Result); RunDir = $runDir; RunId = $RunId; Docker = $docker; Gate = $gate
              DockerNew = @($docker | Select-Object -Skip $dockerBefore); EvidenceNew = $evNew; WorkRoot = $Fx.WorkRoot }
}

function Get-RbFileText { param($R, [string]$Name) $f = Join-Path $R.RunDir $Name; if (Test-Path -LiteralPath $f) { return [System.IO.File]::ReadAllText($f) } return $null }

function Assert-RbStop {
    # The procedure STOPped: non-zero exit, the reason in its failure record, the run closed RECOVERED, and no A4
    # success evidence for a failed use.
    param($R, [string]$Contains, [switch]$AllowEarlierSuccess)
    if ($R.ExitCode -eq 0) { throw "expected a STOP containing '$Contains'; the procedure completed" }
    $failure = Get-RbFileText $R 'failure-1.txt'
    if ($null -eq $failure -or -not $failure.Contains($Contains)) { throw "the failure record does not contain '$Contains': $failure $($R.Output)" }
    $post = Get-RbFileText $R 'post-run-1.txt'
    if ($null -eq $post -or -not $post.StartsWith('outcome RECOVERED')) { throw "post-run is not RECOVERED: $post" }
    if (-not $AllowEarlierSuccess) {
        $ok = @(Get-ChildItem -LiteralPath $R.RunDir -File | Where-Object { $_.Name -like 'a4-verified*' -or $_.Name -like 'a4-use-*' })
        if ($ok.Count -ne 0) { throw "a failed A4 run holds success evidence: $($ok.Name -join ', ')" }
    }
    foreach ($d in $R.Docker) { if ($d -notmatch '^(container ls|volume ls) ') { throw "an unexpected Docker call was attempted: $d" } }
}

function Assert-RbPreRunStop {
    # A4-V2B-2 T32 correction: an A4 authorization refusal at run start. Non-zero exit with the STOP on the console;
    # no run folder (nor any other new evidence folder); no Docker call; the pre-run work root left empty; no A4
    # evidence for the refused run anywhere in the fixture.
    param($R, [string]$Contains)
    if ($R.ExitCode -eq 0) { throw "expected a pre-run STOP containing '$Contains'; the procedure completed" }
    if (-not $R.Output.Contains($Contains)) { throw "the console output does not contain '$Contains': $($R.Output)" }
    if ([System.IO.Directory]::Exists($R.RunDir) -or @($R.EvidenceNew).Count -ne 0) { throw "a run folder was created before the A4 refusal: $(@($R.EvidenceNew) -join ', ')" }
    if (@($R.DockerNew).Count -ne 0) { throw "Docker was called before the A4 refusal: $(@($R.DockerNew) -join ' | ')" }
    if (@([System.IO.Directory]::GetFileSystemEntries($R.WorkRoot)).Count -ne 0) { throw 'the A4 pre-run work root was not left empty' }
    $ok = @(Get-ChildItem -LiteralPath (Split-Path -Parent $R.WorkRoot) -Recurse -File -Force | Where-Object { $_.FullName.Contains($R.RunId) })
    if ($ok.Count -ne 0) { throw "files exist for the refused run: $($ok.Name -join ', ')" }
}

function Get-RbStopLine { param($R) return (@(($R.Output -split "\r?\n") | Where-Object { $_ -match '^STOP: ' } | Select-Object -First 1) -join '') }

function New-RbRecoveryFixture {
    # Route 18 under the harness double: MP places the manifest (run P), the manifest is then lost, and an SL run
    # records the route 18 failure (run F, closed). Returns the fixture and both run identities.
    $fx = New-RbFixture
    $p = Invoke-RbScript $fx 'mp' (Get-ProcedureBody 'od7-mp' @{ AcceptedCandidatePath = $fx.Capture }) -Double 'future'
    if ($p.ExitCode -ne 0) { throw "fixture MP failed: $($p.Output)" }
    (Get-Item -LiteralPath $fx.Manifest).IsReadOnly = $false; [System.IO.File]::Delete($fx.Manifest)
    $f = Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future'
    Assert-RbStop $f 'is missing'
    return @{ Fx = $fx; Placement = $p.RunId; Failure = $f.RunId }
}

function Get-RbMrBody {
    param($Rc)
    return (Get-ProcedureBody 'od7-mr' @{ ManifestRecoveryAuthorization = 'TEST-ONLY-A6-0001'; A4RecordConfirmation = 'TEST-ONLY-CONFIRMATION'
        ManifestFailureRunId = $Rc.Failure; OriginalPlacementRunId = $Rc.Placement; AcceptedCandidatePath = $Rc.Fx.Capture })
}

function Get-RbSlBody {
    # A sealing-shaped A4 procedure (SL1 and the SL4 helper's mount-policy gate), with an optional step in between.
    param([string]$Between = '')
    return @"
`$Ev = `$null; `$Completed = `$false
try {
    Start-NsRun -Procedure 'sl' -RequiresA4
    `$script:NsCurrentStep = 'sl1'
    Assert-NsApprovedManifest -Path `$Manifest
    $Between
    `$script:NsCurrentStep = 'sl4-verify'
    Assert-NsMountPolicy -Step 'sl4-verify' -Map (ConvertFrom-NsMountArgs @('--mount', "type=volume,source=`$Served,target=/equity,readonly", '--mount', `$ManifestMount, '--mount', `$DataCover))
    `$Completed = `$true
} catch {
    if (`$null -ne `$Ev) { Write-NsFailure `$_ }
    throw
} finally {
    if (`$null -ne `$Ev) { Invoke-NsPostRun -Completed `$Completed }
}
"@
}

$script:RbUnchangedBlocks = [ordered]@{
    '# [od7-recovery]' = 'ac19307b75d6144552a1255f9617931b196826fffdec025060a554270182442c'
    '# [od7-futures]' = '83541d7875e3ca9a7b8e11fb057c52b84bf8e5793f52110f86a731760b2e39fa'
    '# [od7-nv]' = 'f1b7ff0c41db0fb7fc3e6e93d4fb681155c27d524622c84a790eb5fd1be71f63'
    "`$Step = 'p1-build'" = '465781987d1f72497eb51849a6bf45b2258ea16cf078e19d24e19696d84caf56'
    '# [od7-p1]' = '22cd8334b8b52e894b5d34d9e9559de1e1032b3cbe1dcdb8986a7d7a6301fb8b'
    '# [od7-s1]' = '6b3e9997a38f984da902fb4de40575aa40f6a661fa0eb4b9fb088b663a195201'
    '# SL1: the approved manifest' = 'f67abab751a641c99a813daff467126cf86932d229708437eacc321ec2781cd0'
    "# B1`n" = '458c97665fc1dc4c18dc2b16fa5915c14da3d1b901c1160ac1aad7182555f14e'
    '# [od7-drill0]' = '8168abf95d67d8573c2cbacbe958325a64afe442133a5b3965dc363578a33ca2'
    '# [od7-drill]' = 'a494f41d63960d8b57fb46c4ff6d1093e4b0e7d7e9ed05aba58acb32ec98c72d'
    '# [od7-hostprep]' = '0ea6e8dcfc80251c54220492e6abbb6b66ddbd5110a4a975a160a7b881410f40'
    '# [od9-lib]' = 'dc8f4aaf38676c58dca43f60a38004c449ee2d86a2131352950e65a0f6aa4ff9'
    '# [od9-archive]' = '29ca06de364a0229a760bc8ea96d63a894ebd10a6575ad450adb2a30bedc2b76'
    '# [od9-verify]' = '43c2258ff1834efa407ac5363f83def6625247907700c9b90d16217e837a9035'
}

# --- A4-V3A authority-statement helpers ------------------------------------------------------------------
# Authority statements are signed with separate TEST-ONLY authority keys in northstar-a4-authority@1. The trust anchor,
# the current evidence and the high-water are TEST-ONLY-SIMULATED objects: no production source exists for any of them.

$script:VerifierSha = Get-Sha ([System.IO.File]::ReadAllBytes($modulePath))
$script:PreflightSha = Get-Sha ([System.IO.File]::ReadAllBytes($preflightPath))
# The merged base (northstar-docs 9298227) of the modules this slice must leave byte-identical.
$script:BaseVerifierSha = 'a133c8ad4af94108ed4b1fd12bcb712326ba5005ec0f8b41044212c42aa95b13'
$script:BasePreflightSha = '9bf4f6e301dc9b662065c0e285a9247f5df5235a9db7431c60e656f9c999f38d'

function Get-V2SpecRev {
    # One trust epoch, key-states format 2, at the given authority revision (the statement revision it is bound to).
    param([int]$Revision = 1, $Owner = $script:K['Owner'], $Backup = $script:K['Backup'])
    return @{ TrustState = @{ Revision = $Revision; Epochs = @(@{ E = 1; First = 1; Cause = 'GENESIS'; Rev = 1 })
              Keys = @(@{ Key = $Owner; E = 1; State = 'ACTIVE' }, @{ Key = $Backup; E = 1; State = 'ACTIVE' }) }
              Records = @(@{ Id = 'a4-20261213-001'; Key = $Owner }); Reference = @{ Key = $Owner } }
}

function Get-AuthSignerLine { param($Key, [string]$Principal = 'northstar-owner', [string]$Ns = 'northstar-a4-authority@1')
    return ('{0} namespaces="{1}" {2} {3}' -f $Principal, $Ns, $Key.Type, $Key.Blob) }
function Get-AuthStateLine { param($Key, [int]$E = 1, [string]$State = 'ACTIVE', [string]$Type)
    if (-not $Type) { $Type = $Key.Type }
    return ('key {0} epoch {1} type {2} {3}' -f $Key.Fingerprint, $E, $Type, $State) }

function New-AuthAnchor {
    # Keys: list of @{ Key; E; State }. Every other field explicit, with test defaults for one epoch.
    param([object[]]$Keys, [string]$Revision = '1', [string]$Epoch = '1', [string]$Opened = '1', [string]$Transition = 'none',
          [string[]]$SignerLines, [string[]]$StateLines, [string]$Source = 'TEST-FIXTURE', [string]$Principal = 'northstar-owner', [string]$Evidence = 'TEST-ONLY simulated owner trust-anchor publication')
    if (-not $PSBoundParameters.ContainsKey('SignerLines')) { $SignerLines = [string[]]@($Keys | ForEach-Object { Get-AuthSignerLine $_.Key }) }
    if (-not $PSBoundParameters.ContainsKey('StateLines')) { $StateLines = [string[]]@($Keys | ForEach-Object { Get-AuthStateLine $_.Key (Get-Opt $_ 'E' 1) (Get-Opt $_ 'State' 'ACTIVE') }) }
    return New-NsA4TestOnlyAuthorityTrustAnchor -AnchorRevision $Revision -TrustEpoch $Epoch -EpochOpenedAtRevision $Opened -EpochTransitionRecordSha256 $Transition `
        -SignerLines $SignerLines -KeyStateLines $StateLines -OwnerPrincipal $Principal -Source $Source -Evidence $Evidence
}

function Get-AnchorSha { param($A, [string]$Policy = 'TestOnly') return (& $script:AuthMod { param($x, $p) (Read-NsA4AuthorityAnchor -Anchor $x -Policy $p).Sha256 } $A $Policy) }

function Get-StatementPairs {
    param($Aw, [int]$Rev, [string]$Prev, $Claim, [hashtable]$Over = @{})
    $w = $Aw.W
    $p = [ordered]@{
        'statement-id' = ('a4s-20261220-{0:D3}' -f $Rev); 'authority-revision' = "$Rev"; 'previous-statement-sha256' = $Prev; 'status' = 'AUTHORIZED'
        'target' = 'equity-d05-sealed-synthetic'; 'environment' = 'PARADOX'; 'scope' = 'SYNTHETIC'; 'approver-principal' = 'northstar-owner'
        'signing-key-fingerprint' = $Claim.Fingerprint; 'issued-utc' = '2026-12-20T00:00:00Z'; 'decision-reference' = 'TEST-ONLY-AUTHORITY-DECISION-0001'
        'a1-reference' = $script:C.A1; 'trust-epoch' = $w.TrustEpoch; 'epoch-transition-record-sha256' = $(if ($w.TrustEpoch -ceq '1') { 'none' } else { $Aw.Transition })
        'allowed-signers-sha256' = $Aw.SignersSha; 'key-states-sha256' = $w.StatesSha
        'current-reference-sequence' = $w.TrustedReference.ReferenceSequence; 'current-reference-sha256' = $w.RefSha
        'current-approval-id' = $w.TrustedReference.CurrentApprovalId; 'current-record-sha256' = $w.TrustedReference.CurrentRecordSha256
        's1-run-id' = $script:C.RunId; 'manifest-sha256' = $script:C.ManifestSha; 'database-sha256' = $script:C.DbSha
        'verifier-module-sha256' = $script:VerifierSha; 'preflight-module-sha256' = $script:PreflightSha
    }
    foreach ($k in $Over.Keys) { $p[$k] = $Over[$k] }
    return $p
}

function New-AuthStatement {
    # One signed statement file. St keys (all optional): Key; ClaimKey; SignKey; Prev; Over; LineMutate; MutateBytes;
    # PostSignBytes; PostSignSig; Namespace; FormatVersion; Tag.
    param($Aw, [int]$Rev, [string]$Prev, [hashtable]$St = @{})
    $key = Get-Opt $St 'Key' $Aw.DefaultKey
    $pairs = Get-StatementPairs $Aw $Rev (Get-Opt $St 'Prev' $Prev) (Get-Opt $St 'ClaimKey' $key) (Get-Opt $St 'Over' @{})
    $bytes = ConvertTo-ObjectBytes 'northstar-a4-authority' $pairs (Get-Opt $St 'LineMutate' $null) (Get-Opt $St 'FormatVersion' '1')
    $mb = Get-Opt $St 'MutateBytes' $null; if ($mb) { $bytes = & $mb $bytes }
    $script:WorldN++
    $path = Join-Path $Aw.W.Dir ('statement-{0:D3}-{1:D4}.a4s.txt' -f $Rev, $script:WorldN)
    Write-Signed $path $bytes (Get-Opt $St 'SignKey' $key) (Get-Opt $St 'Namespace' 'northstar-a4-authority@1')
    $psb = Get-Opt $St 'PostSignBytes' $null; if ($psb) { [System.IO.File]::WriteAllBytes($path, (& $psb $bytes)) }
    $pss = Get-Opt $St 'PostSignSig' $null; if ($pss) { [System.IO.File]::WriteAllBytes("$path.sig", (& $pss ([System.IO.File]::ReadAllBytes("$path.sig")))) }
    return @{ Rev = $Rev; Path = $path; Sig = "$path.sig"; Sha = (Get-Sha $bytes); Bytes = $bytes; Pairs = $pairs }
}

function New-AuthWorld {
    <#
      A record world (key-states format 2 at the head revision) with an authority statement chain. Spec keys (optional):
        World      : the record-world spec (default Get-V2SpecRev <head revision>)
        Revs, Base : the number of statements, and the first revision (default 1 and 1)
        Statements : per-statement New-AuthStatement options, by position
        Key        : the default authority signing key (default Auth1)
        Anchor     : an anchor object, or a hashtable of New-AuthAnchor arguments, where Transition '@world' stands for the
                     world's epoch transition record SHA-256 (default Auth1 and Auth2 ACTIVE, epoch 1)
        HighWater  : 'none' (default), 'prior' (the protected high-water at the first statement), or an object
        HwOver     : overrides of the 'prior' high-water arguments
        Policy     : 'TestOnly' (default) or 'Production'
    #>
    param([hashtable]$Spec = @{})
    $revs = [int](Get-Opt $Spec 'Revs' 1); $base = [int](Get-Opt $Spec 'Base' 1); $headRev = $base + $revs - 1
    $w = New-World (Get-Opt $Spec 'World' (Get-V2SpecRev $headRev))
    $aw = @{ W = $w; Statements = New-Object System.Collections.ArrayList; DefaultKey = (Get-Opt $Spec 'Key' $script:K['Auth1']) }
    $aw.SignersSha = Get-Sha ([System.IO.File]::ReadAllBytes($w.SignersPath))
    $m = [regex]::Match([System.IO.File]::ReadAllText($w.StatesPath), "(?m)^epoch $($w.TrustEpoch) first-sequence [0-9]+ previous \S+ opened-by (\S+) ")
    $aw.Transition = $m.Groups[1].Value
    $sts = @(Get-Opt $Spec 'Statements' @())
    $prev = if ($base -eq 1) { 'none' } else { Get-Sha ($script:Ascii.GetBytes("TEST-ONLY statement before revision $base")) }
    for ($i = 0; $i -lt $revs; $i++) {
        $st = if ($i -lt $sts.Count -and $null -ne $sts[$i]) { $sts[$i] } else { @{} }
        $s = New-AuthStatement $aw ($base + $i) $prev $st
        [void]$aw.Statements.Add($s); $prev = $s.Sha
    }
    $aw.Head = $aw.Statements[$aw.Statements.Count - 1]
    # The default anchor is built only when needed: Auth1 and Auth2 exist only when OpenSSH is available.
    $an = if ($Spec.ContainsKey('Anchor')) { $Spec['Anchor'] } else { New-AuthAnchor @(@{ Key = $script:K['Auth1'] }, @{ Key = $script:K['Auth2'] }) }
    if ($an -is [hashtable]) {
        # GetEnumerator: the spec has a 'Keys' entry, which would shadow the hashtable's own .Keys property.
        $aa = @{}; foreach ($e in $an.GetEnumerator()) { $aa[$e.Key] = $e.Value }
        if ($aa.ContainsKey('Transition') -and $aa['Transition'] -ceq '@world') { $aa['Transition'] = $aw.Transition }
        $an = New-AuthAnchor @aa
    }
    $aw.Anchor = $an
    $aw.Evidence = New-NsA4TestOnlyAuthorityCurrentEvidence -AuthorityRevision "$headRev" -StatementSha256 $aw.Head.Sha -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY simulated current-revision publication'
    $hwSpec = Get-Opt $Spec 'HighWater' 'none'
    if ($hwSpec -is [string] -and $hwSpec -ceq 'none') { $aw.HighWater = New-NsA4TestOnlyAuthorityHighWater -NoPriorRun -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY simulated protected high-water' }
    elseif ($hwSpec -is [string] -and $hwSpec -ceq 'prior') {
        $b0 = $aw.Statements[0]
        $h = @{ AuthorityRevision = "$base"; StatementSha256 = $b0.Sha; TrustEpoch = $b0.Pairs['trust-epoch']; AnchorRevision = [string]$an.AnchorRevision
                AnchorSha256 = (Get-AnchorSha $an); ReferenceSequence = '1'; ReferenceSha256 = $w.RefSha; KeyStatesSha256 = 'none'; Source = 'TEST-FIXTURE'; Evidence = 'TEST-ONLY simulated protected high-water' }
        foreach ($k in (Get-Opt $Spec 'HwOver' @{}).Keys) { $h[$k] = (Get-Opt $Spec 'HwOver' @{})[$k] }
        $aw.HighWater = New-NsA4TestOnlyAuthorityHighWater @h
    } else { $aw.HighWater = $hwSpec }
    $aw.Request = (Get-PreflightPair $w).Request
    $aw.Policy = Get-Opt $Spec 'Policy' 'TestOnly'
    return $aw
}

function Get-AuthArgs {
    param($Aw, [hashtable]$Override = @{})
    $a = @{ Request = $Aw.Request; StatementPaths = [string[]]@($Aw.Statements | ForEach-Object { $_.Path }); StatementSignaturePaths = [string[]]@($Aw.Statements | ForEach-Object { $_.Sig })
            TrustAnchor = $Aw.Anchor; CurrentEvidence = $Aw.Evidence; HighWater = $Aw.HighWater; Policy = $Aw.Policy }
    foreach ($k in $Override.Keys) { if ($null -eq $Override[$k]) { $a.Remove($k) } else { $a[$k] = $Override[$k] } }
    return $a
}

function Invoke-Auth {
    param($Aw, [hashtable]$Override = @{})
    $a = Get-AuthArgs $Aw $Override
    $r = Invoke-NsA4AuthorityStatementVerification @a
    $left = @(Get-ChildItem -LiteralPath $Aw.W.Work -Force)
    if ($left.Count -ne 0) { throw "the work root is not empty after authority verification ($($left.Count) entries)" }
    return $r
}

function Invoke-AuthPre {
    param($Aw, [hashtable]$Override = @{})
    $a = Get-AuthArgs $Aw $Override; $a.Remove('Policy')
    $r = Invoke-NsA4TestOnlyAuthorityPreflight @a
    $left = @(Get-ChildItem -LiteralPath $Aw.W.Work -Force)
    if ($left.Count -ne 0) { throw "the work root is not empty after the authority preflight ($($left.Count) entries)" }
    return $r
}

function Assert-Auth {
    param($R, [string]$Outcome, [string]$Code, [string]$Step)
    if (@($R.PSObject.TypeNames) -notcontains 'Northstar.A4.AuthorityStatementResult') { throw 'not an authority statement result' }
    if ($R.Authorized) { throw 'an authority statement result must never be Authorized' }
    if (@('AUTHORITY_VERIFIED_TEST_ONLY', 'AUTHORITY_INVALID', 'AUTHORITY_STALE', 'AUTHORITY_UNTRUSTED', 'AUTHORITY_UNAVAILABLE') -cnotcontains $R.Outcome) { throw "an outcome outside the contract: $($R.Outcome)" }
    if ($R.Outcome -ceq 'AUTHORITY_VERIFIED_TEST_ONLY' -and ($R.Policy -cne 'TestOnly' -or -not $R.TestOnly)) { throw 'a test-only success outside the TestOnly policy' }
    if ($R.Outcome -cne 'AUTHORITY_VERIFIED_TEST_ONLY' -and ($null -ne $R.Values -or $null -ne $R.ProposedHighWater)) { throw 'a refused statement result carries authority values' }
    if ($R.Outcome -cne $Outcome -or $R.Code -cne $Code -or ($Step -and $R.Step -cne $Step)) { throw "expected $Outcome/$Code/$Step; got $($R.Outcome)/$($R.Code)/$($R.Step): $($R.Detail)" }
    if (-not $R.CleanupComplete) { throw 'the authority verifier did not remove its work directory' }
}

function Assert-AuthPre {
    param($R, [string]$Outcome, [string]$Code, [string]$Step)
    if ($R.MayProceed) { throw 'an authority preflight must never allow an operation to proceed' }
    if ($R.Outcome -ceq 'VERIFIED') { throw 'a production VERIFIED must be impossible' }
    if ($R.Outcome -cne $Outcome -or $R.Code -cne $Code -or ($Step -and $R.Step -cne $Step)) { throw "expected $Outcome/$Code/$Step; got $($R.Outcome)/$($R.Code)/$($R.Step): $($R.Reason)" }
    if (-not $R.CleanupComplete) { throw 'the authority preflight did not remove its work directories' }
}

function Get-SynAuthSpec {
    # A statement world needing no OpenSSH: synthetic keys and signatures, for mock-runner and pre-signature cases only.
    param($AuthKey = $script:K['SynAuth'], [string]$Policy = 'TestOnly')
    return @{ World = (Get-V2SpecRev 1 $script:K['Syn'] $script:K['SkB']); Key = $AuthKey; Policy = $Policy
              Anchor = (New-AuthAnchor @(@{ Key = $AuthKey })) }
}

function Set-AuthLine { param($Lines, [string]$Key, [string]$Value) Set-Line $Lines $Key $Value }

# --- Keys for the whole run ------------------------------------------------------------------------------

$script:K = @{}
try {
    if ($script:Kg) {
        $script:K['Owner'] = New-TestKey 'owner-test-only' 'ed25519'
        $script:K['Backup'] = New-TestKey 'backup-test-only' 'ecdsa'
        $script:K['Untrusted'] = New-TestKey 'untrusted-test-only' 'ed25519'
        $script:K['Rsa'] = New-TestKey 'rsa-test-only' 'rsa'
        $script:K['R1'] = New-TestKey 'recovery1-test-only' 'ed25519'
        $script:K['R2'] = New-TestKey 'recovery2-test-only' 'ed25519'
        # A4-V3A: separate TEST-ONLY authority keys (northstar-a4-authority@1). Auth2 is ECDSA, so re-signing gives new bytes.
        $script:K['Auth1'] = New-TestKey 'authority1-test-only' 'ed25519'
        $script:K['Auth2'] = New-TestKey 'authority2-test-only' 'ecdsa'
        $script:K['AuthR'] = New-TestKey 'authority-recovery-test-only' 'ed25519'
    }
    $script:K['SynAuth'] = New-SyntheticKey 'authority-software-synthetic' 'ed25519' 21
    $script:K['SkAuth'] = New-SyntheticKey 'authority-sk-synthetic' 'ed25519-sk' 23
    $script:K['SkA'] = New-SyntheticKey 'sk-primary-synthetic' 'ed25519-sk' 7
    $script:K['SkB'] = New-SyntheticKey 'sk-backup-synthetic' 'ecdsa-sk' 9
    $script:K['SkC'] = New-SyntheticKey 'sk-recovery-synthetic' 'ed25519-sk' 11
    $script:K['Syn'] = New-SyntheticKey 'software-synthetic' 'ed25519' 5
    $skAnchor = @(@{ Key = $script:K['SkA']; State = 'ACTIVE' }, @{ Key = $script:K['SkB']; State = 'ACTIVE' })

    # ============ Positive cases ============
    Invoke-Case 'A4V1-01' 'A4-T01' 'valid synthetic signed approval (real OpenSSH, TestOnly)' -NeedsOpenSsh {
        $w = New-World; Assert-Result (Invoke-World $w) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
    }
    Invoke-Case 'A4V1-02' 'A4-T51 (software stand-in)' 'ECDSA fallback key signs approval and reference' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Backup'] }); Reference = @{ Key = $script:K['Backup'] } }
        Assert-Result (Invoke-World $w) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
    }
    Invoke-Case 'A4V1-03' 'A4-T13 (positive)' 'superseding approval in a two-record chain is current' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001' }, @{ Id = 'a4-20261213-002'; Supersedes = 'a4-20261213-001' }) }
        Assert-Result (Invoke-World $w) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
    }
    Invoke-Case 'A4V1-04' 'A4-T25' 'retired key within its sequence; rotation to the other key' -NeedsOpenSsh {
        $w = New-World @{ Anchor = @(@{ Key = $script:K['Owner']; State = 'ACTIVE' }, @{ Key = $script:K['Backup']; State = 'RETIRED 1' })
            Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Backup'] }, @{ Id = 'a4-20261213-002'; Supersedes = 'a4-20261213-001' }) }
        Assert-Result (Invoke-World $w) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
    }

    # ============ Authenticity ============
    $altA1 = { param($b) $c = [byte[]]$b.Clone(); $i = [System.Text.Encoding]::ASCII.GetString($c).IndexOf('TEST-ONLY-A1-0001'); $c[$i + 16] = [byte][char]'2'; ,$c }
    Invoke-Case 'A4V1-05' 'A4-T02' 'altered signed approval payload (still canonical)' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; PostSignBytes = $altA1 }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'SIGNATURE_INVALID' 'V5'
    }
    Invoke-Case 'A4V1-06' 'A4-T02' 'altered signed reference payload (still canonical)' -NeedsOpenSsh {
        $w = New-World
        $t = [System.IO.File]::ReadAllText($w.RefPath).Replace('issued-utc 2026-12-13T00:00:00Z', 'issued-utc 2026-12-13T00:00:01Z')
        [System.IO.File]::WriteAllBytes($w.RefPath, $script:Ascii.GetBytes($t))
        $w.TrustedReference.ReferenceSha256 = Get-Sha ([System.IO.File]::ReadAllBytes($w.RefPath))
        Assert-Result (Invoke-World $w) 'REFUSED' 'SIGNATURE_INVALID' 'V3'
    }
    Invoke-Case 'A4V1-07' 'A4-T02' 'altered detached signature' -NeedsOpenSsh {
        $flip = { param($s) $c = [byte[]]$s.Clone(); $i = 60; while ($c[$i] -eq 10) { $i++ }; $c[$i] = $(if ($c[$i] -eq [byte][char]'A') { [byte][char]'B' } else { [byte][char]'A' }); ,$c }
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; PostSignSig = $flip }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'SIGNATURE_INVALID' 'V5'
    }
    Invoke-Case 'A4V1-08' 'A4-T03' 'untrusted signing key' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Untrusted'] }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'SIGNATURE_INVALID' 'V5'
    }
    Invoke-Case 'A4V1-09' 'A4-T03' 'incorrect signer: signed by one trusted key, names the other' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Backup']; ClaimKey = $script:K['Owner'] }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'SIGNER_MISMATCH' 'V5'
    }
    Invoke-Case 'A4V1-10' 'A4-T04' 'record signed in the receipt namespace' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; Namespace = 'northstar-a4-receipt@1' }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'SIGNATURE_INVALID' 'V5'
    }
    Invoke-Case 'A4V1-11' 'A4-T04' 'reference signed in the record namespace' -NeedsOpenSsh {
        $w = New-World @{ Reference = @{ Namespace = 'northstar-a4-record@1' } }
        Assert-Result (Invoke-World $w) 'REFUSED' 'SIGNATURE_INVALID' 'V3'
    }
    Invoke-Case 'A4V1-12' 'A4-T51, A4-T52' 'wrong key algorithm (ssh-rsa) in the trust anchor' -NeedsOpenSsh {
        $w = New-World @{ Anchor = @(@{ Key = $script:K['Owner']; State = 'ACTIVE' }, @{ Key = $script:K['Rsa']; State = 'ACTIVE' }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'KEY_TYPE_NOT_PERMITTED' 'V2'
    }
    Invoke-Case 'A4V1-13' 'A4-T51' 'verified key type differs from the trusted type (mock output)' {
        $w = New-World (Get-SynSpec)
        $script:MockLabel = 'ECDSA'
        try { $r = Invoke-World $w @{ ProcessRunner = $script:MockGood } } finally { $script:MockLabel = 'ED25519-SK' }
        Assert-Result $r 'REFUSED' 'KEY_TYPE_MISMATCH' 'V3'
    }

    # ============ Trust anchor ============
    Invoke-Case 'A4V1-14' 'A4-T06' 'allowed_signers modified (extra key) against the trusted SHA-256' -NeedsOpenSsh {
        $w = New-World
        $orig = [System.IO.File]::ReadAllText($w.SignersPath)
        [System.IO.File]::WriteAllBytes($w.SignersPath, $script:Ascii.GetBytes($orig + ('northstar-owner namespaces="{0}" {1} {2}' -f $script:Ns, $script:K['Untrusted'].Type, $script:K['Untrusted'].Blob) + "`n"))
        Assert-Result (Invoke-World $w) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V1-15' 'A4-T06, A4-T57' 'allowed_signers modified with the SHA-256 updated but the trusted lines not' -NeedsOpenSsh {
        $w = New-World
        $nb = $script:Ascii.GetBytes([System.IO.File]::ReadAllText($w.SignersPath) + ('northstar-owner namespaces="{0}" {1} {2}' -f $script:Ns, $script:K['Untrusted'].Type, $script:K['Untrusted'].Blob) + "`n")
        [System.IO.File]::WriteAllBytes($w.SignersPath, $nb)
        $w.TrustAnchor.ExpectedAllowedSignersSha256 = Get-Sha $nb
        Assert-Result (Invoke-World $w) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V1-16' 'A4-T57' 'extra allowed_signers option (cert-authority), consistently trusted' -NeedsOpenSsh {
        $w = New-World @{ SignerLineMutate = { param($l) $l[0] = $l[0].Replace('northstar-owner namespaces=', 'northstar-owner cert-authority,namespaces=') } }
        Assert-Result (Invoke-World $w) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V1-17' 'A4-T57' 'key-state fingerprint differs from the computed fingerprint' -NeedsOpenSsh {
        $w = New-World @{ StateLineMutate = { param($l) $l[0] = $script:K['Untrusted'].Fingerprint + ' ACTIVE' } }
        Assert-Result (Invoke-World $w) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V1-18' 'A4-T57, A4-T51' 'stated key type differs from the type inside the key blob' -NeedsOpenSsh {
        $w = New-World @{ SignerLineMutate = { param($l) $l[1] = $l[1].Replace(' ecdsa-sha2-nistp256 ', ' ssh-ed25519 ') } }
        Assert-Result (Invoke-World $w) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V1-19' 'A4-T05' 'trust anchor missing' -NeedsOpenSsh {
        $w = New-World; Assert-Result (Invoke-World $w @{ TrustAnchor = $null }) 'REFUSED' 'TRUST_ANCHOR_MISSING' 'V1'
    }
    Invoke-Case 'A4V1-20' 'A4-T05' 'allowed_signers file missing' -NeedsOpenSsh {
        $w = New-World; Remove-Item -LiteralPath $w.SignersPath -Force
        Assert-Result (Invoke-World $w) 'REFUSED' 'INPUT_MISSING' 'V1'
    }
    Invoke-Case 'A4V1-21' 'A4-T57 (TA5)' 'computed fingerprints equal ssh-keygen -l for ed25519, ecdsa and rsa keys' -NeedsOpenSsh {
        foreach ($k in @($script:K['Owner'], $script:K['Backup'], $script:K['Rsa'])) {
            $line = (Invoke-TestKeygen ('-l -f "' + $k.Private + '.pub"')).Trim()
            Assert-True ($line.Split(' ')[1] -ceq $k.Fingerprint) "fingerprint differs for $($k.Name)"
        }
    }

    # ============ Key states ============
    Invoke-Case 'A4V1-22' 'A4-T23' 'record signed by a version-1 REVOKED key: no authenticated boundary, so refused (revised A4-V2B-1; P4-1 rule 6)' -NeedsOpenSsh {
        $w = New-World @{ Anchor = @(@{ Key = $script:K['Owner']; State = 'ACTIVE' }, @{ Key = $script:K['Backup']; State = 'REVOKED' })
            Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Backup'] }) }
        $r = Invoke-World $w; Assert-Result $r 'REFUSED' 'KEY_STATE_REFUSED' 'V6'
        Assert-True ($r.Detail.Contains('no authenticated boundary')) "the refusal does not state the missing boundary: $($r.Detail)"
    }
    Invoke-Case 'A4V1-23' 'A4-T24' 'record signed by a RETIRED key beyond its sequence' -NeedsOpenSsh {
        $w = New-World @{ Anchor = @(@{ Key = $script:K['Owner']; State = 'ACTIVE' }, @{ Key = $script:K['Backup']; State = 'RETIRED 1' })
            Records = @(@{ Id = 'a4-20261213-001' }, @{ Id = 'a4-20261213-002'; Key = $script:K['Backup']; Supersedes = 'a4-20261213-001' }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'KEY_STATE_REFUSED' 'V6'
    }
    Invoke-Case 'A4V1-24' 'A4-T24 (A4-V1 choice)' 'reference signed by a RETIRED key' -NeedsOpenSsh {
        $w = New-World @{ Anchor = @(@{ Key = $script:K['Owner']; State = 'ACTIVE' }, @{ Key = $script:K['Backup']; State = 'RETIRED 1' }); Reference = @{ Key = $script:K['Backup'] } }
        Assert-Result (Invoke-World $w) 'REFUSED' 'KEY_STATE_REFUSED' 'V6'
    }

    # ============ Canonical bytes and schema ============
    $crlf = { param($b) ,$script:Ascii.GetBytes(([System.Text.Encoding]::ASCII.GetString($b)).Replace("`n", "`r`n")) }
    $bom = { param($b) ,([byte[]](@(0xEF, 0xBB, 0xBF) + $b)) }
    Invoke-Case 'A4V1-25' 'A4-T17' 'CRLF line endings, signed over the deviant bytes' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; MutateBytes = $crlf }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'ENCODING_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-26' 'A4-T17' 'UTF-8 BOM' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; MutateBytes = $bom }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'ENCODING_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-27' 'A4-T17' 'trailing space' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) $l[3] = $l[3] + ' ' } }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'ENCODING_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-28' 'A4-T17' 'tab character' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) $l[15] = $l[15].Replace(' ', "`t") } }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'ENCODING_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-29' 'A4-T17' 'no final LF' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; MutateBytes = { param($b) ,([byte[]]$b[0..($b.Length - 2)]) } }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'ENCODING_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-30' 'A4-T18' 'upper-case hex in the record' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) Set-Line $l 'database-sha256' $script:C.DbSha.ToUpperInvariant() } }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'SCHEMA_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-31' 'A4-T19' 'duplicated field' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) $l.Insert(5, $l[5]) } }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'SCHEMA_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-32' 'A4-T19' 'reordered fields' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) $t = $l[10]; $l[10] = $l[11]; $l[11] = $t } }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'SCHEMA_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-33' 'A4-T19' 'missing field' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) $l.RemoveAt(20) } }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'SCHEMA_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-34' 'A4-T19' 'unexpected extra field' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) $l.Add('comment TEST-ONLY') } }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'SCHEMA_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-35' 'A4-T19' 'unsupported schema version' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) $l[0] = 'northstar-a4-record 2' } }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'SCHEMA_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-36' 'A4-T20' 'status other than APPROVED' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) Set-Line $l 'status' 'DRAFT' } }) }; Assert-Result (Invoke-World $w) 'REFUSED' 'SCHEMA_INVALID' 'V4'
    }
    Invoke-Case 'A4V1-37' 'EB6' 'owner pre-signing checker: canonical file accepted, CRLF file refused' -NeedsOpenSsh {
        $w = New-World
        $ok = Test-NsA4RecordFile -Path $w.Records[0].Path -Kind RECORD
        Assert-True ($ok.Canonical -and $ok.Code -ceq 'CANONICAL') 'a canonical record was not accepted'
        $bad = Join-Path $w.Dir 'crlf.a4.txt'; [System.IO.File]::WriteAllBytes($bad, (& $crlf $w.Records[0].Bytes))
        $no = Test-NsA4RecordFile -Path $bad -Kind RECORD
        Assert-True ((-not $no.Canonical) -and $no.Code -ceq 'ENCODING_INVALID') 'a CRLF record was not refused'
    }

    # ============ Candidate identity and hashes ============
    Invoke-Case 'A4V1-38' 'A4-T07' 'incorrect manifest hash (other candidate manifest bytes)' -NeedsOpenSsh {
        $w = New-World @{ ManifestBytes = (Get-ManifestBytes -Extra '-other') }; Assert-Result (Invoke-World $w) 'REFUSED' 'HASH_MISMATCH' 'V11'
    }
    Invoke-Case 'A4V1-39' 'A4-T08' 'incorrect database hash in the approval' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) Set-Line $l 'database-sha256' (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY other database'))) } })
            Candidate = @{ SettingsDatabaseSha256 = (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY other database'))).ToUpperInvariant() } }
        Assert-Result (Invoke-World $w) 'REFUSED' 'HASH_MISMATCH' 'V11'
    }
    Invoke-Case 'A4V1-40' 'A4-T09' 'settings database SHA-256 differs from the verified approval' -NeedsOpenSsh {
        $w = New-World @{ Candidate = @{ SettingsDatabaseSha256 = (Get-Sha ($script:Ascii.GetBytes('x'))).ToUpperInvariant() } }; Assert-Result (Invoke-World $w) 'REFUSED' 'HASH_MISMATCH' 'V11'
    }
    Invoke-Case 'A4V1-41' 'A4-T09 (EB7)' 'settings value not upper-case' -NeedsOpenSsh {
        $w = New-World @{ Candidate = @{ SettingsManifestSha256 = $script:C.ManifestSha } }; Assert-Result (Invoke-World $w) 'REFUSED' 'HASH_MISMATCH' 'V11'
    }
    Invoke-Case 'A4V1-42' 'A4-T10' 'wrong RUN_ID' -NeedsOpenSsh {
        $w = New-World @{ Candidate = @{ RunId = 'northstar-od7-s1-20261213t000000z-ffffffff' } }; Assert-Result (Invoke-World $w) 'REFUSED' 'CANDIDATE_MISMATCH' 'V10'
    }
    Invoke-Case 'A4V1-43' 'A4-T10' 'wrong served volume' -NeedsOpenSsh {
        $w = New-World @{ Candidate = @{ ServedVolume = 'equity-served-other' } }; Assert-Result (Invoke-World $w) 'REFUSED' 'CANDIDATE_MISMATCH' 'V10'
    }
    Invoke-Case 'A4V1-44' 'A4-T10' 'served-volume anchor bytes differ' -NeedsOpenSsh {
        $w = New-World @{ Nv8Bytes = $script:Ascii.GetBytes("TEST-ONLY other anchor`n") }; Assert-Result (Invoke-World $w) 'REFUSED' 'CANDIDATE_MISMATCH' 'V10'
    }
    Invoke-Case 'A4V1-45' 'A4-T11' 'wrong manifest directory' -NeedsOpenSsh {
        $w = New-World @{ Candidate = @{ ManifestDirectory = 'C:\TEST-ONLY\other' } }; Assert-Result (Invoke-World $w) 'REFUSED' 'CANDIDATE_MISMATCH' 'V10'
    }
    Invoke-Case 'A4V1-46' 'A4-T11' 'wrong manifest file name' -NeedsOpenSsh {
        $w = New-World @{ Candidate = @{ ManifestFileName = 'other.json' } }; Assert-Result (Invoke-World $w) 'REFUSED' 'CANDIDATE_MISMATCH' 'V10'
    }

    # ============ Missing inputs (fail closed) ============
    Invoke-Case 'A4V1-47' 'A4-T12' 'approval record missing' -NeedsOpenSsh {
        $w = New-World; Assert-Result (Invoke-World $w @{ ApprovalRecordPath = (Join-Path $w.Dir 'absent.a4.txt') }) 'REFUSED' 'INPUT_MISSING' 'V1'
    }
    Invoke-Case 'A4V1-48' 'A4-T12' 'approval signature missing' -NeedsOpenSsh {
        $w = New-World; Remove-Item -LiteralPath $w.Present.Sig -Force; Assert-Result (Invoke-World $w) 'REFUSED' 'INPUT_MISSING' 'V1'
    }
    Invoke-Case 'A4V1-49' 'A4-T12, A4-R16' 'current-approval reference file missing' -NeedsOpenSsh {
        $w = New-World; Remove-Item -LiteralPath $w.RefPath -Force; Assert-Result (Invoke-World $w) 'REFUSED' 'INPUT_MISSING' 'V1'
    }
    Invoke-Case 'A4V1-50' 'A4-R16' 'independent current-reference authority missing' -NeedsOpenSsh {
        $w = New-World; Assert-Result (Invoke-World $w @{ TrustedReference = $null }) 'REFUSED' 'REFERENCE_AUTHORITY_MISSING' 'V1'
    }
    Invoke-Case 'A4V1-51' 'A4-R16' 'current-reference authority kind not stated' -NeedsOpenSsh {
        $w = New-World @{ ReferenceKind = '' }; Assert-Result (Invoke-World $w) 'REFUSED' 'REFERENCE_AUTHORITY_MISSING' 'V1'
    }
    Invoke-Case 'A4V1-52' 'A4-T15' 'rollback high-water not supplied' -NeedsOpenSsh {
        $w = New-World; Assert-Result (Invoke-World $w @{ HighWater = $null }) 'REFUSED' 'INPUT_MISSING' 'V1'
    }

    # ============ Currency, supersession and rollback ============
    $two = @(@{ Id = 'a4-20261213-001' }, @{ Id = 'a4-20261213-002'; Supersedes = 'a4-20261213-001' })
    Invoke-Case 'A4V1-53' 'A4-T13, A4-T22' 'old approval sequence presented while a newer one is current' -NeedsOpenSsh {
        $w = New-World @{ Records = $two; Present = 'a4-20261213-001' }; Assert-Result (Invoke-World $w) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V8'
    }
    Invoke-Case 'A4V1-54' 'A4-T13' 'superseded approval named by a signed reference' -NeedsOpenSsh {
        $w = New-World @{ Records = $two; Reference = @{ CurrentId = 'a4-20261213-001' } }; Assert-Result (Invoke-World $w) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V9'
    }
    $rev = @(@{ Id = 'a4-20261213-001' }, @{ Type = 'REVOCATION'; Id = 'a4-20261213-002'; Revokes = 'a4-20261213-001' })
    Invoke-Case 'A4V1-55' 'A4-T14, A4-T54' 'revoked approval; reference names no current approval' -NeedsOpenSsh {
        $w = New-World @{ Records = $rev; Reference = @{ CurrentId = 'none' }; Present = 'a4-20261213-001' }; Assert-Result (Invoke-World $w) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V8'
    }
    Invoke-Case 'A4V1-56' 'A4-T14' 'revoked approval still named by a signed reference' -NeedsOpenSsh {
        $w = New-World @{ Records = $rev; Reference = @{ CurrentId = 'a4-20261213-001' } }; Assert-Result (Invoke-World $w) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V9'
    }
    Invoke-Case 'A4V1-89' 'A4-T20' 'a REVOCATION named as the current approval' -NeedsOpenSsh {
        $w = New-World @{ Records = $rev; Reference = @{ CurrentId = 'a4-20261213-002' } }; Assert-Result (Invoke-World $w) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V8'
    }
    Invoke-Case 'A4V1-57' 'A4-T15, A4-T53' 'rollback: older but validly signed local copy against newer trusted values' -NeedsOpenSsh {
        $new = New-World @{ Records = $two; Reference = @{ Seq = 2 } }
        $old = New-World @{ Trusted = @{ ReferenceSequence = '2'; ReferenceSha256 = $new.RefSha; CurrentApprovalId = 'a4-20261213-002'; CurrentRecordSha256 = $new.Records[1].Sha } }
        Assert-Result (Invoke-World $old) 'REFUSED' 'REFERENCE_MISMATCH' 'V8'
    }
    Invoke-Case 'A4V1-58' 'A4-T53' 'newer local reference against older trusted values' -NeedsOpenSsh {
        $old = New-World
        $new = New-World @{ Records = $two; Reference = @{ Seq = 2 }; Trusted = @{ ReferenceSequence = '1'; ReferenceSha256 = $old.RefSha } }
        Assert-Result (Invoke-World $new) 'REFUSED' 'REFERENCE_MISMATCH' 'V8'
    }
    Invoke-Case 'A4V1-59' 'A4-T53' 'current-reference digest mismatch' -NeedsOpenSsh {
        $w = New-World; $bad = (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY other reference')))
        $w.TrustedReference.ReferenceSha256 = $bad; Assert-Result (Invoke-World $w) 'REFUSED' 'REFERENCE_MISMATCH' 'V8'
    }
    Invoke-Case 'A4V1-60' 'A4-T15' 'rollback below the high-water of an earlier closed run' -NeedsOpenSsh {
        $w = New-World @{ HighWater = (New-NsA4HighWater -ReferenceSequence '2' -ReferenceSha256 (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY r2')))) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'ROLLBACK_DETECTED' 'V13'
    }
    Invoke-Case 'A4V1-61' 'A4-T15' 'same sequence as the high-water but a different reference' -NeedsOpenSsh {
        $w = New-World @{ HighWater = (New-NsA4HighWater -ReferenceSequence '1' -ReferenceSha256 (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY r1 other')))) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'ROLLBACK_DETECTED' 'V13'
    }
    Invoke-Case 'A4V1-62' 'A4-T15 (positive)' 'high-water equal to the current reference' -NeedsOpenSsh {
        $w = New-World; $w.HighWater = New-NsA4HighWater -ReferenceSequence '1' -ReferenceSha256 $w.RefSha
        Assert-Result (Invoke-World $w) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
    }
    Invoke-Case 'A4V1-63' 'A4-T16' 'chain gap' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001' }, @{ Id = 'a4-20261213-003'; Seq = 3; Supersedes = 'a4-20261213-001' }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'CHAIN_INVALID' 'V7'
    }
    Invoke-Case 'A4V1-64' 'A4-T16' 'chain fork (two records with one sequence)' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001' }, @{ Id = 'a4-20261213-002'; Supersedes = 'a4-20261213-001' }, @{ Id = 'a4-20261213-003'; Seq = 2; Supersedes = 'a4-20261213-001' }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'CHAIN_INVALID' 'V7'
    }
    Invoke-Case 'A4V1-65' 'A4-T16' 'broken previous-record-sha256 link' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001' }, @{ Id = 'a4-20261213-002'; Supersedes = 'a4-20261213-001'; Prev = (Get-Sha ($script:Ascii.GetBytes('x'))) }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'CHAIN_INVALID' 'V7'
    }
    Invoke-Case 'A4V1-66' 'A4-T15, A4-T16' 'supplied chain lacks the reference chain head' -NeedsOpenSsh {
        $w = New-World @{ Records = $two; Reference = @{ CurrentId = 'a4-20261213-002' } }
        Assert-Result (Invoke-World $w @{ ChainRecordPaths = [string[]]@($w.Records[0].Path); ChainSignaturePaths = [string[]]@($w.Records[0].Sig) }) 'REFUSED' 'CHAIN_INVALID' 'V7'
    }
    Invoke-Case 'A4V1-67' 'A4-T22' 'locally substituted signed approval (another valid approval, same identifier)' -NeedsOpenSsh {
        $w = New-World
        $other = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) Set-Line $l 'a1-reference' 'TEST-ONLY-A1-9999' } }) }
        Copy-Item -LiteralPath $other.Records[0].Path -Destination $w.Present.Path -Force
        Copy-Item -LiteralPath $other.Records[0].Sig -Destination $w.Present.Sig -Force
        Assert-Result (Invoke-World $w) 'REFUSED' 'CHAIN_INVALID' 'V7'
    }
    Invoke-Case 'A4V1-68' 'A4-T22' 'presented approval differs from its chain copy' -NeedsOpenSsh {
        $w = New-World
        $other = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; LineMutate = { param($l) Set-Line $l 'a1-reference' 'TEST-ONLY-A1-9999' } }) }
        Assert-Result (Invoke-World $w @{ ApprovalRecordPath = $other.Records[0].Path; ApprovalSignaturePath = $other.Records[0].Sig }) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V8'
    }

    # ============ External process ============
    Invoke-Case 'A4V1-69' 'A4-T28' 'signature-verification process cannot run (mock throws)' {
        $w = New-World (Get-SynSpec); Assert-Result (Invoke-World $w @{ ProcessRunner = { param($f, $a, $b) throw 'simulated start failure' } }) 'REFUSED' 'VERIFIER_PROCESS_FAILED' 'V3'
    }
    Invoke-Case 'A4V1-70' 'A4-T28' 'signature-verification process times out (mock)' {
        $w = New-World (Get-SynSpec); Assert-Result (Invoke-World $w @{ ProcessRunner = { param($f, $a, $b) [pscustomobject]@{ ExitCode = -1; StdOut = ''; StdErr = ''; TimedOut = $true } } }) 'REFUSED' 'VERIFIER_PROCESS_FAILED' 'V3'
    }
    Invoke-Case 'A4V1-71' 'A4-T28' 'incomplete process result (mock)' {
        $w = New-World (Get-SynSpec); Assert-Result (Invoke-World $w @{ ProcessRunner = { param($f, $a, $b) [pscustomobject]@{ ExitCode = 0 } } }) 'REFUSED' 'VERIFIER_PROCESS_FAILED' 'V3'
    }
    Invoke-Case 'A4V1-72' 'A4-T28' 'exit 0 with unexpected output (mock)' {
        $w = New-World (Get-SynSpec); Assert-Result (Invoke-World $w @{ ProcessRunner = { param($f, $a, $b) [pscustomobject]@{ ExitCode = 0; StdOut = "Signature OK`r`n"; StdErr = ''; TimedOut = $false } } }) 'REFUSED' 'VERIFIER_OUTPUT_UNEXPECTED' 'V3'
    }
    Invoke-Case 'A4V1-73' 'A4-T28' 'exit 0 with text on stderr (mock)' {
        $w = New-World (Get-SynSpec)
        $script:MockLabel = 'ED25519'
        try { $r = Invoke-World $w @{ ProcessRunner = { param($f, $a, $b) $g = & $script:MockGood $f $a $b; $g.StdErr = 'warning'; $g } } } finally { $script:MockLabel = 'ED25519-SK' }
        Assert-Result $r 'REFUSED' 'VERIFIER_OUTPUT_UNEXPECTED' 'V3'
    }
    Invoke-Case 'A4V1-74' 'A4-T28' 'non-zero exit (mock)' {
        $w = New-World (Get-SynSpec); Assert-Result (Invoke-World $w @{ ProcessRunner = { param($f, $a, $b) [pscustomobject]@{ ExitCode = 255; StdOut = "Could not verify signature.`r`n"; StdErr = ''; TimedOut = $false } } }) 'REFUSED' 'SIGNATURE_INVALID' 'V3'
    }
    Invoke-Case 'A4V1-75' 'A4-T28' 'ssh-keygen executable missing (real runner)' -NeedsOpenSsh {
        $w = New-World; Assert-Result (Invoke-World $w @{ SshKeygenPath = (Join-Path $w.Dir 'absent\ssh-keygen.exe') }) 'REFUSED' 'TOOL_UNAVAILABLE' 'V1'
    }

    # ============ Binary safety, temporary copies, repeat use ============
    Invoke-Case 'A4V1-76' 'A4-T29, A4-T56 (EB3, EB4)' 'exact bytes on stdin; fixed arguments; only per-run copies passed' -NeedsOpenSsh {
        $w = New-World @{ Records = $two }
        $real = & $script:Mod { ${function:Invoke-NsA4ExternalProcess} }
        $calls = New-Object System.Collections.ArrayList
        $capture = { param($f, $a, $b) [void]$calls.Add(@{ Args = [string[]]$a; Stdin = [byte[]]$b }); & $real $f $a $b }.GetNewClosure()
        $r = Invoke-World $w @{ ProcessRunner = $capture }
        Assert-Result $r 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        Assert-True ($calls.Count -eq 3) "expected 3 verifier calls, got $($calls.Count)"
        $expected = @([System.IO.File]::ReadAllBytes($w.RefPath), $w.Records[0].Bytes, $w.Records[1].Bytes)
        for ($i = 0; $i -lt 3; $i++) {
            $c = $calls[$i]
            Assert-True ((Get-Sha $c.Stdin) -ceq (Get-Sha $expected[$i]) -and $c.Stdin.Length -eq $expected[$i].Length) "stdin bytes differ for call $i"
            Assert-True ($c.Args.Count -eq 10 -and $c.Args[0] -ceq '-Y' -and $c.Args[1] -ceq 'verify' -and $c.Args[2] -ceq '-f' -and $c.Args[4] -ceq '-I' -and $c.Args[5] -ceq 'northstar-owner' -and $c.Args[6] -ceq '-n' -and $c.Args[8] -ceq '-s') "argument form differs for call $i"
            Assert-True ($c.Args[3].StartsWith($w.Work + '\a4v1-') -and $c.Args[9].StartsWith($w.Work + '\a4v1-')) "call $i was not given per-run copies"
            Assert-True ($c.Args[3] -cne $w.SignersPath -and $c.Args[9] -cne "$($w.RefPath).sig") "call $i was given a source path"
        }
        Assert-True ($calls[0].Args[7] -ceq 'northstar-a4-current@1' -and $calls[1].Args[7] -ceq 'northstar-a4-record@1') 'namespaces differ'
        Assert-True ([Console]::InputEncoding.GetPreamble().Length -eq $script:InputPreamble) 'the console input encoding was not restored'
    }
    Invoke-Case 'A4V1-77' 'A4-T56' 'per-run copies cannot be overwritten, deleted or renamed during verification' -NeedsOpenSsh {
        $w = New-World
        $real = & $script:Mod { ${function:Invoke-NsA4ExternalProcess} }
        $attempts = New-Object System.Collections.ArrayList
        $attack = {
            param($f, $a, $b)
            foreach ($p in @($a[3], $a[9])) {
                try { [System.IO.File]::WriteAllBytes($p, [byte[]](65)); [void]$attempts.Add('WROTE') } catch { [void]$attempts.Add('blocked') }
                try { [System.IO.File]::Delete($p); [void]$attempts.Add('DELETED') } catch { [void]$attempts.Add('blocked') }
                try { [System.IO.File]::Move($p, "$p.moved"); [void]$attempts.Add('MOVED') } catch { [void]$attempts.Add('blocked') }
            }
            & $real $f $a $b
        }.GetNewClosure()
        $r = Invoke-World $w @{ ProcessRunner = $attack }
        Assert-True (@($attempts | Where-Object { $_ -cne 'blocked' }).Count -eq 0) "a substitution attempt succeeded: $($attempts -join ',')"
        Assert-Result $r 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
    }
    Invoke-Case 'A4V1-78' 'A4-T56, A4-T21' 'source anchor swapped during verification: no effect now; refused at the next use' -NeedsOpenSsh {
        $w = New-World
        $real = & $script:Mod { ${function:Invoke-NsA4ExternalProcess} }
        $src = $w.SignersPath; $evil = $script:Ascii.GetBytes(('northstar-owner namespaces="{0}" {1} {2}' -f $script:Ns, $script:K['Untrusted'].Type, $script:K['Untrusted'].Blob) + "`n")
        $swap = { param($f, $a, $b) [System.IO.File]::WriteAllBytes($src, $evil); & $real $f $a $b }.GetNewClosure()
        Assert-Result (Invoke-World $w @{ ProcessRunner = $swap }) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        Assert-Result (Invoke-World $w) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V1-79' 'A4-T30' 'repeated verification is consistent' -NeedsOpenSsh {
        $w = New-World @{ Records = $two }
        $r1 = Invoke-World $w; $r2 = Invoke-World $w
        Assert-Result $r1 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'; Assert-Result $r2 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        Assert-True ((($r1.Inventory) -join "`n") -ceq (($r2.Inventory) -join "`n")) 'inventories differ between identical verifications'
        Assert-Result (Invoke-World $w @{ PriorInventory = [string[]]$r1.Inventory }) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
    }
    Invoke-Case 'A4V1-80' 'A4-T21' 'valid re-signed approval within the same run is detected (V14)' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Backup'] }) }
        $r1 = Invoke-World $w
        Write-Signed $w.Present.Path $w.Present.Bytes $script:K['Backup'] 'northstar-a4-record@1'   # ECDSA: a new, valid signature
        Assert-Result (Invoke-World $w) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        Assert-Result (Invoke-World $w @{ PriorInventory = [string[]]$r1.Inventory }) 'REFUSED' 'SUBSTITUTION_DETECTED' 'V14'
    }

    # ============ Production policy: no test-only bypass ============
    Invoke-Case 'A4V1-81' 'A4-T52' 'software test keys are refused under the production policy (real OpenSSH)' -NeedsOpenSsh {
        $w = New-World @{ Policy = 'Production' }; Assert-Result (Invoke-World $w) 'REFUSED' 'KEY_TYPE_NOT_PERMITTED' 'V2'
    }
    Invoke-Case 'A4V1-82' 'A4-T52, A4-T48' 'security-key anchor passes every check under production, but stays NOT_AUTHORIZED' {
        $w = New-World (Get-SynSpec 'Production' $script:K['SkA'] $skAnchor)
        Assert-Result (Invoke-World $w @{ ProcessRunner = $script:MockGood }) 'NOT_AUTHORIZED' 'AUTHORITY_NOT_ESTABLISHED' 'GATE'
    }
    Invoke-Case 'A4V1-83' 'A4-T51' 'ecdsa-sk fallback key accepted by the production anchor rules (mock verifier)' {
        $w = New-World @{ Policy = 'Production'; Anchor = $skAnchor; Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['SkB'] }); Reference = @{ Key = $script:K['SkA'] } }
        $script:MockLabel = 'ECDSA-SK'
        $mixed = { param($f, $a, $b) $text = [System.Text.Encoding]::ASCII.GetString($b); $script:MockLabel = $(if ($text.StartsWith('northstar-a4-current')) { 'ED25519-SK' } else { 'ECDSA-SK' }); & $script:MockGood $f $a $b }
        try { $r = Invoke-World $w @{ ProcessRunner = $mixed } } finally { $script:MockLabel = 'ED25519-SK' }
        Assert-Result $r 'NOT_AUTHORIZED' 'AUTHORITY_NOT_ESTABLISHED' 'GATE'
    }
    Invoke-Case 'A4V1-84' 'A4-T52' 'an unestablished production authority kind is NOT_AUTHORIZED' {
        $spec = Get-SynSpec 'Production' $script:K['SkA'] $skAnchor; $spec.AnchorKind = 'REGISTER-PUBLICATION'; $spec.ReferenceKind = 'REGISTER-PUBLICATION'
        $w = New-World $spec
        Assert-Result (Invoke-World $w @{ ProcessRunner = $script:MockGood }) 'NOT_AUTHORIZED' 'AUTHORITY_NOT_ESTABLISHED' 'GATE'
    }
    Invoke-Case 'A4V1-85' 'A4-T48' 'TestOnly accepts only the TEST-MOCK authority' {
        $spec = Get-SynSpec; $spec.ReferenceKind = 'EXECUTOR-ENTERED'; $w = New-World $spec
        $script:MockLabel = 'ED25519'
        try { $r = Invoke-World $w @{ ProcessRunner = $script:MockGood } } finally { $script:MockLabel = 'ED25519-SK' }
        Assert-Result $r 'REFUSED' 'AUTHORITY_KIND_INVALID' 'GATE'
    }
    Invoke-Case 'A4V1-86' 'A4-T48, A4-T52' 'Assert-NsSignedA4: production only, no bypass parameter, always STOP in A4-V1' -NeedsOpenSsh {
        $cmd = Get-Command Assert-NsSignedA4
        Assert-True (-not $cmd.Parameters.ContainsKey('KeyPolicy') -and -not $cmd.Parameters.ContainsKey('ProcessRunner')) 'Assert-NsSignedA4 exposes a bypass parameter'
        foreach ($spec in @(@{}, (Get-SynSpec 'Production' $script:K['SkA'] $skAnchor))) {
            $w = New-World $spec
            $a = Get-Args $w; $a.Remove('KeyPolicy')
            $threw = $false
            try { [void](Assert-NsSignedA4 @a) } catch { $threw = ($_.Exception.Message -like 'STOP: A4 *') }
            Assert-True $threw 'Assert-NsSignedA4 did not STOP'
            Assert-True (@(Get-ChildItem -LiteralPath $w.Work -Force).Count -eq 0) 'work root not empty after Assert-NsSignedA4'
        }
    }

    # ============ Static and hygiene ============
    Invoke-Case 'A4V1-87' 'A4-T48, A4-T35 (static), A4-T58 (static)' 'no execution on import; no signing command; no text reads of signed content' {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($modulePath, [ref]$null, [ref]$null)
        $allowed = @('Set-StrictMode', 'New-Object', 'Export-ModuleMember')
        foreach ($st in $ast.EndBlock.Statements) {
            if ($st -is [System.Management.Automation.Language.FunctionDefinitionAst]) { continue }
            $cmds = $st.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true)
            foreach ($c in $cmds) { Assert-True ($allowed -contains $c.GetCommandName()) "top-level command '$($c.GetCommandName())'" }
        }
        $src = [System.IO.File]::ReadAllText($modulePath)
        Assert-True ($src -notmatch "'sign'" -and $src -notmatch '-Y sign' -and $src -notmatch 'ssh-add') 'the verifier contains a signing or agent command (A4-T35)'
        Assert-True ($src -notmatch 'Get-Content|ReadAllText|ReadAllLines|StreamReader') 'the verifier reads input as text (EB1; A4-T58)'
        Assert-True (([regex]::Matches($src, 'ConvertFrom-Json')).Count -eq 1) 'ConvertFrom-Json is used on more than the hashed candidate manifest (EB1)'
        $probe = Join-Path $script:Root 'import-probe'; [void][System.IO.Directory]::CreateDirectory($probe)
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = (Join-Path $PSHOME 'powershell.exe')
        $psi.Arguments = '-NoProfile -NonInteractive -Command "Import-Module ''' + $modulePath + '''; if ((Get-Module NorthstarA4Verifier) -eq $null) { exit 3 }"'
        $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
        $psi.EnvironmentVariables['TEMP'] = $probe; $psi.EnvironmentVariables['TMP'] = $probe; $psi.EnvironmentVariables['PATH'] = ''
        $p = [System.Diagnostics.Process]::Start($psi); [void]$p.WaitForExit(60000)
        Assert-True ($p.ExitCode -eq 0) "isolated import failed ($($p.ExitCode))"
        Assert-True (@(Get-ChildItem -LiteralPath $probe -Force -Recurse | Where-Object { -not $_.PSIsContainer }).Count -eq 0) 'importing the module wrote a file'
    }
    Invoke-Case 'A4V1-88' 'A4-T48 (test isolation)' 'no test key or private key material in the verifier directory' {
        $dir = Split-Path -Parent $modulePath
        $hits = @(Get-ChildItem -LiteralPath $dir -Recurse -File | Where-Object { (Select-String -LiteralPath $_.FullName -Pattern 'BEGIN OPENSSH PRIVATE KEY', 'BEGIN SSH SIGNATURE' -SimpleMatch -Quiet) })
        $hits = @($hits | Where-Object { $_.Name -notlike '*.ps1' -and $_.Name -notlike '*.psm1' })
        Assert-True ($hits.Count -eq 0) "key or signature material found in $($hits.Count) file(s)"
    }
    # ============ A4-V2A: trust authority and test-only preflight ============
    $runId2 = 'northstar-od7-s1-20261213t000000z-ffff0001'
    Invoke-Case 'A4V2A-01' 'A4-T01 (preflight)' 'valid synthetic preflight is VERIFIED_TEST_ONLY and may not proceed' -NeedsOpenSsh {
        $w = New-World; $p = Get-PreflightPair $w; $r = Invoke-Pre $w $p
        Assert-Pre $r 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P5'
        Assert-True ($r.TestOnly -and $r.AuthorityClass -ceq 'TEST-ONLY-SIMULATED' -and $r.Verification.Outcome -ceq 'VERIFIED_TEST_ONLY') 'the test-only result is not marked as such'
    }
    Invoke-Case 'A4V2A-02' 'A4-R16 (authority)' 'missing authority' -NeedsOpenSsh {
        $w = New-World; $p = Get-PreflightPair $w; $p.Authority = $null; Assert-Pre (Invoke-Pre $w $p) 'STOP' 'AUTHORITY_MISSING' 'P2'
    }
    Invoke-Case 'A4V2A-03' 'A4-R16 (authority)' 'unauthenticated authority: an untyped object with the same values' -NeedsOpenSsh {
        $w = New-World; $p = Get-PreflightPair $w; $p.Authority = New-Object psobject -Property $p.Values
        $p.Authority | Add-Member -NotePropertyName Class -NotePropertyValue 'TEST-ONLY-SIMULATED'; $p.Authority | Add-Member -NotePropertyName Status -NotePropertyValue 'RESOLVED'
        Assert-Pre (Invoke-Pre $w $p) 'STOP' 'AUTHORITY_INVALID' 'P2'
    }
    Invoke-Case 'A4V2A-04' 'A4-R16 (authority)' 'executor-typed authority (class UNAUTHENTICATED)' -NeedsOpenSsh {
        $w = New-World; $p = Get-PreflightPair $w; $p.Authority = New-NsA4UnauthenticatedAuthority -Values $p.Values
        Assert-Pre (Invoke-Pre $w $p) 'STOP' 'AUTHORITY_UNAUTHENTICATED' 'P2'
    }
    Invoke-Case 'A4V2A-05' 'A4-T52 (authority)' 'a forged INDEPENDENTLY-AUTHENTICATED authority is refused by the test-only entrypoint' -NeedsOpenSsh {
        $w = New-World; $p = Get-PreflightPair $w; $p.Authority.Class = 'INDEPENDENTLY-AUTHENTICATED'
        Assert-Pre (Invoke-Pre $w $p) 'STOP' 'AUTHORITY_CLASS_INVALID' 'P2'
    }
    Invoke-Case 'A4V2A-06' 'A4-R16 (authority)' 'an unresolved authority' -NeedsOpenSsh {
        $w = New-World; $p = Get-PreflightPair $w; $p.Authority.Status = 'UNAVAILABLE'; Assert-Pre (Invoke-Pre $w $p) 'STOP' 'AUTHORITY_UNAVAILABLE' 'P2'
    }
    Invoke-Case 'A4V2A-07' 'A4-R16 (no derivation)' 'a missing expected value is refused, never derived from the candidate' -NeedsOpenSsh {
        $w = New-World; $p = Get-PreflightPair $w @{ ExpectedDatabaseSha256 = $null }; Assert-Pre (Invoke-Pre $w $p) 'STOP' 'AUTHORITY_INVALID' 'P2'
    }
    Invoke-Case 'A4V2A-08' 'A4-R16 (provenance)' 'missing authority provenance' -NeedsOpenSsh {
        $w = New-World; $p = Get-PreflightPair $w @{ DecisionReference = ''; AuthorityRevision = '0' }; Assert-Pre (Invoke-Pre $w $p) 'STOP' 'AUTHORITY_INVALID' 'P2'
    }
    Invoke-Case 'A4V2A-09' 'A4-T02' 'invalid signed reference (altered after signing)' -NeedsOpenSsh {
        $w = New-World
        $t = [System.IO.File]::ReadAllText($w.RefPath).Replace('issued-utc 2026-12-13T00:00:00Z', 'issued-utc 2026-12-13T00:00:01Z')
        [System.IO.File]::WriteAllBytes($w.RefPath, $script:Ascii.GetBytes($t))
        $p = Get-PreflightPair $w @{ ReferenceSha256 = (Get-Sha ([System.IO.File]::ReadAllBytes($w.RefPath))) }
        Assert-Pre (Invoke-Pre $w $p) 'STOP' 'SIGNATURE_INVALID' 'P4/V3'
    }
    Invoke-Case 'A4V2A-10' 'A4-T03' 'incorrect signer' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Backup']; ClaimKey = $script:K['Owner'] }) }
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w)) 'STOP' 'SIGNER_MISMATCH' 'P4/V5'
    }
    Invoke-Case 'A4V2A-11' 'A4-T57' 'wrong trust-anchor identity in the authority (SHA-256; fingerprint)' -NeedsOpenSsh {
        $w = New-World
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{ AllowedSignersSha256 = (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY other anchor'))) })) 'STOP' 'TRUST_ANCHOR_INVALID' 'P4/V2'
        $states = [string[]]@($script:K['Untrusted'].Fingerprint + ' ACTIVE', $script:K['Backup'].Fingerprint + ' ACTIVE')
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{ KeyStateLines = $states })) 'STOP' 'TRUST_ANCHOR_INVALID' 'P4/V2'
    }
    Invoke-Case 'A4V2A-12' 'A4-T57, A4-T16' 'key-state fork (two states for one key)' -NeedsOpenSsh {
        $w = New-World @{ StateLineMutate = { param($l) $l.Add($script:K['Owner'].Fingerprint + ' REVOKED') } }
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w)) 'STOP' 'TRUST_ANCHOR_INVALID' 'P4/V2'
    }
    Invoke-Case 'A4V2A-13' 'A4-T53, A4-T22' 'current-reference substitution by another validly signed reference' -NeedsOpenSsh {
        $w = New-World; $other = New-World @{ Reference = @{ Seq = 2 } }
        $p = Get-PreflightPair $w
        Copy-Item -LiteralPath $other.RefPath -Destination $w.RefPath -Force; Copy-Item -LiteralPath "$($other.RefPath).sig" -Destination "$($w.RefPath).sig" -Force
        Assert-Pre (Invoke-Pre $w $p) 'STOP' 'REFERENCE_MISMATCH' 'P4/V8'
    }
    Invoke-Case 'A4V2A-14' 'A4-T10' 'incorrect candidate: the authority does not name this RUN_ID or A1' -NeedsOpenSsh {
        $w = New-World
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{} @{ RunId = $runId2 })) 'STOP' 'CANDIDATE_NOT_AUTHORIZED' 'P3'
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{} @{ A1Reference = 'TEST-ONLY-A1-9999' })) 'STOP' 'CANDIDATE_NOT_AUTHORIZED' 'P3'
    }
    Invoke-Case 'A4V2A-15' 'A4-T10' 'incorrect candidate: authority and request agree, the signed approval is for another run' -NeedsOpenSsh {
        $w = New-World
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{ ExpectedRunId = $runId2 } @{ RunId = $runId2 })) 'STOP' 'CANDIDATE_MISMATCH' 'P4/V10'
    }
    Invoke-Case 'A4V2A-16' 'A4-T07' 'manifest hash mismatch (authority value; candidate bytes)' -NeedsOpenSsh {
        $w = New-World
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{ ExpectedManifestSha256 = (Get-Sha ($script:Ascii.GetBytes('x'))) })) 'STOP' 'HASH_MISMATCH' 'P4/V11'
        $w2 = New-World @{ ManifestBytes = (Get-ManifestBytes -Extra '-other') }
        Assert-Pre (Invoke-Pre $w2 (Get-PreflightPair $w2)) 'STOP' 'HASH_MISMATCH' 'P4/V11'
    }
    Invoke-Case 'A4V2A-17' 'A4-T08, A4-T09' 'database hash mismatch (proposed identity; authority and approval)' -NeedsOpenSsh {
        $w = New-World; $other = Get-Sha ($script:Ascii.GetBytes('TEST-ONLY other database'))
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{} @{ CandidateDatabaseSha256 = $other })) 'STOP' 'DATABASE_IDENTITY_MISMATCH' 'P3'
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{ ExpectedDatabaseSha256 = $other } @{ CandidateDatabaseSha256 = $other })) 'STOP' 'HASH_MISMATCH' 'P4/V11'
    }
    Invoke-Case 'A4V2A-18' 'A4-T15' 'high-water rollback from the protected (simulated) high-water (revised A4-V2B-1: epoch-aware high-water)' -NeedsOpenSsh {
        $w = New-World
        $p = Get-PreflightPair $w @{ HighWaterNoPriorRun = $false; HighWaterSequence = '2'; HighWaterSha256 = (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY r2'))); HighWaterTrustEpoch = '1'; HighWaterAuthorityRevision = '0'; HighWaterKeyStatesSha256 = 'none' }
        Assert-Pre (Invoke-Pre $w $p) 'STOP' 'ROLLBACK_DETECTED' 'P4/V13'
    }
    Invoke-Case 'A4V2A-19' 'A4-T13' 'valid but superseded approval' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001' }, @{ Id = 'a4-20261213-002'; Supersedes = 'a4-20261213-001' }); Reference = @{ CurrentId = 'a4-20261213-001' } }
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w)) 'STOP' 'APPROVAL_NOT_CURRENT' 'P4/V9'
    }
    Invoke-Case 'A4V2A-20' 'A4-T23' 'version-1 revoked signing key: no authenticated boundary, so refused (revised A4-V2B-1)' -NeedsOpenSsh {
        $w = New-World @{ Anchor = @(@{ Key = $script:K['Owner']; State = 'ACTIVE' }, @{ Key = $script:K['Backup']; State = 'REVOKED' }); Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Backup'] }) }
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w)) 'STOP' 'KEY_STATE_REFUSED' 'P4/V6'
    }
    Invoke-Case 'A4V2A-21' 'A4-T16' 'record chain gap' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001' }, @{ Id = 'a4-20261213-003'; Seq = 3; Supersedes = 'a4-20261213-001' }) }
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w)) 'STOP' 'CHAIN_INVALID' 'P4/V7'
    }
    Invoke-Case 'A4V2A-22' 'A4-T17' 'invalid canonical bytes (CRLF, signed over the deviant bytes)' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; MutateBytes = $crlf }) }
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w)) 'STOP' 'ENCODING_INVALID' 'P4/V4'
    }
    Invoke-Case 'A4V2A-23' 'A4-T28' 'missing ssh-keygen' -NeedsOpenSsh {
        $w = New-World; Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{} @{ SshKeygenPath = (Join-Path $w.Dir 'absent\ssh-keygen.exe') })) 'STOP' 'TOOL_UNAVAILABLE' 'P4/V1'
    }
    Invoke-Case 'A4V2A-24' 'A4-T29 (BOM regression)' 'preflight passes with a UTF-8 BOM console input encoding, which is restored' -NeedsOpenSsh {
        $w = New-World; $p = Get-PreflightPair $w
        $orig = [Console]::InputEncoding
        try { [Console]::InputEncoding = New-Object System.Text.UTF8Encoding($true) } catch { throw 'NOTRUN: the console input encoding cannot be set in this host' }
        try {
            if ([Console]::InputEncoding.GetPreamble().Length -ne 3) { throw 'NOTRUN: this host did not keep a BOM-bearing console input encoding' }
            Assert-Pre (Invoke-Pre $w $p) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P5'
            Assert-True ([Console]::InputEncoding.GetPreamble().Length -eq 3) 'the verifier did not restore the console input encoding'
        } finally { [Console]::InputEncoding = $orig }
    }
    Invoke-Case 'A4V2A-25' 'A4-T30, A4-T21' 'repeated preflight is consistent; a re-signed approval is caught' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Backup'] }) }
        $p = Get-PreflightPair $w
        $r1 = Invoke-Pre $w $p; $r2 = Invoke-Pre $w $p
        Assert-Pre $r1 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P5'; Assert-Pre $r2 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P5'
        Assert-True ((@($r1.Verification.Inventory) -join "`n") -ceq (@($r2.Verification.Inventory) -join "`n")) 'inventories differ'
        $p3 = Get-PreflightPair $w @{} @{ PriorInventory = [string[]]@($r1.Verification.Inventory) }
        Assert-Pre (Invoke-Pre $w $p3) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P5'
        Write-Signed $w.Present.Path $w.Present.Bytes $script:K['Backup'] 'northstar-a4-record@1'
        Assert-Pre (Invoke-Pre $w $p3) 'STOP' 'SUBSTITUTION_DETECTED' 'P4/V14'
    }
    Invoke-Case 'A4V2A-26' 'A4-T52, A4-T48' 'production preflight: NOT_AUTHORIZED, no bypass parameter, Assert always STOPs' -NeedsOpenSsh {
        $w = New-World; $p = Get-PreflightPair $w
        foreach ($n in @('Invoke-NsA4Preflight', 'Assert-NsA4Preflight')) {
            $names = (@((Get-Command $n).Parameters.Keys) | Sort-Object) -join ','
            Assert-True ($names -ceq 'Request') "$n exposes parameters other than Request: $names"
        }
        $r = Invoke-NsA4Preflight -Request $p.Request
        if ($r.MayProceed -or $r.Outcome -cne 'NOT_AUTHORIZED' -or $r.Code -cne 'PRODUCTION_AUTHORITY_UNAVAILABLE' -or $r.TestOnly) { throw "production preflight: $($r.Outcome)/$($r.Code)" }
        $threw = $false; try { [void](Assert-NsA4Preflight -Request $p.Request) } catch { $threw = ($_.Exception.Message -like 'STOP: A4 preflight PRODUCTION_AUTHORITY_UNAVAILABLE*') }
        Assert-True $threw 'Assert-NsA4Preflight did not STOP'
        Assert-True (@(Get-ChildItem -LiteralPath $w.Work -Force).Count -eq 0) 'the production preflight wrote to the work root'
    }
    Invoke-Case 'A4V2A-27' 'A4-T48' 'a test-only success cannot authorize an operation' -NeedsOpenSsh {
        $w = New-World; $r = Invoke-Pre $w (Get-PreflightPair $w)
        Assert-True ($r.Outcome -ceq 'VERIFIED_TEST_ONLY' -and -not $r.MayProceed) 'a test-only success allowed an operation'
        $src = [System.IO.File]::ReadAllText($preflightPath)
        Assert-True ($src.Contains("MayProceed = (`$Outcome -ceq 'VERIFIED')") -and -not $src.Contains('MayProceed = $true') -and ([regex]::Matches($src, 'MayProceed = \(')).Count -eq 1) 'MayProceed is set other than from a production VERIFIED outcome'
        Assert-True (-not $src.Contains("'VERIFIED' '")) 'a path constructs a VERIFIED preflight result'
    }
    Invoke-Case 'A4V2A-28' 'A4-T48 (side effects)' 'no operational side effect after a failed or a passed preflight (revised A4-V2B-1: epoch-aware high-water)' -NeedsOpenSsh {
        $w = New-World; $before = Get-Snapshot $w.Dir
        $fail = Invoke-Pre $w (Get-PreflightPair $w @{ HighWaterNoPriorRun = $false; HighWaterSequence = '9'; HighWaterSha256 = (Get-Sha ($script:Ascii.GetBytes('x'))); HighWaterTrustEpoch = '1'; HighWaterAuthorityRevision = '0'; HighWaterKeyStatesSha256 = 'none' })
        Assert-Pre $fail 'STOP' 'ROLLBACK_DETECTED' 'P4/V13'
        Assert-True ((Get-Snapshot $w.Dir) -ceq $before) 'a failed preflight changed a file or created state'
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w)) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P5'
        Assert-True ((Get-Snapshot $w.Dir) -ceq $before) 'a passed preflight changed a file or created state'
        [void](Invoke-NsA4Preflight -Request (Get-PreflightPair $w).Request)
        Assert-True ((Get-Snapshot $w.Dir) -ceq $before) 'the production preflight changed a file or created state'
    }
    Invoke-Case 'A4V2A-29' 'A4-T48, A4-T35 (static)' 'preflight module: no signing, no writes, no environment reads, no top-level execution' {
        $src = [System.IO.File]::ReadAllText($preflightPath)
        foreach ($bad in @("'sign'", '-Y sign', 'ssh-add', '$env:', 'GetEnvironmentVariable', 'WriteAllBytes', 'WriteAllText', 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'Remove-Item', 'Copy-Item', 'Move-Item', 'ProcessStartInfo', 'Start-Process', 'Get-Content', 'ReadAllBytes')) {
            Assert-True (-not $src.Contains($bad)) "the preflight module contains '$bad'"
        }
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($preflightPath, [ref]$null, [ref]$null)
        foreach ($st in $ast.EndBlock.Statements) {
            if ($st -is [System.Management.Automation.Language.FunctionDefinitionAst]) { continue }
            foreach ($c in $st.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true)) {
                Assert-True (@('Set-StrictMode', 'Import-Module', 'Join-Path', 'Export-ModuleMember') -contains $c.GetCommandName()) "top-level command '$($c.GetCommandName())'"
            }
        }
        $fn = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -ceq 'Resolve-NsA4ProductionAuthority' }, $true)
        $uses = @($fn.Body.FindAll({ param($n) $n -is [System.Management.Automation.Language.VariableExpressionAst] -and $n.VariablePath.UserPath -ceq 'Request' }, $true) | Where-Object { $_.Parent -isnot [System.Management.Automation.Language.ParameterAst] })
        Assert-True ($uses.Count -eq 0) 'the production resolver reads the request'
    }
    Invoke-Case 'A4V2A-30' 'A4-R16 (production resolver)' 'the production resolver manufactures no trust from request, settings or environment' {
        $req = New-NsA4PreflightRequest -RunId $script:C.RunId -A1Reference $script:C.A1 -CandidateDatabaseSha256 $script:C.DbSha
        $prev = [System.Environment]::GetEnvironmentVariable('NORTHSTAR_A4_AUTHORITY')
        [System.Environment]::SetEnvironmentVariable('NORTHSTAR_A4_AUTHORITY', 'TEST-ONLY attempted override')
        try { $a = Resolve-NsA4ProductionAuthority -Request $req } finally { [System.Environment]::SetEnvironmentVariable('NORTHSTAR_A4_AUTHORITY', $prev) }
        Assert-True ($a.Status -ceq 'UNAVAILABLE' -and $a.Class -ceq 'INDEPENDENTLY-AUTHENTICATED') "production resolver: $($a.Class)/$($a.Status)"
        foreach ($f in @('ReferenceSequence', 'ReferenceSha256', 'CurrentApprovalId', 'ExpectedRunId', 'ExpectedDatabaseSha256', 'SignerLines', 'HighWaterSequence')) {
            Assert-True ($null -eq $a.$f) "the production resolver returned a value for $f"
        }
        $r = Invoke-NsA4Preflight -Request $req
        Assert-True ($r.Outcome -ceq 'NOT_AUTHORIZED' -and -not $r.MayProceed) 'production preflight did not refuse'
    }

    # ============ A4-V2B-1: epoch-aware key revocation and recovery (P4-1) ============
    $o1 = 'a4-20261213-001'; $o2 = 'a4-20261213-002'; $oT = 'a4e-20261213-003'; $o4 = 'a4-20261213-004'
    Invoke-Case 'A4V2B-ER-01' 'A4-T01 (format 2)' 'active key signs a valid current approval (key-states format 2)' -NeedsOpenSsh {
        $w = New-World (Get-V2Spec); $r = Invoke-World $w
        Assert-Result $r 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        Assert-True ($r.TrustStateVersion -eq 2 -and $r.TrustEpoch -eq 1 -and $r.AuthorityRevision -eq 1) 'format-2 epoch and revision are not reported'
        Assert-Audit $r 'record-1 ' 'key-ACTIVE crypto-VALID audit-AUDITABLE current-YES'
    }
    Invoke-Case 'A4V2B-ER-02' 'A4-T24, A4-T59' 'a retired key''s earlier approval stays auditable history' -NeedsOpenSsh {
        $spec = Get-V2Spec 'RETIRED 1'; $spec.Records = @(@{ Id = $o1; Key = $script:K['Owner'] }, @{ Id = $o2; Key = $script:K['Backup']; Supersedes = $o1 }); $spec.Reference = @{ Key = $script:K['Backup'] }
        $r = Invoke-World (New-World $spec); Assert-Result $r 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        Assert-Audit $r 'record-1 ' 'key-RETIRED crypto-VALID audit-AUDITABLE current-NO'; Assert-Audit $r 'record-2 ' 'current-YES'
    }
    Invoke-Case 'A4V2B-ER-03' 'A4-T24' 'a retired key cannot sign a new approval' -NeedsOpenSsh {
        $spec = Get-V2Spec 'RETIRED 1'; $spec.Records = @(@{ Id = $o1; Key = $script:K['Owner'] }, @{ Id = $o2; Key = $script:K['Owner']; Supersedes = $o1 }); $spec.Reference = @{ Key = $script:K['Backup'] }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'KEY_STATE_REFUSED' 'V6'
    }
    Invoke-Case 'A4V2B-ER-04' 'A4-T23, A4-T59' 'a prospectively revoked key''s earlier history stays auditable' -NeedsOpenSsh {
        $spec = Get-V2Spec 'REVOKED 2'; $spec.Records = @(@{ Id = $o1; Key = $script:K['Owner'] }, @{ Id = $o2; Key = $script:K['Backup']; Supersedes = $o1 }); $spec.Reference = @{ Key = $script:K['Backup'] }
        $r = Invoke-World (New-World $spec); Assert-Result $r 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        Assert-Audit $r 'record-1 ' 'key-REVOKED crypto-VALID audit-AUDITABLE current-NO'
    }
    Invoke-Case 'A4V2B-ER-05' 'A4-T23' 'a revoked key cannot authorize at or after its boundary, nor keep an earlier approval current' -NeedsOpenSsh {
        $spec = Get-V2Spec 'REVOKED 2'; $spec.Records = @(@{ Id = $o1; Key = $script:K['Owner'] }, @{ Id = $o2; Key = $script:K['Owner']; Supersedes = $o1 }); $spec.Reference = @{ Key = $script:K['Backup'] }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'KEY_STATE_REFUSED' 'V6'
        $spec = Get-V2Spec 'REVOKED 1'; $spec.Reference = @{ Key = $script:K['Backup'] }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'KEY_STATE_REFUSED' 'V6'
        $spec = Get-V2Spec 'REVOKED 2'; $spec.Reference = @{ Key = $script:K['Backup'] }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V8'
    }
    Invoke-Case 'A4V2B-ER-06' 'A4-T60' 'compromised authority in the current epoch is quarantined' -NeedsOpenSsh {
        foreach ($state in @('COMPROMISED 2', 'COMPROMISED none')) {
            $spec = Get-V2Spec $state; $spec.Records = @(@{ Id = $o1; Key = $script:K['Owner'] }, @{ Id = $o2; Key = $script:K['Backup']; Supersedes = $o1 }); $spec.Reference = @{ Key = $script:K['Backup'] }
            $r = Invoke-World (New-World $spec); Assert-Result $r 'REFUSED' 'AUTHORITY_QUARANTINED' 'V8'
        }
        Assert-Audit $r 'record-1 ' 'key-COMPROMISED crypto-VALID audit-QUARANTINED'
    }
    Invoke-Case 'A4V2B-ER-07' 'A4-T26, A4-T41, A4-T61' 'recovery through an independently authenticated new epoch (TEST-ONLY), for every cause' -NeedsOpenSsh {
        $w = New-World (Get-RecoverySpec); $r = Invoke-World $w
        Assert-Result $r 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        Assert-True ($r.TrustEpoch -eq 2 -and $r.AuthorityRevision -eq 2) 'the recovery epoch is not reported'
        Assert-Audit $r 'record-1 ' 'audit-AUDITABLE current-NO'; Assert-Audit $r 'record-2 ' 'audit-QUARANTINED current-NO'
        Assert-Audit $r 'record-3 ' 'EPOCH-TRANSITION epoch-2 key-ACTIVE crypto-VALID audit-AUDITABLE'; Assert-Audit $r 'record-4 ' 'current-YES'
        foreach ($cause in @('LOSS', 'REVOCATION', 'ROTATION')) { Assert-Result (Invoke-World (New-World (Get-RecoverySpec $cause))) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE' }
        $pre = Invoke-Pre $w (Get-PreflightPair $w)
        Assert-Pre $pre 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P5'
    }
    Invoke-Case 'A4V2B-ER-08' 'A4-T62' 'a self-authorized new epoch is rejected' -NeedsOpenSsh {
        # (a) A deployment process declares epoch 2; the authority still attests epoch 1.
        $before = New-World (Get-V2Spec); $w = New-World (Get-RecoverySpec)
        foreach ($f in @('ExpectedAllowedSignersSha256', 'ExpectedKeyStatesSha256', 'ExpectedSignerLines', 'ExpectedKeyStateLines', 'ExpectedTrustEpoch', 'ExpectedAuthorityRevision')) { $w.TrustAnchor.$f = $before.TrustAnchor.$f }
        Assert-Result (Invoke-World $w) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
        # (b) The authenticated key states open epoch 2 with another record than the one presented.
        $spec = Get-RecoverySpec; $spec.TrustState.Epochs[1].OpenedBy = Get-Sha ($script:Ascii.GetBytes('TEST-ONLY self-declared transition'))
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'EPOCH_TRANSITION_UNAUTHORIZED' 'V7'
        # (c) Version-1 key states, but the chain carries an EPOCH-TRANSITION signed by a listed key.
        $w = New-World @{ Records = @(@{ Id = $o1 }, @{ Type = 'EPOCH'; Id = 'a4e-20261213-002'; Key = $script:K['Owner']; TrustEpoch = 2; PreviousEpoch = 1; Cause = 'ROTATION'; Revision = 2 }); Reference = @{ CurrentId = $o1 } }
        Assert-Result (Invoke-World $w) 'REFUSED' 'EPOCH_TRANSITION_UNAUTHORIZED' 'V7'
        # (d) The trusted epoch claimed by the authority differs from the key states.
        $spec = Get-RecoverySpec; $spec.AnchorEpoch = '3'
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
        # (e) The compromised epoch-1 key signs the transition (unsupported transition without independent recovery).
        $spec = Get-RecoverySpec; $spec.Records[2].Key = $script:K['Owner']
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'KEY_EPOCH_MISMATCH' 'V6'
        # (f) Unauthorized signer replacement: the transition is signed by a key outside the anchor.
        $spec = Get-RecoverySpec; $spec.Records[2].Key = $script:K['Untrusted']
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'SIGNATURE_INVALID' 'V5'
        # (g) An invalid transition signature.
        $spec = Get-RecoverySpec; $spec.Records[2].PostSignSig = { param($x) $c = [byte[]]$x.Clone(); $i = 60; while ($c[$i] -eq 10) { $i++ }; $c[$i] = $(if ($c[$i] -eq [byte][char]'A') { [byte][char]'B' } else { [byte][char]'A' }); ,$c }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'SIGNATURE_INVALID' 'V5'
    }
    Invoke-Case 'A4V2B-ER-09' 'A4-T15, A4-T16, A4-T63' 'an epoch sequence reset or rollback is rejected' -NeedsOpenSsh {
        $spec = Get-RecoverySpec; $spec.TrustState.Epochs[1].First = 1
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
        $spec = Get-RecoverySpec; $spec.TrustState.Epochs[1].Rev = 1
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
        $old = New-World (Get-V2Spec)
        $old.HighWater = New-NsA4HighWater -ReferenceSequence '1' -ReferenceSha256 $old.RefSha -TrustEpoch '2' -AuthorityRevision '2'
        Assert-Result (Invoke-World $old) 'REFUSED' 'ROLLBACK_DETECTED' 'V13'
        $spec = Get-RecoverySpec; $spec.Reference.Seq = 1; $w = New-World $spec
        $w.HighWater = New-NsA4HighWater -ReferenceSequence '2' -ReferenceSha256 (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY r2'))) -TrustEpoch '1' -AuthorityRevision '1'
        Assert-Result (Invoke-World $w) 'REFUSED' 'ROLLBACK_DETECTED' 'V13'
        # Isolated: a lower epoch with a higher authority revision (only the epoch comparison catches it).
        $spec = Get-V2Spec; $spec.TrustState.Revision = 5; $hi = New-World $spec
        $hi.HighWater = New-NsA4HighWater -ReferenceSequence '1' -ReferenceSha256 $hi.RefSha -TrustEpoch '2' -AuthorityRevision '3'
        $r = Invoke-World $hi; Assert-Result $r 'REFUSED' 'ROLLBACK_DETECTED' 'V13'
        Assert-True ($r.Detail.Contains('epoch')) "the rollback was not detected by the epoch comparison: $($r.Detail)"
        # Isolated: the same epoch with a lower authority revision.
        $same = New-World (Get-V2Spec)
        $same.HighWater = New-NsA4HighWater -ReferenceSequence '1' -ReferenceSha256 $same.RefSha -TrustEpoch '1' -AuthorityRevision '2'
        $r = Invoke-World $same; Assert-Result $r 'REFUSED' 'ROLLBACK_DETECTED' 'V13'
        Assert-True ($r.Detail.Contains('revision')) "the rollback was not detected by the revision comparison: $($r.Detail)"
    }
    Invoke-Case 'A4V2B-ER-10' 'A4-T15, A4-T63' 'high-water continuity survives recovery' -NeedsOpenSsh {
        $w = New-World (Get-RecoverySpec); $other = Get-Sha ($script:Ascii.GetBytes('TEST-ONLY r1'))
        $w.HighWater = New-NsA4HighWater -ReferenceSequence '1' -ReferenceSha256 $other -TrustEpoch '1' -AuthorityRevision '1'
        Assert-Result (Invoke-World $w) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        $w.HighWater = New-NsA4HighWater -ReferenceSequence '2' -ReferenceSha256 $w.RefSha -TrustEpoch '2' -AuthorityRevision '2' -KeyStatesSha256 $w.StatesSha
        Assert-Result (Invoke-World $w) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        $w.HighWater = New-NsA4HighWater -ReferenceSequence '2' -ReferenceSha256 $w.RefSha -TrustEpoch '2' -AuthorityRevision '2' -KeyStatesSha256 $other
        Assert-Result (Invoke-World $w) 'REFUSED' 'ROLLBACK_DETECTED' 'V13'
        $w.HighWater = New-NsA4HighWater -ReferenceSequence '2' -ReferenceSha256 $w.RefSha -TrustEpoch '2' -AuthorityRevision '3'
        Assert-Result (Invoke-World $w) 'REFUSED' 'ROLLBACK_DETECTED' 'V13'
        $w.HighWater = New-NsA4HighWater -ReferenceSequence '1' -ReferenceSha256 $other
        Assert-Result (Invoke-World $w) 'REFUSED' 'INPUT_INVALID' 'V13'
        $p = Get-PreflightPair $w @{ HighWaterNoPriorRun = $false; HighWaterSequence = '2'; HighWaterSha256 = $w.RefSha; HighWaterTrustEpoch = '2'; HighWaterAuthorityRevision = '2'; HighWaterKeyStatesSha256 = $w.StatesSha }
        Assert-Pre (Invoke-Pre $w $p) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P5'
        $p = Get-PreflightPair $w @{ HighWaterNoPriorRun = $false; HighWaterSequence = '2'; HighWaterSha256 = $w.RefSha; HighWaterTrustEpoch = '3'; HighWaterAuthorityRevision = '3'; HighWaterKeyStatesSha256 = 'none' }
        Assert-Pre (Invoke-Pre $w $p) 'STOP' 'ROLLBACK_DETECTED' 'P4/V13'
    }
    Invoke-Case 'A4V2B-ER-11' 'A4-T13, A4-T64' 'an old valid signed approval cannot become current after supersession or an epoch change' -NeedsOpenSsh {
        $spec = Get-RecoverySpec; $spec.Reference.CurrentId = $o1
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V8'
        Assert-Result (Invoke-World (New-World (Get-RotationSpec))) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V8'
        $spec = Get-RotationSpec; $spec.Records += @{ Id = 'a4-20261213-003'; Key = $script:K['R1']; Supersedes = $o1 }; $spec.Reference = @{ Key = $script:K['R1'] }
        Assert-Result (Invoke-World (New-World $spec)) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        $spec = Get-V2Spec; $spec.Records = @(@{ Id = $o1 }, @{ Id = $o2; Supersedes = $o1 }); $spec.Reference = @{ CurrentId = $o1 }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V9'
    }
    Invoke-Case 'A4V2B-N01' 'A4-T57' 'an unknown key state is refused' -NeedsOpenSsh {
        $spec = Get-V2Spec; $spec.StateLineMutate = { param($l) $l[5] = $l[5].Replace(' ACTIVE', ' SUSPENDED') }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V2B-N02' 'A4-T57' 'an ambiguous boundary is refused (missing, leading zero, before its epoch)' -NeedsOpenSsh {
        Assert-Result (Invoke-World (New-World (Get-V2Spec 'REVOKED'))) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
        Assert-Result (Invoke-World (New-World (Get-V2Spec 'RETIRED 01'))) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
        $spec = Get-RecoverySpec; $spec.TrustState.Keys[3].State = 'REVOKED 2'
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V2B-N03' 'A4-T57, A4-T63' 'malformed epoch identities are refused (gap, duplicate, current mismatch, unknown version)' -NeedsOpenSsh {
        $spec = Get-RecoverySpec; $spec.TrustState.Epochs[1].E = 3
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
        $spec = Get-RecoverySpec; $spec.StateLineMutate = { param($l) $l.Insert(4, $l[4]) }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
        $spec = Get-RecoverySpec; $spec.TrustState.Current = 1; $spec.AnchorEpoch = '1'
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
        $spec = Get-V2Spec; $spec.StateLineMutate = { param($l) $l[0] = 'northstar-a4-key-states 3' }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V2B-N04' 'A4-R16, A4-T62' 'untrusted recovery evidence is refused at the preflight' -NeedsOpenSsh {
        $w = New-World (Get-RecoverySpec)
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{ EpochTransitionEvidence = 'none' })) 'STOP' 'AUTHORITY_INVALID' 'P2'
        $p = Get-PreflightPair $w; $p.Authority = New-NsA4UnauthenticatedAuthority -Values $p.Values
        Assert-Pre (Invoke-Pre $w $p) 'STOP' 'AUTHORITY_UNAUTHENTICATED' 'P2'
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{ TrustEpoch = '1'; EpochTransitionEvidence = 'none' })) 'STOP' 'TRUST_ANCHOR_INVALID' 'P4/V2'
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w @{ HighWaterNoPriorRun = $false; HighWaterSequence = '1'; HighWaterSha256 = (Get-Sha ($script:Ascii.GetBytes('x'))) })) 'STOP' 'AUTHORITY_INVALID' 'P2'
    }
    Invoke-Case 'A4V2B-N05' 'A4-T62' 'a record in a new epoch signed by an earlier epoch''s key is refused' -NeedsOpenSsh {
        $spec = Get-RotationSpec 'ACTIVE'; $spec.Records += @{ Id = 'a4-20261213-003'; Key = $script:K['Owner']; Supersedes = $o1 }; $spec.Reference = @{ Key = $script:K['R1'] }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'KEY_EPOCH_MISMATCH' 'V6'
    }
    Invoke-Case 'A4V2B-N06' 'A4-T23 (rule 6)' 'a timestamp cannot move a revocation boundary' -NeedsOpenSsh {
        $spec = Get-V2Spec 'REVOKED 2'
        $spec.Records = @(@{ Id = $o1; Key = $script:K['Owner'] }, @{ Id = $o2; Key = $script:K['Owner']; Supersedes = $o1; LineMutate = { param($l) Set-Line $l 'approved-utc' '2025-01-01T00:00:00Z' } })
        $spec.Reference = @{ Key = $script:K['Backup'] }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'KEY_STATE_REFUSED' 'V6'
    }
    Invoke-Case 'A4V2B-N07' 'A4-T62' 'an EPOCH-TRANSITION disagreeing with the authenticated epoch is refused' -NeedsOpenSsh {
        $spec = Get-RecoverySpec; $spec.Records[2].Cause = 'ROTATION'
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'EPOCH_TRANSITION_INVALID' 'V7'
        $spec = Get-RecoverySpec; $spec.Records[2].Revision = 3
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'EPOCH_TRANSITION_INVALID' 'V7'
    }
    Invoke-Case 'A4V2B-N08' 'A4-T62' 'a new epoch without its EPOCH-TRANSITION record is refused' -NeedsOpenSsh {
        $spec = Get-RecoverySpec; $spec.Records[2] = @{ Id = 'a4-20261213-003'; Key = $script:K['R1']; Supersedes = $o2 }; $spec.Records[3].Supersedes = 'a4-20261213-003'
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'EPOCH_TRANSITION_INVALID' 'V7'
        $spec = Get-RecoverySpec; $spec.Records = @($spec.Records[0], $spec.Records[1]); $spec.Reference = @{ Key = $script:K['R1']; CurrentId = $o1 }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'EPOCH_TRANSITION_INVALID' 'V7'
    }
    Invoke-Case 'A4V2B-N09' 'A4-T24' 'a reference signed outside the current epoch, or by a retired key, is refused' -NeedsOpenSsh {
        $spec = Get-RotationSpec 'ACTIVE'; $spec.Records += @{ Id = 'a4-20261213-003'; Key = $script:K['R1']; Supersedes = $o1 }; $spec.Reference = @{ Key = $script:K['Owner'] }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'KEY_EPOCH_MISMATCH' 'V6'
        $spec = Get-V2Spec 'RETIRED 1'; $spec.Reference = @{ Key = $script:K['Owner'] }
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'KEY_STATE_REFUSED' 'V6'
    }
    Invoke-Case 'A4V2B-N10' 'A4-T19' 'record format versions are never reinterpreted' -NeedsOpenSsh {
        $spec = Get-V2Spec; $spec.Records = @(@{ Id = $o1; FormatVersion = '2' })
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'SCHEMA_INVALID' 'V4'
        $spec = Get-RecoverySpec; $spec.Records[2].FormatVersion = '1'
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'SCHEMA_INVALID' 'V4'
    }
    Invoke-Case 'A4V2B-N11' 'A4-T20' 'an EPOCH-TRANSITION presented as the approval is refused' -NeedsOpenSsh {
        $spec = Get-RecoverySpec; $spec.Present = $oT
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'APPROVAL_NOT_CURRENT' 'V8'
    }
    Invoke-Case 'A4V2B-N12' 'A4-T60' 'a quarantined approval cannot be named current, even after recovery' -NeedsOpenSsh {
        $spec = Get-RecoverySpec; $spec.Reference.CurrentId = $o2
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'AUTHORITY_QUARANTINED' 'V8'
    }
    Invoke-Case 'A4V2B-N13' 'A4-T61' 'LOSS with a key still ACTIVE in the previous epoch is refused' -NeedsOpenSsh {
        $spec = Get-RecoverySpec 'LOSS'; $spec.TrustState.Keys[0].State = 'ACTIVE'
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V2B-N14' 'A4-T52' 'production policy: an epoch-aware security-key world stays NOT_AUTHORIZED (mock verifier)' {
        $sk1 = $script:K['SkA']; $sk2 = $script:K['SkC']
        $spec = @{ Policy = 'Production'
            TrustState = @{ Revision = 2; Epochs = @(@{ E = 1; First = 1; Cause = 'GENESIS'; Rev = 1 }, @{ E = 2; First = 2; Cause = 'COMPROMISE'; Rev = 2 })
                Keys = @(@{ Key = $sk1; E = 1; State = 'COMPROMISED none' }, @{ Key = $sk2; E = 2; State = 'ACTIVE' }) }
            Records = @(@{ Id = $o1; Key = $sk1 }, @{ Type = 'EPOCH'; Id = 'a4e-20261213-002'; Key = $sk2; TrustEpoch = 2; PreviousEpoch = 1; Cause = 'COMPROMISE'; Revision = 2 },
                        @{ Id = 'a4-20261213-003'; Key = $sk2; Supersedes = $o1 })
            Reference = @{ Key = $sk2 } }
        Assert-Result (Invoke-World (New-World $spec) @{ ProcessRunner = $script:MockGood }) 'NOT_AUTHORIZED' 'AUTHORITY_NOT_ESTABLISHED' 'GATE'
    }
    Invoke-Case 'A4V2B-N15' 'A4-T52' 'production preflight of a recovered epoch stays NOT_AUTHORIZED' -NeedsOpenSsh {
        $w = New-World (Get-RecoverySpec); $r = Invoke-NsA4Preflight -Request (Get-PreflightPair $w).Request
        Assert-True ($r.Outcome -ceq 'NOT_AUTHORIZED' -and $r.Code -ceq 'PRODUCTION_AUTHORITY_UNAVAILABLE' -and -not $r.MayProceed) "production preflight: $($r.Outcome)/$($r.Code)"
    }
    Invoke-Case 'A4V2B-N16' 'A4-T60' 'COMPROMISE cited without a compromised key in the previous epoch is refused' -NeedsOpenSsh {
        $spec = Get-RecoverySpec; $spec.TrustState.Keys[0].State = 'RETIRED 2'; $spec.TrustState.Keys[1].State = 'RETIRED 2'
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V2B-N17' 'A4-T62' 'version-1 key states cannot claim a later epoch' -NeedsOpenSsh {
        Assert-Result (Invoke-World (New-World @{ AnchorEpoch = '2' })) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V2B-N18' 'A4-T57' 'a key placed in an unknown epoch is refused' -NeedsOpenSsh {
        $spec = Get-RecoverySpec; $spec.TrustState.Keys[3].E = 5
        Assert-Result (Invoke-World (New-World $spec)) 'REFUSED' 'TRUST_ANCHOR_INVALID' 'V2'
    }
    Invoke-Case 'A4V2B-N19' 'A4-T30' 'repeated verification of a recovered epoch is consistent' -NeedsOpenSsh {
        $w = New-World (Get-RecoverySpec); $r1 = Invoke-World $w; $r2 = Invoke-World $w
        Assert-Result $r1 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'; Assert-Result $r2 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
        Assert-True ((@($r1.Inventory) -join "`n") -ceq (@($r2.Inventory) -join "`n") -and (@($r1.RecordAudit) -join "`n") -ceq (@($r2.RecordAudit) -join "`n")) 'repeated results differ'
        Assert-Result (Invoke-World $w @{ PriorInventory = [string[]]$r1.Inventory }) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'GATE'
    }

    # ============ A4-V2B-2: fail-closed runbook integration (composed runbook blocks, fresh PS 5.1 process) ============
    $mpBody = { param($fx) Get-ProcedureBody 'od7-mp' @{ AcceptedCandidatePath = $fx.Capture } }
    Invoke-Case 'A4V2B2-RB-01' 'A4-T65' 'MP with no production authority STOPs at run start, before the run folder and any Docker call' -NeedsOpenSsh {
        $fx = New-RbFixture; $r = Invoke-RbScript $fx 'mp' (& $mpBody $fx)
        Assert-RbPreRunStop $r 'STOP: A4 preflight PRODUCTION_AUTHORITY_UNAVAILABLE at P2'
        Assert-True (-not (Test-Path -LiteralPath $fx.Manifest)) 'MP5 placed a manifest after the A4 STOP'
    }
    Invoke-Case 'A4V2B2-RB-02' 'A4-T65' 'drill 0 and MR STOP at run start while the production authority is unavailable' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest
        $r = Invoke-RbScript $fx 'drill0' (Get-ProcedureBody 'od7-drill0' @{ A5BackupId = 'backup-20261213t000000z-0000abcd'; Drill0Id = 'drill-0-20261213t000000z-0000abcd' })
        Assert-RbPreRunStop $r 'PRODUCTION_AUTHORITY_UNAVAILABLE'
        Assert-True (@(Get-ChildItem -LiteralPath (Join-Path $fx.Root 'backup') -Force).Count -eq 0) 'drill 0 created a folder after the A4 STOP'
        $mr = Get-ProcedureBody 'od7-mr' @{ ManifestRecoveryAuthorization = 'TEST-ONLY-A6-0001'; A4RecordConfirmation = 'TEST-ONLY-CONFIRMATION'
            ManifestFailureRunId = 'northstar-od7-sl-20261213t000001z-0000abcd'; OriginalPlacementRunId = 'northstar-od7-mp-20261213t000001z-0000abcd'; AcceptedCandidatePath = $fx.Capture }
        $r = Invoke-RbScript $fx 'mr' $mr
        Assert-RbPreRunStop $r 'PRODUCTION_AUTHORITY_UNAVAILABLE'
        Assert-True (-not [System.IO.Directory]::Exists($r.RunDir)) 'MR reached MR2 after the A4 STOP'
    }
    Invoke-Case 'A4V2B2-RB-03' 'A4-T67' 'a test-only verification result never permits an operation' -NeedsOpenSsh {
        $fx = New-RbFixture; $r = Invoke-RbScript $fx 'mp' (& $mpBody $fx) -Double 'testonly-raw'
        Assert-RbPreRunStop $r 'did not return a production VERIFIED result'
        Assert-True ($r.Gate.Count -eq 1) 'the gate did not consult the preflight exactly once'
        Assert-True (-not (Test-Path -LiteralPath $fx.Manifest)) 'a manifest was placed on a test-only result'
    }
    Invoke-Case 'A4V2B2-RB-04' 'A4-T67' 'no execution after a NOT_AUTHORIZED result, even if it is returned rather than thrown' -NeedsOpenSsh {
        $fx = New-RbFixture; $r = Invoke-RbScript $fx 'mp' (& $mpBody $fx) -Double 'not-authorized'
        Assert-RbPreRunStop $r 'did not return a production VERIFIED result'
        Assert-True (-not (Test-Path -LiteralPath $fx.Manifest)) 'a manifest was placed after NOT_AUTHORIZED'
        # Each condition alone: one field of an otherwise production-shaped VERIFIED result is wrong.
        foreach ($mode in @('refused-outcome', 'refused-mayproceed', 'refused-testonly', 'refused-verification', 'refused-authorized')) {
            Assert-RbPreRunStop (Invoke-RbScript (New-RbFixture -PlaceManifest) 'sl' (Get-RbSlBody) -Double $mode) 'did not return a production VERIFIED result'
        }
    }
    Invoke-Case 'A4V2B2-RB-05' 'A4-T12, A4-T32' 'missing approved manifest: a manifest failure (route 18), recorded in its run for MR2, before the preflight is asked' -NeedsOpenSsh {
        $fx = New-RbFixture; $r = Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future'
        Assert-RbStop $r 'is missing'
        Assert-True ((Get-RbFileText $r 'failure-1.txt').Contains('step h0-a4')) 'the route 18 failure was not recorded at h0-a4'
        Assert-True ($r.Gate.Count -eq 0) 'the preflight was asked without a candidate'
        Assert-True ($null -eq (Get-RbFileText $r 'fs1-futures-before.txt')) 'the run continued past H-0 after the manifest failure'
    }
    Invoke-Case 'A4V2B2-RB-06' 'A4-T07' 'incorrect manifest hash, even with the settings made to match it' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest
        $bad = $script:Ascii.GetBytes([System.IO.File]::ReadAllText($fx.Capture).Replace('TEST-ONLY"', 'TEST-ONLX"'))
        (Get-Item -LiteralPath $fx.Manifest).IsReadOnly = $false; [System.IO.File]::WriteAllBytes($fx.Manifest, $bad); (Get-Item -LiteralPath $fx.Manifest).IsReadOnly = $true
        $r = Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future' -Over @{ A4ManifestSha256 = (Get-Sha $bad).ToUpperInvariant() }
        Assert-RbPreRunStop $r 'HASH_MISMATCH'
    }
    Invoke-Case 'A4V2B2-RB-07' 'A4-T08, A4-T09' 'incorrect database hash: a settings mismatch is a recorded manifest failure; the authority must match' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest
        $r = Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future' -Over @{ A4DatabaseSha256 = ('A' * 64) }
        Assert-RbStop $r 'the approved manifest and A4 disagree on the database SHA-256'
        Assert-True ($r.Gate.Count -eq 0) 'the preflight was asked for a manifest that fails its file checks'
        $other = Get-Sha ($script:Ascii.GetBytes('TEST-ONLY other database'))
        $fx2 = New-RbFixture -PlaceManifest -Auth @{ ExpectedDatabaseSha256 = $other }
        $r = Invoke-RbScript $fx2 'sl' (Get-RbSlBody) -Double 'future'
        Assert-RbPreRunStop $r 'DATABASE_IDENTITY_MISMATCH'
    }
    Invoke-Case 'A4V2B2-RB-08' 'A4-T10, A4-T22' 'substituted candidate capture with matching settings is refused' -NeedsOpenSsh {
        $fx = New-RbFixture
        $alt = Join-Path $fx.Root 'evidence\northstar-od7-s1-20261213t000099z-0000ffff'
        [void][System.IO.Directory]::CreateDirectory((Join-Path $alt 's1-capture')); [System.IO.File]::WriteAllBytes((Join-Path $alt 'run-complete.txt'), $script:Ascii.GetBytes("run complete`n"))
        $altCapture = Join-Path $alt 's1-capture\candidate-manifest.json'
        $bytes = Get-ManifestBytes -Extra '-substituted'; [System.IO.File]::WriteAllBytes($altCapture, $bytes); (Get-Item -LiteralPath $altCapture).IsReadOnly = $true
        $r = Invoke-RbScript $fx 'mp' (Get-ProcedureBody 'od7-mp' @{ AcceptedCandidatePath = $altCapture }) -Double 'future' -Over @{ A4ManifestSha256 = (Get-Sha $bytes).ToUpperInvariant() }
        Assert-RbPreRunStop $r 'HASH_MISMATCH'
        Assert-True (-not (Test-Path -LiteralPath $fx.Manifest)) 'the substituted candidate was placed'
    }
    Invoke-Case 'A4V2B2-RB-09' 'A4-T53, A4-T15' 'stale signed reference in the runtime copy is refused' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest -Spec @{ Reference = @{ Seq = 2 } }
        $old = New-WorldIn $fx.ManifestDir @{}
        Copy-Item -LiteralPath $old.RefPath -Destination $fx.World.RefPath -Force; Copy-Item -LiteralPath "$($old.RefPath).sig" -Destination "$($fx.World.RefPath).sig" -Force
        Assert-RbPreRunStop (Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future') 'REFERENCE_MISMATCH'
    }
    Invoke-Case 'A4V2B2-RB-10' 'A4-T23' 'revoked signing key: the A4 operation STOPs' -NeedsOpenSsh {
        $spec = Get-V2Spec 'REVOKED 1'; $spec.Reference = @{ Key = $script:K['Backup'] }
        Assert-RbPreRunStop (Invoke-RbScript (New-RbFixture -PlaceManifest -Spec $spec) 'sl' (Get-RbSlBody) -Double 'future') 'KEY_STATE_REFUSED'
    }
    Invoke-Case 'A4V2B2-RB-11' 'A4-T60' 'compromised authority: the A4 operation STOPs' -NeedsOpenSsh {
        $spec = Get-V2Spec 'COMPROMISED none'; $spec.Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Owner'] }, @{ Id = 'a4-20261213-002'; Key = $script:K['Backup']; Supersedes = 'a4-20261213-001' }); $spec.Reference = @{ Key = $script:K['Backup'] }
        Assert-RbPreRunStop (Invoke-RbScript (New-RbFixture -PlaceManifest -Spec $spec) 'sl' (Get-RbSlBody) -Double 'future') 'AUTHORITY_QUARANTINED'
    }
    Invoke-Case 'A4V2B2-RB-12' 'A4-T62' 'invalid epoch transition: the A4 operation STOPs' -NeedsOpenSsh {
        $spec = Get-RecoverySpec; $spec.TrustState.Epochs[1].OpenedBy = Get-Sha ($script:Ascii.GetBytes('TEST-ONLY self-declared transition'))
        Assert-RbPreRunStop (Invoke-RbScript (New-RbFixture -PlaceManifest -Spec $spec) 'sl' (Get-RbSlBody) -Double 'future') 'EPOCH_TRANSITION_UNAUTHORIZED'
    }
    Invoke-Case 'A4V2B2-RB-13' 'A4-T63' 'cross-epoch rollback: the A4 operation STOPs' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest -Spec (Get-RecoverySpec)
        $fx.Authority.HighWaterNoPriorRun = $false; $fx.Authority.HighWaterSequence = '2'; $fx.Authority.HighWaterSha256 = $fx.World.RefSha
        $fx.Authority.HighWaterTrustEpoch = '3'; $fx.Authority.HighWaterAuthorityRevision = '3'; $fx.Authority.HighWaterKeyStatesSha256 = 'none'
        Assert-RbPreRunStop (Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future') 'ROLLBACK_DETECTED'
    }
    Invoke-Case 'A4V2B2-RB-14' 'A4-T03' 'wrong owner approval: an untrusted signer, or a different approval named in the settings' -NeedsOpenSsh {
        Assert-RbPreRunStop (Invoke-RbScript (New-RbFixture -PlaceManifest -Spec @{ Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Untrusted'] }) }) 'sl' (Get-RbSlBody) -Double 'future') 'SIGNATURE_INVALID'
        Assert-RbPreRunStop (Invoke-RbScript (New-RbFixture -PlaceManifest) 'sl' (Get-RbSlBody) -Double 'future' -Over @{ A4Reference = 'a4-20261213-999' }) 'disagrees with the settings cross-check values'
    }
    Invoke-Case 'A4V2B2-RB-15' 'A4-T67' 'incorrect provenance (test-only authority class on a VERIFIED-shaped result) is refused' -NeedsOpenSsh {
        Assert-RbPreRunStop (Invoke-RbScript (New-RbFixture -PlaceManifest) 'sl' (Get-RbSlBody) -Double 'wrong-provenance') 'did not return a production VERIFIED result'
    }
    Invoke-Case 'A4V2B2-RB-16' 'A4-T63' 'missing epoch-aware high-water: the A4 operation STOPs' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest -Auth @{ HighWaterNoPriorRun = $false; HighWaterSequence = '1'; HighWaterSha256 = (Get-Sha ($script:Ascii.GetBytes('x'))) }
        Assert-RbPreRunStop (Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future') 'AUTHORITY_INVALID'
    }
    Invoke-Case 'A4V2B2-RB-17' 'A4-T06' 'unauthorized trust-anchor replacement in the runtime copy is refused' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest
        [System.IO.File]::AppendAllText($fx.World.SignersPath, ('northstar-owner namespaces="{0}" {1} {2}' -f $script:Ns, $script:K['Untrusted'].Type, $script:K['Untrusted'].Blob) + "`n")
        Assert-RbPreRunStop (Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future') 'TRUST_ANCHOR_INVALID'
    }
    Invoke-Case 'A4V2B2-RB-18' 'A4-T66, A4-T68, A4-T31' 'A4 is re-verified before every manifest use, with factual evidence (harness double for the future production result)' -NeedsOpenSsh {
        $fx = New-RbFixture
        $r = Invoke-RbScript $fx 'mp' (& $mpBody $fx) -Double 'future'
        Assert-True ($r.ExitCode -eq 0) "MP did not complete under the harness double: $($r.Output)"
        Assert-True ((Get-RbFileText $r 'post-run-1.txt').StartsWith('outcome COMPLETE')) 'MP post-run is not COMPLETE'
        Assert-True ((Test-Path -LiteralPath $fx.Manifest) -and (Get-Item -LiteralPath $fx.Manifest).IsReadOnly) 'the manifest was not placed read-only'
        $ver = Get-RbFileText $r 'a4-verified.txt'; $use = Get-RbFileText $r 'a4-use-1.txt'
        Assert-True (@([System.IO.Directory]::GetFileSystemEntries($fx.WorkRoot)).Count -eq 0) 'the A4 pre-run work root was not left empty'
        foreach ($f in @('use run-start', 'phase pre-run: verified before the run folder existed and before any Docker call', 'approval-id a4-20261213-001', 'trust-epoch 1', 'outcome VERIFIED VERIFIED', 'provenance production preflight Assert-NsA4Preflight; authority class INDEPENDENTLY-AUTHENTICATED', 'inventory allowed-signers ')) {
            Assert-True ($ver.Contains($f)) "a4-verified.txt lacks '$f'"
        }
        Assert-True ($use.Contains('use mp6') -and -not $use.Contains('inventory ')) 'a4-use-1.txt is not the MP6 use record'
        Assert-True ($r.Gate.Count -eq 2 -and $r.Gate[0].StartsWith('gate prior=0 manifest=candidate-manifest.json') -and $r.Gate[1] -match '^gate prior=([1-9][0-9]*) ') 'the gate did not run at run start and again, with the first inventory, at MP6'
        $s = Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future'
        Assert-True ($s.ExitCode -eq 0) "SL did not complete under the harness double: $($s.Output)"
        Assert-True ($s.Gate.Count -eq 5) "SL did not re-verify at run start, SL1 and the SL4 mount ($($s.Gate.Count - 2) calls)"
        Assert-True ((Get-RbFileText $s 'a4-use-1.txt').Contains('use sl1') -and (Get-RbFileText $s 'a4-use-2.txt').Contains('use sl4-verify')) 'SL use records are missing'
    }
    Invoke-Case 'A4V2B2-RB-19' 'A4-T21, A4-T68' 'an input changed between uses STOPs the next use; the failed use records no success' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest -Spec @{ Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Backup'] }); Reference = @{ Key = $script:K['Backup'] } }
        $alt = Join-Path $fx.Root 'resigned.a4.txt'; Write-Signed $alt $fx.World.Present.Bytes $script:K['Backup'] 'northstar-a4-record@1'
        $between = "[System.IO.File]::Copy('" + ("$alt.sig").Replace("'", "''") + "', '" + $fx.World.Present.Sig.Replace("'", "''") + "', `$true)"
        $r = Invoke-RbScript $fx 'sl' (Get-RbSlBody -Between $between) -Double 'future'
        Assert-RbStop $r 'SUBSTITUTION_DETECTED' -AllowEarlierSuccess
        Assert-True ($null -ne (Get-RbFileText $r 'a4-verified.txt') -and $null -ne (Get-RbFileText $r 'a4-use-1.txt') -and $null -eq (Get-RbFileText $r 'a4-use-2.txt')) 'the failed SL4 use left success evidence, or earlier evidence is missing'
    }
    Invoke-Case 'A4V2B2-RB-20' 'A4-T65, A4-T32' 'no operational change at all after a run-start A4 refusal' -NeedsOpenSsh {
        $fx = New-RbFixture
        $scope = @(@('evidence', 'backup', 'src', 'futdeploy', 'futev', 'pd', 'a4work') | ForEach-Object { Join-Path $fx.Root $_ }) + @($fx.World.Dir)
        $before = ($scope | ForEach-Object { "$_`n" + (Get-Snapshot $_) }) -join "`n"
        $r = Invoke-RbScript $fx 'mp' (& $mpBody $fx)
        Assert-RbPreRunStop $r 'PRODUCTION_AUTHORITY_UNAVAILABLE'
        $after = ($scope | ForEach-Object { "$_`n" + (Get-Snapshot $_) }) -join "`n"
        Assert-True ($before -ceq $after) 'a run-start A4 refusal changed a file in the fixture'
        Assert-True ($r.Docker.Count -eq 0 -and -not (Test-Path -LiteralPath $fx.DockerLog)) 'Docker was called'
    }
    Invoke-Case 'A4V2B2-RB-21' 'A4-T32, A4-T65' 'recovery classifications: nothing to recover after a run-start refusal; a recorded run is still recovered' -NeedsOpenSsh {
        $fx = New-RbFixture
        $r = Invoke-RbScript $fx 'mp' (& $mpBody $fx); Assert-RbPreRunStop $r 'PRODUCTION_AUTHORITY_UNAVAILABLE'
        $rec = Invoke-RbScript $fx 'mp' (Get-ProcedureBody 'od7-recovery') -RunId $r.RunId
        Assert-True ($rec.ExitCode -ne 0 -and $rec.Output.Contains('does not exist') -and @($rec.EvidenceNew).Count -eq 0 -and @($rec.DockerNew).Count -eq 0) "recovery of a refused run did not STOP cleanly: $($rec.Output)"
        $f = Invoke-RbScript $fx 'sl' (Get-RbSlBody); Assert-RbStop $f 'is missing'
        $rec = Invoke-RbScript $fx 'sl' (Get-ProcedureBody 'od7-recovery') -RunId $f.RunId
        Assert-True ($rec.ExitCode -eq 0 -and (Get-RbFileText $rec 'post-run-2.txt').StartsWith('outcome RECOVERED')) "the recovery script did not reconcile the recorded run: $($rec.Output)"
        $again = Invoke-RbScript $fx 'mp' (& $mpBody $fx)
        Assert-RbPreRunStop $again 'PRODUCTION_AUTHORITY_UNAVAILABLE'
    }
    Invoke-Case 'A4V2B2-RB-22' 'A4-T29' 'UTF-8 BOM console input: the runbook gate still verifies byte-exact signatures' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest
        $marker = $fx.Marker.Replace("'", "''")
        $prefix = "try { [Console]::InputEncoding = New-Object System.Text.UTF8Encoding(`$true) } catch { }`n[System.IO.File]::WriteAllText('$marker', [string][Console]::InputEncoding.GetPreamble().Length)"
        $r = Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future' -Prefix $prefix
        $pre = if (Test-Path -LiteralPath $fx.Marker) { [System.IO.File]::ReadAllText($fx.Marker) } else { '' }
        if ($pre -ne '3') { throw "NOTRUN: the child console did not keep a BOM-bearing input encoding (preamble '$pre')" }
        Assert-True ($r.ExitCode -eq 0 -and $null -ne (Get-RbFileText $r 'a4-verified.txt')) "the gate failed under a BOM console input encoding: $($r.Output)"
    }
    Invoke-Case 'A4V2B2-RB-23' 'A4-T48, A4-T67' 'no production bypass: static library checks, and environment variables change nothing' -NeedsOpenSsh {
        $lib = Get-RunbookBlock '# [od7-lib]'
        foreach ($bad in @('Invoke-NsA4TestOnlyPreflight', 'New-NsA4TestOnlySimulatedAuthority', 'VERIFIED_TEST_ONLY', 'TEST-ONLY-SIMULATED', '-Policy', '-ProcessRunner', '$env:', 'GetEnvironmentVariable', "'sign'", '-Y sign')) {
            Assert-True (-not $lib.Contains($bad)) "the run library contains '$bad'"
        }
        Assert-True (([regex]::Matches($lib, 'Assert-NsA4Preflight -Request')).Count -eq 1) 'the run library calls the A4 preflight other than once, in the gate'
        $settings = Get-RunbookBlock '# [od7-settings]'
        Assert-True (-not $settings.Contains('TestOnly') -and -not $settings.Contains('$env:')) 'the settings block holds a test-only or environment switch'
        $fx = New-RbFixture
        $r = Invoke-RbScript $fx 'mp' (& $mpBody $fx) -Env @{ NORTHSTAR_A4_AUTHORITY = 'TEST-ONLY attempted override'; NORTHSTAR_A4_TEST_ONLY = '1'; NORTHSTAR_A4_ALLOW = 'true' }
        Assert-RbPreRunStop $r 'PRODUCTION_AUTHORITY_UNAVAILABLE'
    }
    Invoke-Case 'A4V2B2-RB-24' 'A4-T69' 'procedures that do not require A4 are not gated, even with the A4 settings unset' -NeedsOpenSsh {
        $fx = New-RbFixture
        $body = "`$Ev = `$null; `$Completed = `$false`ntry { Start-NsRun -Procedure 'p1'; `$Completed = `$true } catch { if (`$null -ne `$Ev) { Write-NsFailure `$_ }; throw } finally { if (`$null -ne `$Ev) { Invoke-NsPostRun -Completed `$Completed } }"
        $r = Invoke-RbScript $fx 'p1' $body -Double 'future' -Over @{ A4ModuleRoot = '<A1: ABSOLUTE DIRECTORY OF THE REVIEWED A4 VERIFIER MODULES>'; A4RuntimeDir = '<unset>'; A4PreRunWorkRoot = '<unset>'; A4Reference = '<A4_REFERENCE>' }
        Assert-True ($r.ExitCode -eq 0 -and (Get-RbFileText $r 'post-run-1.txt').StartsWith('outcome COMPLETE')) "a non-A4 procedure was blocked: $($r.Output)"
        Assert-True ($r.Gate.Count -eq 0 -and $null -eq (Get-RbFileText $r 'a4-inputs.txt') -and $null -eq (Get-RbFileText $r 'a4-verified.txt')) 'a non-A4 procedure consulted A4'
        foreach ($n in @('run-state.txt', 'run-volumes-before.txt', 'fs1-futures-before.txt')) { Assert-True ($null -ne (Get-RbFileText $r $n)) "a non-A4 procedure lost its $n" }
        Assert-True (@($r.DockerNew | Where-Object { $_ -like 'container ls *label=northstar.od7.run *' }).Count -eq 1) 'the non-A4 H-0 Docker listing changed'
    }
    Invoke-Case 'A4V2B2-RB-25' 'A4-T48' 'an A4 module differing from the reviewed one recorded in A1 STOPs' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest
        Assert-RbPreRunStop (Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future' -Over @{ A4VerifierModuleSha256 = ('A' * 64) }) 'differs from the reviewed module recorded in A1'
    }
    Invoke-Case 'A4V2B2-RB-26' 'A4-T05, A4-T65' 'A4 settings left as written (placeholders) STOP fail-closed' -NeedsOpenSsh {
        $fx = New-RbFixture -PlaceManifest
        Assert-RbPreRunStop (Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Over @{ A4ModuleRoot = '<A1: ABSOLUTE DIRECTORY OF THE REVIEWED A4 VERIFIER MODULES>' }) 'A4 module directory (A1)'
        Assert-RbPreRunStop (Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Over @{ A4RuntimeDir = '<A1: A4 RUNTIME COPY DIRECTORY (C1-5 PACKAGE SECTION 7.6)>' }) 'A4 runtime directory (A1)'
        Assert-RbPreRunStop (Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Over @{ A4PreRunWorkRoot = '<A1: EMPTY DIRECTORY FOR THE RUN-START A4 VERIFICATION, OUTSIDE EVERY EQUITY ROOT>' }) 'A4 pre-run work root (A1)'
        Assert-RbPreRunStop (Invoke-RbScript $fx 'mp' (Get-ProcedureBody 'od7-mp' @{ AcceptedCandidatePath = $fx.Capture }) -Over @{ A4Reference = '<A4_REFERENCE>' }) 'A4 input $A4Reference is unset or unsafe'
        # The pre-run work root: inside an Equity root, or not empty, STOPs fail-closed
        Assert-RbPreRunStop (Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future' -Over @{ A4PreRunWorkRoot = (Join-Path $fx.Root 'backup') }) 'the A4 pre-run work root overlaps the backup root'
        [void][System.IO.Directory]::CreateDirectory((Join-Path $fx.WorkRoot 'a4v1-leftover'))
        try { Assert-True ((Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future').Output.Contains('the A4 pre-run work root is not empty')) 'a non-empty pre-run work root did not STOP' }
        finally { [System.IO.Directory]::Delete((Join-Path $fx.WorkRoot 'a4v1-leftover')) }
    }
    Invoke-Case 'A4V2B2-RB-28' 'A4-T32, A4-T65' 'MR with an invalid A4 record: refused before any run folder or Docker call; no change; deterministic' -NeedsOpenSsh {
        $rc = New-RbRecoveryFixture; $fx = $rc.Fx
        [System.IO.File]::AppendAllText($fx.World.SignersPath, ('northstar-owner namespaces="{0}" {1} {2}' -f $script:Ns, $script:K['Untrusted'].Type, $script:K['Untrusted'].Blob) + "`n")
        $scope = @(@('evidence', 'backup', 'src', 'futdeploy', 'futev', 'pd', 'a4work') | ForEach-Object { Join-Path $fx.Root $_ }) + @($fx.World.Dir)
        $before = ($scope | ForEach-Object { "$_`n" + (Get-Snapshot $_) }) -join "`n"
        $lines = @()
        foreach ($double in @('', 'future', 'future')) {
            $r = Invoke-RbScript $fx 'mr' (Get-RbMrBody $rc) -Double $double
            $code = if ($double) { 'STOP: A4 preflight TRUST_ANCHOR_INVALID' } else { 'STOP: A4 preflight PRODUCTION_AUTHORITY_UNAVAILABLE at P2' }
            Assert-RbPreRunStop $r $code
            if ($double) { $lines += ('{0}|{1}' -f $r.ExitCode, (Get-RbStopLine $r)) }
        }
        Assert-True ($lines[0] -ceq $lines[1] -and $lines[0] -match '^1\|STOP: A4 preflight TRUST_ANCHOR_INVALID at ') "the refusal is not deterministic: $($lines -join ' / ')"
        $after = ($scope | ForEach-Object { "$_`n" + (Get-Snapshot $_) }) -join "`n"
        Assert-True ($before -ceq $after) 'a refused MR changed a file in the fixture'
        Assert-True (-not (Test-Path -LiteralPath $fx.Manifest)) 'a refused MR placed a manifest'
    }
    Invoke-Case 'A4V2B2-RB-29' 'A4-T32' 'MR route 18 with a verified record re-places identical bytes (harness double for the future production result)' -NeedsOpenSsh {
        $rc = New-RbRecoveryFixture; $fx = $rc.Fx
        $r = Invoke-RbScript $fx 'mr' (Get-RbMrBody $rc) -Double 'future'
        Assert-True ($r.ExitCode -eq 0 -and (Get-RbFileText $r 'post-run-1.txt').StartsWith('outcome COMPLETE')) "route 18 did not complete: $($r.Output)"
        Assert-True ((Get-Sha ([System.IO.File]::ReadAllBytes($fx.Manifest))) -ceq (Get-Sha ([System.IO.File]::ReadAllBytes($fx.Capture))) -and (Get-Item -LiteralPath $fx.Manifest).IsReadOnly) 'route 18 did not re-place identical read-only bytes'
        foreach ($n in @('mr3-route-18-absent.txt', 'mr7-recovered.txt', 'a4-verified.txt', 'a4-use-1.txt', 'a4-use-2.txt')) { Assert-True ($null -ne (Get-RbFileText $r $n)) "route 18 lacks $n" }
        Assert-True ((Get-RbFileText $r 'a4-use-1.txt').Contains('use mr6') -and (Get-RbFileText $r 'a4-use-2.txt').Contains('use mr7')) 'route 18 did not re-verify at MR6 and the MR7 mount check'
        $s = Invoke-RbScript $fx 'sl' (Get-RbSlBody) -Double 'future'
        Assert-True ($s.ExitCode -eq 0) "MR8: the resumed procedure did not pass as a new run: $($s.Output)"
    }
    Invoke-Case 'A4V2B2-RB-27' 'A4-T34, A4-T49, A4-T33 (partial)' 'unrelated runbook templates are byte-identical to the merged base; no development-machine step' {
        foreach ($k in $script:RbUnchangedBlocks.Keys) {
            $sha = Get-Sha ([System.Text.Encoding]::UTF8.GetBytes((Get-RunbookBlock $k)))
            Assert-True ($sha -ceq $script:RbUnchangedBlocks[$k]) "runbook block '$k' changed"
        }
        Assert-True (@(Get-RunbookBlocks).Count -eq 19) 'the runbook no longer has 19 PowerShell blocks'
        foreach ($b in Get-RunbookBlocks) { $errs = $null; [void][System.Management.Automation.Language.Parser]::ParseInput($b, [ref]$null, [ref]$errs); Assert-True (@($errs).Count -eq 0) 'a runbook PowerShell block does not parse' }
        # The one existing mention (H-0 item 6, a status note that the A4 must not live there) is unchanged; no A4
        # block names the development machine.
        Assert-True (([regex]::Matches([System.IO.File]::ReadAllText($script:RunbookPath), '(?i)development machine')).Count -eq 1) 'the runbook adds a development-machine mention'
        foreach ($k in @('# [od7-settings]', '# [od7-lib]', '# [od7-mp]', '# [od7-mr]')) { Assert-True (-not ((Get-RunbookBlock $k) -match '(?i)development|dev machine|dev-machine')) "runbook block '$k' names the development machine" }
    }

    # ============ A4-V3A: owner-signed authority statement and trust verification ============
    $histSha = Get-Sha ($script:Ascii.GetBytes('TEST-ONLY historical value'))
    $epoch1Over = @{ 'trust-epoch' = '1'; 'epoch-transition-record-sha256' = 'none'; 'current-approval-id' = $o2; 'current-record-sha256' = $histSha }
    function Get-RecAuthSpec {
        # Recovery: record epochs 1 -> 2 (Get-RecoverySpec); statements revision 1 (epoch 1, Auth1) and 2 (epoch 2, AuthR, opening it);
        # the TEST-ONLY anchor revision 2 authenticates epoch 2 at revision 2 and its transition record.
        param([string]$Cause = 'COMPROMISE', [string]$S1 = 'COMPROMISED 2', [string]$S2 = 'COMPROMISED none', [hashtable]$HeadSt = @{}, [hashtable]$Rev1Over = $epoch1Over)
        $head = @{ Key = $script:K['AuthR'] }; foreach ($k in $HeadSt.Keys) { $head[$k] = $HeadSt[$k] }
        return @{ World = (Get-RecoverySpec $Cause); Revs = 2; HighWater = 'prior'; HwOver = @{ AnchorRevision = '1'; AnchorSha256 = $histSha }
                  Statements = @(@{ Over = $Rev1Over }, $head)
                  Anchor = @{ Keys = @(@{ Key = $script:K['Auth1']; State = $S1 }, @{ Key = $script:K['Auth2']; State = $S2 }, @{ Key = $script:K['AuthR']; E = 2 })
                              Revision = '2'; Epoch = '2'; Opened = '2'; Transition = '@world' } }
    }

    Invoke-Case 'A4V3A-01' 'A4-T70' 'valid synthetic authority statement (genesis, no prior run) is AUTHORITY_VERIFIED_TEST_ONLY and never authorizes' -NeedsOpenSsh {
        $aw = New-AuthWorld; $r = Invoke-Auth $aw
        Assert-Auth $r 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        $fields = @(& $script:PreMod { $script:AuthorityFields })
        Assert-True ((@($r.Values.Keys) | Sort-Object) -join ',' -ceq (($fields | Sort-Object) -join ',')) 'the verified values are not exactly the 24 preflight authority fields'
        Assert-True ($r.AuthorityRevision -eq 1 -and $r.StatementSha256 -ceq $aw.Head.Sha -and $r.AnchorSha256 -ceq (Get-AnchorSha $aw.Anchor)) 'the statement identity is not reported'
        Assert-True ($r.ProposedHighWater.AuthorityRevision -ceq '1' -and $r.ProposedHighWater.StatementSha256 -ceq $aw.Head.Sha) 'the proposed high-water is not the verified statement'
        Assert-True ($r.StatementAudit[0] -cmatch '^statement-1 a4s-20261220-001 epoch-1 key-ACTIVE crypto-VALID audit-AUDITABLE head-YES$') "audit: $($r.StatementAudit -join ' | ')"
    }
    Invoke-Case 'A4V3A-02' 'A4-T70, A4-T73, A4-T74' 'valid two-statement chain from the protected high-water of an earlier closed run' -NeedsOpenSsh {
        $aw = New-AuthWorld @{ Revs = 2; HighWater = 'prior' }; $r = Invoke-Auth $aw
        Assert-Auth $r 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        Assert-True ($r.ChainLength -eq 2 -and $r.ProposedHighWater.AuthorityRevision -ceq '2' -and $r.Values.HighWaterNoPriorRun -eq $false -and $r.Values.HighWaterAuthorityRevision -ceq '1') 'the chain or the high-water is not carried'
    }
    Invoke-Case 'A4V3A-03' 'A4-T78, A4-T70' 'composition: a verified statement feeds the unchanged test-only preflight and epoch-aware verifier' -NeedsOpenSsh {
        foreach ($spec in @(@{}, @{ Revs = 2; HighWater = 'prior' })) {
            $aw = New-AuthWorld $spec; $r = Invoke-AuthPre $aw
            Assert-AuthPre $r 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P/P5'
            Assert-True ($r.TestOnly -and $r.Preflight.AuthorityClass -ceq 'TEST-ONLY-SIMULATED' -and $r.Preflight.Verification.Outcome -ceq 'VERIFIED_TEST_ONLY' -and -not $r.Preflight.Verification.Authorized) 'the composed result is not test-only'
            Assert-True ($r.Preflight.Verification.ApprovalId -ceq $aw.Head.Pairs['current-approval-id'] -and $r.Preflight.Verification.ReferenceSha256 -ceq $aw.Head.Pairs['current-reference-sha256']) 'the verified approval is not the one the statement names'
        }
    }
    Invoke-Case 'A4V3A-04' 'A4-T71' 'invalid authority signature: altered payload (still canonical) and altered detached signature' -NeedsOpenSsh {
        $alt = { param($b) $c = [byte[]]$b.Clone(); $i = [System.Text.Encoding]::ASCII.GetString($c).IndexOf('DECISION-0001'); $c[$i + 12] = [byte][char]'2'; ,$c }
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ PostSignBytes = $alt }) })) 'AUTHORITY_INVALID' 'SIGNATURE_INVALID' 'AS5'
        $flip = { param($s) $c = [byte[]]$s.Clone(); $i = 60; while ($c[$i] -eq 10) { $i++ }; $c[$i] = $(if ($c[$i] -eq [byte][char]'A') { [byte][char]'B' } else { [byte][char]'A' }); ,$c }
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ PostSignSig = $flip }) })) 'AUTHORITY_INVALID' 'SIGNATURE_INVALID' 'AS5'
    }
    Invoke-Case 'A4V3A-05' 'A4-T71, A4-T72' 'wrong namespace: record and current namespaces never verify a statement; a record-namespace anchor line is refused' -NeedsOpenSsh {
        foreach ($ns in @('northstar-a4-record@1', 'northstar-a4-current@1', 'northstar-a4-receipt@1')) {
            Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Namespace = $ns }) })) 'AUTHORITY_INVALID' 'SIGNATURE_INVALID' 'AS5'
        }
        $lines = [string[]]@((Get-AuthSignerLine $script:K['Auth1'] -Ns $script:Ns), (Get-AuthSignerLine $script:K['Auth2']))
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Anchor = (New-AuthAnchor @(@{ Key = $script:K['Auth1'] }, @{ Key = $script:K['Auth2'] }) -SignerLines $lines) })) 'AUTHORITY_UNTRUSTED' 'TRUST_ANCHOR_INVALID' 'AS2'
    }
    Invoke-Case 'A4V3A-06' 'A4-T71, A4-T72' 'wrong owner principal: in the statement, the anchor, or an anchor line; ssh-rsa refused in the anchor' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = @{ 'approver-principal' = 'northstar-other' } }) })) 'AUTHORITY_INVALID' 'SCHEMA_INVALID' 'AS4'
        $k2 = @(@{ Key = $script:K['Auth1'] }, @{ Key = $script:K['Auth2'] })
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Anchor = (New-AuthAnchor $k2 -Principal 'northstar-other') })) 'AUTHORITY_UNTRUSTED' 'TRUST_ANCHOR_INVALID' 'AS2'
        $lines = [string[]]@((Get-AuthSignerLine $script:K['Auth1'] -Principal 'northstar-other'), (Get-AuthSignerLine $script:K['Auth2']))
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Anchor = (New-AuthAnchor $k2 -SignerLines $lines) })) 'AUTHORITY_UNTRUSTED' 'TRUST_ANCHOR_INVALID' 'AS2'
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Anchor = (New-AuthAnchor @(@{ Key = $script:K['Auth1'] }, @{ Key = $script:K['Rsa'] })) })) 'AUTHORITY_UNTRUSTED' 'KEY_TYPE_NOT_PERMITTED' 'AS2'
    }
    Invoke-Case 'A4V3A-07' 'A4-T71, A4-T72' 'wrong signer fingerprint: signed by one trusted key while naming the other; a state fingerprint not matching any blob' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Key = $script:K['Auth1']; SignKey = $script:K['Auth2'] }) })) 'AUTHORITY_UNTRUSTED' 'SIGNER_MISMATCH' 'AS5'
        $states = [string[]]@((Get-AuthStateLine $script:K['Untrusted']), (Get-AuthStateLine $script:K['Auth2']))
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Anchor = (New-AuthAnchor @(@{ Key = $script:K['Auth1'] }, @{ Key = $script:K['Auth2'] }) -StateLines $states) })) 'AUTHORITY_UNTRUSTED' 'TRUST_ANCHOR_INVALID' 'AS2'
    }
    Invoke-Case 'A4V3A-08' 'A4-T72' 'untrusted public key: a record key the statement itself binds cannot sign it; an untrusted key naming a trusted one' -NeedsOpenSsh {
        # The record allowed_signers that the statement binds holds Owner; that never makes Owner an authority key.
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Key = $script:K['Owner'] })) 'AUTHORITY_UNTRUSTED' 'SIGNER_UNTRUSTED' 'AS5'
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Key = $script:K['Untrusted'] })) 'AUTHORITY_UNTRUSTED' 'SIGNER_UNTRUSTED' 'AS5'
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Key = $script:K['Auth1']; SignKey = $script:K['Untrusted'] }) })) 'AUTHORITY_INVALID' 'SIGNATURE_INVALID' 'AS5'
    }
    Invoke-Case 'A4V3A-09' 'A4-T71' 'unsigned statement: no signature file; a signature file that is not an armoured SSHSIG' -NeedsOpenSsh {
        $aw = New-AuthWorld; Remove-Item -LiteralPath $aw.Head.Sig -Force
        Assert-Auth (Invoke-Auth $aw) 'AUTHORITY_UNAVAILABLE' 'INPUT_MISSING' 'AS4'
        $aw = New-AuthWorld; [System.IO.File]::WriteAllBytes($aw.Head.Sig, $aw.Head.Bytes)
        Assert-Auth (Invoke-Auth $aw) 'AUTHORITY_INVALID' 'SIGNATURE_INVALID' 'AS4'
    }
    Invoke-Case 'A4V3A-10' 'A4-T71' 'modified canonical bytes (CRLF, trailing space, tab, no final LF), each signed over the deviant bytes' -NeedsOpenSsh {
        $noLf = { param($b) ,([byte[]]$b[0..($b.Length - 2)]) }
        foreach ($st in @(@{ MutateBytes = $crlf }, @{ LineMutate = { param($l) $l[3] = $l[3] + ' ' } }, @{ LineMutate = { param($l) $l[11] = $l[11].Replace(' ', "`t") } }, @{ MutateBytes = $noLf })) {
            Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @($st) })) 'AUTHORITY_INVALID' 'ENCODING_INVALID' 'AS4'
        }
    }
    Invoke-Case 'A4V3A-11' 'A4-T71, A4-T29' 'UTF-8 BOM: a BOM-prefixed statement is refused; a BOM console input encoding still verifies byte-exact and is restored' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ MutateBytes = $bom }) })) 'AUTHORITY_INVALID' 'ENCODING_INVALID' 'AS4'
        $aw = New-AuthWorld @{ Revs = 2; HighWater = 'prior' }
        $orig = [Console]::InputEncoding
        try { [Console]::InputEncoding = New-Object System.Text.UTF8Encoding($true) } catch { throw 'NOTRUN: the console input encoding cannot be set in this host' }
        try {
            if ([Console]::InputEncoding.GetPreamble().Length -ne 3) { throw 'NOTRUN: this host did not keep a BOM-bearing console input encoding' }
            Assert-Auth (Invoke-Auth $aw) 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
            Assert-AuthPre (Invoke-AuthPre $aw) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P/P5'
            Assert-True ([Console]::InputEncoding.GetPreamble().Length -eq 3) 'the console input encoding was not restored'
        } finally { [Console]::InputEncoding = $orig }
    }
    Invoke-Case 'A4V3A-12' 'A4-T71' 'duplicated, reordered, missing or extra field; unsupported format version; another format line' -NeedsOpenSsh {
        $mut = @({ param($l) $l.Insert(5, $l[5]) }, { param($l) $t = $l[13]; $l[13] = $l[14]; $l[14] = $t }, { param($l) $l.RemoveAt(20) },
                 { param($l) $l.Add('comment TEST-ONLY') }, { param($l) $l[0] = 'northstar-a4-authority 2' }, { param($l) $l[0] = 'northstar-a4-current 1' })
        foreach ($m in $mut) { Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ LineMutate = $m }) })) 'AUTHORITY_INVALID' 'SCHEMA_INVALID' 'AS4' }
    }
    Invoke-Case 'A4V3A-13' 'A4-T75' 'wrong A1: the statement is bound to another A1 authorization' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = @{ 'a1-reference' = 'TEST-ONLY-A1-9999' } }) })) 'AUTHORITY_INVALID' 'BINDING_MISMATCH' 'AS9'
    }
    Invoke-Case 'A4V3A-14' 'A4-T75' 'wrong RUN_ID, and wrong database identity' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = @{ 's1-run-id' = 'northstar-od7-s1-20261213t000000z-ffff0001' } }) })) 'AUTHORITY_INVALID' 'BINDING_MISMATCH' 'AS9'
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = @{ 'database-sha256' = $histSha } }) })) 'AUTHORITY_INVALID' 'BINDING_MISMATCH' 'AS9'
    }
    Invoke-Case 'A4V3A-15' 'A4-T75, A4-T78' 'wrong current approval: another record SHA-256 at AS9; another approval identifier at the verifier (V8)' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = @{ 'current-record-sha256' = $histSha } }) })) 'AUTHORITY_INVALID' 'BINDING_MISMATCH' 'AS9'
        Assert-AuthPre (Invoke-AuthPre (New-AuthWorld @{ Statements = @(@{ Over = @{ 'current-approval-id' = 'a4-20261213-009' } }) })) 'STOP' 'REFERENCE_MISMATCH' 'P/P4/V8'
    }
    Invoke-Case 'A4V3A-16' 'A4-T75, A4-T78' 'wrong reference hash at AS9; wrong reference sequence at the verifier (V8)' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = @{ 'current-reference-sha256' = $histSha } }) })) 'AUTHORITY_INVALID' 'BINDING_MISMATCH' 'AS9'
        Assert-AuthPre (Invoke-AuthPre (New-AuthWorld @{ Statements = @(@{ Over = @{ 'current-reference-sequence' = '7' } }) })) 'STOP' 'REFERENCE_MISMATCH' 'P/P4/V8'
    }
    Invoke-Case 'A4V3A-17' 'A4-T73' 'stale authority revision: an older statement, or one newer than the authenticated current revision' -NeedsOpenSsh {
        $aw = New-AuthWorld @{ Revs = 2 }; $s1 = $aw.Statements[0]
        $r = Invoke-Auth $aw @{ StatementPaths = [string[]]@($s1.Path); StatementSignaturePaths = [string[]]@($s1.Sig) }; Assert-Auth $r 'AUTHORITY_STALE' 'AUTHORITY_STALE' 'AS8'
        Assert-True ($r.Detail.Contains('(replay)')) "the older statement is not refused as a replay: $($r.Detail)"
        $ev1 = New-NsA4TestOnlyAuthorityCurrentEvidence -AuthorityRevision '1' -StatementSha256 $s1.Sha -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY'
        $r = Invoke-Auth $aw @{ CurrentEvidence = $ev1 }; Assert-Auth $r 'AUTHORITY_STALE' 'AUTHORITY_STALE' 'AS8'
        Assert-True ($r.Detail.Contains('newer than the authenticated current revision')) "detail: $($r.Detail)"
    }
    Invoke-Case 'A4V3A-18' 'A4-T73' 'equal-revision conflicting statements: against the current evidence, and against the high-water' -NeedsOpenSsh {
        $aw = New-AuthWorld @{ Revs = 2 }; $s1 = $aw.Statements[0]
        $b = New-AuthStatement $aw 2 $s1.Sha @{ Over = @{ 'decision-reference' = 'TEST-ONLY-AUTHORITY-DECISION-0002' } }
        $fork = @{ StatementPaths = [string[]]@($s1.Path, $b.Path); StatementSignaturePaths = [string[]]@($s1.Sig, $b.Sig) }
        $r = Invoke-Auth $aw $fork; Assert-Auth $r 'AUTHORITY_STALE' 'AUTHORITY_STALE' 'AS8'
        Assert-True ($r.Detail.Contains('same revision')) "detail: $($r.Detail)"
        $hw = New-NsA4TestOnlyAuthorityHighWater -AuthorityRevision '2' -StatementSha256 $aw.Head.Sha -TrustEpoch '1' -AnchorRevision '1' -AnchorSha256 (Get-AnchorSha $aw.Anchor) `
            -ReferenceSequence '1' -ReferenceSha256 $aw.W.RefSha -KeyStatesSha256 'none' -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY'
        $evB = New-NsA4TestOnlyAuthorityCurrentEvidence -AuthorityRevision '2' -StatementSha256 $b.Sha -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY'
        $fork.HighWater = $hw; $fork.CurrentEvidence = $evB
        $r = Invoke-Auth $aw $fork; Assert-Auth $r 'AUTHORITY_STALE' 'AUTHORITY_STALE' 'AS8'
        Assert-True ($r.Detail.Contains('earlier closed run')) "detail: $($r.Detail)"
    }
    Invoke-Case 'A4V3A-19' 'A4-T74' 'missing previous-statement link: none at revision 2; a chain that does not reach the high-water or revision 1' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 2; Statements = @(@{}, @{ Prev = 'none' }) })) 'AUTHORITY_INVALID' 'SCHEMA_INVALID' 'AS4'
        $aw = New-AuthWorld @{ Revs = 2; HighWater = 'prior' }; $s2 = $aw.Statements[1]
        $only2 = @{ StatementPaths = [string[]]@($s2.Path); StatementSignaturePaths = [string[]]@($s2.Sig) }
        Assert-Auth (Invoke-Auth $aw $only2) 'AUTHORITY_INVALID' 'CHAIN_INVALID' 'AS8'
        $only2.HighWater = New-NsA4TestOnlyAuthorityHighWater -NoPriorRun -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY'
        Assert-Auth (Invoke-Auth $aw $only2) 'AUTHORITY_INVALID' 'CHAIN_INVALID' 'AS8'
    }
    Invoke-Case 'A4V3A-20' 'A4-T74' 'broken authority chain: a wrong link, a revision gap, and a reversed order' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 2; Statements = @(@{}, @{ Prev = $histSha }) })) 'AUTHORITY_INVALID' 'CHAIN_INVALID' 'AS7'
        $aw = New-AuthWorld @{ Revs = 3 }; $s = $aw.Statements
        Assert-Auth (Invoke-Auth $aw @{ StatementPaths = [string[]]@($s[0].Path, $s[2].Path); StatementSignaturePaths = [string[]]@($s[0].Sig, $s[2].Sig) }) 'AUTHORITY_INVALID' 'CHAIN_INVALID' 'AS7'
        $ev = New-NsA4TestOnlyAuthorityCurrentEvidence -AuthorityRevision '1' -StatementSha256 $s[0].Sha -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY'
        Assert-Auth (Invoke-Auth $aw @{ StatementPaths = [string[]]@($s[1].Path, $s[0].Path); StatementSignaturePaths = [string[]]@($s[1].Sig, $s[0].Sig); CurrentEvidence = $ev }) 'AUTHORITY_INVALID' 'CHAIN_INVALID' 'AS7'
    }
    Invoke-Case 'A4V3A-21' 'A4-T73' 'old statement replay (with a later issued-utc): stale against the current evidence; rollback against the high-water' -NeedsOpenSsh {
        $aw = New-AuthWorld @{ Revs = 2; Statements = @(@{ Over = @{ 'issued-utc' = '2099-12-31T23:59:59Z' } }) }; $s1 = $aw.Statements[0]
        $old = @{ StatementPaths = [string[]]@($s1.Path); StatementSignaturePaths = [string[]]@($s1.Sig) }
        $r = Invoke-Auth $aw $old; Assert-Auth $r 'AUTHORITY_STALE' 'AUTHORITY_STALE' 'AS8'
        Assert-True ($r.Detail.Contains('(replay)')) "the replay is not refused as a replay: $($r.Detail)"
        $old.HighWater = New-NsA4TestOnlyAuthorityHighWater -AuthorityRevision '2' -StatementSha256 $aw.Head.Sha -TrustEpoch '1' -AnchorRevision '1' -AnchorSha256 (Get-AnchorSha $aw.Anchor) `
            -ReferenceSequence '1' -ReferenceSha256 $aw.W.RefSha -KeyStatesSha256 'none' -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY'
        Assert-Auth (Invoke-Auth $aw $old) 'AUTHORITY_STALE' 'ROLLBACK_DETECTED' 'AS8'
    }
    Invoke-Case 'A4V3A-22' 'A4-T73' 'high-water rollback: current evidence below the protected high-water' -NeedsOpenSsh {
        $aw = New-AuthWorld @{ Revs = 2 }; $s1 = $aw.Statements[0]
        $hw = New-NsA4TestOnlyAuthorityHighWater -AuthorityRevision '2' -StatementSha256 $aw.Head.Sha -TrustEpoch '1' -AnchorRevision '1' -AnchorSha256 (Get-AnchorSha $aw.Anchor) `
            -ReferenceSequence '1' -ReferenceSha256 $aw.W.RefSha -KeyStatesSha256 'none' -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY'
        $ev = New-NsA4TestOnlyAuthorityCurrentEvidence -AuthorityRevision '1' -StatementSha256 $s1.Sha -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY'
        Assert-Auth (Invoke-Auth $aw @{ StatementPaths = [string[]]@($s1.Path); StatementSignaturePaths = [string[]]@($s1.Sig); HighWater = $hw; CurrentEvidence = $ev }) 'AUTHORITY_STALE' 'ROLLBACK_DETECTED' 'AS3'
    }
    Invoke-Case 'A4V3A-23' 'A4-T76, A4-T73' 'epoch rollback: an anchor epoch, or a statement epoch, below the high-water epoch' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 2; HighWater = 'prior'; HwOver = @{ TrustEpoch = '2' } })) 'AUTHORITY_STALE' 'ROLLBACK_DETECTED' 'AS3'
        $spec = Get-RecAuthSpec 'ROTATION' 'ACTIVE' 'RETIRED 1'; $spec.HwOver = @{ TrustEpoch = '2' }
        $aw = New-AuthWorld $spec; $s1 = $aw.Statements[0]
        $ev = New-NsA4TestOnlyAuthorityCurrentEvidence -AuthorityRevision '1' -StatementSha256 $s1.Sha -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY'
        Assert-Auth (Invoke-Auth $aw @{ StatementPaths = [string[]]@($s1.Path); StatementSignaturePaths = [string[]]@($s1.Sig); CurrentEvidence = $ev }) 'AUTHORITY_STALE' 'ROLLBACK_DETECTED' 'AS8'
    }
    Invoke-Case 'A4V3A-24' 'A4-T76' 'revoked authority key: it cannot sign at or after its boundary; its earlier statement stays auditable history' -NeedsOpenSsh {
        $an = New-AuthAnchor @(@{ Key = $script:K['Auth1']; State = 'REVOKED 2' }, @{ Key = $script:K['Auth2'] })
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 2; Anchor = $an })) 'AUTHORITY_UNTRUSTED' 'KEY_STATE_REFUSED' 'AS6'
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 1; Anchor = (New-AuthAnchor @(@{ Key = $script:K['Auth1']; State = 'REVOKED 1' }, @{ Key = $script:K['Auth2'] })) })) 'AUTHORITY_UNTRUSTED' 'KEY_STATE_REFUSED' 'AS6'
        # Isolating: the revoked key signs a non-head statement at its boundary, and the head is signed by an ACTIVE key.
        $an1 = New-AuthAnchor @(@{ Key = $script:K['Auth1']; State = 'REVOKED 1' }, @{ Key = $script:K['Auth2'] })
        $r = Invoke-Auth (New-AuthWorld @{ Revs = 2; Anchor = $an1; Statements = @(@{}, @{ Key = $script:K['Auth2'] }) }); Assert-Auth $r 'AUTHORITY_UNTRUSTED' 'KEY_STATE_REFUSED' 'AS6'
        Assert-True ($r.Detail.Contains('REVOKED at or before its revision')) "detail: $($r.Detail)"
        $r = Invoke-Auth (New-AuthWorld @{ Revs = 2; Anchor = $an; Statements = @(@{}, @{ Key = $script:K['Auth2'] }) })
        Assert-Auth $r 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        Assert-True ($r.StatementAudit[0] -cmatch 'key-REVOKED crypto-VALID audit-AUDITABLE head-NO$') "audit: $($r.StatementAudit -join ' | ')"
    }
    Invoke-Case 'A4V3A-25' 'A4-T76' 'compromised authority: a compromised key in the anchor epoch quarantines every statement of that epoch' -NeedsOpenSsh {
        foreach ($st in @('COMPROMISED none', 'COMPROMISED 2')) {
            $an = New-AuthAnchor @(@{ Key = $script:K['Auth1']; State = $st }, @{ Key = $script:K['Auth2'] })
            Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 2; Anchor = $an; Statements = @(@{}, @{ Key = $script:K['Auth2'] }) })) 'AUTHORITY_UNTRUSTED' 'AUTHORITY_QUARANTINED' 'AS6'
        }
    }
    Invoke-Case 'A4V3A-26' 'A4-T76, A4-T72' 'unauthorized key replacement: a substituted or reinstating anchor at a recorded revision; an anchor rollback; a replacement signer' -NeedsOpenSsh {
        $aw = New-AuthWorld @{ Revs = 2; HighWater = 'prior' }
        Assert-Auth (Invoke-Auth $aw @{ TrustAnchor = (New-AuthAnchor @(@{ Key = $script:K['Auth1'] }, @{ Key = $script:K['AuthR'] })) }) 'AUTHORITY_UNTRUSTED' 'TRUST_ANCHOR_SUBSTITUTED' 'AS3'
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 2; HighWater = 'prior'; HwOver = @{ AnchorRevision = '2' } })) 'AUTHORITY_STALE' 'ROLLBACK_DETECTED' 'AS3'
        $rev = New-AuthAnchor @(@{ Key = $script:K['Auth1']; State = 'REVOKED 2' }, @{ Key = $script:K['Auth2'] })
        $aw = New-AuthWorld @{ Revs = 2; HighWater = 'prior'; Anchor = $rev; Statements = @(@{}, @{ Key = $script:K['Auth2'] }) }
        Assert-Auth (Invoke-Auth $aw @{ TrustAnchor = (New-AuthAnchor @(@{ Key = $script:K['Auth1'] }, @{ Key = $script:K['Auth2'] })) }) 'AUTHORITY_UNTRUSTED' 'TRUST_ANCHOR_SUBSTITUTED' 'AS3'
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 2; HighWater = 'prior'; Statements = @(@{}, @{ Key = $script:K['AuthR'] }) })) 'AUTHORITY_UNTRUSTED' 'SIGNER_UNTRUSTED' 'AS5'
    }
    Invoke-Case 'A4V3A-27' 'A4-T76, A4-T72' 'unauthenticated recovery: a recovery anchor from a forbidden source or class; a recovery that reopens recorded revisions' {
        $aw = New-AuthWorld (Get-SynAuthSpec)
        foreach ($src in @('CANDIDATE', 'AUTHORITY-STATEMENT', 'EXECUTOR-SETTINGS', 'WRITABLE-FILE', 'GIT-CHECKOUT', 'ONEDRIVE-SYNC', 'UNKNOWN-SOURCE')) {
            $an = New-AuthAnchor @(@{ Key = $script:K['SynAuth']; E = 2 }) -Revision '2' -Epoch '2' -Opened '2' -Transition $histSha -Source $src
            $r = Invoke-Auth $aw @{ TrustAnchor = $an; ProcessRunner = $script:MockGood }; Assert-Auth $r 'AUTHORITY_UNTRUSTED' 'TRUST_ANCHOR_UNTRUSTED' 'AS2'
            if ($src -cne 'UNKNOWN-SOURCE') { Assert-True ($r.Detail.Contains('cannot originate from')) "detail for ${src}: $($r.Detail)" }
        }
        $an = New-AuthAnchor @(@{ Key = $script:K['SynAuth']; E = 2 }) -Revision '2' -Epoch '2' -Opened '2' -Transition $histSha; $an.Class = 'UNAUTHENTICATED'
        Assert-Auth (Invoke-Auth $aw @{ TrustAnchor = $an; ProcessRunner = $script:MockGood }) 'AUTHORITY_UNTRUSTED' 'TRUST_ANCHOR_UNTRUSTED' 'AS2'
        $an = New-AuthAnchor @(@{ Key = $script:K['SynAuth']; E = 2 }) -Revision '2' -Epoch '2' -Opened '2' -Transition $histSha
        $hw = New-NsA4TestOnlyAuthorityHighWater -AuthorityRevision '2' -StatementSha256 $histSha -TrustEpoch '1' -AnchorRevision '1' -AnchorSha256 $histSha `
            -ReferenceSequence '1' -ReferenceSha256 $histSha -KeyStatesSha256 'none' -Source 'TEST-FIXTURE' -Evidence 'TEST-ONLY'
        $r = Invoke-Auth $aw @{ TrustAnchor = $an; HighWater = $hw; ProcessRunner = $script:MockGood }; Assert-Auth $r 'AUTHORITY_STALE' 'ROLLBACK_DETECTED' 'AS3'
        Assert-True ($r.Detail.Contains('cannot reopen')) "detail: $($r.Detail)"
    }
    Invoke-Case 'A4V3A-28' 'A4-T76' 'self-authorized new epoch: declared without the anchor; a wrong transition; an old-epoch signer; a pre-recovery epoch after the boundary' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = @{ 'trust-epoch' = '2'; 'epoch-transition-record-sha256' = $histSha } }) })) 'AUTHORITY_UNTRUSTED' 'EPOCH_UNAUTHORIZED' 'AS6'
        Assert-Auth (Invoke-Auth (New-AuthWorld (Get-RecAuthSpec -HeadSt @{ Over = @{ 'epoch-transition-record-sha256' = $histSha } }))) 'AUTHORITY_UNTRUSTED' 'EPOCH_UNAUTHORIZED' 'AS6'
        Assert-Auth (Invoke-Auth (New-AuthWorld (Get-RecAuthSpec 'COMPROMISE' 'COMPROMISED 2' 'RETIRED 3' -HeadSt @{ Key = $script:K['Auth2'] }))) 'AUTHORITY_UNTRUSTED' 'KEY_EPOCH_MISMATCH' 'AS6'
        Assert-Auth (Invoke-Auth (New-AuthWorld (Get-RecAuthSpec -HeadSt @{ Key = $script:K['Auth1']; Over = @{ 'trust-epoch' = '1'; 'epoch-transition-record-sha256' = 'none' } }))) 'AUTHORITY_UNTRUSTED' 'EPOCH_UNAUTHORIZED' 'AS6'
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 2; Statements = @(@{}, @{ Key = $script:K['AuthR'] }) })) 'AUTHORITY_UNTRUSTED' 'SIGNER_UNTRUSTED' 'AS5'
    }
    Invoke-Case 'A4V3A-29' 'A4-T76, A4-T78' 'owner-controlled recovery through an authenticated new anchor epoch, with no revision or high-water reset (TEST-ONLY)' -NeedsOpenSsh {
        foreach ($s2 in @('COMPROMISED none', 'RETIRED 1')) {
            $aw = New-AuthWorld (Get-RecAuthSpec -S2 $s2); $r = Invoke-Auth $aw
            Assert-Auth $r 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
            Assert-True ($r.TrustEpoch -eq 2 -and $r.AnchorRevision -eq 2 -and $r.StatementAudit[1] -cmatch '^statement-2 \S+ epoch-2 key-ACTIVE crypto-VALID audit-AUDITABLE head-YES$') "audit: $($r.StatementAudit -join ' | ')"
            Assert-AuthPre (Invoke-AuthPre $aw) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P/P5'
        }
        $aw = New-AuthWorld (Get-RecAuthSpec 'COMPROMISE' 'COMPROMISED none'); $r = Invoke-Auth $aw
        Assert-Auth $r 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        Assert-True ($r.StatementAudit[0] -cmatch 'epoch-1 key-COMPROMISED crypto-VALID audit-QUARANTINED head-NO$') "quarantined history is not reported: $($r.StatementAudit -join ' | ')"
    }
    Invoke-Case 'A4V3A-30' 'A4-T76, A4-T78' 're-approval required after an epoch change: at the statement chain, and at the epoch-aware verifier' -NeedsOpenSsh {
        $carry = @{}; foreach ($k in $epoch1Over.Keys) { $carry[$k] = $epoch1Over[$k] }; $carry['current-approval-id'] = $o4
        Assert-Auth (Invoke-Auth (New-AuthWorld (Get-RecAuthSpec -Rev1Over $carry))) 'AUTHORITY_INVALID' 'REAPPROVAL_REQUIRED' 'AS7'
        $spec = Get-RecAuthSpec 'ROTATION' 'RETIRED 2' 'RETIRED 2'; $spec.World.Reference = @{ Key = $script:K['R1']; Seq = 2; CurrentId = $o2 }
        $over = @{}; foreach ($k in $epoch1Over.Keys) { $over[$k] = $epoch1Over[$k] }; $over['current-approval-id'] = $o1; $spec.Statements[0] = @{ Over = $over }
        $aw = New-AuthWorld $spec
        Assert-Auth (Invoke-Auth $aw) 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        Assert-AuthPre (Invoke-AuthPre $aw) 'STOP' 'APPROVAL_NOT_CURRENT' 'P/P4/V8'
    }
    Invoke-Case 'A4V3A-31' 'A4-T77' 'test-only trust mistakenly offered to production is refused; a forged production-class anchor is refused under both policies' {
        $aw = New-AuthWorld (Get-SynAuthSpec)
        $r = Invoke-Auth $aw @{ Policy = 'Production'; ProcessRunner = $script:MockGood }; Assert-Auth $r 'AUTHORITY_UNTRUSTED' 'TEST_ONLY_TRUST_REFUSED' 'AS2'
        $a = Get-AuthArgs $aw @{ ProcessRunner = $script:MockGood }; $a.Remove('Policy')
        Assert-Auth (Invoke-NsA4AuthorityStatementVerification @a) 'AUTHORITY_UNTRUSTED' 'TEST_ONLY_TRUST_REFUSED' 'AS2'
        $sk = New-AuthAnchor @(@{ Key = $script:K['SkAuth'] }) -Source 'PARADOX-OWNER-STORE'; $sk.Class = 'INDEPENDENTLY-AUTHENTICATED'
        foreach ($p in @('Production', 'TestOnly')) { Assert-Auth (Invoke-Auth $aw @{ TrustAnchor = $sk; Policy = $p; ProcessRunner = $script:MockGood }) 'AUTHORITY_UNTRUSTED' 'TRUST_ANCHOR_UNTRUSTED' 'AS2' }
        $forgedEv = New-NsA4TestOnlyAuthorityCurrentEvidence -AuthorityRevision '1' -StatementSha256 $aw.Head.Sha -Source 'PARADOX-OWNER-STORE' -Evidence 'forged'; $forgedEv.Class = 'INDEPENDENTLY-AUTHENTICATED'
        Assert-Auth (Invoke-Auth $aw @{ CurrentEvidence = $forgedEv; ProcessRunner = $script:MockGood }) 'AUTHORITY_UNTRUSTED' 'EVIDENCE_UNTRUSTED' 'AS3'
        Assert-True (-not (Get-Command Invoke-NsA4TestOnlyAuthorityPreflight).Parameters.ContainsKey('Policy')) 'the test-only composition exposes a policy parameter'
    }
    Invoke-Case 'A4V3A-32' 'A4-T77' 'missing production authority: production ends AUTHORITY_UNAVAILABLE; the production preflight, gate and resolver are unchanged' {
        $aw = New-AuthWorld (Get-SynAuthSpec)
        Assert-Auth (Invoke-Auth $aw @{ Policy = 'Production'; TrustAnchor = $null; ProcessRunner = $script:MockGood }) 'AUTHORITY_UNAVAILABLE' 'PRODUCTION_AUTHORITY_UNAVAILABLE' 'AS1'
        foreach ($n in @('Resolve-NsA4ProductionAuthority', 'Invoke-NsA4Preflight', 'Assert-NsA4Preflight')) { Assert-True ((Get-Command $n).Source -ceq 'NorthstarA4Preflight') "$n is not the preflight module's own" }
        $a = Resolve-NsA4ProductionAuthority -Request $aw.Request
        Assert-True ($a.Status -ceq 'UNAVAILABLE' -and $null -eq $a.ReferenceSha256 -and $null -eq $a.TrustEpoch) 'the production resolver returned authority'
        $p = Invoke-NsA4Preflight -Request $aw.Request
        Assert-True ($p.Outcome -ceq 'NOT_AUTHORIZED' -and $p.Code -ceq 'PRODUCTION_AUTHORITY_UNAVAILABLE' -and -not $p.MayProceed) "production preflight: $($p.Outcome)/$($p.Code)"
        $threw = $false; try { [void](Assert-NsA4Preflight -Request $aw.Request) } catch { $threw = ($_.Exception.Message -like 'STOP: A4 preflight PRODUCTION_AUTHORITY_UNAVAILABLE*') }
        Assert-True $threw 'Assert-NsA4Preflight did not STOP'
    }
    Invoke-Case 'A4V3A-33' 'A4-T71, A4-T28' 'missing ssh-keygen: AUTHORITY_UNAVAILABLE before any statement is read' {
        $aw = New-AuthWorld (Get-SynAuthSpec)
        $req = (Get-PreflightPair $aw.W @{} @{ SshKeygenPath = (Join-Path $aw.W.Dir 'absent\ssh-keygen.exe') }).Request
        Assert-Auth (Invoke-Auth $aw @{ Request = $req }) 'AUTHORITY_UNAVAILABLE' 'TOOL_UNAVAILABLE' 'AS1'
        Assert-Auth (Invoke-Auth $aw @{ Request = (Get-PreflightPair $aw.W @{} @{ SshKeygenPath = '' }).Request }) 'AUTHORITY_UNAVAILABLE' 'TOOL_UNAVAILABLE' 'AS1'
    }
    Invoke-Case 'A4V3A-34' 'A4-T73, A4-T30, A4-T21' 'repeated verification is consistent; a re-signed statement within the run is caught' -NeedsOpenSsh {
        $aw = New-AuthWorld @{ Revs = 2; HighWater = 'prior'; Statements = @(@{}, @{ Key = $script:K['Auth2'] }) }
        $r1 = Invoke-Auth $aw; $r2 = Invoke-Auth $aw
        Assert-Auth $r1 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'; Assert-Auth $r2 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        Assert-True ((@($r1.Inventory) -join "`n") -ceq (@($r2.Inventory) -join "`n") -and $r1.StatementSha256 -ceq $r2.StatementSha256) 'inventories differ between identical verifications'
        Assert-Auth (Invoke-Auth $aw @{ PriorInventory = [string[]]$r1.Inventory }) 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        Write-Signed $aw.Head.Path $aw.Head.Bytes $script:K['Auth2'] 'northstar-a4-authority@1'
        Assert-Auth (Invoke-Auth $aw) 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        Assert-Auth (Invoke-Auth $aw @{ PriorInventory = [string[]]$r1.Inventory }) 'AUTHORITY_INVALID' 'SUBSTITUTION_DETECTED' 'AS10'
    }
    Invoke-Case 'A4V3A-35' 'A4-T72' 'missing or untyped inputs fail closed (anchor, evidence, high-water, request, statement pairs)' {
        $aw = New-AuthWorld (Get-SynAuthSpec); $m = @{ ProcessRunner = $script:MockGood }
        $cases = @(
            @(@{ TrustAnchor = $null }, 'AUTHORITY_UNAVAILABLE', 'TRUST_ANCHOR_MISSING', 'AS1'), @(@{ CurrentEvidence = $null }, 'AUTHORITY_UNAVAILABLE', 'CURRENT_EVIDENCE_MISSING', 'AS1'),
            @(@{ HighWater = $null }, 'AUTHORITY_UNAVAILABLE', 'HIGH_WATER_MISSING', 'AS1'), @(@{ Request = @{ RunId = $script:C.RunId } }, 'AUTHORITY_INVALID', 'REQUEST_INVALID', 'AS1'),
            @(@{ CurrentEvidence = [pscustomobject]@{ AuthorityRevision = '1'; StatementSha256 = $aw.Head.Sha } }, 'AUTHORITY_INVALID', 'INPUT_INVALID', 'AS1'),
            @(@{ TrustAnchor = [pscustomobject]@{ Class = 'TEST-ONLY-SIMULATED' } }, 'AUTHORITY_UNTRUSTED', 'TRUST_ANCHOR_UNTRUSTED', 'AS2'),
            @(@{ StatementSignaturePaths = [string[]]@() }, 'AUTHORITY_UNAVAILABLE', 'INPUT_MISSING', 'AS1'))
        foreach ($c in $cases) { $o = $c[0].Clone(); foreach ($k in $m.Keys) { $o[$k] = $m[$k] }; Assert-Auth (Invoke-Auth $aw $o) $c[1] $c[2] $c[3] }
    }
    Invoke-Case 'A4V3A-36' 'A4-T72' 'trust-anchor form: duplicate key, extra options, unknown or unbounded state, type downgrade, unknown or missing key state, epoch form' {
        $aw = New-AuthWorld (Get-SynAuthSpec); $k = $script:K['SynAuth']; $line = Get-AuthSignerLine $k; $state = Get-AuthStateLine $k
        $bad = @(
            @{ SignerLines = [string[]]@($line, $line); StateLines = [string[]]@($state) },
            @{ SignerLines = [string[]]@($line.Replace('northstar-owner namespaces=', 'northstar-owner cert-authority,namespaces=')) },
            @{ SignerLines = [string[]]@($line.Replace('northstar-owner namespaces=', 'northstar-owner valid-before="20991231",namespaces=')) },
            @{ SignerLines = [string[]]@($line.Replace('"northstar-a4-authority@1"', '"northstar-a4-authority@1,northstar-a4-record@1"')) },
            @{ StateLines = [string[]]@((Get-AuthStateLine $k 1 'SUSPENDED')) }, @{ StateLines = [string[]]@((Get-AuthStateLine $k 1 'REVOKED 01')) },
            @{ StateLines = [string[]]@((Get-AuthStateLine $k 1 'RETIRED')) }, @{ StateLines = [string[]]@((Get-AuthStateLine $k 1 'ACTIVE' 'sk-ssh-ed25519@openssh.com')) },
            @{ StateLines = [string[]]@($state, (Get-AuthStateLine $script:K['SkAuth'])) }, @{ StateLines = [string[]]@() }, @{ StateLines = [string[]]@((Get-AuthStateLine $k 2)) },
            @{ SignerLines = [string[]]@() }, @{ Opened = '2' }, @{ Epoch = '2'; Opened = '2' }, @{ Revision = '01' })
        foreach ($b in $bad) {
            $an = New-AuthAnchor @(@{ Key = $k }) @b
            Assert-Auth (Invoke-Auth $aw @{ TrustAnchor = $an; ProcessRunner = $script:MockGood }) 'AUTHORITY_UNTRUSTED' 'TRUST_ANCHOR_INVALID' 'AS2'
        }
        $script:MockLabel = 'ECDSA'
        try { $r = Invoke-Auth $aw @{ ProcessRunner = $script:MockGood } } finally { $script:MockLabel = 'ED25519-SK' }
        Assert-Auth $r 'AUTHORITY_UNTRUSTED' 'KEY_TYPE_MISMATCH' 'AS5'
    }
    Invoke-Case 'A4V3A-37' 'A4-T72, A4-T73' 'current evidence and high-water provenance: forbidden or unknown sources, classes, empty evidence, malformed values' {
        $aw = New-AuthWorld (Get-SynAuthSpec); $m = $script:MockGood
        $ev = { param($src, $evd) New-NsA4TestOnlyAuthorityCurrentEvidence -AuthorityRevision '1' -StatementSha256 $aw.Head.Sha -Source $src -Evidence $evd }
        foreach ($e in @((& $ev 'WRITABLE-FILE' 'x'), (& $ev 'ONEDRIVE-SYNC' 'x'), (& $ev 'TEST-FIXTURE' ''), (& $ev 'SETTINGS' 'x'))) {
            Assert-Auth (Invoke-Auth $aw @{ CurrentEvidence = $e; ProcessRunner = $m }) 'AUTHORITY_UNTRUSTED' 'EVIDENCE_UNTRUSTED' 'AS3'
        }
        $h = New-NsA4TestOnlyAuthorityHighWater -NoPriorRun -Source 'GIT-CHECKOUT' -Evidence 'x'
        Assert-Auth (Invoke-Auth $aw @{ HighWater = $h; ProcessRunner = $m }) 'AUTHORITY_UNTRUSTED' 'EVIDENCE_UNTRUSTED' 'AS3'
        $e = & $ev 'TEST-FIXTURE' 'x'; $e.AuthorityRevision = '01'
        Assert-Auth (Invoke-Auth $aw @{ CurrentEvidence = $e; ProcessRunner = $m }) 'AUTHORITY_INVALID' 'INPUT_INVALID' 'AS3'
        $h = New-NsA4TestOnlyAuthorityHighWater -AuthorityRevision '1' -StatementSha256 $aw.Head.Sha -TrustEpoch '1' -Source 'TEST-FIXTURE' -Evidence 'x'
        Assert-Auth (Invoke-Auth $aw @{ HighWater = $h; ProcessRunner = $m }) 'AUTHORITY_INVALID' 'INPUT_INVALID' 'AS3'
    }
    Invoke-Case 'A4V3A-38' 'A4-T75' 'explicit authority status: WITHDRAWN authorizes nothing; no other or implicit status is accepted' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = @{ 'status' = 'WITHDRAWN'; 'current-approval-id' = 'none'; 'current-record-sha256' = 'none' } }) })) 'AUTHORITY_INVALID' 'AUTHORITY_WITHDRAWN' 'AS9'
        foreach ($o in @(@{ 'status' = 'DRAFT' }, @{ 'current-approval-id' = 'none'; 'current-record-sha256' = 'none' }, @{ 'status' = 'WITHDRAWN' })) {
            Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = $o }) })) 'AUTHORITY_INVALID' 'SCHEMA_INVALID' 'AS4'
        }
    }
    Invoke-Case 'A4V3A-39' 'A4-T75' 'record trust-anchor and verification provenance bindings: key states, signers, revision, format, verifier and preflight modules' -NeedsOpenSsh {
        foreach ($o in @(@{ 'key-states-sha256' = $histSha }, @{ 'allowed-signers-sha256' = $histSha })) {
            Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = $o }) })) 'AUTHORITY_INVALID' 'BINDING_MISMATCH' 'AS9'
        }
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 2; World = (Get-V2SpecRev 1) })) 'AUTHORITY_INVALID' 'BINDING_MISMATCH' 'AS9'
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ World = @{} })) 'AUTHORITY_INVALID' 'BINDING_MISMATCH' 'AS9'
        foreach ($o in @(@{ 'verifier-module-sha256' = $histSha }, @{ 'preflight-module-sha256' = $histSha })) {
            Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = $o }) })) 'AUTHORITY_INVALID' 'PROVENANCE_MISMATCH' 'AS9'
        }
    }
    Invoke-Case 'A4V3A-40' 'A4-T73' 'no timestamp establishes freshness: a very old issued-utc still verifies; an invalid one is refused' -NeedsOpenSsh {
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = @{ 'issued-utc' = '2000-01-01T00:00:00Z' } }) })) 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Statements = @(@{ Over = @{ 'issued-utc' = '2026-02-30T00:00:00Z' } }) })) 'AUTHORITY_INVALID' 'SCHEMA_INVALID' 'AS4'
    }
    Invoke-Case 'A4V3A-41' 'A4-T77, A4-T48, A4-T35 (static)' 'static: no signing, writes, environment or text reads; no production success; nothing wires it in; base modules byte-identical' {
        $src = [System.IO.File]::ReadAllText($authorityPath)
        foreach ($bad in @("'sign'", '-Y sign', 'ssh-add', '$env:', 'GetEnvironmentVariable', 'Get-Content', 'ReadAllText', 'ReadAllLines', 'ReadAllBytes', 'StreamReader', 'WriteAllBytes',
                           'WriteAllText', 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'Remove-Item', 'Copy-Item', 'Move-Item', 'ProcessStartInfo', 'Start-Process',
                           'ConvertFrom-Json', 'MayProceed = $true', 'Authorized = $true', 'INDEPENDENTLY-AUTHENTICATED', "'VERIFIED'", '[datetime]', 'ParseExact', 'Get-Date')) {
            Assert-True (-not $src.Contains($bad)) "the authority module contains '$bad'"
        }
        Assert-True ($src -cnotmatch "issued-utc'\]\s*-c?(lt|gt|le|ge|eq|ne)") 'the authority module compares a time'
        Assert-True (([regex]::Matches($src, "Outcome = 'AUTHORITY_VERIFIED_TEST_ONLY'")).Count -eq 1 -and
                     $src -cmatch "if \(\`$Policy -ceq 'TestOnly'\) \{\r?\n\s*\`$result\.Outcome = 'AUTHORITY_VERIFIED_TEST_ONLY'") 'the only success is not set solely under the TestOnly policy'
        Assert-True ($src.Contains('$script:ProductionClasses  = @()') -and $src.Contains('$script:ProductionSources  = @()')) 'a production provenance class or source is established'
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($authorityPath, [ref]$null, [ref]$null)
        foreach ($st in $ast.EndBlock.Statements) {
            if ($st -is [System.Management.Automation.Language.FunctionDefinitionAst]) { continue }
            foreach ($c in $st.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true)) {
                Assert-True (@('Set-StrictMode', 'Import-Module', 'Join-Path', 'Export-ModuleMember') -contains $c.GetCommandName()) "top-level command '$($c.GetCommandName())'"
            }
        }
        $rb = [System.IO.File]::ReadAllText($script:RunbookPath); $pre = [System.IO.File]::ReadAllText($preflightPath); $ver = [System.IO.File]::ReadAllText($modulePath)
        foreach ($t in @($rb, $pre, $ver)) { foreach ($n in @('NorthstarA4Authority', 'Invoke-NsA4AuthorityStatementVerification', 'Invoke-NsA4TestOnlyAuthorityPreflight', 'northstar-a4-authority')) { Assert-True (-not $t.Contains($n)) "a production path refers to '$n'" } }
        Assert-True ($script:VerifierSha -ceq $script:BaseVerifierSha -and $script:PreflightSha -ceq $script:BasePreflightSha) 'the verifier or preflight module differs from the merged base'
        $mine = @($script:AuthMod.ExportedFunctions.Keys); $theirs = @((Get-Module NorthstarA4Verifier).ExportedFunctions.Keys) + @($script:PreMod.ExportedFunctions.Keys)
        Assert-True (@($mine | Where-Object { $theirs -contains $_ }).Count -eq 0) 'the authority module shadows a verifier or preflight function'
        # Overlapping fields reuse the verifier's exact definitions.
        $sch = @{}; foreach ($e in @(& $script:AuthMod { (Get-NsA4AuthorityConstants).Schema })) { $sch[$e[0]] = $e[1] }
        $vs = @{}; foreach ($e in @(& $script:Mod { $script:SchemaApproval + $script:SchemaCurrent })) { if (-not $vs.ContainsKey($e[0])) { $vs[$e[0]] = $e[1] } }
        foreach ($f in @('approver-principal', 'signing-key-fingerprint', 'target', 'environment', 'scope', 'a1-reference', 's1-run-id', 'manifest-sha256', 'database-sha256', 'current-approval-id', 'current-record-sha256')) {
            Assert-True ($sch[$f] -ceq $vs[$f]) "statement field '$f' is not defined exactly as the verifier defines it"
        }
        Assert-True (-not (& $script:Mod { $script:AnchorNamespaces }).Contains('northstar-a4-authority@1')) 'the authority namespace is accepted by the record trust anchor'
    }
    Invoke-Case 'A4V3A-42' 'A4-T77, A4-T48 (side effects)' 'no operational side effect after passed, failed, composed or production verifications' -NeedsOpenSsh {
        $aw = New-AuthWorld @{ Revs = 2; HighWater = 'prior' }; $before = Get-Snapshot $aw.W.Dir
        Assert-Auth (Invoke-Auth $aw) 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        Assert-Auth (Invoke-Auth $aw @{ CurrentEvidence = (New-NsA4TestOnlyAuthorityCurrentEvidence -AuthorityRevision '3' -StatementSha256 $histSha -Source 'TEST-FIXTURE' -Evidence 'x') }) 'AUTHORITY_STALE' 'AUTHORITY_STALE' 'AS8'
        Assert-AuthPre (Invoke-AuthPre $aw) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P/P5'
        Assert-Auth (Invoke-Auth $aw @{ Policy = 'Production' }) 'AUTHORITY_UNTRUSTED' 'TEST_ONLY_TRUST_REFUSED' 'AS2'
        Assert-True ((Get-Snapshot $aw.W.Dir) -ceq $before) 'an authority verification changed a file or created state'
    }
    Invoke-Case 'A4V3A-43' 'A4-T71, A4-T28' 'mock process seam: a passing mock, and every failed or unexpected subprocess result refused' {
        $aw = New-AuthWorld (Get-SynAuthSpec)
        $script:MockLabel = 'ED25519'
        try {
            Assert-Auth (Invoke-Auth $aw @{ ProcessRunner = $script:MockGood }) 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
            Assert-AuthPre (Invoke-AuthPre $aw @{ ProcessRunner = $script:MockGood }) 'VERIFIED_TEST_ONLY' 'VERIFIED_TEST_ONLY' 'P/P5'
        } finally { $script:MockLabel = 'ED25519-SK' }
        $runners = @(
            @({ param($f, $a, $b) throw 'TEST-ONLY process start failure' }, 'AUTHORITY_UNAVAILABLE', 'VERIFIER_PROCESS_FAILED'),
            @({ param($f, $a, $b) [pscustomobject]@{ ExitCode = -1; StdOut = ''; StdErr = ''; TimedOut = $true } }, 'AUTHORITY_UNAVAILABLE', 'VERIFIER_PROCESS_FAILED'),
            @({ param($f, $a, $b) [pscustomobject]@{ ExitCode = 255; StdOut = ''; StdErr = 'Could not verify signature.'; TimedOut = $false } }, 'AUTHORITY_INVALID', 'SIGNATURE_INVALID'),
            @({ param($f, $a, $b) [pscustomobject]@{ ExitCode = 0; StdOut = 'Good'; StdErr = ''; TimedOut = $false } }, 'AUTHORITY_INVALID', 'VERIFIER_OUTPUT_UNEXPECTED'),
            @({ param($f, $a, $b) [pscustomobject]@{ ExitCode = 0; StdOut = '' } }, 'AUTHORITY_UNAVAILABLE', 'VERIFIER_PROCESS_FAILED'))
        foreach ($x in $runners) { Assert-Auth (Invoke-Auth $aw @{ ProcessRunner = $x[0] }) $x[1] $x[2] 'AS5' }
    }
    Invoke-Case 'A4V3A-44' 'A4-T76' 'authority key rotation: a retired key''s statement stays history; a retired key cannot sign a new statement' -NeedsOpenSsh {
        $an = New-AuthAnchor @(@{ Key = $script:K['Auth1']; State = 'RETIRED 1' }, @{ Key = $script:K['Auth2'] })
        $r = Invoke-Auth (New-AuthWorld @{ Revs = 2; Anchor = $an; Statements = @(@{}, @{ Key = $script:K['Auth2'] }) })
        Assert-Auth $r 'AUTHORITY_VERIFIED_TEST_ONLY' 'AUTHORITY_VERIFIED_TEST_ONLY' 'GATE'
        Assert-True ($r.StatementAudit[0] -cmatch 'key-RETIRED crypto-VALID audit-AUDITABLE head-NO$') "audit: $($r.StatementAudit -join ' | ')"
        Assert-Auth (Invoke-Auth (New-AuthWorld @{ Revs = 2; Anchor = $an })) 'AUTHORITY_UNTRUSTED' 'KEY_STATE_REFUSED' 'AS6'
        # Isolating: a key retired at the head's own revision is within its boundary, but cannot sign the current statement.
        $an2 = New-AuthAnchor @(@{ Key = $script:K['Auth1']; State = 'RETIRED 2' }, @{ Key = $script:K['Auth2'] })
        $r = Invoke-Auth (New-AuthWorld @{ Revs = 2; Anchor = $an2 }); Assert-Auth $r 'AUTHORITY_UNTRUSTED' 'KEY_STATE_REFUSED' 'AS6'
        Assert-True ($r.Detail.Contains('not signed by an ACTIVE authority key')) "detail: $($r.Detail)"
    }
    Invoke-Case 'A4V3A-45' 'A4-T77, A4-T65' 'the runbook gate is unchanged: an A4 procedure still STOPs with the authority module beside the reviewed modules' -NeedsOpenSsh {
        Assert-True ([System.IO.File]::Exists((Join-Path $script:ModuleDir 'NorthstarA4Authority.psm1'))) 'the authority module is not in the module directory'
        $fx = New-RbFixture
        $r = Invoke-RbScript $fx 'mp' (& $mpBody $fx) -Env @{ NORTHSTAR_A4_AUTHORITY = 'TEST-ONLY attempted override'; NORTHSTAR_A4_AUTHORITY_STATEMENT = 'TEST-ONLY' }
        Assert-RbPreRunStop $r 'PRODUCTION_AUTHORITY_UNAVAILABLE'
    }
} finally {
    # Remove every test key and synthetic world; nothing is retained.
    $removed = $false
    try {
        Get-ChildItem -LiteralPath $script:Root -Recurse -Force | Where-Object { -not $_.PSIsContainer } | ForEach-Object { $_.Attributes = 'Normal' }
        Remove-Item -LiteralPath $script:Root -Recurse -Force
        $removed = -not (Test-Path -LiteralPath $script:Root)
    } catch { $removed = $false }
    [void]$script:Results.Add([pscustomobject]@{ Id = 'A4V1-90'; Scenarios = 'A4-T48 (cleanup)'; Name = 'temporary keys and worlds removed'; Status = $(if ($removed) { 'PASS' } else { 'FAIL' }); Note = $(if ($removed) { '' } else { 'test directory not removed' }) })
}

# --- Report ----------------------------------------------------------------------------------------------
$script:Results | Format-Table -AutoSize -Wrap Id, Status, Scenarios, Name, Note | Out-String -Width 220 | Write-Output
$pass = @($script:Results | Where-Object { $_.Status -eq 'PASS' }).Count
$fail = @($script:Results | Where-Object { $_.Status -eq 'FAIL' }).Count
$notRun = @($script:Results | Where-Object { $_.Status -eq 'NOT RUN' }).Count
$kgInfo = if ($script:Kg) { $script:Kg } else { 'not available' }
Write-Output ("A4-V1, A4-V2A, A4-V2B-1, A4-V2B-2 and A4-V3A tests: {0} total, {1} PASS, {2} FAIL, {3} NOT RUN. ssh-keygen: {4}. PowerShell {5}. Console input preamble: {6} bytes." -f $script:Results.Count, $pass, $fail, $notRun, $kgInfo, $PSVersionTable.PSVersion, $script:InputPreamble)
if ($Only) { Write-Output 'FILTERED RUN (-Only): not a full acceptance run.' }
if ($fail -gt 0) { exit 1 }
if ($notRun -gt 0 -or $Only) { exit 2 }
exit 0
