# NEXTRIX — Owner Handover Report

**Version:** v0.10.2 shipped + Phase B-I committed + v0.10.3-beta working tree (2026-12-08) - **Date:** 2026-12-06 (surface counts updated 2026-12-08)
**Status:** Phases 0–6 delivered per the master directive. **Owner hardware validation is pending — by design, owner-only.** v0.10.3-beta (P0-3 activation, P0-4 protection-first pre-flight) is not yet AME-load-tested or applied to hardware.

---

## 1. What NEXTRIX is

An adaptive, hardware-aware Windows 11 optimization playbook: 286 registry-defined tweaks across 20 categories, delivered as an AME Wizard playbook, driven by a PowerShell 5.1 engine whose state journal is the sole rollback authority. Engineered for precision; nothing claims performance without owner evidence.

## 2. Implemented (verified, in-repo, CI-gated)

| Area | What exists | Evidence |
|---|---|---|
| **Engine** | NxJournal (hash-chained, capture-refusal, only-if-ours, re-arm with archival), NxBuild (build/capability + edition/arch gates), NxHardware (read-only detection, uncertainty-marked), NxCompat (hardware/build/edition/architecture/excluded gates), NxVerify, NxRollback (4 scopes + category delegation + irreversible labeling), NxApply (10-step protocol, Plan mode, approval gate, function dispatcher), Import-NxCore.ps1 loader | Full gate: 18 PASS / 1 FAIL (only the known non-admin `Test-NX06`); `Test-NX08` 54/0; focused `Test-NX09` 121, `Test-NX16` 86, `Test-NXBuild` 49; one transient `Test-NXBuild` child-process crash (`0xC0000005`) did not reproduce |
| **Registry** | 20 categories, 286 entries, 32-field metadata; 246 SyntaxValidated / 40 Defined (each with a stated reason); banned targets + never-touch services enforced at build | `registry/*.json`, validator PASS |
| **Playbook** | Generated AME source: 24 files + `playbook.png`, 5 wizard pages (Desktop/Laptop form factor + 4 checkbox pages), 16 wizard options (2 form factor + 14 checkboxes), option-gated actions from the mapped tweaks (surface in `docs/PROJECT_ARCHITECTURE.md` §3.3.1), rollback CLI-only (no wizard page), presetExcluded entries excluded from the wizard, all checkboxes unchecked by default with `IsRequired="false"`, no `TopLine`/`BottomLine` in any feature page, `UseKernelDriver: false`, no security-neutralization requirements | `playbook/`, generator determinism test, package staging |
| **NX18 Session Manager** | Detection, profile store, plan-first + `-Approved`, journaled apply, monitor/heartbeat, verified-step restore, cooldown, manual stop, integrity-gated crash recovery, protected-process guard (6 classes, no override) | 77 assertions |
| **Tooling** | Registry validator, bounded test runner (per-suite timeouts, PS 5.1), matrix exporter (110 dependency edges, 116 rows, 4 topological layers; 12 symmetric conflict pairs), packager (28 engine pins, SHA256SUMS, bootstrap loader) | `tools/` |
| **Docs** | Architecture, catalogue, classification, profiles, research (6 streams + synthesis), licensing, security policy, journal/rollback design, compatibility (hardware/Windows), packaging, testing guide, decisions (ADR-001…008) | Root + `docs/` + `research/` |

**v0.10.3-beta working tree (unreleased).** NX09-002 now creates **and activates** the NEXTRIX Ultimate Performance plan, with a verified stock High Performance fallback and only-if-ours rollback (a pre-existing plan is kept). NX16-004 now refuses an all-empty target set before mutation, enables System Restore protection before the checkpoint (policy removals journaled; enablement not automatically reversible), and makes the generated command throw when `allComplete=false`. Counts are unchanged: 286 entries, 5 pages / 14 checkboxes, 24 generated files + `playbook.png`, 28 manifest pins. Evidence: validator 286/0/0; NX09 121/0; NX16 86/0; NXBuild 49/0; generator 24/0/9; manifest 28/28; full gate 18 PASS / 1 FAIL (known non-admin `Test-NX06` only), with one transient NXBuild child-process crash that did not reproduce. No live AME load or hardware apply.

## 3. Not implemented / deliberately withheld (honest)

1. **Owner-gated statuses:** no entry has been promoted beyond `SyntaxValidated`; E2+ evidence is zero until the owner tests.
2. **NX18-007** service suspension: plan-only (no journaled service-state engine yet).
3. **NX02-009/010/011 + NX01-009:** composition functions pending (emitted by name; playbook options act as probes).
4. **NX12 removals:** playbook actions are the read-only plan; guarded write functions await explicit-selection wiring (Phase 6 selection tooling).
5. **NX17:** 12 of 14 entries read-only by design (BCD/device/verifier paths withheld until documented interfaces and safety gates exist).
6. **GPU vendor driver profiles:** guided-only (no documented OS write path); NEXTRIX does not fake capability.
7. **Packaging:** staging + hashes + bootstrap are automated; the final `.apbx` container is an owner 7-Zip step (documented, by platform convention).

## 4. Unresolved research / open watch items

- AME wizard EULA text is not published online (PD-2 residual); wizard schema drift tracked via docs changelog.
- 26H2 = 26300 is a four-source projection; no NEXTRIX tweak has been owner-validated on it.
- Intel hybrid / AMD dual-CCD X3D behavior is synthetic-tested only; physical validation pending (NX19).
- AME ≥1.0 "universal reversibility" would reopen ADR-006 (compensations already isolate rollback).

## 5. Manual testing instructions

1. Read `MANUAL_TESTING_GUIDE.md` (286 per-tweak sheets; pre-flight section first). **Never test on a daily-driver machine; use a disposable VM or imaged physical disk.**
2. Start with NX16 (restore point, pre-flight, backups), then read-only reports, then CORE entries, then CONDITIONAL; ADVANCED/EXPERIMENTAL only after a snapshot.
3. For each tweak: record pre-state → apply (`-Approved`) → verify per the sheet → inspect side effects → roll back (`Invoke-NxRollback -TweakId`) → verify exact original state → record evidence (journal seq, before/after, screenshots) in the guide's template.
4. Run the static gate before and after: `powershell.exe -File tools\Test-NxAll.ps1` (18 suites) and `pwsh -File tools\Test-NxRegistry.ps1`.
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

1. Owner hardware validation wave 1 → promote real statuses (NX16/NX01 first).
2. NX12 explicit-selection wiring (removal actions).
3. Composition functions: NX02-009/010/011, NX01-009.
4. NX18-007 once a journaled service engine exists; PD-4 decision (manual/boot-time vs consent-gated logon task — separate ADR).
5. Packaging polish: optional signed release pipeline; AME 1.0 readiness re-check.
6. Parser localization (English-format fail-closed today) and per-user Default-hive support if demand exists.

## 9. Handover checklist

- [ ] Read: `README.md` → `DECISIONS.md` → `PROJECT_ARCHITECTURE.md` → `MANUAL_TESTING_GUIDE.md`.
- [ ] Run the static gate on a clean machine (validator + bounded runner).
- [ ] Release sequence for **v0.10.3-beta** (AME needs a plain numeric `-Version`; beta is the release label):
  1. `powershell.exe -NoProfile -File tools\Test-NxRegistry.ps1` → 286 tweaks, 0 errors, 0 warnings.
  2. `powershell.exe -NoProfile -File tools\Invoke-NxBuild.ps1 -Version 0.10.3` → 24 generated files + `playbook.png`, 0 errors, 9 known warnings.
  3. `powershell.exe -NoProfile -File tools\New-NxPackage.ps1 -Version 0.10.3` → staging tree, **28/28 manifest pins matched**, `SHA256SUMS.txt`.
  4. Run the focused suites (`Test-NX09`, `Test-NX16`, `Test-NXBuild`) and then the full bounded runner before publishing.
- [ ] Build the package, verify `SHA256SUMS`, follow `PACKAGING.md` for the owner 7-Zip step.
- [ ] Snapshot the test machine; execute the guide's NX16 → read-only → CORE path; record evidence.
- [ ] Promote statuses yourself (owner-only) and send findings back into `KNOWN_ISSUES.md`.

**NEXTRIX — ENGINEERED FOR PRECISION.**
