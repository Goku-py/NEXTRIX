# SPDX-License-Identifier: MIT
#Requires -Version 5.1
<#
    Test-NX04.ps1 - NX04 (GPU & Graphics) category self-test.

    SAFETY BOUNDARY: static registry analysis, read-only helper calls and a
    playbook generation into a throwaway temp -OutDir. No GPU/registry write
    and no generated playbook execution.

    Covers: entry set + required fields; NX04-003/005 evidence consistency
    (registry vs catalogue vs documentation sources); NX04-005 guided
    read-only contract; NX04-008 is NOT gated behind the laptop form factor.

    Exit code: 0 = all assertions pass, 1 = at least one failure.
    Unlanded Phase C fixes are reported as PENDING, never a false PASS.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$repo = Join-Path $PSScriptRoot '..\..'
$core = Join-Path $repo 'src\nxcore'
foreach ($m in 'NxJournal.ps1', 'NxBuild.ps1', 'NxVerify.ps1', 'NxHardware.ps1', 'NxCompat.ps1', 'NxRollback.ps1', 'NxApply.ps1') {
    . (Join-Path $core $m)
}
. (Join-Path $core 'functions\NX04.ps1')

$script:pass = 0
$script:fail = 0
$script:pending = 0
function Assert-Nx([string]$Name, [bool]$Condition, [string]$Detail = '') {
    if ($Condition) { $script:pass++; Write-Output ("PASS: $Name") }
    else { $script:fail++; Write-Output ("FAIL: $Name $Detail") }
}
function Assert-NxPending([string]$Name, [bool]$Landed, [string]$Detail = '') {
    if ($Landed) { $script:pass++; Write-Output ("PASS: $Name") }
    else { $script:pending++; Write-Output ("PENDING: $Name - Phase C fix not landed ($Detail)") }
}

$tmpRoot = Join-Path ([IO.Path]::GetTempPath()) ('nx04-selftest-' + [guid]::NewGuid().ToString('N'))
New-Item -Path $tmpRoot -ItemType Directory -Force | Out-Null

try {
    $schema = Get-Content (Join-Path $repo 'registry\schema.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $cat = Get-Content (Join-Path $repo 'registry\NX04.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $tweaks = @($cat.tweaks)

    # -----------------------------------------------------------------------
    # 0. Entry set, required fields, enums
    # -----------------------------------------------------------------------
    Assert-Nx 'NX04.json declares 23 entries' ($tweaks.Count -eq 23) ("count=$($tweaks.Count)")
    Assert-Nx 'NX04.json category id' ($cat.category -eq 'NX04')
    $expectedIds = @(1..23 | ForEach-Object { 'NX04-{0:000}' -f $_ })
    $actualIds = @($tweaks | ForEach-Object { $_.id })
    Assert-Nx 'all NX04-001..023 present' ((@($expectedIds | Where-Object { $actualIds -notcontains $_ })).Count -eq 0) (($expectedIds | Where-Object { $actualIds -notcontains $_ }) -join ',')

    $fieldIssues = New-Object System.Collections.Generic.List[string]
    foreach ($t in $tweaks) {
        foreach ($rf in @($schema.requiredFields)) {
            if (-not $t.PSObject.Properties[$rf]) { $fieldIssues.Add("$($t.id): $rf") }
        }
        if (@($schema.riskClasses) -notcontains $t.risk) { $fieldIssues.Add("$($t.id): risk") }
        if (@($schema.evidenceLevels) -notcontains $t.evidence) { $fieldIssues.Add("$($t.id): evidence") }
        if (@($schema.statuses) -notcontains $t.status) { $fieldIssues.Add("$($t.id): status") }
        if (@($schema.modificationTypes) -notcontains $t.modificationType) { $fieldIssues.Add("$($t.id): modificationType") }
    }
    Assert-Nx 'required fields and enums valid' ($fieldIssues.Count -eq 0) ($fieldIssues -join '; ')

    # -----------------------------------------------------------------------
    # 1. Evidence consistency for NX04-003 / NX04-005
    #    - E1 needs a Microsoft/vendor documentation URL;
    #    - the registry level must equal the catalogue row (single source of
    #      truth cross-check);
    #    - nothing above the owner-testing floor (E2+) is claimed.
    # -----------------------------------------------------------------------
    $catalogue = Get-Content (Join-Path $repo 'docs\TWEAK_CATALOGUE.md') -Raw -Encoding UTF8
    function Get-NxCatalogueEvidence([string]$Id) {
        $m = [regex]::Match($catalogue, '(?m)^\|\s*' + [regex]::Escape($Id) + '\s*\|([^\n]*)$')
        if (-not $m.Success) { return $null }
        $cells = @($m.Groups[1].Value -split '\|' | ForEach-Object { $_.Trim() })
        $ev = @($cells | Where-Object { $_ -match '^E[0-4]$' })
        if ($ev.Count -ge 1) { return $ev[0] }
        return $null
    }
    foreach ($id in @('NX04-003', 'NX04-005')) {
        $t = @($tweaks | Where-Object { $_.id -eq $id })[0]
        $vendorDoc = @($t.documentationSource | Where-Object { ([string]$_) -match '(?i)(microsoft\.com|windows\.com|nvidia\.com|amd\.com|intel\.com)' }).Count -gt 0
        $sourceOk = (@($t.documentationSource).Count -ge 1) -and (($t.evidence -ne 'E1') -or $vendorDoc)
        Assert-Nx ("$id evidence has matching documentation provenance") $sourceOk ("evidence=$($t.evidence) vendorDoc=$vendorDoc")
        $catEv = Get-NxCatalogueEvidence $id
        Assert-Nx ("$id evidence matches the catalogue") ($null -ne $catEv -and [string]$t.evidence -eq [string]$catEv) ("registry=$($t.evidence) catalogue=$catEv")
        Assert-Nx ("$id claims no owner/performance evidence") (@('E0', 'E1', 'E2', 'E3', 'E4') -contains $t.evidence -and $t.evidence -notin @('E3', 'E4'))
    }

    $t005 = @($tweaks | Where-Object { $_.id -eq 'NX04-005' })[0]
    Assert-Nx 'NX04-005 TROUBLESHOOTING is presetExcluded' ([string]$t005.risk -eq 'TROUBLESHOOTING' -and [bool]$t005.presetExcluded)
    $fn005 = @($t005.apply.actions | ForEach-Object { [string]$_.function })
    Assert-Nx 'NX04-005 uses the read-only FSO guide only' ($fn005.Count -eq 1 -and $fn005[0] -eq 'Get-NxGameFsoOverrideGuide' -and $null -ne (Get-Command -Name $fn005[0] -ErrorAction SilentlyContinue)) ($fn005 -join ',')
    $guide = Get-NxGameFsoOverrideGuide -AppPath (Join-Path $tmpRoot 'game.exe')
    Assert-Nx 'NX04-005 guide is the documented UI route, never a write' ($guide.mechanismAvailability -eq 'DocumentedOwnerUiRoute' -and [string]$guide.honestyStatement -match '(?i)does not write')
    Assert-Nx 'NX04-005 guide keeps the documented-problem gate' ([string]$guide.documentedProblemGate -match '(?i)documented FSO-related symptom')
    Assert-Nx 'NX04-005 is read-only with honest rollback labeling' (
        $t005.rollback.reversible -eq $false -and
        [string]$t005.rollback.procedure -match 'Read-only; no state change'
    ) ("reversible=$($t005.rollback.reversible) procedure=$($t005.rollback.procedure)")

    # -----------------------------------------------------------------------
    # 2. NX04-008 is a read-only report and must not be laptop-gated (P1-11)
    # -----------------------------------------------------------------------
    $t008 = @($tweaks | Where-Object { $_.id -eq 'NX04-008' })[0]
    $fn008 = @($t008.apply.actions | ForEach-Object { [string]$_.function })
    Assert-Nx 'NX04-008 is a read-only Get- report' ([string]$t008.modificationType -eq 'none' -and [string]$t008.kind -eq 'diagnostic' -and $fn008.Count -eq 1 -and $fn008[0] -match '^Get-') ("kind=$($t008.kind) mt=$($t008.modificationType) fn=$($fn008 -join ',')")

    $generator = Join-Path $repo 'tools\Invoke-NxBuild.ps1'
    $outDir = Join-Path $tmpRoot 'gen'
    $savedEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { $raw = & powershell.exe @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $generator, '-Version', '0.11.0', '-OutDir', $outDir) 2>&1; $code = $LASTEXITCODE }
    finally { $ErrorActionPreference = $savedEap }
    $genText = (@($raw) | Out-String)
    $genFailLine = (@($genText -split "`r?`n" | Where-Object { $_ -match 'ERROR:|RESULT:' } | Select-Object -First 1) -join ' ')

    if ($code -ne 0) {
        Assert-Nx 'NX04-008 is not gated behind the laptop form factor' $false ("generation did not complete: $genFailLine")
    } else {
        $option008 = ''
        $block008 = $false
        $nx04Yml = Join-Path $outDir 'Configuration\Tasks\nx04.yml'
        if (Test-Path -LiteralPath $nx04Yml) {
            $current = $null
            foreach ($line in @(Get-Content -LiteralPath $nx04Yml -Encoding UTF8)) {
                if ($line -match "^\s*#\s*'(?<id>NX04-\d{3})\b") { $current = $Matches['id']; if ($current -eq 'NX04-008') { $block008 = $true }; continue }
                if ($null -ne $current -and $line -match "^\s*option:\s*'(?<opt>[^']+)'" -and $current -eq 'NX04-008') { $option008 = $Matches['opt']; break }
            }
        }
        Assert-Nx 'NX04-008 is emitted in the generated task' $block008 'NX04-008 block missing from nx04.yml'
        Assert-Nx 'NX04-008 is not gated behind the laptop form factor' ($block008 -and [string]::IsNullOrWhiteSpace($option008)) ("emitted option='$option008'")
    }

    Write-Output ''
    Write-Output ("RESULT: " + $(if ($script:fail -eq 0) { 'PASSED' } else { 'FAILED' }) + " - $script:pass passed, $script:fail failed ($script:pending pending)")
}
finally {
    if (Test-Path -LiteralPath $tmpRoot) { Remove-Item -LiteralPath $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue }
}

if ($script:fail -gt 0) { exit 1 }
exit 0
