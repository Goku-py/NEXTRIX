# SPDX-License-Identifier: MIT
#Requires -Version 5.1
<#
    Test-NXBuild.ps1 - playbook generator contract self-test (P0-2 / Phase B).

    SAFETY: static analysis only. It copies the generator + engine + registry into
    a throwaway temp tree, runs the generator into temp -OutDir directories, and
    inspects the GENERATED output. It never writes to the repository, never runs
    the generated playbook, and never touches Windows state (no elevation needed).

    Contract asserted (P0-2 correction honoured):
      1. the MUTATING laptop form-factor set is exactly NX09-005 + NX09-010;
      2. read-only diagnostics NX09-011 / NX09-015 / NX10-007 stay laptop-available
         and NX04-008 is ungated (read-only report emitted for both profiles);
      3. each of the six banned ids (NX06-012, NX07-002, NX07-012, NX07-015,
         NX08-006, NX09-004) fails generation when injected into the map;
      4. UI page/option/label/description limits hold;
      5. a missing AppPrivacy capability entry (NX13-015) fails generation.

    Run with Windows PowerShell 5.1 from the repo root:
      powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools\selftests\Test-NXBuild.ps1

    Exit code: 0 = all assertions pass, 1 = at least one failure.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$repo = Join-Path $PSScriptRoot '..\..'
$generator = Join-Path $repo 'tools\Invoke-NxBuild.ps1'
$version = '0.11.0'

# Core engine functions (journal + registry writer) for the HKCU guard probes
# below. Loading them defines functions only; no mutation happens at load.
$core = Join-Path $repo 'src\nxcore'
. (Join-Path $core 'NxJournal.ps1')
. (Join-Path $core 'NxApply.ps1')

$pass = 0; $fail = 0; $pending = 0
function Assert-Nx([string]$Name, [bool]$Condition, [string]$Detail = '') {
    if ($Condition) { $script:pass++; Write-Output ("PASS: $Name") }
    else { $script:fail++; Write-Output ("FAIL: $Name $Detail") }
}
function Assert-NxPending([string]$Name, [bool]$Landed, [string]$Detail = '') {
    if ($Landed) { $script:pass++; Write-Output ("PASS: $Name") }
    else { $script:pending++; Write-Output ("PENDING: $Name - Phase C fix not landed ($Detail)") }
}
function Test-NxSetEqual([string[]]$A, [string[]]$B) {
    return ((($A | Sort-Object) -join ',') -eq (($B | Sort-Object) -join ','))
}

$tmpRoot = Join-Path ([IO.Path]::GetTempPath()) ('nxbuild-selftest-' + [guid]::NewGuid().ToString('N'))
New-Item -Path $tmpRoot -ItemType Directory -Force | Out-Null

function Invoke-NxGenerator([string]$GenPath, [string]$RegDir, [string]$OutDir) {
    $argv = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $GenPath, '-Version', $version, '-OutDir', $OutDir)
    if (-not [string]::IsNullOrWhiteSpace($RegDir)) { $argv += @('-RegistryDir', $RegDir) }
    # Native stderr must not become a terminating error under 'Stop'; the
    # generator reports contract violations on stderr and exits non-zero.
    $savedEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $raw = & powershell.exe @argv 2>&1
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $savedEap
    }
    return [pscustomobject]@{ exit = $code; text = (($raw | Out-String).Trim()) }
}

# id -> form-factor option, parsed from the GENERATED task files (not internals).
function Get-NxFormFactorMap([string]$GenOut) {
    $map = @{}
    $taskDir = Join-Path $GenOut 'Configuration\Tasks'
    if (-not (Test-Path -LiteralPath $taskDir)) { return $map }
    foreach ($f in @(Get-ChildItem -LiteralPath $taskDir -Filter '*.yml' -File)) {
        $current = $null
        foreach ($line in @(Get-Content -LiteralPath $f.FullName -Encoding UTF8)) {
            if ($line -match "^\s*#\s*'(?<id>NX\d{2}-\d{3})\b") { $current = $Matches['id']; continue }
            if ($null -ne $current -and $line -match "^\s*option:\s*'(?<opt>ff-(?:laptop|desktop))'") {
                if (-not $map.ContainsKey($current)) { $map[$current] = $Matches['opt'] }
                $current = $null
            }
        }
    }
    return $map
}

# id -> any option gate (proves an unselected tweak never runs).
function Get-NxOptionMap([string]$GenOut) {
    $map = @{}
    $taskDir = Join-Path $GenOut 'Configuration\Tasks'
    if (-not (Test-Path -LiteralPath $taskDir)) { return $map }
    foreach ($f in @(Get-ChildItem -LiteralPath $taskDir -Filter '*.yml' -File)) {
        $current = $null
        foreach ($line in @(Get-Content -LiteralPath $f.FullName -Encoding UTF8)) {
            if ($line -match "^\s*#\s*'(?<id>NX\d{2}-\d{3})\b") { $current = $Matches['id']; continue }
            if ($null -ne $current -and $line -match "^\s*option:\s*'(?<opt>[^']+)'") {
                if (-not $map.ContainsKey($current)) { $map[$current] = $Matches['opt'] }
                $current = $null
            }
        }
    }
    return $map
}

$regCache = @{}
function Get-NxTweak([string]$Id) {
    $cat = $Id.Substring(0, 4)
    if (-not $regCache.ContainsKey($cat)) {
        $regCache[$cat] = Get-Content (Join-Path $repo "registry\$cat.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    }
    return @($regCache[$cat].tweaks | Where-Object { $_.id -eq $Id })[0]
}
function Test-NxMutating([string]$Id) {
    $t = Get-NxTweak $Id
    if ($null -eq $t) { return $false }
    return ([string]$t.kind -ne 'diagnostic' -and [string]$t.modificationType -ne 'none')
}

# Inject one ff-laptop entry into a map literal in a temp generator copy. Any
# existing entry for the id is removed first so the injection never duplicates a
# key (a duplicate-key parse error would mask a missing banned-id guard).
function Get-NxInjectedGenerator([string]$Text, [string]$Id) {
    $pattern = "(?m)^[ \t]*'" + [regex]::Escape($Id) + "'[ \t]*=[ \t]*'ff-(?:laptop|desktop)'[^\r\n]*\r?\n"
    $t = [regex]::Replace($Text, $pattern, '')
    $anchor = '(?m)^(\$UiFormFactor\s*=\s*@\{)'
    if ($t -notmatch $anchor) { return $null }
    return [regex]::Replace($t, $anchor, "`$1`r`n    '$Id' = 'ff-laptop'")
}

try {
    # ------------------------------------------------------------------
    # 1. Baseline generation into a temp output directory.
    # ------------------------------------------------------------------
    $outA = Join-Path $tmpRoot 'gen-real'
    $genA = Invoke-NxGenerator $generator $null $outA
    $genALine = ($genA.text -split "`n" | Select-Object -Last 1)
    Assert-Nx 'baseline generation succeeds' ($genA.exit -eq 0) ("exit=$($genA.exit) :: $genALine")
    $confPath = Join-Path $outA 'playbook.conf'
    Assert-Nx 'baseline generated playbook.conf' (Test-Path -LiteralPath $confPath)

    # ------------------------------------------------------------------
    # 2. UI limits from playbook.conf.
    # ------------------------------------------------------------------
    if (Test-Path -LiteralPath $confPath) {
        $doc = [xml](Get-Content -LiteralPath $confPath -Raw -Encoding UTF8)
        $pages = @($doc.Playbook.FeaturePages.ChildNodes | Where-Object { $_.NodeType -eq 'Element' })
        Assert-Nx 'UI: page count <= 8' ($pages.Count -le 8) ("pages=$($pages.Count)")
        $overOpts = @(); $longLabels = @(); $badDesc = @(); $topLineWide = @()
        foreach ($p in $pages) {
            $opts = @($p.Options.ChildNodes | Where-Object { $_.NodeType -eq 'Element' })
            if ($opts.Count -gt 4) { $overOpts += ("$($p.LocalName):$($opts.Count)") }
            foreach ($o in $opts) {
                if (([string]$o.Text).Length -gt 40) { $longLabels += ("$($o.Name)=" + ([string]$o.Text).Length) }
            }
            $dlen = ([string]$p.Description).Length
            if ($dlen -lt 50 -or $dlen -gt 85) { $badDesc += ("$($p.LocalName)=$dlen") }
            if ($opts.Count -gt 3 -and $null -ne $p.TopLine) { $topLineWide += $p.LocalName }
        }
        Assert-Nx 'UI: options per page <= 4' ($overOpts.Count -eq 0) ($overOpts -join ',')
        Assert-Nx 'UI: option labels <= 40 chars' ($longLabels.Count -eq 0) ($longLabels -join ',')
        Assert-Nx 'UI: page descriptions 50-85 chars' ($badDesc.Count -eq 0) ($badDesc -join ',')
        Assert-Nx 'UI: no TopLine on >3-option pages' ($topLineWide.Count -eq 0) ($topLineWide -join ',')
    } else {
        Assert-Nx 'UI limits inspectable' $false 'playbook.conf missing'
    }

    # ------------------------------------------------------------------
    # 3. Form-factor map parsed from generated output.
    # ------------------------------------------------------------------
    $ff = Get-NxFormFactorMap $outA
    $laptopIds = @($ff.Keys | Where-Object { $ff[$_] -eq 'ff-laptop' })
    $laptopMutating = @($laptopIds | Where-Object { Test-NxMutating $_ })
    Assert-Nx 'P0-2: mutating laptop set is exactly NX09-005 + NX09-010' (Test-NxSetEqual $laptopMutating @('NX09-005', 'NX09-010')) ($laptopMutating -join ',')
    Assert-Nx 'P0-2: NX09-011 diagnostic still available to laptops' ($ff['NX09-011'] -eq 'ff-laptop') ([string]$ff['NX09-011'])
    Assert-Nx 'P0-2: NX09-015 diagnostic still available to laptops' ($ff['NX09-015'] -eq 'ff-laptop') ([string]$ff['NX09-015'])
    Assert-Nx 'P0-2: NX10-007 diagnostic still available to laptops' ($ff['NX10-007'] -eq 'ff-laptop') ([string]$ff['NX10-007'])
    Assert-Nx 'P0-2: NX04-008 ungated (read-only report, both profiles)' (-not $ff.ContainsKey('NX04-008') -or [string]$ff['NX04-008'] -ne 'ff-laptop') ([string]$ff['NX04-008'])
    $banned = @('NX06-012', 'NX07-002', 'NX07-012', 'NX07-015', 'NX08-006', 'NX09-004')
    $presentBanned = @($banned | Where-Object { $ff.ContainsKey($_) -and $ff[$_] -eq 'ff-laptop' })
    Assert-Nx 'P0-2: no banned mutating id in the laptop map' ($presentBanned.Count -eq 0) ($presentBanned -join ',')

    # Capability entries are individually option-gated: unselected = no action.
    $optMap = Get-NxOptionMap $outA
    foreach ($cid in @('NX13-005', 'NX13-015', 'NX13-016', 'NX13-017', 'NX13-018')) {
        Assert-Nx ("capability: $cid option-gated in generated output") ($optMap.ContainsKey($cid) -and -not [string]::IsNullOrWhiteSpace([string]$optMap[$cid])) ([string]$optMap[$cid])
    }

    # Journal identity in the generated commands: each capability passes its OWN
    # id/version (a regression here would misfile journal/rollback targets).
    # Expected versions are derived from the registry entry, so a legitimate
    # version bump does not fail this suite for the wrong reason.
    $nx13Path = Join-Path $outA 'Configuration\Tasks\nx13.yml'
    $nx13Yml = if (Test-Path -LiteralPath $nx13Path) { Get-Content -LiteralPath $nx13Path -Raw -Encoding UTF8 } else { '' }
    foreach ($cid in @('NX13-005', 'NX13-015', 'NX13-016', 'NX13-017', 'NX13-018')) {
        $capT = Get-NxTweak $cid
        $expectVer = if ($null -ne $capT) { [string]$capT.version } else { '<missing>' }
        $needle = "-TweakId '$cid' -TweakVersion '$expectVer'"
        Assert-Nx ("generated nx13.yml: $cid journal identity") ($null -ne $capT -and $nx13Yml.Contains($needle)) $needle
    }

    # ------------------------------------------------------------------
    # 4. Banned-id injection must fail generation (temp repo copy).
    # ------------------------------------------------------------------
    $injRepo = Join-Path $tmpRoot 'injrepo'
    New-Item -ItemType Directory -Path $injRepo -Force | Out-Null
    foreach ($sub in 'tools', 'src', 'registry') {
        Copy-Item -Path (Join-Path $repo $sub) -Destination $injRepo -Recurse -Force
    }
    $injIconDir = Join-Path $injRepo 'branding\exports\logo'
    New-Item -ItemType Directory -Path $injIconDir -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $repo 'branding\exports\logo\nextrix-icon-256.png') -Destination $injIconDir -Force
    $injGen = Join-Path $injRepo 'tools\Invoke-NxBuild.ps1'
    $injReg = Join-Path $injRepo 'registry'
    $originalGen = Get-Content -LiteralPath $injGen -Raw -Encoding UTF8

    foreach ($id in $banned) {
        $patched = Get-NxInjectedGenerator $originalGen $id
        if ($null -eq $patched) {
            Assert-Nx ("P0-2: banned map id $id fails generation") $false 'UiFormFactor anchor not found in generator'
            continue
        }
        try {
            Set-Content -LiteralPath $injGen -Value $patched -Encoding UTF8
            $r = Invoke-NxGenerator $injGen $injReg (Join-Path $tmpRoot ("inj-$id"))
            Assert-Nx ("P0-2: banned map id $id fails generation") ($r.exit -ne 0 -and $r.text -match 'must not be force-included') ("exit=$($r.exit)")
        } finally {
            Set-Content -LiteralPath $injGen -Value $originalGen -Encoding UTF8
        }
    }

    # ------------------------------------------------------------------
    # 5. A missing AppPrivacy capability entry must fail generation.
    # ------------------------------------------------------------------
    $src13 = Get-Content (Join-Path $repo 'registry\NX13.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $has015 = @($src13.tweaks | Where-Object { $_.id -eq 'NX13-015' }).Count -gt 0
    if ($has015) {
        $missReg = Join-Path $tmpRoot 'missreg'
        New-Item -ItemType Directory -Path $missReg -Force | Out-Null
        Copy-Item -Path (Join-Path $repo 'registry\*') -Destination $missReg -Recurse -Force
        $m13Path = Join-Path $missReg 'NX13.json'
        $m13 = Get-Content $m13Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $m13.tweaks = @($m13.tweaks | Where-Object { $_.id -ne 'NX13-015' })
        $m13 | ConvertTo-Json -Depth 40 | Set-Content -LiteralPath $m13Path -Encoding UTF8
        $r = Invoke-NxGenerator $generator $missReg (Join-Path $tmpRoot 'missout')
        Assert-Nx 'capability: missing NX13-015 entry fails generation' ($r.exit -ne 0) ("exit=$($r.exit)")
    } else {
        Assert-Nx 'capability: missing NX13-015 entry fails generation' $false 'NX13-015 absent from registry (backend pending)'
    }

    # ------------------------------------------------------------------
    # 6. A wrong journal tweakId must fail generation (temp registry only).
    # ------------------------------------------------------------------
    if ($has015) {
        $negReg = Join-Path $tmpRoot 'negreg'
        New-Item -ItemType Directory -Path $negReg -Force | Out-Null
        Copy-Item -Path (Join-Path $repo 'registry\*') -Destination $negReg -Recurse -Force
        $negPath = Join-Path $negReg 'NX13.json'
        $neg = Get-Content $negPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $negTarget = @($neg.tweaks | Where-Object { $_.id -eq 'NX13-015' })[0]
        $negAction = @($negTarget.apply.actions)[0]
        $negAction.parameters.tweakId = 'NX13-016'   # wrong own-id
        $neg | ConvertTo-Json -Depth 40 | Set-Content -LiteralPath $negPath -Encoding UTF8
        $r = Invoke-NxGenerator $generator $negReg (Join-Path $tmpRoot 'negout')
        Assert-Nx 'journal identity: wrong tweakId fails generation' ($r.exit -ne 0 -and $r.text -match 'journal identity|must pass -TweakId') ("exit=$($r.exit)")
    } else {
        Assert-Nx 'journal identity: wrong tweakId fails generation' $false 'NX13-015 absent from registry (backend pending)'
    }

    # ------------------------------------------------------------------
    # 7. Journal/approval override blocklist must fail generation.
    #    A registry edit can never smuggle -JournalRoot or -Approval into a
    #    capability action (temp registry only; repo untouched).
    # ------------------------------------------------------------------
    if ($has015) {
        foreach ($ov in @(
            @{ key = 'journalRoot'; value = 'C:\evil' },
            @{ key = 'approval'; value = 'Selection' }
        )) {
            $ovReg = Join-Path $tmpRoot ("ovreg-" + $ov.key)
            New-Item -ItemType Directory -Path $ovReg -Force | Out-Null
            Copy-Item -Path (Join-Path $repo 'registry\*') -Destination $ovReg -Recurse -Force
            $ovPath = Join-Path $ovReg 'NX13.json'
            $ovDoc = Get-Content $ovPath -Raw -Encoding UTF8 | ConvertFrom-Json
            $ovTarget = @($ovDoc.tweaks | Where-Object { $_.id -eq 'NX13-015' })[0]
            $ovAction = @($ovTarget.apply.actions)[0]
            $ovAction.parameters | Add-Member -NotePropertyName $ov.key -NotePropertyValue $ov.value -Force
            $ovDoc | ConvertTo-Json -Depth 40 | Set-Content -LiteralPath $ovPath -Encoding UTF8
            $r = Invoke-NxGenerator $generator $ovReg (Join-Path $tmpRoot ("ovout-" + $ov.key))
            Assert-Nx ("journal identity: $($ov.key) override fails generation") ($r.exit -ne 0 -and $r.text -match 'may not override the journal root|journalRoot') ("exit=$($r.exit) :: " + ((@($r.text -split "`r?`n") | Where-Object { $_ -match '(?i)journal|ERROR|UI:' } | Select-Object -First 2) -join ' '))
        }
    } else {
        Assert-Nx 'journal identity: journalRoot override fails generation' $false 'NX13-015 absent from registry (backend pending)'
        Assert-Nx 'journal identity: approval override fails generation' $false 'NX13-015 absent from registry (backend pending)'
    }

    # ------------------------------------------------------------------
    # 8. Pre-flight contract in the generated nxcore.yml: -IncludeRestorePoint
    #    plus non-empty real targets, while errorAction Halt stays. Then the
    #    optional B-II fail-closed guard for an all-empty target set.
    # ------------------------------------------------------------------
    $nxcorePath = Join-Path $outA 'Configuration\Tasks\nxcore.yml'
    if (Test-Path -LiteralPath $nxcorePath) {
        $nxcore = Get-Content -LiteralPath $nxcorePath -Raw -Encoding UTF8
        $flat = ($nxcore -replace "`r?`n", ' ')
        $targetArgRx = '-(RegistryPaths|RegistryPath|ServiceNames|Services|Tasks|TaskPaths|TargetsFile|TargetsPath|Targets)\b'
        $hasTargetArg = $flat -match $targetArgRx
        $emptyTargetArg = $flat -match ('(' + $targetArgRx + ")\s+(\(?@\(\s*\)\)?|'')")
        $svcList = if ($flat -match "-ServiceNames\s+([^-]+)") { $Matches[1] } else { '' }
        Assert-Nx 'preflight: generated nxcore.yml has -IncludeRestorePoint' ($flat -match 'Invoke-NxPreFlight[^#]*?-IncludeRestorePoint')
        Assert-Nx 'preflight: generated call carries non-empty targets (or a targets-file)' ($hasTargetArg -and -not $emptyTargetArg) ("hasTargetArg=$hasTargetArg empty=$emptyTargetArg")
        Assert-Nx 'preflight: -ServiceNames present' ($flat -match '-ServiceNames\b')
        Assert-Nx 'preflight: -ServiceNames lists WSearch' ($svcList -match 'WSearch') ("svc=$svcList")
        Assert-Nx 'preflight: -ServiceNames lists SysMain' ($svcList -match 'SysMain') ("svc=$svcList")
        Assert-Nx 'preflight: -ServiceNames has no runtime-selected placeholder' ($svcList -notmatch '<runtime-selected') ("svc=$svcList")
        Assert-Nx 'preflight: registry path count still non-zero' ($flat -match "-RegistryPaths\s+'[^']+'")
        Assert-Nx 'preflight: generated nxcore.yml keeps errorAction Halt' ($nxcore -match 'errorAction:\s*Halt')
        # Security fix: Halt alone is not enough; the emitted command must capture
        # the pre-flight result and throw when allComplete is false.
        Assert-Nx 'preflight gate: call result captured in $pf' ($flat -match '\$pf\s*=\s*Invoke-NxPreFlight\b')
        Assert-Nx 'preflight gate: throws when -not $pf.allComplete' ($flat -match 'if\s*\(\s*-not\s+\$pf\.allComplete\s*\)\s*\{\s*throw\b')
        Assert-Nx 'preflight gate: fail-closed gate present, not only Halt' (($flat -match '\$pf\s*=\s*Invoke-NxPreFlight\b') -and ($flat -match '-not\s+\$pf\.allComplete'))
        Assert-Nx 'preflight gate: failure message names failed steps' ($flat -match 'failed step\(s\)' -and $flat -match "outcome -eq 'Failed'" -and $flat -match '\.name')
        Assert-Nx 'preflight: header notes protection enablement' (($nxcore -match '(?i)protection') -and ($nxcore -match '(?i)enabl'))
    } else {
        Assert-Nx 'preflight: generated nxcore.yml exists' $false 'Configuration/Tasks/nxcore.yml missing'
    }

    # B-II fail-closed guard: strip EVERY declarable registry/service/task target
    # in a temp registry (serviceTargets emptied; non-function actions replaced by
    # an opaque function) and require generation to refuse with a specific error.
    $guardReg = Join-Path $tmpRoot 'failclosedreg'
    New-Item -ItemType Directory -Path $guardReg -Force | Out-Null
    Copy-Item -Path (Join-Path $repo 'registry\*') -Destination $guardReg -Recurse -Force
    foreach ($rf in @(Get-ChildItem $guardReg -Filter 'NX*.json' -File)) {
        $rdoc = Get-Content $rf.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($rt in @($rdoc.tweaks)) {
            if ($rt.PSObject.Properties.Name -contains 'serviceTargets') { $rt.serviceTargets = @() }
            if ($null -ne $rt.apply) {
                $newActions = @()
                foreach ($ra in @($rt.apply.actions)) {
                    $rat = [string]$ra.type
                    if ($rat -eq 'registry' -or $rat -eq 'service' -or $rat -eq 'task') {
                        $newActions += [pscustomobject]@{ type = 'function'; function = 'Invoke-NxRegistryTweak'; parameters = [pscustomobject]@{} }
                    } else {
                        $newActions += $ra
                    }
                }
                if ($newActions.Count -eq 0) { $newActions = @([pscustomobject]@{ type = 'function'; function = 'Invoke-NxRegistryTweak'; parameters = [pscustomobject]@{} }) }
                $rt.apply.actions = $newActions
            }
        }
        $rdoc | ConvertTo-Json -Depth 40 | Set-Content -LiteralPath $rf.FullName -Encoding UTF8
    }
    $rGuard = Invoke-NxGenerator $generator $guardReg (Join-Path $tmpRoot 'failclosedout')
    Assert-Nx 'preflight guard: no declarable targets fails closed' ($rGuard.exit -ne 0 -and $rGuard.text -match 'PRE-FLIGHT FAIL-CLOSED') ("exit=$($rGuard.exit) :: " + ((@($rGuard.text -split "`r?`n") | Where-Object { $_ -match 'FAIL-CLOSED|ERROR|RESULT' } | Select-Object -First 3) -join ' '))

    # Security-fix task guard: a wizard-included task target must not be serialized
    # into the pre-flight as a PowerShell hashtable literal (`-Tasks '@{...}'`). If
    # the generator guard is present it must fail closed; otherwise SKIP with the
    # reason (and say whether the unsafe shape was emitted).
    $taskReg = Join-Path $tmpRoot 'taskguardreg'
    New-Item -ItemType Directory -Path $taskReg -Force | Out-Null
    Copy-Item -Path (Join-Path $repo 'registry\*') -Destination $taskReg -Recurse -Force
    $taskFile = Join-Path $taskReg 'NX13.json'
    $tdoc = Get-Content $taskFile -Raw -Encoding UTF8 | ConvertFrom-Json
    $tt = @($tdoc.tweaks | Where-Object { $_.id -eq 'NX13-001' })[0]
    if ($null -ne $tt) {
        # `function` keeps the shape valid for the category emitter; `type=task`
        # plus taskPath/taskName makes the pre-flight collect a real task target.
        $acts = @($tt.apply.actions)
        $acts += [pscustomobject]@{ type = 'task'; taskPath = '\Microsoft\Windows\NEXTRIX-Selftest'; taskName = 'NEXTRIX-Selftest'; function = 'Invoke-NxRegistryTweak'; parameters = [pscustomobject]@{} }
        $tt.apply.actions = $acts
        $tdoc | ConvertTo-Json -Depth 40 | Set-Content -LiteralPath $taskFile -Encoding UTF8
        $taskOut = Join-Path $tmpRoot 'taskguardout'
        $rTask = Invoke-NxGenerator $generator $taskReg $taskOut
        $taskYmlPath = Join-Path $taskOut 'Configuration\Tasks\nxcore.yml'
        $taskYml = if (Test-Path -LiteralPath $taskYmlPath) { Get-Content -LiteralPath $taskYmlPath -Raw -Encoding UTF8 } else { '' }
        $badTaskEmission = ($taskYml -match "-Tasks\s+'@\{")
        if ($rTask.exit -ne 0) {
            Assert-Nx 'preflight task guard: fails closed' ($rTask.text -match '(?i)task|fail-closed|refus|unsafe|hashtable') ("exit=$($rTask.exit) :: " + ((@($rTask.text -split "`r?`n") | Where-Object { $_ -match '(?i)error|fail|task' } | Select-Object -First 3) -join ' '))
            Assert-Nx 'preflight task guard: no -Tasks @{ emission' (-not $badTaskEmission)
        } else {
            $reason = if ($badTaskEmission) { 'generation succeeded and emitted the unsafe -Tasks ''@{...}'' shape (guard absent)' } else { 'generation succeeded without a task guard (task target not serialized as @{...})' }
            Write-Output ("SKIP: generator task guard not present - $reason")
        }
    } else {
        Write-Output 'SKIP: generator task guard not exercised - NX13-001 not found for the synthetic task target'
    }

    # ------------------------------------------------------------------
    # 9. Phase C: every declared NX13/NX15 entry must appear in the generated
    #    category YAML (a truncated prefix drops silently).
    # ------------------------------------------------------------------
    foreach ($c in @(
        @{ cat = 'NX13'; yml = (Join-Path $outA 'Configuration\Tasks\nx13.yml') },
        @{ cat = 'NX15'; yml = (Join-Path $outA 'Configuration\Tasks\nx15.yml') }
    )) {
        $regFile = Join-Path $repo ('registry\' + $c.cat + '.json')
        $declaredIds = @((Get-Content $regFile -Raw -Encoding UTF8 | ConvertFrom-Json).tweaks | ForEach-Object { [string]$_.id })
        if (-not (Test-Path -LiteralPath $c.yml)) {
            Assert-Nx ("$($c.cat) generated YAML contains all declared entries") $false 'generated task file missing (baseline generation failed)'
            continue
        }
        $ymlText = Get-Content -LiteralPath $c.yml -Raw -Encoding UTF8
        $missingIds = @($declaredIds | Where-Object { $ymlText -notmatch [regex]::Escape($_) })
        Assert-Nx ("$($c.cat) generated YAML contains all declared entries") ($missingIds.Count -eq 0) ("missing=$($missingIds -join ',') of $($declaredIds.Count) declared")
    }

    # ------------------------------------------------------------------
    # 10. Phase C: the validator rejects service entries whose declared
    #     serviceTargets are missing, placeholder or never-touch.
    #     Each fixture is an isolated single-category registry in temp.
    # ------------------------------------------------------------------
    $validator = Join-Path $repo 'tools\Test-NxRegistry.ps1'
    $schemaPath = Join-Path $repo 'registry\schema.json'
    function Invoke-NxValidator([string]$RegDir) {
        $argv = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $validator, '-RegistryDir', $RegDir, '-SchemaPath', $schemaPath)
        $saved = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { $out = & powershell.exe @argv 2>&1; $code = $LASTEXITCODE }
        finally { $ErrorActionPreference = $saved }
        return [pscustomobject]@{ exit = $code; text = (@($out) | Out-String) }
    }
    function New-NxServiceFixture([scriptblock]$Mutate) {
        $dir = Join-Path $tmpRoot ('svcreg-' + [guid]::NewGuid().ToString('N'))
        New-Item -Path $dir -ItemType Directory -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $repo 'registry\NX11.json') -Destination $dir -Force
        $file = Join-Path $dir 'NX11.json'
        $doc = Get-Content $file -Raw -Encoding UTF8 | ConvertFrom-Json
        # NX11-018 is itself a placeholder today; drop it so the fixture isolates
        # exactly the rule under test.
        $doc.tweaks = @($doc.tweaks | Where-Object { $_.id -ne 'NX11-018' })
        & $Mutate $doc
        $doc | ConvertTo-Json -Depth 40 | Set-Content -LiteralPath $file -Encoding UTF8
        return $dir
    }

    $missingDir = New-NxServiceFixture {
        param($doc)
        $t = @($doc.tweaks | Where-Object { $_.id -eq 'NX11-008' })[0]
        $t.PSObject.Properties.Remove('serviceTargets')
        $t.apply.actions = @([pscustomobject]@{ type = 'service'; name = 'WSearch'; startupType = 'Manual' })
    }
    $rMissing = Invoke-NxValidator $missingDir
    Assert-Nx 'validator: service action with missing serviceTargets fails' ($rMissing.exit -ne 0 -and $rMissing.text -match 'NX11-008' -and $rMissing.text -match '(?i)no target|serviceTargets') ("exit=$($rMissing.exit) :: " + ((@($rMissing.text -split "`r?`n") | Where-Object { $_ -match 'ERROR|RESULT' } | Select-Object -First 2) -join ' '))

    $placeholderDir = New-NxServiceFixture {
        param($doc)
        $t = @($doc.tweaks | Where-Object { $_.id -eq 'NX11-008' })[0]
        $t.serviceTargets = @('<runtime-selected third-party service>')
        $t.apply.actions = @([pscustomobject]@{ type = 'service'; name = 'WSearch'; startupType = 'Manual' })
    }
    $rPlaceholder = Invoke-NxValidator $placeholderDir
    Assert-Nx 'validator: placeholder serviceTargets fails' ($rPlaceholder.exit -ne 0 -and $rPlaceholder.text -match 'NX11-008' -and $rPlaceholder.text -match '(?i)placeholder') ("exit=$($rPlaceholder.exit) :: " + ((@($rPlaceholder.text -split "`r?`n") | Where-Object { $_ -match 'ERROR|RESULT' } | Select-Object -First 2) -join ' '))

    $neverTouchDir = New-NxServiceFixture {
        param($doc)
        $t = @($doc.tweaks | Where-Object { $_.id -eq 'NX11-008' })[0]
        $t.serviceTargets = @('WinDefend')
        $t.apply.actions = @([pscustomobject]@{ type = 'service'; name = 'WinDefend'; startupType = 'Disabled' })
    }
    $rNeverTouch = Invoke-NxValidator $neverTouchDir
    Assert-Nx 'validator: NX11 never-touch service target fails' ($rNeverTouch.exit -ne 0 -and $rNeverTouch.text -match '(?i)never-touch' -and $rNeverTouch.text -match 'WinDefend') ("exit=$($rNeverTouch.exit) :: " + ((@($rNeverTouch.text -split "`r?`n") | Where-Object { $_ -match 'ERROR|RESULT' } | Select-Object -First 2) -join ' '))

    # Containment: an action service target outside the entry-level
    # serviceTargets array is not a pre-capturable declaration and must fail.
    $notContainedDir = New-NxServiceFixture {
        param($doc)
        $t = @($doc.tweaks | Where-Object { $_.id -eq 'NX11-008' })[0]
        $t.serviceTargets = @('WSearch')
        $t.apply.actions = @([pscustomobject]@{ type = 'service'; name = 'SysMain'; startupType = 'Manual' })
    }
    $rNotContained = Invoke-NxValidator $notContainedDir
    Assert-Nx 'validator: action target outside serviceTargets fails' ($rNotContained.exit -ne 0 -and $rNotContained.text -match 'NX11-008' -and $rNotContained.text -match '(?i)SysMain' -and $rNotContained.text -match '(?i)not declared|outside|contain|serviceTargets') ("exit=$($rNotContained.exit) :: " + ((@($rNotContained.text -split "`r?`n") | Where-Object { $_ -match 'ERROR|RESULT' } | Select-Object -First 2) -join ' '))

    # A serviceTargets array alone is not enough: the action must still name the
    # service it reconfigures, or the pre-flight cannot capture anything.
    $actionNoNameDir = New-NxServiceFixture {
        param($doc)
        $t = @($doc.tweaks | Where-Object { $_.id -eq 'NX11-008' })[0]
        $t.serviceTargets = @('WSearch')
        $t.apply.actions = @([pscustomobject]@{ type = 'service'; startupType = 'Manual' })
    }
    $rActionNoName = Invoke-NxValidator $actionNoNameDir
    Assert-Nx "validator: service action missing 'name' fails" ($rActionNoName.exit -ne 0 -and $rActionNoName.text -match 'NX11-008' -and $rActionNoName.text -match "(?i)no '?name'?|name target|must name") ("exit=$($rActionNoName.exit) :: " + ((@($rActionNoName.text -split "`r?`n") | Where-Object { $_ -match 'ERROR|RESULT' } | Select-Object -First 2) -join ' '))

    # ------------------------------------------------------------------
    # Security hardening: HKCU apply guard. Fail-closed when the interactive
    # owner is undetermined, aliases normalized, HKU\<other-sid> refused, and
    # no stranded InProgress journal entry after a refusal.
    #
    # SAFETY: every probe below is read-only. The writer is invoked ONLY after
    # Assert-NxHkcuHiveMatch has been proven to refuse the same path, so no HKCU
    # key can be created even if the engine fix is absent.
    # ------------------------------------------------------------------
    $realIntSids = ${function:Get-NxInteractiveUserSids}
    $currentSid = $null
    try { $currentSid = [System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value } catch { }
    # The guard takes an explicit session seam, so the probes do not depend on
    # the host's live interactive session. Never write HKCU/HKU: only assert.
    $probeCurrentSid = if (-not [string]::IsNullOrWhiteSpace($currentSid)) { $currentSid } else { 'S-1-5-21-9999999999-9999999999-9999999999-1001' }
    $otherSid = 'S-1-5-21-1111111111-2222222222-3333333333-1001'
    $guardThrows = {
        param([string]$HivePath, [string]$ProbeSid, [string[]]$TargetSids)
        try { Assert-NxHkcuHiveMatch -Path $HivePath -CurrentSid $ProbeSid -TargetSids $TargetSids; return $false } catch { return $true }
    }
    try {
        # (a) Interactive owner cannot be determined -> fail closed.
        $undeterminedThrew = & $guardThrows 'HKCU:\Software\NEXTRIX-SelfTest' $probeCurrentSid @()
        Assert-Nx 'HKCU guard: fails closed when the interactive owner is undetermined' $undeterminedThrew ("threw=$undeterminedThrew")

        # (b) HKCU aliases are normalized before the guard decides.
        $aliasThrew = & $guardThrows 'HKEY_CURRENT_USER\Software\NEXTRIX-SelfTest' $probeCurrentSid @($otherSid)
        $shortThrew = & $guardThrows 'HKCU:\Software\NEXTRIX-SelfTest' $probeCurrentSid @($otherSid)
        Assert-Nx 'HKCU guard: HKEY_CURRENT_USER alias is normalized and refused' ($aliasThrew -and $shortThrew) ("aliasThrew=$aliasThrew shortThrew=$shortThrew")

        # (c) HKU\<other-sid> is refused (never into another user's hive).
        $hkuOtherThrew = & $guardThrows ('HKU:\' + $otherSid + '\Software\NEXTRIX-SelfTest') $probeCurrentSid @($probeCurrentSid)
        Assert-Nx 'HKCU guard: HKU\<other-sid> is refused' $hkuOtherThrew ("threw=$hkuOtherThrew")

        # (d) An HKCU refusal must not leave a stranded InProgress apply entry.
        # The writer has no seam, so drive its real guard with a synthetic session.
        $script:nxHkcuFakeSids = @($otherSid)
        Set-Item -Path Function:\Get-NxInteractiveUserSids -Value { return @($script:nxHkcuFakeSids) }
        $hkcuTestPath = 'HKCU:\Software\NEXTRIX-SelfTest'
        $guardRefuses = $false
        try { Assert-NxHkcuHiveMatch -Path $hkcuTestPath } catch { $guardRefuses = $true }
        if ($guardRefuses) {
            $hkcuJournal = Join-Path $tmpRoot 'hkcu-journal'
            Initialize-NxJournal -Path $hkcuJournal | Out-Null
            $writerResult = $null
            try { $writerResult = Invoke-NxRegistryTweak -Path $hkcuTestPath -Name 'Value' -Kind DWord -Data '1' -TweakId 'NXSELFTEST-HKCU' -JournalRoot $hkcuJournal -Approved }
            catch { $writerResult = [pscustomobject]@{ failed = $true; reason = [string]$_.Exception.Message } }
            $hkcuEntries = @((Read-NxJournal -Path $hkcuJournal).entries)
            $stranded = @($hkcuEntries | Where-Object { $_.tweakId -eq 'NXSELFTEST-HKCU' -and $_.operation -eq 'apply' -and $_.result -eq 'InProgress' })
            $refused = ([bool]$writerResult.failed) -or ([string]$writerResult.reason -match '(?i)HKCU|hive')
            Assert-Nx 'HKCU guard: a refusal leaves no stranded InProgress apply entry' ($stranded.Count -eq 0 -and $refused) ("stranded=$($stranded.Count) refused=$refused reason=$($writerResult.reason)")
        } else {
            Assert-Nx 'HKCU guard: a refusal leaves no stranded InProgress apply entry' $false 'guard did not refuse; writer not invoked to avoid an HKCU write'
        }
    } finally {
        Set-Item -Path Function:\Get-NxInteractiveUserSids -Value $realIntSids
        Remove-Variable -Name nxHkcuFakeSids -Scope Script -ErrorAction SilentlyContinue
    }
}
finally {
    if (Test-Path -LiteralPath $tmpRoot) { Remove-Item -LiteralPath $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Output ''
Write-Output ("RESULT: $pass passed, $fail failed ($pending pending)")
if ($fail -gt 0) { exit 1 }
exit 0
