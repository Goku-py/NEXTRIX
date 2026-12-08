# NEXTRIX v0.10.2 / v0.11.0 - Detailed Fix & Improvement Plan

**Status:** proposed, not started — **partially superseded 2026-12-08 (Phase B-I + B-II + C + D P2):** the workstream-A safety fixes are implemented (P0-1 permission split and P0-2 laptop map/values in Phase B-I; P0-3 activation and the P0-4 pre-flight gate in Phase B-II; the A4 P1 values and claim corrections in Phase C). **Phase C and the Phase D P2 hygiene pass are implemented in the working tree and target v0.11.0-beta.** The shipped A3 implementation activates by default with a verified High Performance fallback and only-if-ours rollback, rather than the optional `-Activate` switch sketched below. The gaming-page workstream (B) and the structural debloat (C4) remain unstarted; the no-op/deprecated labelling (C1/C2) is implemented. Baseline counts in this plan (4 pages / 10 checkboxes / 282 entries) are superseded by the shipped **5 pages / 14 checkboxes / 286 entries**.
**Source:** [AUDIT_REPORT_2026-12-06.md](AUDIT_REPORT_2026-12-06.md)  
**Scope:** safety fixes, value corrections, wizard surface improvements, validation and release.  
**Recommended release split:** v0.10.2 = safety hotfix (P0 + P1 values, no new page); v0.11.0 = Gaming & Performance page + catalogue hygiene.

---

## Phase status (2026-12-08)

| Workstream | State |
|---|---|
| A1 permission split, A2 laptop map, A3 activation, A5 generator guards | Implemented (Phase B-I / B-II, committed or in the working tree) |
| A4 P1 value corrections (NX03-001, NX05-004, NX08-008, NX11-009, NX11-008, NX15-006, NX09-006, NX09-007, NX17-011, plus NX13-005) | **Implemented in the Phase C working tree, targeting v0.11.0-beta** |
| Claim corrections (NX02-003 E0, NX01-009 report-only) and catalogue relabels (C2/C3) | **Implemented in Phase C** |
| Emission model, `serviceTargets` validation, HKCU hive guard, NX01/NX02/NX04 suites | **Implemented in Phase C** |
| Security hardening (HKCU fail-closed/headless/`HKU` refusal, NX09 reparse refusal + touched planes, NX06 locale/BITS) | **Implemented in Phase C** |
| Matrix regeneration (110 edges / 116 rows / 4 layers / 12 pairs / 5 groups; 242/199/3 engine actions) and CI gate (freshness + 28 pins) | **Implemented in Phase C** |
| B gaming page | Not started |
| C1 no-op labelling | **Implemented (Phase D P2)** — no-op entries labelled "verification/default assertion; no performance claim" and preset-excluded |
| C2 deprecated-entry labelling | **Implemented (Phase C/D)** — "NOT RECOMMENDED" and preset-excluded; IDs retained until v0.12.0 |
| C4 structural debloat / NX12 / NX19 implementation / composition functions | Not started |

Validation for Phase C: validator 286/0/0; generator 24 files / 0 errors / **8 warnings**; full gate **22 bounded runs, 21 PASS + 1 known non-admin `Test-NX06`**; focused NXBuild 60/0, NX09 129/0, NX11 76/0, NX04 17/0, NX01 17/0, NX02 13/0, NX19 151/0. For Phase D P2: validator 286/0/0, generator dry run 0 errors / 8 warnings, a temp-generation byte-comparison matched all 25 committed playbook files, and the matrix export reported 286 entries / 110 edges / 116 rows / 4 layers / 12 conflict pairs / 5 groups. GitHub Actions, an AME load and hardware apply/rollback were **not** run. The unchecked boxes in §9 remain the release gate and are not evidence of completion.

---

## 0. Goals and non-goals

### Goals

1. Remove every known way the current playbook can break a normal user (camera/microphone denial, laptop battery/network regressions, false Desktop power claim).
2. Correct values that hurt performance, battery, security or supportability.
3. Add a small, honest gaming surface that delivers the safe wins (Game DVR/background recording, windowed optimizations, VRR, active power plan) without promising "mid-high FPS".
4. Keep every change journaled and reversible; no new automatic security reductions.
5. Leave a validation trail: validator, generator, self-tests, clean-VM apply/rollback, and hardware/FPS evidence where claims are made.

### Non-goals for this plan

- No VBS/HVCI disable, Defender disable, Windows Update disable, UAC change, or timer/HPET/MSI snake oil.
- No app-removal implementation in v0.10.2/v0.11.0 (NX12 stays plan-only until its own milestone).
- No new kernel drivers, services or bundled binaries.
- No performance claims until measured with PresentMon/CapFrameX on real hardware.

---

## 1. Release strategy

| Release | Contents | Risk | Gate |
|---|---|---|---|
| v0.10.2 | P0 fixes + P1 value corrections + guards. No new wizard page; same 4-page/10-checkbox shape. | Low-medium | Validator + generator + self-tests + clean-VM apply/rollback for changed tweaks |
| v0.11.0 | 5th "Gaming & Performance" page (3 checkboxes), catalogue hygiene, docs refresh. | Medium | v0.10.2 gates + AME load test with 5 pages + gaming apply/rollback + FPS measurement |

Why split: the safety fixes can ship immediately without waiting for the page-layout and hardware/FPS validation. If v0.11.0 slips, users still get the safe build.

---

## 2. Workstream A - v0.10.2 safety hotfix

### A1. Make "Location" mean location only

**Files**

- [registry/NX13.json](registry/NX13.json#L119) - NX13-005.
- [tools/Invoke-NxBuild.ps1](tools/Invoke-NxBuild.ps1#L613) - q-location bundle text.
- Generated [playbook/Configuration/Tasks/nx13.yml](playbook/Configuration/Tasks/nx13.yml#L109).
- [docs/PROJECT_ARCHITECTURE.md](docs/PROJECT_ARCHITECTURE.md#L93), [docs/MANUAL_TESTING_GUIDE.md](docs/MANUAL_TESTING_GUIDE.md), [docs/CHANGELOG.md](docs/CHANGELOG.md).

**Exact changes**

1. In NX13-005 apply.actions[0].parameters:
   - before: permissions = ["location","camera","microphone","contacts","calendar"], mode = "Deny"
   - after: permissions = ["location"], mode = "Deny"
2. Update NX13-005 text:
   - description: "Force-denies the AppPrivacy default for location only; camera, microphone, contacts and calendar remain user-controlled."
   - proposedState: location = 2; other capabilities untouched.
   - sideEffects: location-dependent apps may stop; no camera/microphone impact.
   - technicalExplanation: state the scope decision and that other capabilities are separate explicit-consent CLI calls.
   - version: 1 -> 2.
3. Change the q-location display text to "Block location access" (<=40 chars). Keep the page description generic.
4. Add a generator guard in New-NxPlaybookConf (after selectableById is built):
   - resolve the q-location bundle's actions;
   - if any is Set-NxAppPermissionDefaults and its permissions contains camera or microphone, throw with a clear message;
   - allow only location for the deny path, or require Approval = ExplicitConsent and no wizard bundle.
5. Add a selftest tools/selftests/Test-NxGenerator.ps1 (new):
   - copies the registry to a temp directory;
   - mutates NX13-005 to add camera to permissions;
   - runs Invoke-NxBuild.ps1 -RegistryDir <temp> -OutDir <temp>;
   - asserts a non-zero exit and the guard message;
   - restores nothing (temp only).

**Acceptance**

- Generated nx13.yml contains -Permissions 'location' only.
- Generated playbook.conf still has 5 pages / 14 checkboxes (the 4 pages / 10 checkboxes figure this acceptance was written against is superseded).
- The negative test fails with the guard message.
- No camera/microphone string in the q-location action.

**Estimate:** 0.5 day.

---

### A2. Remove the unsafe automatic laptop pack

**Files**

- [tools/Invoke-NxBuild.ps1](tools/Invoke-NxBuild.ps1#L642) - $UiFormFactor.
- Generated nx06.yml, nx07.yml, nx08.yml, nx09.yml.
- [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md#L26), [docs/PROJECT_ARCHITECTURE.md](docs/PROJECT_ARCHITECTURE.md#L93), [docs/OWNER_HANDOVER.md](docs/OWNER_HANDOVER.md).

**Exact changes**

1. Remove these keys from $UiFormFactor:
   - NX06-012 (storage D3 PreventD3)
   - NX07-002 (all NIC power saving disabled)
   - NX07-012 (Wi-Fi roaming Lowest)
   - NX07-015 (Wi-Fi transmit Highest)
   - NX08-006 (Bluetooth remote wake Disabled)
   - NX09-004 (PCIe ASPM 0/0)
2. Keep:
   - NX09-005 (USB selective suspend AC off / DC on)
   - NX09-010 (lid close AC do nothing / DC sleep)
   - NX04-008, NX09-011, NX09-015, NX10-007 (reports)
   - NX09-002 (Desktop; see A3)
3. Add a blocklist guard:
   - $UiFormFactorBlocklist = @('NX06-012','NX07-002','NX07-012','NX07-015','NX08-006','NX09-004')
   - throw if any blocklisted ID is ever added back to $UiFormFactor.
4. Update docs: form-factor count 13 -> 7; explain the six are CLI-only, not auto-applied.
5. Keep the registry entries intact; the CLI functions remain available for users who explicitly want them.

**Acceptance**

- Generated YAML contains no option: 'ff-laptop' action for the six IDs.
- ff-laptop still has NX09-005/010 + four reports.
- The blocklist guard fails a synthetic re-add in a selftest.
- Docs and handover counts agree.

**Estimate:** 0.5 day.

---

### A3. Actually activate the Desktop Ultimate Performance plan

**Files**

- [src/nxcore/functions/NX09.ps1](src/nxcore/functions/NX09.ps1#L739) - Add-NxUltimatePerformancePlan.
- [registry/NX09.json](registry/NX09.json#L36) - NX09-002 action parameters.
- Generated [nx09.yml](playbook/Configuration/Tasks/nx09.yml#L15).
- Rollback path [NX09.ps1](src/nxcore/functions/NX09.ps1#L1451).

**Exact changes**

1. Add [switch]$Activate to Add-NxUltimatePerformancePlan.
2. After the plan is verified ($verified block), if -Activate:
   - call Invoke-NxPowerCfg -PowerCfgArgs @('/setactive', $createdGuid);
   - re-read Get-NxActivePowerScheme and verify the GUID;
   - extend $modified with activated = $true and priorActiveGuid = $original.priorActiveGuid;
   - journal a verify entry with the active GUID.
3. On activation failure:
   - best-effort switch back to $original.priorActiveGuid if it still exists;
   - delete the just-created plan if it is not active;
   - journal failed with the reason;
   - return Failed; do not leave the new plan active.
4. Handle the already-provisioned path: when the NEXTRIX plan already exists (for example from a v0.10.1 run) and -Activate is set, switch to it if it is not active, verify, and journal an idempotent activation instead of returning early.
5. Registry NX09-002 parameters: add "activate": true; bump version to 2.
6. Generator already passes function parameters; no emitter change needed beyond regeneration.
7. Rollback: the existing powerPlanLifecycle path already switches to priorActiveGuid before deleting the created plan ([NX09.ps1](src/nxcore/functions/NX09.ps1#L1483)); verify with a test. If priorActiveGuid is missing, it falls back to Balanced and journals the divergence.
7. Add selftest coverage in tools/selftests/Test-NX09.ps1:
   - create a test plan with a non-stock GUID;
   - assert active GUID changes after apply;
   - assert rollback restores the prior GUID and deletes the created plan.

**Acceptance**

- powercfg /getactivescheme shows the NEXTRIX GUID after Desktop apply.
- Rollback restores the prior plan and the NEXTRIX plan is gone.
- On a failed activation, no NEXTRIX plan is active.
- The Desktop TopLine is now true.

**Estimate:** 1 day.

---

### A4. P1 value corrections

Apply only the values that affect shipped or clearly harmful behaviour in v0.10.2. Values that only affect CLI-only advanced entries can move to v0.11.0/catalogue hygiene.

| ID | File | Current | New | Version |
|---|---|---|---|---|
| NX03-001 | registry/NX03.json | acPercent: 100 | acPercent: 10 (DC stays 5) | 2 |
| NX05-004 | registry/NX05.json | enabled: false | enabled: true | 2 |
| NX08-008 | registry/NX08.json | queueSize: 16 | queueSize: 100 | 2 |
| NX11-009 | registry/NX11.json | startupType: 'Disabled' | startupType: 'Manual' | 2 |
| NX11-008 | registry/NX11.json | startupType: 'Manual' | startupType: 'Automatic' | 2 |
| NX15-006 | registry/NX15.json | SeparateProcess: 1 | SeparateProcess: 0 | 2 |
| NX09-006 | registry/NX09.json | acSeconds: 0 | acSeconds: 600 | 2 |
| NX09-007 | registry/NX09.json | acSeconds: 0 | acSeconds: 1800 | 2 |
| NX17-011 | registry/NX17.json | mode: 'Excluded' | mode: 'Default' | 2 |
| NX13-005 | registry/NX13.json | all five permissions | ['location'] | 2 |

**Interaction note for NX05-004:** enabling memory compression requires SysMain to be running. After A4, NX11-009 sets SysMain to Manual, so a user who applies NX11-009 first and then NX05-004 can hit documented error 1058. Apply NX05-004 before NX11-009, or keep SysMain Automatic when memory compression is enabled; document this in the entry side effects.

**Do not change in v0.10.2 (deprecate/label in v0.11.0):**

- NX05-007 LargeSystemCache=1, NX05-008 ClearPageFileAtShutdown=1 - remove from catalogue in v0.12.0; for now add "not recommended" to docs and remove from any profile text.
- NX05-002 fixed 1/8 GB pagefile, NX05-010 PoolUsageMaximum=60 - keep explicit CLI only; no default use.
- NX06-008/009 last-access/8.3, NX07-003/004/006/007/010/011/016/018, NX03-005/007/008/009 - advanced/troubleshooting; leave CLI-only and relabel in v0.11.0.
- NX01-013 hard-coded active hours - remove from recommended docs; mark as example-only.

**For every changed tweak**

- Update description, proposedState, sideEffects and technicalExplanation where the old text describes the old behaviour.
- Bump version to 2.
- Regenerate matrices (Export-NxMatrices.ps1).
- Update docs/MANUAL_TESTING_GUIDE.md expected values and docs/TWEAK_CATALOGUE.md text.

**Acceptance**

- Generated YAML shows the new values.
- A selftest reads each changed registry entry and asserts the new parameter.
- Validator still passes.

**Estimate:** 1-2 days.

---

### A5. Generator safety guards (shared by A1/A2/A4)

Add a single Assert-NxWizardSafety function in [tools/Invoke-NxBuild.ps1](tools/Invoke-NxBuild.ps1) called from New-NxPlaybookConf:

1. Location guard: q-location may only deny location.
2. Form-factor blocklist: the six IDs may not appear in $UiFormFactor.
3. Consent guard: no Selection/SelectionPlusConfirmation bundle may contain a camera/microphone deny.
4. Page rule: keep Assert-NxAmeFeatureRules (no CheckboxPage with TopLine/BottomLine and >3 options); add a check for 5 pages if B1 lands.
5. Option count: 13 checkboxes in v0.11.0, 10 in v0.10.2; make the constant a variable so it cannot drift.

Add a new selftest tools/selftests/Test-NxGenerator.ps1 with three negative cases:
- camera in q-location;
- blocklisted ID in $UiFormFactor;
- 5-option page without a TopLine (should be allowed) and 4-option with TopLine (should fail).

**Estimate:** 1 day (including tests).

---

### A6. v0.10.2 validation and release

1. Run:
   - powershell.exe -NoProfile -File tools\Test-NxRegistry.ps1
   - powershell.exe -NoProfile -File tools\Export-NxMatrices.ps1
   - powershell.exe -NoProfile -File tools\Invoke-NxBuild.ps1 -Version 0.10.2
   - powershell.exe -NoProfile -File tools\New-NxPackage.ps1 -Version 0.10.2
   - powershell.exe -NoProfile -File tools\Test-NxAll.ps1
2. Verify:
   - generated nx13.yml has location only;
   - no blocklisted ff-laptop actions;
   - Desktop activation works on a test machine;
   - package SHA256SUMS;
   - APBX with 7z a -tzip NEXTRIX-v0.10.2.apbx * -p"malte".
3. Update [docs/CHANGELOG.md](docs/CHANGELOG.md), [docs/OWNER_HANDOVER.md](docs/OWNER_HANDOVER.md), [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md), [docs/PROJECT_ARCHITECTURE.md](docs/PROJECT_ARCHITECTURE.md).
4. Tag and publish only after the clean-VM test.

---

## 3. Workstream B - v0.11.0 Gaming & Performance page

### B1. Add the page

**Baseline when this plan was written:** 4 pages, 10 checkboxes (282 entries). **Shipped baseline since 2026-12-08 (Phase B-I):** 5 pages, 14 checkboxes, 286 entries. **New shape if this workstream proceeds as written:** 6 pages, 17 checkboxes — re-check the AME 8-page ceiling and the 4-options-per-page rule before adopting.

Add to $UiBundles in [tools/Invoke-NxBuild.ps1](tools/Invoke-NxBuild.ps1#L609):

| Bundle | Text (<=40 chars) | IDs |
|---|---|---|
| g-game-dvr | Game DVR & background recording | NX02-003, NX02-004 |
| g-windowed | Windowed optimizations & VRR | NX02-005, NX04-003 |
| g-power | High-performance power plan | NX09-001 (High Performance; Desktop still gets Ultimate automatically via ff-desktop/NX09-002) |

Add a 4th $UiPages entry:

- desc: "Cut gaming overhead and enable supported display features." (63 chars; verify 50-85)
- bundles: the three IDs above.
- No TopLine (3 options would allow one, but keeping pages consistent is simpler).

Update generator constants:

- $UiBundles.Count -ne 13
- $UiPages.Count -ne 4
- $checkboxCount -ne 13
- $pageNo -gt 5
- Page count / option count checks.

**Why NX09-001, not NX09-002:** NX09-002 is already the ff-desktop target; the generator refuses a tweak that is both a form-factor target and a checkbox member. NX09-001 (High Performance) is the checkbox-safe alternative. On a Desktop where both run, NX09-001 is emitted before NX09-002, so the Ultimate plan activation (A3) wins; verify the order in the generated nx09.yml.

**Why not HAGS:** NX04-001 is ADVANCED + presetExcluded: true; the generator refuses presetExcluded IDs in checkbox bundles. Adding it would require a policy exception or a new explicit-consent page. Keep HAGS CLI-only with a warning in v0.11.0; revisit in v0.12.0 with a dedicated "Advanced" page.

**Why not Edge/WER:** safe resource options, but they add page count; put them on a 6th "Resource savers" page only if v0.11.0 QA is clean.

**Acceptance**

- AME wizard loads 5 pages, 13 checkboxes, no TopLine rule violation.
- Game DVR, windowed/VRR, and active power plan apply and roll back.
- No camera/microphone options added.
- Docs table matches 5 pages/13 checkboxes.

**Estimate:** 1-2 days + AME load test.

---

### B2. Safe defaults / recommended selection (optional, decide before build)

Options:

1. Keep all checkboxes unchecked (current consent model); add a Description line "Recommended: Game DVR, Windowed optimizations, High-performance plan".
2. Default-check only the three gaming options (IsChecked="true"), leaving privacy/services unchecked.
3. Add a "Recommended" radio option that uses DependsOn pages - not supported for auto-checking checkboxes.

**Recommendation:** option 1 for v0.11.0 (no silent changes); revisit a "Recommended" build in v0.12.0 with UX testing.

---

### B3. Docs and claims

- Add the page to docs/PROJECT_ARCHITECTURE.md section 3.3.1 table.
- Update docs/OWNER_HANDOVER.md counts.
- Add an FPS honesty section to docs/TWEAK_CATALOGUE/README: safe playbook 0-8%; no "mid-high FPS" claim.
- Add a "what this does not do" line: no VBS-off, no overclock, no GPU driver replacement.

---

## 4. Workstream C - Catalogue hygiene (v0.11.0 / v0.12.0)

### C1. No-op entries

**Status 2026-12-08 (Phase D P2): implemented.** Every listed entry now says "verification/default assertion; no performance claim" and is `presetExcluded: true`. `NX08-002` is E0 and `NX08-004` is E1; IDs are retained until v0.12.0.

For NX03-002, NX03-003, NX03-008, NX03-009, NX08-002, NX05-009, NX06-002, NX06-003, NX01-007, NX02-001, NX14-003, NX14-004, NX14-008:

- Update descriptions to "verification/default assertion; no performance claim".
- Remove them from "optimization" lists in docs.
- Do not delete IDs in v0.11.0 (breaks references); schedule removal in v0.12.0 if desired.
- Keep them out of presets/profiles where they add no value.

### C2. Deprecate harmful/legacy entries

**Status 2026-12-08 (Phase D P2): implemented.** The listed entries say "NOT RECOMMENDED" and are `presetExcluded: true`; IDs remain until v0.12.0.

- NX05-007, NX05-008, NX05-010, NX05-002, NX06-008, NX06-009.
- Mark presetExcluded: true (already true for most), add "not recommended" to descriptions, remove from profile text.
- v0.12.0: delete from the registry and regenerate matrices/docs; keep the functions if CLI users need them.

### C3. Network "performance" relabel

- NX07-003, 004, 006, 007, 010, 011, 016, 018: label as "latency/throughput experiment" or "troubleshooting", not optimization.
- NX07-016 DNS: change the default action to DHCP/report or remove it from the catalogue; do not hard-code Cloudflare.

### C4. Structural work not in v0.10.2/v0.11.0

- Implement NX12 removal functions (debloat) with restore.
- Add startup-app selection to the wizard.
- Implement NX19 scheduling (currently plan-only).
- Implement vendor GPU profiles (NX04-009...023) or drop them.
- Fix the three missing NX02 composition functions (NX02-009/010/011); NX01-009 is now intentionally report-only (`modificationType: none`).

Each gets its own plan because it adds destructive/apply surface and needs its own tests.

---

## 5. Workstream D - Validation plan

### D1. Static gates (every build)

- Registry validator: 0 errors/warnings.
- Generator: 0 errors; determinism (two runs, hash compare).
- AME page rules: no CheckboxPage with TopLine/BottomLine and >3 options; page count; option count.
- New guards: q-location, form-factor blocklist, consent.
- Parser check for all PS files.

### D2. Unit / self-tests

- NX09: activation, rollback, failure switch-back.
- NX13: location-only apply; camera/mic never written by the bundle.
- NX11: Search Automatic, SysMain Manual.
- NX08: queue 100.
- NX03: min state 10.
- NX15: SeparateProcess 0.
- NX17: driver policy Default.
- Generator negative tests (A5).

### D3. Clean-VM integration (must pass before release)

| Build | Edition | Device | Storage | RAM | Network | GPU |
|---|---|---|---|---|---|---|
| 22631 | Home/Pro | VM | NVMe | 8/16 GB | NAT | virtual |
| 26100 | Home/Pro | laptop | NVMe | 16/32 GB | Wi-Fi + Ethernet | Intel/AMD/NVIDIA |
| 26200 | Pro | desktop | NVMe/SATA | 16/32 GB | Ethernet/Wi-Fi | NVIDIA/AMD |

For each shipped checkbox and form-factor option:

1. Apply individually; capture before/after values.
2. Verify journal entries.
3. Roll back; verify exact restore.
4. Re-apply; verify idempotence.
5. Check event log for errors.

### D4. Performance measurement

- 3 games (CPU-bound, GPU-bound, esports) x 3 runs x 1% lows with PresentMon/CapFrameX.
- Baseline vs v0.10.2 vs v0.11.0.
- Only publish a delta if E2+ evidence exists; otherwise say "no measured claim".
- Laptop: AC and battery, thermals, fan noise, battery life.

### D5. Anti-cheat / compatibility

- Launch Vanguard/EAC/BattlEye titles after HAGS, service, and overlay changes.
- Test Windows Update driver path after NX17-011 default.
- Test Home edition policy enforcement (documentation-limited).

---

## 6. Workstream E - Docs and release checklist

### Docs to update

- [docs/CHANGELOG.md](docs/CHANGELOG.md) - v0.10.2 and v0.11.0 entries.
- [docs/PROJECT_ARCHITECTURE.md](docs/PROJECT_ARCHITECTURE.md) - surface table, form-factor count, guards.
- [docs/OWNER_HANDOVER.md](docs/OWNER_HANDOVER.md) - version, counts, new page.
- [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md) - form-factor item 18, new limitations.
- [docs/MANUAL_TESTING_GUIDE.md](docs/MANUAL_TESTING_GUIDE.md) - changed values and expected results.
- [docs/TWEAK_CATALOGUE.md](docs/TWEAK_CATALOGUE.md) - no-op/advanced labels.
- [docs/PACKAGING.md](docs/PACKAGING.md) - version examples, 5-page note.
- README.md - no FPS overclaim; link the audit report.

### Release commands

    powershell.exe -NoProfile -File tools\Test-NxRegistry.ps1
    powershell.exe -NoProfile -File tools\Export-NxMatrices.ps1
    powershell.exe -NoProfile -File tools\Invoke-NxBuild.ps1 -Version 0.10.2
    powershell.exe -NoProfile -File tools\New-NxPackage.ps1 -Version 0.10.2
    powershell.exe -NoProfile -File tools\Test-NxAll.ps1

Then, inside the staging directory:

    7z a -tzip NEXTRIX-v0.10.2.apbx * -p"malte"

Verify SHA256SUMS.txt, publish the APBX, tag v0.10.2. Repeat for 0.11.0 after B1 and D3/D4.

---

## 7. Schedule and dependency graph

| Week | Work | Depends on |
|---|---|---|
| 1 | A1, A2, A3 (P0), A5 guards | Registry decisions |
| 1-2 | A4 values, A6 v0.10.2 release | A1-A3 |
| 2 | B1 gaming page, docs | A3 activation, A5 guards |
| 2-3 | D3 clean-VM integration, D4 FPS | v0.10.2 build |
| 3 | v0.11.0 release | B1, D3/D4 |
| 3+ | C catalogue cleanup, NX12/NX19 features | v0.11.0 stable |

Effort estimate: 6-10 engineering days + 3-5 QA days, assuming access to clean VMs and one laptop + one desktop.

---

## 8. Risk register

| Risk | Impact | Mitigation |
|---|---|---|
| AME rejects 5 pages | v0.11.0 blocked | Test early on AME Beta v0.8.4; fallback: keep 4 pages and add gaming options to existing pages (check option limits) |
| HAGS/ADVANCED policy blocks page inclusion | Gaming page smaller | Keep HAGS CLI-only; add a dedicated explicit-consent page in v0.12 |
| Power-plan activation fails on some OEM plans | Desktop no-op | Verify powercfg /list parse; switch back on failure; test on clean VM/laptop |
| Version bump breaks journal rollback matching | Rollback fails | Run rollback tests for each changed tweak; keep version 1 if matching is by ID only |
| Removing form-factor tweaks surprises laptop users | Less optimized but safer | Changelog explains; keep CLI access |
| Home edition ignores policies | Privacy tweak no-op | Keep documented "Home enforcement limited" text |
| Deleting catalogue entries breaks docs/matrices | Build/doc drift | Defer deletion to v0.12.0; regenerate matrices and docs in one commit |
| Anti-cheat flags service/HAGS changes | Game lockouts | Test Vanguard/EAC/BattlEye; keep HAGS CLI-only |

---

## 9. Definition of done

### v0.10.2

- [ ] q-location writes location only; guard + negative test.
- [ ] Six blocklisted IDs are not in $UiFormFactor; guard + test.
- [ ] Desktop apply activates the NEXTRIX plan; rollback restores prior.
- [ ] P1 values applied and documented.
- [ ] Validator 0/0; generator deterministic; 18+ self-tests pass.
- [ ] Clean-VM apply/rollback for every changed tweak.
- [ ] Package and APBX SHA256 verified.
- [ ] Changelog/handover/known-issues updated.

### v0.11.0

- [ ] 5 pages / 13 checkboxes load in AME.
- [ ] Gaming page applies Game DVR, windowed/VRR, active plan; rollback works.
- [ ] No camera/microphone/security-regression options added.
- [ ] FPS measurement recorded; no unverified claim.
- [ ] Docs and counts consistent.
- [ ] Release notes state the honest expectation (0-8%, not "mid-high").

---

## 10. Decisions needed before coding

1. Release split: approve v0.10.2 hotfix + v0.11.0 page (recommended), or one combined release?
2. HAGS: keep CLI-only (recommended because it is presetExcluded/can hurt), or create an explicit-consent "Advanced gaming" page?
3. Gaming page options: 3 options as proposed, or add HAGS as a 4th with a policy exception?
4. Deprecation: keep harmful/no-op IDs in v0.11.0 and delete in v0.12.0 (recommended), or delete now?
5. Defaults: keep all checkboxes unchecked (recommended), or default-check the safe gaming options?
6. Version: v0.10.2 + v0.11.0 (recommended), or a single v0.11.0?

Once these are answered, the work can start with A1/A2/A3 in parallel.
