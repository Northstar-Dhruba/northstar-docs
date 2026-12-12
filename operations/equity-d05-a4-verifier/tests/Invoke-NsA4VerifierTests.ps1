#Requires -Version 5.1
<#
.SYNOPSIS
    A4-V1 and A4-V2A synthetic acceptance tests for NorthstarA4Verifier.psm1 and
    NorthstarA4Preflight.psm1. TEST-ONLY.

.DESCRIPTION
    Every key, record, reference, manifest and signature used here is synthetic and TEST-ONLY.

    - Software test keys are generated with ssh-keygen in a new temporary directory, are accepted
      only under the verifier's TestOnly policy, and are deleted when the run ends. They are never
      written to the repository, never added to any SSH agent, and never printed.
    - Security-key (sk) behaviour cannot be produced without a physical device. It is simulated by
      synthetic sk public keys and a mocked process runner; no physical FIDO2 test is performed.
    - Nothing is written outside the temporary test directory.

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

function ConvertTo-ObjectBytes {
    param([string]$FormatKey, $Pairs, [scriptblock]$LineMutate)
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("$FormatKey 1")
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

    # Trust anchor (TEST-MOCK authority).
    $anchorSpec = @(Get-Opt $Spec 'Anchor' @(@{ Key = $script:K['Owner']; State = 'ACTIVE' }, @{ Key = $script:K['Backup']; State = 'ACTIVE' }))
    $signerLines = New-Object System.Collections.Generic.List[string]
    $stateLines = New-Object System.Collections.Generic.List[string]
    foreach ($a in $anchorSpec) {
        $signerLines.Add(('northstar-owner namespaces="{0}" {1} {2}' -f $script:Ns, $a.Key.Type, $a.Key.Blob))
        $stateLines.Add(('{0} {1}' -f $a.Key.Fingerprint, $a.State))
    }
    $slm = Get-Opt $Spec 'SignerLineMutate' $null; if ($slm) { & $slm $signerLines }
    $sgm = Get-Opt $Spec 'StateLineMutate' $null; if ($sgm) { & $sgm $stateLines }
    $signersBytes = $script:Ascii.GetBytes((($signerLines.ToArray()) -join "`n") + "`n")
    $statesBytes = $script:Ascii.GetBytes((($stateLines.ToArray()) -join "`n") + "`n")
    $w.SignersPath = Join-Path $dir 'allowed_signers'; [System.IO.File]::WriteAllBytes($w.SignersPath, $signersBytes)
    $w.StatesPath = Join-Path $dir 'key-states.txt'; [System.IO.File]::WriteAllBytes($w.StatesPath, $statesBytes)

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
        if ((Get-Opt $rs 'Type' 'APPROVAL') -eq 'APPROVAL') { $pairs = Get-ApprovalPairs $rs.Id $seq $prev (Get-Opt $rs 'Supersedes' 'none') $claim.Fingerprint }
        else { $pairs = Get-RevocationPairs $rs.Id $seq $prev $rs.Revokes $claim.Fingerprint }
        $bytes = ConvertTo-ObjectBytes 'northstar-a4-record' $pairs (Get-Opt $rs 'LineMutate' $null)
        $mb = Get-Opt $rs 'MutateBytes' $null; if ($mb) { $bytes = & $mb $bytes }
        $path = Join-Path $dir ('{0}-{1}.a4.txt' -f ($i + 1), $rs.Id)
        Write-Signed $path $bytes (Get-Opt $rs 'SignKey' $key) (Get-Opt $rs 'Namespace' 'northstar-a4-record@1')
        $psb = Get-Opt $rs 'PostSignBytes' $null; if ($psb) { [System.IO.File]::WriteAllBytes($path, (& $psb $bytes)) }
        $pss = Get-Opt $rs 'PostSignSig' $null; if ($pss) { [System.IO.File]::WriteAllBytes("$path.sig", (& $pss ([System.IO.File]::ReadAllBytes("$path.sig")))) }
        $sha = Get-Sha $bytes
        [void]$w.Records.Add(@{ Id = $rs.Id; Path = $path; Sig = "$path.sig"; Sha = $sha; Seq = $seq; Bytes = $bytes })
        $prevSha = $sha
    }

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
        -ExpectedSignerLines $expSigners -ExpectedKeyStateLines $expStates -AuthorityKind (Get-Opt $Spec 'AnchorKind' 'TEST-MOCK') -AuthorityEvidence 'TEST-ONLY mock trust-anchor publication'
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
        DecisionReference = 'TEST-ONLY-AUTHORITY-DECISION-0001'; AuthorityRevision = '1'; ResolvedBy = 'TEST-ONLY simulated resolver'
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

# --- Keys for the whole run ------------------------------------------------------------------------------

$script:K = @{}
try {
    if ($script:Kg) {
        $script:K['Owner'] = New-TestKey 'owner-test-only' 'ed25519'
        $script:K['Backup'] = New-TestKey 'backup-test-only' 'ecdsa'
        $script:K['Untrusted'] = New-TestKey 'untrusted-test-only' 'ed25519'
        $script:K['Rsa'] = New-TestKey 'rsa-test-only' 'rsa'
    }
    $script:K['SkA'] = New-SyntheticKey 'sk-primary-synthetic' 'ed25519-sk' 7
    $script:K['SkB'] = New-SyntheticKey 'sk-backup-synthetic' 'ecdsa-sk' 9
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
    Invoke-Case 'A4V1-22' 'A4-T23' 'record signed by a REVOKED key' -NeedsOpenSsh {
        $w = New-World @{ Anchor = @(@{ Key = $script:K['Owner']; State = 'ACTIVE' }, @{ Key = $script:K['Backup']; State = 'REVOKED' })
            Records = @(@{ Id = 'a4-20261213-001'; Key = $script:K['Backup'] }) }
        Assert-Result (Invoke-World $w) 'REFUSED' 'KEY_STATE_REFUSED' 'V6'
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
    Invoke-Case 'A4V2A-18' 'A4-T15' 'high-water rollback from the protected (simulated) high-water' -NeedsOpenSsh {
        $w = New-World
        $p = Get-PreflightPair $w @{ HighWaterNoPriorRun = $false; HighWaterSequence = '2'; HighWaterSha256 = (Get-Sha ($script:Ascii.GetBytes('TEST-ONLY r2'))) }
        Assert-Pre (Invoke-Pre $w $p) 'STOP' 'ROLLBACK_DETECTED' 'P4/V13'
    }
    Invoke-Case 'A4V2A-19' 'A4-T13' 'valid but superseded approval' -NeedsOpenSsh {
        $w = New-World @{ Records = @(@{ Id = 'a4-20261213-001' }, @{ Id = 'a4-20261213-002'; Supersedes = 'a4-20261213-001' }); Reference = @{ CurrentId = 'a4-20261213-001' } }
        Assert-Pre (Invoke-Pre $w (Get-PreflightPair $w)) 'STOP' 'APPROVAL_NOT_CURRENT' 'P4/V9'
    }
    Invoke-Case 'A4V2A-20' 'A4-T23' 'revoked signing key' -NeedsOpenSsh {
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
    Invoke-Case 'A4V2A-28' 'A4-T48 (side effects)' 'no operational side effect after a failed or a passed preflight' -NeedsOpenSsh {
        $w = New-World; $before = Get-Snapshot $w.Dir
        $fail = Invoke-Pre $w (Get-PreflightPair $w @{ HighWaterNoPriorRun = $false; HighWaterSequence = '9'; HighWaterSha256 = (Get-Sha ($script:Ascii.GetBytes('x'))) })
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
Write-Output ("A4-V1 and A4-V2A tests: {0} total, {1} PASS, {2} FAIL, {3} NOT RUN. ssh-keygen: {4}. PowerShell {5}. Console input preamble: {6} bytes." -f $script:Results.Count, $pass, $fail, $notRun, $kgInfo, $PSVersionTable.PSVersion, $script:InputPreamble)
if ($Only) { Write-Output 'FILTERED RUN (-Only): not a full acceptance run.' }
if ($fail -gt 0) { exit 1 }
if ($notRun -gt 0 -or $Only) { exit 2 }
exit 0
