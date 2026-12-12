#Requires -Version 5.1
<#
.SYNOPSIS
    A4-V1: the isolated verifier for signed EI7E-D05 A4 approval records.

.DESCRIPTION
    ENGINEERING SLICE A4-V1 -- NOT INTEGRATED, NOT AUTHORIZED FOR OPERATIONAL USE.

    Implements the record contract, the exact-byte rules EB1 to EB7, the
    trust-anchor rules TA1 to TA8 and the verification steps V1 to V11, V13 and
    V14 of the C1-5 Signed A4 Custody Implementation and Acceptance Package
    (northstar-docs, product/). V12 (custody receipt) is not part of this slice.

    Trust boundary:
      - Authenticity: OpenSSH SSHSIG signatures, verified by `ssh-keygen -Y verify`
        against a separately supplied trust anchor.
      - Currency: a separately supplied, independently authenticated
        current-approval reference (sequence and SHA-256).
      - Nothing in a candidate record is ever trusted as authority.

    In this slice no production authority kind is established, so the
    production policy can end at most NOT_AUTHORIZED, never VERIFIED.
    Software (test) keys and the TEST-MOCK authority are accepted only under the
    explicit TestOnly policy, whose success outcome is VERIFIED_TEST_ONLY.

    Importing this module defines functions and constants only. It starts no
    process and reads or writes no file.
#>

Set-StrictMode -Version 2.0

# --- Constants (C1-5 package, sections 5 and 6.8) ---------------------------------------------

$script:A4Principal        = 'northstar-owner'
$script:NsRecord           = 'northstar-a4-record@1'
$script:NsReceipt          = 'northstar-a4-receipt@1'
$script:NsCurrent          = 'northstar-a4-current@1'
$script:AnchorNamespaces   = 'northstar-a4-record@1,northstar-a4-receipt@1,northstar-a4-current@1'
$script:ProductionKeyTypes = @('sk-ssh-ed25519@openssh.com', 'sk-ecdsa-sha2-nistp256@openssh.com')
$script:TestOnlyKeyTypes   = @('ssh-ed25519', 'ecdsa-sha2-nistp256')
$script:ProductionAuthorityKinds = @()    # none is established in A4-V1
$script:TestAuthorityKind  = 'TEST-MOCK'
$script:MaxRecordBytes     = 8192
$script:MaxSignatureBytes  = 4096
$script:MaxAnchorBytes     = 65536
$script:MaxManifestBytes   = 1048576
$script:MaxInputBytes      = 1048576
$script:ProcessTimeoutMs   = 60000

$script:LabelOfType = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([System.StringComparer]::Ordinal)
$script:LabelOfType.Add('sk-ssh-ed25519@openssh.com', 'ED25519-SK')
$script:LabelOfType.Add('sk-ecdsa-sha2-nistp256@openssh.com', 'ECDSA-SK')
$script:LabelOfType.Add('ssh-ed25519', 'ED25519')
$script:LabelOfType.Add('ecdsa-sha2-nistp256', 'ECDSA')

$script:RxHex      = '^[0-9a-f]{64}$'
$script:RxHexUpper = '^[0-9A-F]{64}$'
$script:RxHexNone  = '^([0-9a-f]{64}|none)$'
$script:RxAid      = '^a4-[0-9]{8}-[0-9]{3}$'
$script:RxAidNone  = '^(a4-[0-9]{8}-[0-9]{3}|none)$'
$script:RxRid      = '^a4c-[0-9]{8}-[0-9]{3}$'
$script:RxSeq      = '^[1-9][0-9]{0,8}$'
$script:RxFp       = '^SHA256:[A-Za-z0-9+/]{43}$'
$script:RxUtc      = '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$'
$script:RxRunId    = '^northstar-od7-[a-z0-9]+-[0-9]{8}t[0-9]{6}z-[0-9a-f]{8}$'
$script:RxImage    = '^sha256:[0-9a-f]{64}$'
$script:RxRev      = '^[0-9a-f]{40}$'
$script:RxVolume   = '^[A-Za-z0-9][A-Za-z0-9_.-]+$'
$script:RxDir      = '^[A-Za-z]:\\[^"*?]*[^\\ ]$'
$script:RxFile     = '^[A-Za-z0-9][A-Za-z0-9._-]*$'
$script:RxSize     = '^(0|[1-9][0-9]{0,17})$'
$script:RxAny      = '^.+$'

# Field schemas, in the exact order of the package (sections 5.3 and 5.6). A value of the form
# '=<text>' is a fixed literal; otherwise it is a regular expression, matched case-sensitively.
$script:SchemaApproval = @(
    @('record-type', '=APPROVAL'), @('approval-id', $script:RxAid), @('sequence', $script:RxSeq),
    @('previous-record-sha256', $script:RxHexNone), @('status', '=APPROVED'), @('supersedes', $script:RxAidNone),
    @('approver-principal', '=northstar-owner'), @('approved-utc', $script:RxUtc), @('signing-key-fingerprint', $script:RxFp),
    @('scope', '=SYNTHETIC'), @('content-profile', '=northstar.equity-sealed-journey-profile/1'),
    @('manifest-format', '=northstar.equity-sealed-database-manifest/1'), @('environment', '=PARADOX'),
    @('target', '=equity-d05-sealed-synthetic'), @('a1-reference', $script:RxAny), @('s1-run-id', $script:RxRunId),
    @('s1-capture-path', $script:RxAny), @('s1-image-id', $script:RxImage), @('t1-source-revision', $script:RxRev),
    @('served-volume', $script:RxVolume), @('served-volume-anchor-sha256', $script:RxHex),
    @('manifest-directory', $script:RxDir), @('manifest-file-name', $script:RxFile), @('manifest-sha256', $script:RxHex),
    @('database-file-name', '=equity.sqlite3'), @('database-size-bytes', $script:RxSize), @('database-sha256', $script:RxHex),
    @('schema-sha256', $script:RxHex)
)
$script:SchemaRevocation = @(
    @('record-type', '=REVOCATION'), @('approval-id', $script:RxAid), @('sequence', $script:RxSeq),
    @('previous-record-sha256', $script:RxHexNone), @('status', '=REVOKED'), @('revokes', $script:RxAid),
    @('approver-principal', '=northstar-owner'), @('approved-utc', $script:RxUtc), @('signing-key-fingerprint', $script:RxFp),
    @('reason-reference', $script:RxAny)
)
$script:SchemaCurrent = @(
    @('reference-id', $script:RxRid), @('reference-sequence', $script:RxSeq), @('previous-reference-sha256', $script:RxHexNone),
    @('target', '=equity-d05-sealed-synthetic'), @('current-approval-id', $script:RxAidNone),
    @('current-record-sha256', $script:RxHexNone), @('chain-head-sequence', $script:RxSeq),
    @('chain-head-record-sha256', $script:RxHex), @('approver-principal', '=northstar-owner'),
    @('signing-key-fingerprint', $script:RxFp), @('issued-utc', $script:RxUtc)
)

# --- Typed refusals ------------------------------------------------------------------------------

function New-NsA4Refusal {
    # A refusal carried as an exception, so that every check fails closed. Detail never holds a path,
    # key material or record content beyond field names.
    param([string]$Code, [string]$Step, [string]$Detail)
    $e = New-Object System.Exception ("A4 refusal $Code at ${Step}: $Detail")
    $e.Data['NsA4Code'] = $Code
    $e.Data['NsA4Step'] = $Step
    $e.Data['NsA4Detail'] = $Detail
    return $e
}

function Stop-NsA4 {
    param([string]$Code, [string]$Step, [string]$Detail)
    throw (New-NsA4Refusal -Code $Code -Step $Step -Detail $Detail)
}

# --- Bytes and hashing (EB1 to EB3, EB7) ----------------------------------------------------------

function Get-NsA4Sha256Hex {
    param([byte[]]$Bytes)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { $h = $sha.ComputeHash($Bytes) } finally { $sha.Dispose() }
    $sb = New-Object System.Text.StringBuilder 64
    foreach ($b in $h) { [void]$sb.Append($b.ToString('x2')) }
    return $sb.ToString()
}

function Read-NsA4InputBytes {
    # EB1: one read of the exact bytes. The path must be absolute and name a plain file (no
    # directory, no reparse point); its size is bounded before it is read.
    param([string]$Path, [string]$What, [int]$MaxBytes, [string]$Step)
    if ([string]::IsNullOrWhiteSpace($Path)) { Stop-NsA4 'INPUT_MISSING' $Step "$What is not supplied" }
    if (-not [System.IO.Path]::IsPathRooted($Path) -or $Path -match '^\\\\' -or $Path.Contains('"')) { Stop-NsA4 'INPUT_INVALID' $Step "$What is not an absolute local path" }
    if (-not [System.IO.File]::Exists($Path)) { Stop-NsA4 'INPUT_MISSING' $Step "$What does not exist" }
    $attr = [System.IO.File]::GetAttributes($Path)
    if (($attr -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { Stop-NsA4 'INPUT_INVALID' $Step "$What is a reparse point" }
    $fs = New-Object System.IO.FileStream($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read)
    try {
        if ($fs.Length -gt $MaxBytes) { Stop-NsA4 'INPUT_INVALID' $Step "$What is larger than $MaxBytes bytes" }
        $buf = New-Object byte[] ([int]$fs.Length)
        $off = 0
        while ($off -lt $buf.Length) {
            $n = $fs.Read($buf, $off, $buf.Length - $off)
            if ($n -le 0) { Stop-NsA4 'INPUT_INVALID' $Step "$What changed size while being read" }
            $off += $n
        }
        if ($fs.ReadByte() -ne -1) { Stop-NsA4 'INPUT_INVALID' $Step "$What changed size while being read" }
    } finally { $fs.Dispose() }
    return ,$buf
}

function Get-NsA4CanonicalLines {
    # EB2: the canonical rules of package section 5.2, checked on bytes before any decoding:
    # only 0x0A and 0x20 to 0x7E; non-empty; ends in LF; no empty line. Returns the lines.
    param([byte[]]$Bytes, [int]$MaxBytes, [string]$What, [string]$Step)
    if ($null -eq $Bytes -or $Bytes.Length -eq 0) { Stop-NsA4 'ENCODING_INVALID' $Step "$What is empty" }
    if ($Bytes.Length -gt $MaxBytes) { Stop-NsA4 'ENCODING_INVALID' $Step "$What exceeds $MaxBytes bytes" }
    $prev = 10
    for ($i = 0; $i -lt $Bytes.Length; $i++) {
        $b = $Bytes[$i]
        if ($b -eq 10) {
            if ($prev -eq 10) { Stop-NsA4 'ENCODING_INVALID' $Step "$What has an empty line" }
        } elseif ($b -lt 32 -or $b -gt 126) {
            Stop-NsA4 'ENCODING_INVALID' $Step ("$What has a byte outside ASCII 0x20-0x7E and LF (0x{0:X2} at offset $i)" -f $b)
        }
        $prev = $b
    }
    if ($Bytes[$Bytes.Length - 1] -ne 10) { Stop-NsA4 'ENCODING_INVALID' $Step "$What does not end in LF" }
    $text = [System.Text.Encoding]::ASCII.GetString($Bytes, 0, $Bytes.Length - 1)
    return ,($text.Split([char]10))
}

function Split-NsA4Line {
    # A '<key> <value>' line: the key, exactly one space, then a value with no leading or trailing
    # space and none of '<', '>', '|'.
    param([string]$Line, [string]$What, [string]$Step)
    if ($Line -cnotmatch '^([a-z0-9][a-z0-9-]*) ([^ ].*)$') { Stop-NsA4 'ENCODING_INVALID' $Step "$What has a line that is not '<key> <value>'" }
    $k = $Matches[1]; $v = $Matches[2]
    if ($v.EndsWith(' ')) { Stop-NsA4 'ENCODING_INVALID' $Step "$What has trailing space in '$k'" }
    if ($v.IndexOfAny([char[]]'<>|') -ge 0) { Stop-NsA4 'ENCODING_INVALID' $Step "$What has a forbidden character in '$k'" }
    return @($k, $v)
}

function Test-NsA4Utc {
    param([string]$Value)
    $parsed = [datetime]::MinValue
    return [datetime]::TryParseExact($Value, "yyyy-MM-dd'T'HH:mm:ss'Z'", [System.Globalization.CultureInfo]::InvariantCulture,
        [System.Globalization.DateTimeStyles]::AdjustToUniversal -bor [System.Globalization.DateTimeStyles]::AssumeUniversal, [ref]$parsed)
}

function ConvertFrom-NsA4Object {
    # Package sections 5.2, 5.3 and 5.6: the format line, then exactly the schema's fields in order.
    # Kind: RECORD (APPROVAL or REVOCATION) or CURRENT. Returns an ordered dictionary of fields.
    param([byte[]]$Bytes, [ValidateSet('RECORD', 'CURRENT')][string]$Kind, [string]$What, [string]$Step)
    $lines = Get-NsA4CanonicalLines -Bytes $Bytes -MaxBytes $script:MaxRecordBytes -What $What -Step $Step
    $pairs = @(foreach ($l in $lines) { ,(Split-NsA4Line -Line $l -What $What -Step $Step) })
    $formatKey = if ($Kind -eq 'RECORD') { 'northstar-a4-record' } else { 'northstar-a4-current' }
    if ($pairs[0][0] -cne $formatKey) { Stop-NsA4 'SCHEMA_INVALID' $Step "$What does not begin with the '$formatKey' format line" }
    if ($pairs[0][1] -cne '1') { Stop-NsA4 'SCHEMA_INVALID' $Step "$What has an unsupported format version" }
    if ($Kind -eq 'CURRENT') { $schema = $script:SchemaCurrent }
    else {
        if ($pairs.Count -lt 2 -or $pairs[1][0] -cne 'record-type') { Stop-NsA4 'SCHEMA_INVALID' $Step "$What has no record-type after the format line" }
        switch -CaseSensitive ($pairs[1][1]) {
            'APPROVAL'   { $schema = $script:SchemaApproval }
            'REVOCATION' { $schema = $script:SchemaRevocation }
            default      { Stop-NsA4 'SCHEMA_INVALID' $Step "$What has an unknown record-type" }
        }
    }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    for ($i = 1; $i -lt $pairs.Count; $i++) {
        if (-not $seen.Add($pairs[$i][0])) { Stop-NsA4 'SCHEMA_INVALID' $Step "$What repeats the field '$($pairs[$i][0])'" }
    }
    if (($pairs.Count - 1) -ne $schema.Count) { Stop-NsA4 'SCHEMA_INVALID' $Step "$What has $($pairs.Count - 1) fields; the schema has $($schema.Count)" }
    $fields = [ordered]@{}
    for ($i = 0; $i -lt $schema.Count; $i++) {
        $key = $schema[$i][0]; $rule = $schema[$i][1]; $pair = $pairs[$i + 1]
        if ($pair[0] -cne $key) { Stop-NsA4 'SCHEMA_INVALID' $Step "$What field $($i + 1) is '$($pair[0])'; expected '$key'" }
        if ($rule.StartsWith('=')) {
            if ($pair[1] -cne $rule.Substring(1)) { Stop-NsA4 'SCHEMA_INVALID' $Step "$What field '$key' has an unexpected value" }
        } elseif ($pair[1] -cnotmatch $rule) { Stop-NsA4 'SCHEMA_INVALID' $Step "$What field '$key' is malformed" }
        $fields[$key] = $pair[1]
    }
    foreach ($tk in @('approved-utc', 'issued-utc')) {
        if ($fields.Contains($tk) -and -not (Test-NsA4Utc $fields[$tk])) { Stop-NsA4 'SCHEMA_INVALID' $Step "$What field '$tk' is not a valid UTC time" }
    }
    if ($Kind -eq 'RECORD') {
        $isFirst = ($fields['sequence'] -ceq '1')
        if ($isFirst -ne ($fields['previous-record-sha256'] -ceq 'none')) { Stop-NsA4 'SCHEMA_INVALID' $Step "${What}: previous-record-sha256 must be 'none' exactly when sequence is 1" }
        if ($fields['record-type'] -ceq 'APPROVAL') {
            if ($fields['supersedes'] -ceq $fields['approval-id']) { Stop-NsA4 'SCHEMA_INVALID' $Step "$What supersedes itself" }
            if ($fields['s1-capture-path'] -cne ($fields['s1-run-id'] + '/s1-capture/candidate-manifest.json')) { Stop-NsA4 'SCHEMA_INVALID' $Step "$What field 's1-capture-path' does not match its s1-run-id" }
        } elseif ($fields['revokes'] -ceq $fields['approval-id']) { Stop-NsA4 'SCHEMA_INVALID' $Step "$What revokes itself" }
    } else {
        if (($fields['reference-sequence'] -ceq '1') -ne ($fields['previous-reference-sha256'] -ceq 'none')) { Stop-NsA4 'SCHEMA_INVALID' $Step "${What}: previous-reference-sha256 must be 'none' exactly when reference-sequence is 1" }
        if (($fields['current-approval-id'] -ceq 'none') -ne ($fields['current-record-sha256'] -ceq 'none')) { Stop-NsA4 'SCHEMA_INVALID' $Step "${What}: current-approval-id and current-record-sha256 must both be 'none' or both be set" }
    }
    return $fields
}

function Assert-NsA4SignatureBytes {
    # EB5: an opaque, armoured SSHSIG of bounded size, passed on unchanged.
    param([byte[]]$Bytes, [string]$What, [string]$Step)
    [void](Get-NsA4CanonicalLines -Bytes $Bytes -MaxBytes $script:MaxSignatureBytes -What $What -Step $Step)
    $text = [System.Text.Encoding]::ASCII.GetString($Bytes)
    if (-not $text.StartsWith("-----BEGIN SSH SIGNATURE-----`n", [System.StringComparison]::Ordinal) -or
        -not $text.EndsWith("-----END SSH SIGNATURE-----`n", [System.StringComparison]::Ordinal)) {
        Stop-NsA4 'SIGNATURE_INVALID' $Step "$What is not an armoured SSH signature"
    }
}

# --- Trust anchor (TA1 to TA8) -------------------------------------------------------------------

function Get-NsA4KeyBlobFingerprint {
    # TA5: SHA256: plus the unpadded base64 of the SHA-256 of the decoded key blob; also returns the
    # key type embedded in the blob.
    param([string]$Blob, [string]$Step)
    try { $raw = [System.Convert]::FromBase64String($Blob) } catch { Stop-NsA4 'TRUST_ANCHOR_INVALID' $Step 'a trusted key blob is not valid base64' }
    if ($raw.Length -lt 4) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $Step 'a trusted key blob is truncated' }
    $len = ([int]$raw[0] -shl 24) -bor ([int]$raw[1] -shl 16) -bor ([int]$raw[2] -shl 8) -bor [int]$raw[3]
    if ($len -le 0 -or $len -gt 64 -or (4 + $len) -gt $raw.Length) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $Step 'a trusted key blob has no valid key type' }
    $embedded = [System.Text.Encoding]::ASCII.GetString($raw, 4, $len)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { $h = $sha.ComputeHash($raw) } finally { $sha.Dispose() }
    return @{ Type = $embedded; Fingerprint = ('SHA256:' + [System.Convert]::ToBase64String($h).TrimEnd('=')) }
}

function Read-NsA4TrustAnchor {
    # V2 with TA2 to TA7. Returns a dictionary fingerprint -> @{ Type; Label; State; RetiredAfter }.
    param($Anchor, [byte[]]$SignersBytes, [byte[]]$StatesBytes, [string]$KeyPolicy)
    $step = 'V2'
    if ((Get-NsA4Sha256Hex $SignersBytes) -cne $Anchor.ExpectedAllowedSignersSha256) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'allowed_signers SHA-256 differs from the trusted value' }
    if ((Get-NsA4Sha256Hex $StatesBytes) -cne $Anchor.ExpectedKeyStatesSha256) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'key-states SHA-256 differs from the trusted value' }
    $signerLines = Get-NsA4CanonicalLines -Bytes $SignersBytes -MaxBytes $script:MaxAnchorBytes -What 'allowed_signers' -Step $step
    $stateLines = Get-NsA4CanonicalLines -Bytes $StatesBytes -MaxBytes $script:MaxAnchorBytes -What 'key-states' -Step $step
    $expSigners = @($Anchor.ExpectedSignerLines); $expStates = @($Anchor.ExpectedKeyStateLines)
    if ($signerLines.Count -ne $expSigners.Count) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'allowed_signers lines differ from the trusted lines' }
    for ($i = 0; $i -lt $signerLines.Count; $i++) { if ($signerLines[$i] -cne [string]$expSigners[$i]) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'allowed_signers lines differ from the trusted lines' } }
    if ($stateLines.Count -ne $expStates.Count) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'key-states lines differ from the trusted lines' }
    for ($i = 0; $i -lt $stateLines.Count; $i++) { if ($stateLines[$i] -cne [string]$expStates[$i]) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'key-states lines differ from the trusted lines' } }

    $permitted = if ($KeyPolicy -ceq 'Production') { $script:ProductionKeyTypes } else { $script:ProductionKeyTypes + $script:TestOnlyKeyTypes }
    $keys = New-Object 'System.Collections.Generic.Dictionary[string,hashtable]' ([System.StringComparer]::Ordinal)
    $rxLine = '^' + [regex]::Escape($script:A4Principal) + ' namespaces="' + [regex]::Escape($script:AnchorNamespaces) + '" ([a-z0-9@.-]+) ([A-Za-z0-9+/]+={0,2})$'
    foreach ($line in $signerLines) {
        if ($line -cnotmatch $rxLine) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'an allowed_signers line is not in the exact required form (TA4)' }
        $type = $Matches[1]; $blob = $Matches[2]
        if ($permitted -cnotcontains $type) { Stop-NsA4 'KEY_TYPE_NOT_PERMITTED' $step "key type '$type' is not permitted under the $KeyPolicy policy" }
        $fp = Get-NsA4KeyBlobFingerprint -Blob $blob -Step $step
        if ($fp.Type -cne $type) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'a trusted key blob does not carry its stated key type' }
        if ($keys.ContainsKey($fp.Fingerprint)) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'a trusted key is listed twice' }
        $keys.Add($fp.Fingerprint, @{ Type = $type; Label = $script:LabelOfType[$type]; State = $null; RetiredAfter = 0 })
    }
    if ($keys.Count -eq 0) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'no trusted key' }
    $stated = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($line in $stateLines) {
        if ($line -cnotmatch '^(SHA256:[A-Za-z0-9+/]{43}) (ACTIVE|REVOKED|RETIRED ([1-9][0-9]{0,8}))$') { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'a key-states line is malformed' }
        $fp = $Matches[1]; $state = $Matches[2]
        if (-not $keys.ContainsKey($fp)) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'a key state names a fingerprint that no trusted key has (TA5)' }
        if (-not $stated.Add($fp)) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'a key has two states' }
        if ($state.StartsWith('RETIRED ')) { $keys[$fp].State = 'RETIRED'; $keys[$fp].RetiredAfter = [int]$state.Substring(8) }
        else { $keys[$fp].State = $state }
    }
    if ($stated.Count -ne $keys.Count) { Stop-NsA4 'TRUST_ANCHOR_INVALID' $step 'a trusted key has no state' }
    return $keys
}

# --- Per-run held copies (EB4, TA6) ----------------------------------------------------------------

function New-NsA4HeldCopy {
    # Writes the checked bytes to a new file in the private work directory, marks it read-only, and
    # holds it open with FileShare.Read: while held it cannot be written, replaced, renamed or
    # deleted. Its content is re-checked through the held handle.
    param([string]$Directory, [string]$Name, [byte[]]$Bytes, [System.Collections.ArrayList]$Held)
    $path = [System.IO.Path]::Combine($Directory, $Name)
    $w = New-Object System.IO.FileStream($path, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
    try { $w.Write($Bytes, 0, $Bytes.Length); $w.Flush($true) } finally { $w.Dispose() }
    [System.IO.File]::SetAttributes($path, [System.IO.FileAttributes]::ReadOnly)
    $h = New-Object System.IO.FileStream($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read)
    $entry = @{ Path = $path; Handle = $h; Sha256 = (Get-NsA4Sha256Hex $Bytes); Name = $Name }
    [void]$Held.Add($entry)
    Assert-NsA4HeldCopies -Held $Held -Step 'V14'
    return $path
}

function Assert-NsA4HeldCopies {
    param([System.Collections.ArrayList]$Held, [string]$Step)
    foreach ($e in $Held) {
        $h = $e.Handle
        [void]$h.Seek(0, [System.IO.SeekOrigin]::Begin)
        $buf = New-Object byte[] ([int]$h.Length)
        $off = 0
        while ($off -lt $buf.Length) { $n = $h.Read($buf, $off, $buf.Length - $off); if ($n -le 0) { break }; $off += $n }
        if ($off -ne $buf.Length -or (Get-NsA4Sha256Hex $buf) -cne $e.Sha256) { Stop-NsA4 'SUBSTITUTION_DETECTED' $Step "the per-run copy '$($e.Name)' changed" }
    }
}

function Remove-NsA4WorkDirectory {
    # Removes only the files this verification created, then the directory if it is empty.
    # Returns $true when everything was removed.
    param([string]$Directory, [System.Collections.ArrayList]$Held)
    $ok = $true
    foreach ($e in $Held) {
        try { $e.Handle.Dispose() } catch { $ok = $false }
        try {
            if ([System.IO.File]::Exists($e.Path)) {
                [System.IO.File]::SetAttributes($e.Path, [System.IO.FileAttributes]::Normal)
                [System.IO.File]::Delete($e.Path)
            }
        } catch { $ok = $false }
    }
    if ($Directory -and [System.IO.Directory]::Exists($Directory)) {
        try { [System.IO.Directory]::Delete($Directory, $false) } catch { $ok = $false }
    }
    return $ok
}

# --- External process (binary-safe stdin) ----------------------------------------------------------

function ConvertTo-NsA4ArgumentString {
    param([string[]]$Arguments)
    $parts = foreach ($a in $Arguments) {
        if ($a.Contains('"') -or $a.Length -eq 0) { throw 'an argument is empty or contains a quote' }
        if ($a -cmatch '^[A-Za-z0-9@._:=,/+-]+$') { $a }
        else {
            if ($a.EndsWith('\')) { throw 'a quoted argument ends in a backslash' }
            '"' + $a + '"'
        }
    }
    return ($parts -join ' ')
}

function Invoke-NsA4ExternalProcess {
    # Runs FilePath with fixed arguments, writes StdinBytes to the standard-input base stream (never
    # through the PowerShell pipeline), and returns exit code, stdout and stderr. Bounded in time.
    #
    # Binary safety: .NET Framework creates the child's stdin writer from [Console]::InputEncoding and
    # enables AutoFlush at Start, which writes that encoding's preamble (a UTF-8 BOM, when the console
    # input encoding carries one) before any caller byte. The preamble-free UTF-8 encoding of the same
    # code page is therefore set for the duration of Start only, and the writer is checked to carry no
    # preamble; otherwise the process is killed and the call fails closed.
    param([string]$FilePath, [string[]]$ArgumentList, [byte[]]$StdinBytes)
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $FilePath
    $psi.Arguments = ConvertTo-NsA4ArgumentString $ArgumentList
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardInput = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $restore = $null
    $current = [Console]::InputEncoding
    if ($current.GetPreamble().Length -gt 0) {
        if ($current.CodePage -ne 65001) { throw 'the console input encoding carries a preamble and is not UTF-8' }
        $restore = $current
        [Console]::InputEncoding = New-Object System.Text.UTF8Encoding($false)
    }
    try { $p = [System.Diagnostics.Process]::Start($psi) }
    finally { if ($null -ne $restore) { [Console]::InputEncoding = $restore } }
    if ($p.StandardInput.Encoding.GetPreamble().Length -ne 0) {
        try { $p.Kill() } catch { }
        $p.Dispose()
        throw 'the standard-input writer would prefix a preamble to the signed bytes'
    }
    try {
        $outTask = $p.StandardOutput.ReadToEndAsync()
        $errTask = $p.StandardError.ReadToEndAsync()
        try {
            if ($null -ne $StdinBytes -and $StdinBytes.Length -gt 0) { $p.StandardInput.BaseStream.Write($StdinBytes, 0, $StdinBytes.Length) }
            $p.StandardInput.BaseStream.Flush()
        } catch [System.IO.IOException] { }   # the process exited before reading all input; its exit code decides
        finally { try { $p.StandardInput.Close() } catch { } }
        if (-not $p.WaitForExit($script:ProcessTimeoutMs)) {
            try { $p.Kill() } catch { }
            return [pscustomobject]@{ ExitCode = -1; StdOut = ''; StdErr = ''; TimedOut = $true }
        }
        $p.WaitForExit()
        return [pscustomobject]@{ ExitCode = $p.ExitCode; StdOut = $outTask.Result; StdErr = $errTask.Result; TimedOut = $false }
    } finally { $p.Dispose() }
}

function Get-NsA4ToolReason {
    # The first line of ssh-keygen's stderr, bounded, with the private work directory masked, for the
    # refusal detail. Never includes key material (ssh-keygen prints none on verification).
    param([string]$StdErr, [string]$AnyWorkPath)
    if ([string]::IsNullOrWhiteSpace($StdErr)) { return '' }
    $line = ($StdErr -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -First 1).Trim()
    if ($AnyWorkPath) { $line = $line.Replace([System.IO.Path]::GetDirectoryName($AnyWorkPath), '<work>') }
    if ($line.Length -gt 160) { $line = $line.Substring(0, 160) }
    return "; ssh-keygen: $line"
}

function Assert-NsA4Signature {
    # V3 or V5: ssh-keygen -Y verify with fixed arguments, the per-run copies, and the exact bytes on
    # stdin; then the output line, the fingerprint (TA5) and the key type are checked.
    param([string]$Tool, [scriptblock]$Runner, [string]$SignersCopy, [string]$SignatureCopy, [byte[]]$MessageBytes,
          [string]$Namespace, [string]$ClaimedFingerprint, $Keys, [System.Collections.ArrayList]$Held, [string]$What, [string]$Step)
    $argv = @('-Y', 'verify', '-f', $SignersCopy, '-I', $script:A4Principal, '-n', $Namespace, '-s', $SignatureCopy)
    try { $r = & $Runner $Tool $argv $MessageBytes }
    catch { Stop-NsA4 'VERIFIER_PROCESS_FAILED' $Step "ssh-keygen could not be run for $What ($($_.Exception.GetType().Name))" }
    Assert-NsA4HeldCopies -Held $Held -Step $Step
    if ($null -eq $r) { Stop-NsA4 'VERIFIER_PROCESS_FAILED' $Step "no process result for $What" }
    foreach ($pn in @('ExitCode', 'StdOut', 'StdErr', 'TimedOut')) {
        if ($null -eq $r.PSObject.Properties[$pn]) { Stop-NsA4 'VERIFIER_PROCESS_FAILED' $Step "an incomplete process result for $What" }
    }
    if ($r.TimedOut) { Stop-NsA4 'VERIFIER_PROCESS_FAILED' $Step "ssh-keygen timed out for $What" }
    if ($r.ExitCode -ne 0) {
        Stop-NsA4 'SIGNATURE_INVALID' $Step ("the signature of $What did not verify (ssh-keygen exit $($r.ExitCode)" + (Get-NsA4ToolReason $r.StdErr $SignersCopy) + ')')
    }
    $out = [string]$r.StdOut
    if ($out.EndsWith("`r`n")) { $out = $out.Substring(0, $out.Length - 2) } elseif ($out.EndsWith("`n")) { $out = $out.Substring(0, $out.Length - 1) }
    $rx = '^Good "' + [regex]::Escape($Namespace) + '" signature for ' + [regex]::Escape($script:A4Principal) + ' with ([A-Z0-9-]+) key (SHA256:[A-Za-z0-9+/]{43})$'
    if ([string]$r.StdErr -ne '' -or $out.IndexOfAny([char[]]"`r`n") -ge 0 -or $out -cnotmatch $rx) {
        Stop-NsA4 'VERIFIER_OUTPUT_UNEXPECTED' $Step "ssh-keygen reported success for $What in an unexpected form"
    }
    $label = $Matches[1]; $fp = $Matches[2]
    if (-not $Keys.ContainsKey($fp)) { Stop-NsA4 'SIGNER_MISMATCH' $Step "$What was signed by a key outside the trust anchor" }
    if ($fp -cne $ClaimedFingerprint) { Stop-NsA4 'SIGNER_MISMATCH' $Step "$What names a signing key other than the one that signed it" }
    if ($label -cne $Keys[$fp].Label) { Stop-NsA4 'KEY_TYPE_MISMATCH' $Step "$What was verified with a key type other than the trusted type" }
}

# --- Public: input objects --------------------------------------------------------------------------

function New-NsA4TrustAnchor {
    <#
    .SYNOPSIS
        The trust anchor (TA1, TA2): runtime files plus the independently authenticated expected values.
    .PARAMETER AuthorityKind
        How the expected values were authenticated. 'TEST-MOCK' only under the TestOnly policy; no
        production kind is established in A4-V1.
    #>
    param([string]$AllowedSignersPath, [string]$KeyStatesPath, [string]$ExpectedAllowedSignersSha256, [string]$ExpectedKeyStatesSha256,
          [string[]]$ExpectedSignerLines, [string[]]$ExpectedKeyStateLines, [string]$AuthorityKind, [string]$AuthorityEvidence)
    return [pscustomobject]@{
        PSTypeName = 'Northstar.A4.TrustAnchor'
        AllowedSignersPath = $AllowedSignersPath; KeyStatesPath = $KeyStatesPath
        ExpectedAllowedSignersSha256 = $ExpectedAllowedSignersSha256; ExpectedKeyStatesSha256 = $ExpectedKeyStatesSha256
        ExpectedSignerLines = $ExpectedSignerLines; ExpectedKeyStateLines = $ExpectedKeyStateLines
        AuthorityKind = $AuthorityKind; AuthorityEvidence = $AuthorityEvidence
    }
}

function New-NsA4TrustedReference {
    <#
    .SYNOPSIS
        The independently authenticated current-approval values (package section 5.6; V8).
    #>
    param([string]$ReferenceSequence, [string]$ReferenceSha256, [string]$CurrentApprovalId, [string]$CurrentRecordSha256,
          [string]$AuthorityKind, [string]$AuthorityEvidence)
    return [pscustomobject]@{
        PSTypeName = 'Northstar.A4.TrustedReference'
        ReferenceSequence = $ReferenceSequence; ReferenceSha256 = $ReferenceSha256
        CurrentApprovalId = $CurrentApprovalId; CurrentRecordSha256 = $CurrentRecordSha256
        AuthorityKind = $AuthorityKind; AuthorityEvidence = $AuthorityEvidence
    }
}

function New-NsA4Candidate {
    <#
    .SYNOPSIS
        The run's own view of the candidate (V10, V11): never taken from the record.
    .PARAMETER SettingsManifestSha256
        The runbook's upper-case settings value ($A4ManifestSha256); compared after upper-casing the
        verified value only (EB7).
    #>
    param([string]$RunId, [string]$ServedVolume, [string]$A1Reference, [string]$ServedVolumeAnchorPath, [string]$ManifestPath,
          [string]$ManifestDirectory, [string]$ManifestFileName, [string]$SettingsManifestSha256, [string]$SettingsDatabaseSha256)
    return [pscustomobject]@{
        PSTypeName = 'Northstar.A4.Candidate'
        RunId = $RunId; ServedVolume = $ServedVolume; A1Reference = $A1Reference; ServedVolumeAnchorPath = $ServedVolumeAnchorPath
        ManifestPath = $ManifestPath; ManifestDirectory = $ManifestDirectory; ManifestFileName = $ManifestFileName
        SettingsManifestSha256 = $SettingsManifestSha256; SettingsDatabaseSha256 = $SettingsDatabaseSha256
    }
}

function New-NsA4HighWater {
    <#
    .SYNOPSIS
        The highest reference recorded by any closed run (V13). -NoPriorRun must be stated explicitly.
    #>
    param([switch]$NoPriorRun, [string]$ReferenceSequence, [string]$ReferenceSha256)
    return [pscustomobject]@{
        PSTypeName = 'Northstar.A4.HighWater'
        NoPriorRun = [bool]$NoPriorRun; ReferenceSequence = $ReferenceSequence; ReferenceSha256 = $ReferenceSha256
    }
}

function Test-NsA4RecordFile {
    <#
    .SYNOPSIS
        EB6: the owner's pre-signing checker. Applies the same canonical and schema rules the verifier
        applies to a record or current-approval reference file. Returns a result; never signs.
    #>
    param([string]$Path, [ValidateSet('RECORD', 'CURRENT')][string]$Kind)
    try {
        $bytes = Read-NsA4InputBytes -Path $Path -What 'record' -MaxBytes $script:MaxRecordBytes -Step 'EB6'
        $f = ConvertFrom-NsA4Object -Bytes $bytes -Kind $Kind -What 'record' -Step 'EB6'
        return [pscustomobject]@{ Canonical = $true; Code = 'CANONICAL'; Detail = 'the file meets the canonical and schema rules'; Sha256 = (Get-NsA4Sha256Hex $bytes) }
    } catch {
        $c = $_.Exception.Data['NsA4Code']; if (-not $c) { $c = 'INTERNAL_ERROR' }
        $d = $_.Exception.Data['NsA4Detail']; if (-not $d) { $d = 'unexpected failure' }
        return [pscustomobject]@{ Canonical = $false; Code = $c; Detail = $d; Sha256 = $null }
    }
}

# --- Public: verification ----------------------------------------------------------------------------

function Invoke-NsA4Verification {
    <#
    .SYNOPSIS
        Verifies one signed A4 approval for one candidate. Always returns a typed result; never throws.
    .DESCRIPTION
        Steps, in this fixed order (package section 9.3): V1 inputs; V2 trust anchor; V3 and V4 the
        canonical form and schema of the reference and every chain record; V3 the reference signature;
        V5 every record signature; V6 key states; V7 the chain; V8 the current-approval reference against
        the trusted values; V9 the approval is current; V10 candidate identity; V11 hashes; V13 the
        rollback high-water; V14 the input inventory; then the authority gate.

        Outcomes: VERIFIED (production; unreachable in A4-V1), VERIFIED_TEST_ONLY, NOT_AUTHORIZED,
        REFUSED. Only VERIFIED has Authorized = $true.
    .PARAMETER KeyPolicy
        'Production' (default): security-key types only, production authority kinds only.
        'TestOnly': also software test keys and the TEST-MOCK authority; never VERIFIED.
    .PARAMETER ProcessRunner
        Test seam replacing the external process. Supplying it caps the outcome below VERIFIED.
    .PARAMETER PriorInventory
        The Inventory of an earlier verification in the same run (V14). Omit only for the run's first use.
    #>
    param(
        [string]$SshKeygenPath,
        [string]$WorkRoot,
        [string]$ApprovalRecordPath,
        [string]$ApprovalSignaturePath,
        [string[]]$ChainRecordPaths,
        [string[]]$ChainSignaturePaths,
        [string]$CurrentReferencePath,
        [string]$CurrentReferenceSignaturePath,
        $TrustedReference,
        $TrustAnchor,
        $Candidate,
        $HighWater,
        [string[]]$PriorInventory,
        [ValidateSet('Production', 'TestOnly')][string]$KeyPolicy = 'Production',
        [scriptblock]$ProcessRunner
    )
    $held = New-Object System.Collections.ArrayList
    $workDir = $null
    $result = [ordered]@{
        Outcome = 'REFUSED'; Code = 'INTERNAL_ERROR'; Step = 'V1'; Detail = 'not started'; Authorized = $false
        KeyPolicy = $KeyPolicy; ApprovalId = $null; ApprovalRecordSha256 = $null; ReferenceSequence = $null
        ReferenceSha256 = $null; ManifestSha256 = $null; DatabaseSha256 = $null; Inventory = @(); CleanupComplete = $true
    }
    $mockRunner = ($null -ne $ProcessRunner)
    $runner = if ($mockRunner) { $ProcessRunner } else { ${function:Invoke-NsA4ExternalProcess} }
    try {
        # V1: every required input, fail closed.
        if ($null -eq $TrustAnchor) { Stop-NsA4 'TRUST_ANCHOR_MISSING' 'V1' 'no trust anchor is supplied' }
        if ($null -eq $TrustedReference) { Stop-NsA4 'REFERENCE_AUTHORITY_MISSING' 'V1' 'no independently authenticated current-approval reference is supplied' }
        if ($null -eq $Candidate) { Stop-NsA4 'INPUT_MISSING' 'V1' 'no candidate is supplied' }
        if ($null -eq $HighWater) { Stop-NsA4 'INPUT_MISSING' 'V1' 'no rollback high-water is supplied (use -NoPriorRun explicitly)' }
        foreach ($o in @(@($TrustAnchor, 'Northstar.A4.TrustAnchor'), @($TrustedReference, 'Northstar.A4.TrustedReference'),
                         @($Candidate, 'Northstar.A4.Candidate'), @($HighWater, 'Northstar.A4.HighWater'))) {
            if (@($o[0].PSObject.TypeNames) -notcontains $o[1]) { Stop-NsA4 'INPUT_INVALID' 'V1' "an input is not a $($o[1]) object" }
        }
        foreach ($p in @(@($TrustAnchor.AuthorityKind, 'trust-anchor authority kind'), @($TrustedReference.AuthorityKind, 'reference authority kind'))) {
            if ([string]::IsNullOrWhiteSpace($p[0])) { Stop-NsA4 'REFERENCE_AUTHORITY_MISSING' 'V1' "the $($p[1]) is not stated" }
        }
        if ($TrustedReference.ReferenceSequence -cnotmatch $script:RxSeq -or $TrustedReference.ReferenceSha256 -cnotmatch $script:RxHex -or
            $TrustedReference.CurrentApprovalId -cnotmatch $script:RxAidNone -or $TrustedReference.CurrentRecordSha256 -cnotmatch $script:RxHexNone -or
            (($TrustedReference.CurrentApprovalId -ceq 'none') -ne ($TrustedReference.CurrentRecordSha256 -ceq 'none'))) {
            Stop-NsA4 'REFERENCE_AUTHORITY_MISSING' 'V1' 'the trusted current-approval values are missing or malformed'
        }
        if ($TrustAnchor.ExpectedAllowedSignersSha256 -cnotmatch $script:RxHex -or $TrustAnchor.ExpectedKeyStatesSha256 -cnotmatch $script:RxHex -or
            $null -eq $TrustAnchor.ExpectedSignerLines -or $null -eq $TrustAnchor.ExpectedKeyStateLines) {
            Stop-NsA4 'TRUST_ANCHOR_MISSING' 'V1' 'the trusted anchor values are missing or malformed'
        }
        if (-not $HighWater.NoPriorRun -and ($HighWater.ReferenceSequence -cnotmatch $script:RxSeq -or $HighWater.ReferenceSha256 -cnotmatch $script:RxHex)) {
            Stop-NsA4 'INPUT_INVALID' 'V1' 'the rollback high-water is malformed'
        }
        if (-not $mockRunner) {
            if ([string]::IsNullOrWhiteSpace($SshKeygenPath) -or -not [System.IO.Path]::IsPathRooted($SshKeygenPath) -or -not [System.IO.File]::Exists($SshKeygenPath)) {
                Stop-NsA4 'TOOL_UNAVAILABLE' 'V1' 'ssh-keygen is not available at the supplied absolute path'
            }
        }
        if ([string]::IsNullOrWhiteSpace($WorkRoot) -or -not [System.IO.Path]::IsPathRooted($WorkRoot) -or -not [System.IO.Directory]::Exists($WorkRoot) -or
            (([System.IO.File]::GetAttributes($WorkRoot) -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)) {
            Stop-NsA4 'INPUT_INVALID' 'V1' 'the work root is not an existing, plain, absolute directory'
        }
        $chainR = @($ChainRecordPaths); $chainS = @($ChainSignaturePaths)
        if ($null -eq $ChainRecordPaths -or $chainR.Count -eq 0 -or $null -eq $ChainSignaturePaths -or $chainR.Count -ne $chainS.Count) {
            Stop-NsA4 'INPUT_MISSING' 'V1' 'the record chain and its signatures are not supplied in pairs'
        }

        # EB1: read every input once.
        $bApproval  = Read-NsA4InputBytes $ApprovalRecordPath 'the approval record' $script:MaxRecordBytes 'V1'
        $bApprovalS = Read-NsA4InputBytes $ApprovalSignaturePath 'the approval signature' $script:MaxSignatureBytes 'V1'
        $bRef       = Read-NsA4InputBytes $CurrentReferencePath 'the current-approval reference' $script:MaxRecordBytes 'V1'
        $bRefS      = Read-NsA4InputBytes $CurrentReferenceSignaturePath 'the reference signature' $script:MaxSignatureBytes 'V1'
        $bSigners   = Read-NsA4InputBytes $TrustAnchor.AllowedSignersPath 'allowed_signers' $script:MaxAnchorBytes 'V1'
        $bStates    = Read-NsA4InputBytes $TrustAnchor.KeyStatesPath 'key-states' $script:MaxAnchorBytes 'V1'
        $bManifest  = Read-NsA4InputBytes $Candidate.ManifestPath 'the candidate manifest' $script:MaxManifestBytes 'V1'
        $bAnchorNv8 = Read-NsA4InputBytes $Candidate.ServedVolumeAnchorPath 'the served-volume anchor' $script:MaxInputBytes 'V1'
        $chain = New-Object System.Collections.ArrayList
        for ($i = 0; $i -lt $chainR.Count; $i++) {
            $br = Read-NsA4InputBytes $chainR[$i] "chain record $($i + 1)" $script:MaxRecordBytes 'V1'
            $bs = Read-NsA4InputBytes $chainS[$i] "chain signature $($i + 1)" $script:MaxSignatureBytes 'V1'
            [void]$chain.Add(@{ Bytes = $br; SigBytes = $bs; Sha256 = (Get-NsA4Sha256Hex $br); Fields = $null })
        }

        # V2: the trust anchor.
        $keys = Read-NsA4TrustAnchor -Anchor $TrustAnchor -SignersBytes $bSigners -StatesBytes $bStates -KeyPolicy $KeyPolicy

        # V3 and V4: canonical form and schema of every signed object, before any signature check.
        $ref = ConvertFrom-NsA4Object -Bytes $bRef -Kind 'CURRENT' -What 'the current-approval reference' -Step 'V3'
        Assert-NsA4SignatureBytes -Bytes $bRefS -What 'the reference signature' -Step 'V3'
        $approval = ConvertFrom-NsA4Object -Bytes $bApproval -Kind 'RECORD' -What 'the approval record' -Step 'V4'
        Assert-NsA4SignatureBytes -Bytes $bApprovalS -What 'the approval signature' -Step 'V4'
        for ($i = 0; $i -lt $chain.Count; $i++) {
            $chain[$i].Fields = ConvertFrom-NsA4Object -Bytes $chain[$i].Bytes -Kind 'RECORD' -What "chain record $($i + 1)" -Step 'V4'
            Assert-NsA4SignatureBytes -Bytes $chain[$i].SigBytes -What "chain signature $($i + 1)" -Step 'V4'
        }

        # EB4 / TA6: a private work directory holding the checked bytes, held open read-only.
        $workDir = [System.IO.Path]::Combine($WorkRoot, ('a4v1-' + [guid]::NewGuid().ToString('N')))
        if ([System.IO.Directory]::Exists($workDir) -or [System.IO.File]::Exists($workDir)) { Stop-NsA4 'INTERNAL_ERROR' 'V2' 'the work directory name is not new' }
        [void][System.IO.Directory]::CreateDirectory($workDir)
        $signersCopy = New-NsA4HeldCopy -Directory $workDir -Name 'allowed_signers' -Bytes $bSigners -Held $held

        # V3: the reference signature, then its key state (an ACTIVE key only).
        $refSigCopy = New-NsA4HeldCopy -Directory $workDir -Name 'reference.sig' -Bytes $bRefS -Held $held
        Assert-NsA4Signature -Tool $SshKeygenPath -Runner $runner -SignersCopy $signersCopy -SignatureCopy $refSigCopy -MessageBytes $bRef `
            -Namespace $script:NsCurrent -ClaimedFingerprint $ref['signing-key-fingerprint'] -Keys $keys -Held $held -What 'the current-approval reference' -Step 'V3'
        if ($keys[$ref['signing-key-fingerprint']].State -cne 'ACTIVE') { Stop-NsA4 'KEY_STATE_REFUSED' 'V6' 'the current-approval reference is not signed by an ACTIVE key' }

        # V5 and V6: every chain record's signature, then its key state.
        for ($i = 0; $i -lt $chain.Count; $i++) {
            $sigCopy = New-NsA4HeldCopy -Directory $workDir -Name ("record-$($i + 1).sig") -Bytes $chain[$i].SigBytes -Held $held
            $f = $chain[$i].Fields
            Assert-NsA4Signature -Tool $SshKeygenPath -Runner $runner -SignersCopy $signersCopy -SignatureCopy $sigCopy -MessageBytes $chain[$i].Bytes `
                -Namespace $script:NsRecord -ClaimedFingerprint $f['signing-key-fingerprint'] -Keys $keys -Held $held -What "chain record $($i + 1)" -Step 'V5'
            $k = $keys[$f['signing-key-fingerprint']]
            if ($k.State -ceq 'REVOKED') { Stop-NsA4 'KEY_STATE_REFUSED' 'V6' "chain record $($i + 1) is signed by a REVOKED key" }
            if ($k.State -ceq 'RETIRED' -and [int]$f['sequence'] -gt $k.RetiredAfter) { Stop-NsA4 'KEY_STATE_REFUSED' 'V6' "chain record $($i + 1) is signed by a key RETIRED before its sequence" }
        }

        # V7: one complete chain from sequence 1.
        $ordered = @($chain | Sort-Object { [int]$_.Fields['sequence'] })
        $ids = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
        $approvals = @{}
        for ($i = 0; $i -lt $ordered.Count; $i++) {
            $f = $ordered[$i].Fields
            if ([int]$f['sequence'] -ne ($i + 1)) { Stop-NsA4 'CHAIN_INVALID' 'V7' 'the record chain has a gap or a fork' }
            $expectedPrev = if ($i -eq 0) { 'none' } else { $ordered[$i - 1].Sha256 }
            if ($f['previous-record-sha256'] -cne $expectedPrev) { Stop-NsA4 'CHAIN_INVALID' 'V7' "record $($i + 1) does not link to its predecessor" }
            if (-not $ids.Add($f['approval-id'])) { Stop-NsA4 'CHAIN_INVALID' 'V7' 'an approval-id is used twice in the chain' }
            if ($f['record-type'] -ceq 'APPROVAL') {
                if ($f['supersedes'] -cne 'none' -and -not $approvals.ContainsKey($f['supersedes'])) { Stop-NsA4 'CHAIN_INVALID' 'V7' "record $($i + 1) supersedes an approval not earlier in the chain" }
                $approvals[$f['approval-id']] = @{ Entry = $ordered[$i]; Superseded = $false; Revoked = $false }
                if ($f['supersedes'] -cne 'none') { $approvals[$f['supersedes']].Superseded = $true }
            } else {
                if (-not $approvals.ContainsKey($f['revokes'])) { Stop-NsA4 'CHAIN_INVALID' 'V7' "record $($i + 1) revokes an approval not earlier in the chain" }
                $approvals[$f['revokes']].Revoked = $true
            }
        }
        $last = $ordered[$ordered.Count - 1]
        if ($ref['chain-head-sequence'] -cne $last.Fields['sequence'] -or $ref['chain-head-record-sha256'] -cne $last.Sha256) {
            Stop-NsA4 'CHAIN_INVALID' 'V7' 'the reference chain head differs from the supplied chain'
        }

        # V8: the current-approval reference against the independently authenticated values.
        $refSha = Get-NsA4Sha256Hex $bRef
        if ($ref['reference-sequence'] -cne $TrustedReference.ReferenceSequence -or $refSha -cne $TrustedReference.ReferenceSha256) {
            Stop-NsA4 'REFERENCE_MISMATCH' 'V8' 'the current-approval reference is not the independently authenticated one'
        }
        if ($ref['current-approval-id'] -ceq 'none') { Stop-NsA4 'APPROVAL_NOT_CURRENT' 'V8' 'the current-approval reference names no current approval' }
        if ($ref['current-approval-id'] -cne $TrustedReference.CurrentApprovalId -or $ref['current-record-sha256'] -cne $TrustedReference.CurrentRecordSha256) {
            Stop-NsA4 'REFERENCE_MISMATCH' 'V8' 'the reference names a current approval other than the trusted one'
        }
        $approvalSha = Get-NsA4Sha256Hex $bApproval
        if ($approval['record-type'] -cne 'APPROVAL') { Stop-NsA4 'APPROVAL_NOT_CURRENT' 'V8' 'the presented record is not an APPROVAL' }
        if ($approval['approval-id'] -cne $ref['current-approval-id'] -or $approvalSha -cne $ref['current-record-sha256']) {
            Stop-NsA4 'APPROVAL_NOT_CURRENT' 'V8' 'the presented approval is not the current approval'
        }
        if (-not $approvals.ContainsKey($approval['approval-id'])) { Stop-NsA4 'CHAIN_INVALID' 'V8' 'the presented approval is not in the chain' }
        $entry = $approvals[$approval['approval-id']].Entry
        if ($entry.Sha256 -cne $approvalSha) { Stop-NsA4 'CHAIN_INVALID' 'V8' 'the presented approval differs from its chain record' }
        if ((Get-NsA4Sha256Hex $entry.SigBytes) -cne (Get-NsA4Sha256Hex $bApprovalS)) { Stop-NsA4 'CHAIN_INVALID' 'V8' 'the presented approval signature differs from its chain signature' }

        # V9: the current approval is neither superseded nor revoked.
        if ($approvals[$approval['approval-id']].Superseded) { Stop-NsA4 'APPROVAL_NOT_CURRENT' 'V9' 'the approval is superseded in the chain' }
        if ($approvals[$approval['approval-id']].Revoked) { Stop-NsA4 'APPROVAL_NOT_CURRENT' 'V9' 'the approval is revoked in the chain' }

        # V10: the exact candidate, from the run's own values.
        if ($approval['s1-run-id'] -cne [string]$Candidate.RunId) { Stop-NsA4 'CANDIDATE_MISMATCH' 'V10' 'the approval is for another S1 run' }
        if ($approval['served-volume'] -cne [string]$Candidate.ServedVolume) { Stop-NsA4 'CANDIDATE_MISMATCH' 'V10' 'the approval is for another served volume' }
        if ($approval['a1-reference'] -cne [string]$Candidate.A1Reference) { Stop-NsA4 'CANDIDATE_MISMATCH' 'V10' 'the approval is for another A1 authorization' }
        if ($approval['served-volume-anchor-sha256'] -cne (Get-NsA4Sha256Hex $bAnchorNv8)) { Stop-NsA4 'CANDIDATE_MISMATCH' 'V10' 'the served-volume anchor differs from the approved one' }
        if ($approval['manifest-directory'] -cne [string]$Candidate.ManifestDirectory) { Stop-NsA4 'CANDIDATE_MISMATCH' 'V10' 'the approval names another manifest directory' }
        if ($approval['manifest-file-name'] -cne [string]$Candidate.ManifestFileName) { Stop-NsA4 'CANDIDATE_MISMATCH' 'V10' 'the approval names another manifest file name' }

        # V11: manifest and database hashes.
        $manifestSha = Get-NsA4Sha256Hex $bManifest
        if ($manifestSha -cne $approval['manifest-sha256']) { Stop-NsA4 'HASH_MISMATCH' 'V11' 'the candidate manifest bytes differ from the approved manifest SHA-256' }
        try {
            $enc = [System.Text.Encoding]::GetEncoding('us-ascii', (New-Object System.Text.EncoderExceptionFallback), (New-Object System.Text.DecoderExceptionFallback))
            $m = ConvertFrom-Json -InputObject ($enc.GetString($bManifest))
            $mDb = $m.database; $mSchema = $m.schema
            $mFields = @([string]$m.manifest_format, [string]$m.verification_profile, [string]$mDb.file_name, [string]$mDb.size_bytes, [string]$mDb.sha256, [string]$mSchema.sha256)
        } catch { Stop-NsA4 'HASH_MISMATCH' 'V11' 'the candidate manifest cannot be read as a manifest' }
        $want = @($approval['manifest-format'], $approval['content-profile'], $approval['database-file-name'], $approval['database-size-bytes'], $approval['database-sha256'], $approval['schema-sha256'])
        for ($i = 0; $i -lt $want.Count; $i++) { if ($mFields[$i] -cne $want[$i]) { Stop-NsA4 'HASH_MISMATCH' 'V11' 'the manifest and the approval disagree on the database identity' } }
        if ([string]$Candidate.SettingsManifestSha256 -cnotmatch $script:RxHexUpper -or [string]$Candidate.SettingsDatabaseSha256 -cnotmatch $script:RxHexUpper) {
            Stop-NsA4 'HASH_MISMATCH' 'V11' 'the settings hash values are not upper-case SHA-256'
        }
        if ($approval['manifest-sha256'].ToUpperInvariant() -cne $Candidate.SettingsManifestSha256) { Stop-NsA4 'HASH_MISMATCH' 'V11' 'the settings manifest SHA-256 differs from the verified approval' }
        if ($approval['database-sha256'].ToUpperInvariant() -cne $Candidate.SettingsDatabaseSha256) { Stop-NsA4 'HASH_MISMATCH' 'V11' 'the settings database SHA-256 differs from the verified approval' }

        # V13: the rollback high-water of earlier closed runs.
        if (-not $HighWater.NoPriorRun) {
            $hw = [int]$HighWater.ReferenceSequence; $now = [int]$ref['reference-sequence']
            if ($now -lt $hw) { Stop-NsA4 'ROLLBACK_DETECTED' 'V13' 'the reference sequence is below the high-water of an earlier closed run' }
            if ($now -eq $hw -and $refSha -cne $HighWater.ReferenceSha256) { Stop-NsA4 'ROLLBACK_DETECTED' 'V13' 'the reference differs from the one an earlier closed run recorded at the same sequence' }
        }

        # V14: the input inventory, and its equality with an earlier use in the same run.
        $inv = New-Object System.Collections.Generic.List[string]
        foreach ($pair in @(@('allowed-signers', $bSigners), @('key-states', $bStates), @('reference', $bRef), @('reference-signature', $bRefS),
                            @('approval', $bApproval), @('approval-signature', $bApprovalS), @('manifest', $bManifest), @('served-volume-anchor', $bAnchorNv8))) {
            $inv.Add(('{0} {1} {2}' -f $pair[0], (Get-NsA4Sha256Hex $pair[1]), $pair[1].Length))
        }
        for ($i = 0; $i -lt $ordered.Count; $i++) {
            $inv.Add(('record-{0} {1} {2}' -f ($i + 1), $ordered[$i].Sha256, $ordered[$i].Bytes.Length))
            $inv.Add(('record-{0}-signature {1} {2}' -f ($i + 1), (Get-NsA4Sha256Hex $ordered[$i].SigBytes), $ordered[$i].SigBytes.Length))
        }
        $inventory = $inv.ToArray()
        if ($PSBoundParameters.ContainsKey('PriorInventory')) {
            $prior = @($PriorInventory)
            if ($prior.Count -ne $inventory.Length -or ((@(0..($inventory.Length - 1)) | Where-Object { [string]$prior[$_] -cne $inventory[$_] }) | Measure-Object).Count -ne 0) {
                Stop-NsA4 'SUBSTITUTION_DETECTED' 'V14' 'an input differs from the earlier verification in this run'
            }
        }
        Assert-NsA4HeldCopies -Held $held -Step 'V14'

        $result.ApprovalId = $approval['approval-id']; $result.ApprovalRecordSha256 = $approvalSha
        $result.ReferenceSequence = $ref['reference-sequence']; $result.ReferenceSha256 = $refSha
        $result.ManifestSha256 = $manifestSha; $result.DatabaseSha256 = $approval['database-sha256']; $result.Inventory = $inventory

        # Authority gate: never VERIFIED without an established production authority and the real process.
        $kinds = @([string]$TrustAnchor.AuthorityKind, [string]$TrustedReference.AuthorityKind)
        if ($KeyPolicy -ceq 'TestOnly') {
            foreach ($k in $kinds) { if ($k -cne $script:TestAuthorityKind) { Stop-NsA4 'AUTHORITY_KIND_INVALID' 'GATE' 'the TestOnly policy accepts only the TEST-MOCK authority' } }
            $result.Outcome = 'VERIFIED_TEST_ONLY'; $result.Code = 'VERIFIED_TEST_ONLY'; $result.Step = 'GATE'
            $result.Detail = 'every check passed under the TestOnly policy; this is not an authorization'
        } else {
            $established = $true
            foreach ($k in $kinds) { if ($script:ProductionAuthorityKinds -cnotcontains $k) { $established = $false } }
            if (-not $established -or $mockRunner) {
                $result.Outcome = 'NOT_AUTHORIZED'; $result.Code = 'AUTHORITY_NOT_ESTABLISHED'; $result.Step = 'GATE'
                $result.Detail = 'every check passed, but no production authority for the trust anchor and current reference is established'
            } else {
                $result.Outcome = 'VERIFIED'; $result.Code = 'VERIFIED'; $result.Step = 'GATE'; $result.Authorized = $true
                $result.Detail = 'the signed approval is authentic, current and for this candidate'
            }
        }
    } catch {
        $x = $_.Exception
        $result.Outcome = 'REFUSED'; $result.Authorized = $false
        if ($x.Data.Contains('NsA4Code')) { $result.Code = $x.Data['NsA4Code']; $result.Step = $x.Data['NsA4Step']; $result.Detail = $x.Data['NsA4Detail'] }
        else { $result.Code = 'INTERNAL_ERROR'; $result.Detail = "unexpected failure ($($x.GetType().Name))" }
    } finally {
        $result.CleanupComplete = Remove-NsA4WorkDirectory -Directory $workDir -Held $held
    }
    $o = New-Object psobject -Property $result
    $o.PSObject.TypeNames.Insert(0, 'Northstar.A4.VerificationResult')
    return $o
}

function Assert-NsSignedA4 {
    <#
    .SYNOPSIS
        The runbook-facing assertion (package section 9.3): production policy and the real ssh-keygen
        only. Returns the result when VERIFIED; otherwise throws 'STOP: A4 <Code> at <Step>: <Detail>'.
    .DESCRIPTION
        It has no key-policy or process-runner parameter. In A4-V1 no production authority kind is
        established, so it always STOPs (at least NOT_AUTHORIZED / AUTHORITY_NOT_ESTABLISHED).
    #>
    param(
        [string]$SshKeygenPath, [string]$WorkRoot, [string]$ApprovalRecordPath, [string]$ApprovalSignaturePath,
        [string[]]$ChainRecordPaths, [string[]]$ChainSignaturePaths, [string]$CurrentReferencePath, [string]$CurrentReferenceSignaturePath,
        $TrustedReference, $TrustAnchor, $Candidate, $HighWater, [string[]]$PriorInventory
    )
    $splat = @{}
    foreach ($k in $PSBoundParameters.Keys) { $splat[$k] = $PSBoundParameters[$k] }
    $r = Invoke-NsA4Verification @splat -KeyPolicy 'Production'
    if ($r.Outcome -cne 'VERIFIED' -or -not $r.Authorized) { throw ("STOP: A4 {0} at {1}: {2}" -f $r.Code, $r.Step, $r.Detail) }
    return $r
}

Export-ModuleMember -Function @(
    'New-NsA4TrustAnchor', 'New-NsA4TrustedReference', 'New-NsA4Candidate', 'New-NsA4HighWater',
    'Test-NsA4RecordFile', 'Invoke-NsA4Verification', 'Assert-NsSignedA4'
)
