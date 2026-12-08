# SPDX-License-Identifier: MIT
#Requires -Version 5.1
<#
    Test-NX02.ps1 - NX02 (Gaming) category self-test.

    SAFETY BOUNDARY: static registry analysis only. It dot-sources the engine
    for surface checks but never invokes a mutating NX02 function and never
    touches Windows state.

    Covers: entry set + required fields; NX02-003 claim honesty (the
    ApplicationManagement CSP AllowGameDVR leg is a Windows 10-era documented
    policy - no Windows 11 machine-wide claim); the Game DVR action shape.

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
. (Join-Path $core 'functions\NX02.ps1')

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
$cat = Get-Content (Join-Path $repo 'registry\NX02.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$tweaks = @($cat.tweaks)

# ---------------------------------------------------------------------------
# 0. Entry set, required fields, enums
# ---------------------------------------------------------------------------
Assert-Nx 'NX02.json declares 12 entries' ($tweaks.Count -eq 12) ("count=$($tweaks.Count)")
Assert-Nx 'NX02.json category id' ($cat.category -eq 'NX02')
$expectedIds = @(1..12 | ForEach-Object { 'NX02-{0:000}' -f $_ })
$actualIds = @($tweaks | ForEach-Object { $_.id })
Assert-Nx 'all NX02-001..012 present' ((@($expectedIds | Where-Object { $actualIds -notcontains $_ })).Count -eq 0) (($expectedIds | Where-Object { $actualIds -notcontains $_ }) -join ',')

# P2 hygiene: NX02-001 asserts the Windows default, so it is not an optimization.
$t201 = @($tweaks | Where-Object { $_.id -eq 'NX02-001' })[0]
Assert-Nx 'NX02-001 is preset-excluded and labelled a default assertion' (
    [bool]$t201.presetExcluded -and
    [string]$t201.description -match '(?i)verification/default assertion; no performance claim'
) ("presetExcluded=$($t201.presetExcluded) description=$($t201.description)")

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

$perfClaim = @($tweaks | Where-Object { ($_.description + ' ' + $_.objective + ' ' + $_.technicalExplanation + ' ' + (@($_.sideEffects) -join ' ')) -match '(?i)\b(faster|smoother|lower latency|fps|boost)\b' })
Assert-Nx 'no performance claims in NX02 text' ($perfClaim.Count -eq 0) (@($perfClaim | ForEach-Object { $_.id }) -join ',')

# ---------------------------------------------------------------------------
# 1. NX02-003 action shape: the documented three-write Game DVR set
# ---------------------------------------------------------------------------
$t003 = @($tweaks | Where-Object { $_.id -eq 'NX02-003' })[0]
$acts = @($t003.apply.actions)
$regActs = @($acts | Where-Object { [string]$_.type -eq 'registry' })
Assert-Nx 'NX02-003 is three declarative registry writes' ($acts.Count -eq 3 -and $regActs.Count -eq 3) ("actions=$($acts.Count) registry=$($regActs.Count)")

$expectedTargets = @{
    'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR|AppCaptureEnabled' = 0
    'HKCU:\SYSTEM\GameConfigStore|GameDVR_Enabled' = 0
    'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR|AllowGameDVR' = 0
}
$actionIssues = New-Object System.Collections.Generic.List[string]
foreach ($k in $expectedTargets.Keys) {
    $m = @($regActs | Where-Object { ("$($_.path)|$($_.name)").ToLower() -eq $k.ToLower() })
    if ($m.Count -ne 1) { $actionIssues.Add("missing/duplicate $k") }
    elseif ([string]$m[0].kind -ne 'DWord' -or [int]$m[0].data -ne $expectedTargets[$k]) { $actionIssues.Add("wrong kind/value for $k") }
}
Assert-Nx 'NX02-003 targets exactly the documented Game DVR values (DWord 0)' ($actionIssues.Count -eq 0) ($actionIssues -join '; ')
Assert-Nx 'NX02-003 uses no IFEO debugger hijack' (@($regActs | Where-Object { [string]$_.path -match '(?i)Image File Execution Options' }).Count -eq 0)
Assert-Nx 'NX02-003 leaves NX04-005 FSE values untouched' (@($regActs | Where-Object { [string]$_.name -match 'GameDVR_FSEBehavior|HonorUserFSEBehaviorMode|FSEBehaviorMode' }).Count -eq 0)
Assert-Nx 'NX02-003 is Admin (policy leg) with contingent approval' ([string]$t003.privileges -eq 'Admin' -and [string]$t003.approval -eq 'SelectionPlusConfirmation')
Assert-Nx 'NX02-003 discloses the per-user-only alternative entries' (
    ([string]$t003.technicalExplanation + ' ' + (@($t003.sideEffects) -join ' ')) -match 'NX02-004|NX02-007'
)

# ---------------------------------------------------------------------------
# 2. NX02-003 claim: the AllowGameDVR leg is the Windows 10-era
#    ApplicationManagement CSP; it must not be sold as a Windows 11
#    machine-wide guarantee.
# ---------------------------------------------------------------------------
$claim = ([string]$t003.description + ' ' + [string]$t003.objective + ' ' + [string]$t003.technicalExplanation + ' ' + (@($t003.sideEffects) -join ' ') + ' ' + [string]$t003.proposedState)
$qualifiesScope = $claim -match '(?i)windows\s*10|legacy|csp'
$explicitlyNotClaimed = $claim -match '(?i)not claimed[^.]{0,100}windows\s*11|no longer claims|does not (establish|claim|honor)[^.]{0,100}windows\s*11'
$unqualifiedMachineWide = @(($claim -split '(?<=[.!?])\s+') | Where-Object {
    $_ -match '(?i)machine-wide' -and $_ -notmatch '(?i)not claimed|no longer claims|not asserted|does not (establish|claim|honor)|legacy'
})
Assert-Nx 'NX02-003 qualifies the machine-wide leg as Windows 10 CSP scope' ($qualifiesScope -and $explicitlyNotClaimed -and $unqualifiedMachineWide.Count -eq 0) ("qualified=$qualifiesScope notClaimed=$explicitlyNotClaimed unqualified=" + ($unqualifiedMachineWide -join ' | '))

# The claim must still tell the owner what the policy leg does today, not hide it.
Assert-Nx 'NX02-003 still documents the AllowGameDVR policy action' ([string]$t003.technicalExplanation -match 'AllowGameDVR' -and [string]$t003.technicalExplanation -match 'ApplicationManagement|GameDVR.admx')

Write-Output ''
Write-Output ("RESULT: " + $(if ($script:fail -eq 0) { 'PASSED' } else { 'FAILED' }) + " - $script:pass passed, $script:fail failed ($script:pending pending)")
if ($script:fail -gt 0) { exit 1 }
exit 0
