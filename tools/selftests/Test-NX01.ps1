# SPDX-License-Identifier: MIT
#Requires -Version 5.1
<#
    Test-NX01.ps1 - NX01 (Start, Search & Updates) category self-test.

    SAFETY BOUNDARY: read-only toward Windows and writes only to a throwaway
    temp path. It dot-sources the engine + NX01 functions (no side effects at
    load), validates registry/NX01.json statically against the schema, and
    calls only read-only helpers (Get-NxSearchCrawlScopeInventory).
    It NEVER applies, journals or changes a Windows setting.

    Covers: entry set + required fields, edition consistency, NX01-009
    report-only/Defined state, NX01-013 example-only window, NX01-004 evidence.

    Exit code: 0 = all assertions pass, 1 = at least one failure.
    Assertions whose Phase C fix has not landed are reported as PENDING (never
    a false PASS) and do not fail the suite.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$repo = Join-Path $PSScriptRoot '..\..'
$core = Join-Path $repo 'src\nxcore'
foreach ($m in 'NxJournal.ps1', 'NxBuild.ps1', 'NxVerify.ps1', 'NxHardware.ps1', 'NxCompat.ps1', 'NxRollback.ps1', 'NxApply.ps1') {
    . (Join-Path $core $m)
}
. (Join-Path $core 'functions\NX01.ps1')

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

$schema = Get-Content (Join-Path $repo 'registry\schema.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$cat = Get-Content (Join-Path $repo 'registry\NX01.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$tweaks = @($cat.tweaks)

# ---------------------------------------------------------------------------
# 0. Entry set, required fields and enums
# ---------------------------------------------------------------------------
Assert-Nx 'NX01.json declares 16 entries' ($tweaks.Count -eq 16) ("count=$($tweaks.Count)")
Assert-Nx 'NX01.json category id' ($cat.category -eq 'NX01')
$expectedIds = @(1..16 | ForEach-Object { 'NX01-{0:000}' -f $_ })
$actualIds = @($tweaks | ForEach-Object { $_.id })
Assert-Nx 'all NX01-001..016 present' ((@($expectedIds | Where-Object { $actualIds -notcontains $_ })).Count -eq 0) (($expectedIds | Where-Object { $actualIds -notcontains $_ }) -join ',')

# P2 hygiene: NX01-007 asserts the Windows default, so it is not an optimization.
$t107 = @($tweaks | Where-Object { $_.id -eq 'NX01-007' })[0]
Assert-Nx 'NX01-007 is preset-excluded and labelled a default assertion' (
    [bool]$t107.presetExcluded -and
    [string]$t107.description -match '(?i)verification/default assertion; no performance claim'
) ("presetExcluded=$($t107.presetExcluded) description=$($t107.description)")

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

# ---------------------------------------------------------------------------
# 1. Edition consistency
#    - every declared edition is a real Windows edition;
#    - a Windows Update policy write is documented for Pro/Enterprise/
#      Education only, so it is never offered to Home;
#    - every entry with an HKLM policy write requires Admin.
# ---------------------------------------------------------------------------
$validEditions = @('Home', 'Pro', 'Enterprise', 'Education')
$editionIssues = New-Object System.Collections.Generic.List[string]
foreach ($t in $tweaks) {
    if (@($t.editions).Count -eq 0) { $editionIssues.Add("$($t.id): no editions") }
    foreach ($e in @($t.editions)) {
        if ($validEditions -notcontains $e) { $editionIssues.Add("$($t.id): edition '$e'") }
    }
    $policyWrites = @($t.apply.actions | Where-Object {
        [string]$_.type -eq 'registry' -and [string]$_.path -like 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\*'
    })
    $updatePolicyWrites = @($policyWrites | Where-Object { [string]$_.path -like '*\WindowsUpdate*' })
    if ($updatePolicyWrites.Count -gt 0 -and @($t.editions) -contains 'Home') {
        $editionIssues.Add("$($t.id): Home offered a Windows Update policy write")
    }
    if ($policyWrites.Count -gt 0 -and [string]$t.privileges -ne 'Admin') {
        $editionIssues.Add("$($t.id): policy write without Admin privilege")
    }
}
Assert-Nx 'edition declarations are consistent with policy scope' ($editionIssues.Count -eq 0) ($editionIssues -join '; ')

# ---------------------------------------------------------------------------
# 2. Registry target hygiene (no ControlSet00x, no duplicate targets)
# ---------------------------------------------------------------------------
$targetMap = @{}
$targetIssues = New-Object System.Collections.Generic.List[string]
foreach ($t in $tweaks) {
    foreach ($a in @($t.apply.actions)) {
        if ([string]$a.type -ne 'registry') { continue }
        $key = ("$($a.path)|$($a.name)").ToLower()
        if ($targetMap.ContainsKey($key)) { $targetIssues.Add("$($t.id) duplicates $($targetMap[$key]) -> $key") } else { $targetMap[$key] = $t.id }
        if ($a.path -match 'ControlSet00[12]') { $targetIssues.Add("$($t.id): ControlSet00x") }
        if ($a.path -match '(?i)ContentDeliveryManager' -and $a.name -match '^Start_Track') { $targetIssues.Add("$($t.id): NX15-005 Start_Track family") }
    }
}
Assert-Nx 'registry targets unique, CurrentControlSet only, no NX15-005 family' ($targetIssues.Count -eq 0) ($targetIssues -join '; ')

# ---------------------------------------------------------------------------
# 3. NX01-004 evidence + boundary
#    E1 requires a Microsoft/vendor documentation URL; E0 must still list its
#    provenance. The entry owns the Start suggestion families only.
# ---------------------------------------------------------------------------
$t104 = @($tweaks | Where-Object { $_.id -eq 'NX01-004' })[0]
$docUrls = @($t104.documentationSource | Where-Object { ([string]$_) -match '^https?://' })
$hasVendorDoc = @($docUrls | Where-Object { $_ -match '(?i)(microsoft\.com|windows\.com)' }).Count -gt 0
$evidenceOk = ($t104.evidence -eq 'E1' -and $hasVendorDoc) -or ($t104.evidence -eq 'E0' -and @($t104.documentationSource).Count -ge 1)
Assert-Nx 'NX01-004 evidence matches its documentation sources' $evidenceOk ("evidence=$($t104.evidence) vendorDoc=$hasVendorDoc sources=$(@($t104.documentationSource).Count)")

$acts104 = @($t104.apply.actions)
$names104 = @($acts104 | Where-Object { [string]$_.type -eq 'registry' } | ForEach-Object { [string]$_.name })
Assert-Nx 'NX01-004 writes exactly the two documented suggestion values' (
    $acts104.Count -eq 2 -and
    @($names104 | Where-Object { $_ -eq 'SubscribedContent-338389Enabled' }).Count -eq 1 -and
    @($names104 | Where-Object { $_ -eq 'Start_IrisRecommendations' }).Count -eq 1
) ($names104 -join ',')
Assert-Nx 'NX01-004 declares capability paths (missing family skips, never fabricated)' (@($acts104 | Where-Object { [string]::IsNullOrWhiteSpace([string]$_.capabilityPath) }).Count -eq 0)
Assert-Nx 'NX01-004 does not claim the NX15-005 recent/pinned families' (@($acts104 | Where-Object { [string]$_.name -match '^Start_(TrackDocs|TrackProgs)' }).Count -eq 0)

# ---------------------------------------------------------------------------
# 4. NX01-009: Defined/report-only, and its declared action must exist
# ---------------------------------------------------------------------------
$t109 = @($tweaks | Where-Object { $_.id -eq 'NX01-009' })[0]
Assert-Nx 'NX01-009 is Defined (no shipped mutation path)' ($t109.status -eq 'Defined') ("status=$($t109.status)")
$inv = Get-NxSearchCrawlScopeInventory
Assert-Nx 'NX01-009 read-only inventory ships and reports readOnly' ($inv.readOnly -eq $true -and $null -ne $inv.service)
Assert-Nx 'NX01-009 inventory owns scope only (WSearch config stays NX11-008)' ([string]$inv.service.note -match 'NX11-008')

$fn109 = @($t109.apply.actions | ForEach-Object { [string]$_.function })
$missing109 = @($fn109 | Where-Object { $null -eq (Get-Command -Name $_ -ErrorAction SilentlyContinue) })
$mutating109 = @($fn109 | Where-Object { $_ -match '^Set-' })
Assert-Nx 'NX01-009 declares no executable apply action' (@($t109.apply.actions).Count -eq 0) ("actions=$(@($t109.apply.actions).Count) fns=$($fn109 -join ',')")
$nx01Source = Get-Content (Join-Path $core 'functions\NX01.ps1') -Raw -Encoding UTF8
Assert-Nx 'NX01-009 read-only inventory helper is implemented in the module' (
    $nx01Source -match '(?m)^function\s+Get-NxSearchCrawlScopeInventory\b' -and
    $null -ne (Get-Command -Name 'Get-NxSearchCrawlScopeInventory' -ErrorAction SilentlyContinue) -and
    $missing109.Count -eq 0 -and $mutating109.Count -eq 0
) ("missing=$($missing109 -join ',') set=$($mutating109 -join ',')")

# ---------------------------------------------------------------------------
# 5. NX01-013: example-only active-hours window (audit P1: hard-coded 8-17)
# ---------------------------------------------------------------------------
$t113 = @($tweaks | Where-Object { $_.id -eq 'NX01-013' })[0]
$fixedWindow = @($t113.apply.actions | Where-Object { [string]$_.type -eq 'registry' -and ([int]$_.data -eq 8 -or [int]$_.data -eq 17) })
$declaresExample = ([string]$t113.technicalExplanation + ' ' + [string]$t113.proposedState) -match '(?i)example|defaults?.*edit|editable'
Assert-Nx 'NX01-013 states the window is editable, not a preference' $declaresExample
$exampleOnly = ($fixedWindow.Count -eq 0) -or ([bool]$t113.presetExcluded) -or ($t113.status -eq 'Defined')
Assert-Nx 'NX01-013 is example-only or configurable, not a fixed 08-17 write' $exampleOnly ("actions=$($fixedWindow.Count) status=$($t113.status) presetExcluded=$($t113.presetExcluded)")

Write-Output ''
Write-Output ("RESULT: " + $(if ($script:fail -eq 0) { 'PASSED' } else { 'FAILED' }) + " - $script:pass passed, $script:fail failed ($script:pending pending)")
if ($script:fail -gt 0) { exit 1 }
exit 0
