# NEXTRIX — Owner Handover Report

**Version:** v0.10.3-beta tagged + **v0.11.1-beta working tree** (2026-12-08) - **Date:** 2026-12-06 (surface and Phase C state updated 2026-12-08)
**Status:** Phases 0-6 delivered per the master directive. **Owner hardware validation is pending - by design, owner-only.** v0.10.3-beta and the v0.11.1-beta working tree are not AME-load-tested or applied to hardware.

---

## 1. What NEXTRIX is

An adaptive, hardware-aware Windows 11 optimization playbook: 286 registry-defined tweaks across 20 categories, delivered as an AME Wizard playbook, driven by a PowerShell 5.1 engine whose state journal is the sole rollback authority. Engineered for precision; nothing claims performance without owner evidence.

## 2. Implemented (verified, in-repo, CI-gated)

| Area | What exists | Evidence |
|---|---|---|
| **Engine** | NxJournal (hash-chained, capture-refusal, only-if-ours, re-arm with archival), NxBuild (build/capability + edition/arch gates), NxHardware (read-only detection, uncertainty-marked), NxCompat (hardware/build/edition/architecture/excluded gates), NxVerify, NxRollback (4 scopes + category delegation + irreversible labeling), NxApply (10-step protocol, Plan mode, approval gate, function dispatcher, fail-closed HKCU guard), Import-NxCore.ps1 loader | Full gate: **22 bounded runs, 21 PASS + 1 known non-admin `Test-NX06` fail** (Delivery Optimization cache access). Focused: `NXBuild` 60/0, `NX09` 129/0, `NX11` 76/0, `NX04` 17/0, `NX01` 17/0, `NX02` 13/0, `NX19` 151/0 |
| **Registry** | 20 categories, 286 entries, 32-field metadata; 245 SyntaxValidated / 40 Defined / 1 Implemented (`NX17-004`); banned targets + never-touch services enforced at build | `registry/*.json`, validator PASS |
| **Playbook** | Generated AME source at **0.11.1**: 24 files + `playbook.png`, 5 wizard pages (Desktop/Laptop form factor + 4 checkbox pages), 16 wizard options (2 form factor + 14 checkboxes), option-gated actions from the mapped tweaks (surface in `docs/PROJECT_ARCHITECTURE.md` §3.3.1), every other selectable entry emitted as a non-executing CLI comment block (§3.3.2), `NX04-008` ungated for both profiles, rollback CLI-only (no wizard page), presetExcluded entries excluded from the wizard, all checkboxes unchecked by default with `IsRequired="false"`, no `TopLine`/`BottomLine` in any feature page, `UseKernelDriver: false`, no security-neutralization requirements | `playbook/`, generator determinism test, committed-playbook freshness check, **28/28 manifest pins, 0 mismatches** |
| **NX18 Session Manager** | Detection, profile store, plan-first + `-Approved`, journaled apply, monitor/heartbeat, verified-step restore, cooldown, manual stop, integrity-gated crash recovery, protected-process guard (6 classes, no override) | 77 assertions |
| **Tooling** | Registry validator, bounded test runner (22 runs, per-suite timeouts, PS 5.1), matrix exporter (20 files / 286 entries, 110 dependency edges, 116 rows, 4 topological layers, 12 symmetric conflict pairs, 5 groups; 242 engine-action entries, 199 distinct functions, 3 missing), packager (28 engine pins, SHA256SUMS, bootstrap loader), CI workflow (validator, determinism, committed-playbook freshness, manifest pins, suites) | `tools/`, `.github/workflows/verify.yml` |
| **Docs** | Architecture, catalogue, classification, profiles, research (6 streams + synthesis), licensing, security policy, journal/rollback design, compatibility (hardware/Windows), packaging, testing guide, decisions (ADR-001…009) | Root + `docs/` + `research/` |

**v0.10.3-beta (tagged `a52a06a`).** NX09-002 creates **and activates** the NEXTRIX Ultimate Performance plan, with a verified stock High Performance fallback and only-if-ours rollback (a pre-existing plan is kept). NX16-004 refuses an all-empty target set before mutation, enables System Restore protection before the checkpoint (policy removals journaled; enablement not automatically reversible), and makes the generated command throw when `allComplete=false`.

**v0.11.0-beta working tree (unreleased).** Phase C applies the P1 value corrections (`NX03-001` AC 10, `NX05-004` compression enabled, `NX08-008` queue 100, `NX11-009` Manual, `NX11-008` Automatic, `NX15-006` SeparateProcess 0, `NX09-006` 600 s, `NX09-007` 1800 s, `NX17-011` Default), corrects `NX02-003` to E0 and makes `NX01-009` report-only, relabels the legacy/experimental rows, emits every selectable entry (CLI-only as comments), validates `serviceTargets`, fails closed on unresolved placeholders, and hardens execution: the HKCU guard fails closed (including headless/session-0 and `HKU\<other-sid>`), NX09 refuses reparse-point components and restores only touched planes, and NX06 treats localized S0 as uncertain and lets a busy BITS block cleanup. **Phase D P2** then labels the no-op entries ("verification/default assertion; no performance claim"), the deprecated entries ("NOT RECOMMENDED") and the read-only entries ("Read-only; no state change"); all are preset-excluded, `NX17-004` is `Implemented`, `NX08-002` is E0 and `NX08-004` is E1, and the generated playbook changes only by the 0.11.1 version bump. Counts: 286 entries, 5 pages / 14 checkboxes, **playbook 0.11.1**, 24 generated files + `playbook.png`, **28/28 manifest pins, 0 mismatches**. The matrix export now reports 110 edges / 116 rows / 4 layers / 12 conflict pairs / 5 groups, 242 engine-action entries / 199 distinct / 3 missing. The CI workflow covers validator, deterministic generation, committed-playbook freshness and all 28 pins; local negatives passed, GitHub Actions has not run. Evidence: validator 286/0/0; generator 24/0/8; full gate **22 runs, 21 PASS + the known non-admin `Test-NX06` fail**. **Not run:** the full gate after the P2 edits, live AME load, hardware apply/rollback and real restore-point/protection proof.

## 3. Not implemented / deliberately withheld (honest)

1. **Owner-gated statuses:** no entry has been promoted beyond `SyntaxValidated`; E2+ evidence is zero until the owner tests.
2. **NX18-007** service suspension: plan-only (no journaled service-state engine yet).
3. **NX02-009/010/011:** composition functions pending (emitted by name; playbook options act as probes). **NX01-009 is report-only by design** (`modificationType: none`) and is not a missing function.
4. **NX12 removals:** playbook actions are the read-only plan; guarded write functions await explicit-selection wiring (Phase 6 selection tooling).
5. **NX17:** 12 of 14 entries read-only by design (BCD/device/verifier paths withheld until documented interfaces and safety gates exist).
6. **GPU vendor driver profiles:** guided-only (no documented OS write path); NEXTRIX does not fake capability.
7. **Packaging:** staging + hashes + bootstrap are automated; the final `.apbx` container is an owner 7-Zip step (documented, by platform convention).
8. **Scheduler/task capture (`captureTargets`):** the pre-flight declares 13 registry paths, 3 services and 0 tasks; scheduled-task targets and function-internal targets are not yet representable (`KNOWN_ISSUES.md` 26).
9. **HKCU writes in headless/session-0 contexts** are refused by design (fail-closed guard). Interactive installs must run from the user's own elevated session (`KNOWN_ISSUES.md` 29).
10. **`NX09-013` explicit `.pow` export** still creates its caller-supplied parent without the reparse-point helper; do not target a junction/symlink parent (`KNOWN_ISSUES.md` 30).

## 4. Unresolved research / open watch items

- AME wizard EULA text is not published online (PD-2 residual); wizard schema drift tracked via docs changelog.
- 26H2 = 26300 is a four-source projection; no NEXTRIX tweak has been owner-validated on it.
- Intel hybrid / AMD dual-CCD X3D behavior is synthetic-tested only; physical validation pending (NX19).
- AME ≥1.0 "universal reversibility" would reopen ADR-006 (compensations already isolate rollback).

## 5. Manual testing instructions

1. Read `MANUAL_TESTING_GUIDE.md` (286 per-tweak sheets; pre-flight section first). **Never test on a daily-driver machine; use a disposable VM or imaged physical disk.**
2. Start with NX16 (restore point, pre-flight, backups), then read-only reports, then CORE entries, then CONDITIONAL; ADVANCED/EXPERIMENTAL only after a snapshot.
3. For each tweak: record pre-state → apply (`-Approved`) → verify per the sheet → inspect side effects → roll back (`Invoke-NxRollback -TweakId`) → verify exact original state → record evidence (journal seq, before/after, screenshots) in the guide's template.
4. Run the static gate before and after, elevated: `powershell.exe -File tools\Test-NxAll.ps1` (**22 bounded runs; a non-admin red is only the known `Test-NX06`**) and `powershell.exe -File tools\Test-NxRegistry.ps1`. Confirm the CI job's local checks (committed-playbook freshness, 28 manifest pins) before packaging.
5. Session manager: `Start-NxSession -Plan` first (writes nothing); hardware targets H1–H7 per `HARDWARE_COMPATIBILITY.md`; recovery drill with `Invoke-NxSessionRecovery -WhatIf` then real on a dummy profile.
6. Promote statuses only from real evidence; performance claims require the guide's appendix methodology (metric-matched, 3–5 baseline, one change, 3–5 after runs).

## 6. Known risks

- **Platform trust posture (ADR-006):** unsigned AME beta; Defender exclusions in its documented flow; playbook verification discretionary. NEXTRIX offsets: journal-only rollback, no security-neutralization requirements, hash-pinned artifacts, disclosed posture.
- **Removal irreversibility:** NX12 removals are labeled `Success-Irreversible`; ensure Store reinstall paths exist before removing.
- **Security entries:** NX14 can only maintain or raise protection; consent gates are enforced in code and registry.
- **Host flakiness:** PS7 DISM/Appx + some WMI/TPM calls hang on the dev host; gate uses the bounded runner under PS 5.1. Do not read a provider TIMEOUT as a suite failure.
- **Session records are untrusted input:** journal-root restriction enforced; residual local-writer scenario documented (KNOWN_ISSUES 14 area).

## 7. Compatibility limits

x64 Windows 11 only, builds 22631–26300; Home included where an ADMX-backed local policy exists (documented-limited otherwise); 24H2 is a reference-divergent caution zone; ARM64 and Windows 10 are out of scope; 26H2 data is projection-based.

## 8. Future priorities (in order)

1. **Phase D — owner hardware validation wave 1.** On a disposable VM/imaging target: run the 22-run gate elevated, load `v0.11.1-beta` in AME Wizard, then test NX16 → read-only → CORE, recording journal seq/before-after for each entry; promote statuses only from that evidence.
2. Confirm the first green GitHub Actions run and record its URL in the release notes.
3. Implement `captureTargets` and scheduled-task target representation so the pre-flight can declare a complete target set.
4. NX12 explicit-selection wiring (removal actions).
5. Composition functions: NX02-009/010/011.
6. NX18-007 once a journaled service engine exists; PD-4 decision (manual/boot-time vs consent-gated logon task — separate ADR).
7. Gaming page and structural debloat (originally planned for v0.11.0, still unstarted — see `PLAN_v0.11.0.md` workstreams B and C4).
8. Packaging polish: optional signed release pipeline; AME 1.0 readiness re-check.
9. Parser localization (English-format fail-closed today) and per-user Default-hive support if demand exists.

## 9. Handover checklist

- [ ] Read: `README.md` → `DECISIONS.md` → `PROJECT_ARCHITECTURE.md` → `MANUAL_TESTING_GUIDE.md`.
- [ ] Run the static gate on a clean machine (validator + bounded runner + CI local checks).
- [ ] Release sequence for **v0.11.1-beta** (AME needs a plain numeric `-Version`; beta is the release label):
  1. `powershell.exe -NoProfile -File tools\Test-NxRegistry.ps1` → 286 tweaks, 0 errors, 0 warnings.
  2. `powershell.exe -NoProfile -File tools\Invoke-NxBuild.ps1 -Version 0.11.1` → 24 generated files + `playbook.png` at `0.11.1`, 0 errors, **8 known warnings** (5 ordering + 3 missing NX02 functions).
  3. `powershell.exe -NoProfile -File tools\New-NxPackage.ps1 -Version 0.11.1` → staging tree, **28/28 manifest pins matched, 0 mismatches**, `SHA256SUMS.txt`.
  4. `powershell.exe -NoProfile -File tools\Test-NxAll.ps1` elevated → **22 bounded runs; a true green is 21 PASS + the known non-admin `Test-NX06` red resolved by elevation** — do not record the non-admin red as a pass.
  5. Verify the CI local checks (committed-playbook freshness at `0.11.1`, 28 pins) and, once available, a green GitHub Actions run.
  6. Commit, tag `v0.11.1-beta`, publish release notes + `SHA256SUMS.txt`. Tag only after the AME load test; otherwise publish a beta pre-release without claiming load verification.
- [ ] Build the package, verify `SHA256SUMS`, follow `PACKAGING.md` for the owner 7-Zip step.
- [ ] Snapshot the test machine; execute the guide's NX16 → read-only → CORE path; record evidence.
- [ ] Promote statuses yourself (owner-only) and send findings back into `KNOWN_ISSUES.md`.

**NEXTRIX — ENGINEERED FOR PRECISION.**
