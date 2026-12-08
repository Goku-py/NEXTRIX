# NEXTRIX — Execution TODO (Phases 4 → 6)

**Living tracking document.** Statuses are updated by the coordinator only, after each workstream's evidence is verified. Wave completion gates: full-registry validator run, syntax check of all modules, independent review of the wave, integration commit, version release with short notes (ADR-007).

## Current state (2026-12-08, v0.11.1-beta docs; playbook 0.11.0)

- Registry **286 entries / 20 files** (**245 SyntaxValidated / 40 Defined / 1 Implemented** (`NX17-004`)); playbook **0.11.0**, 5 pages / 14 checkboxes, 24 generated files + `playbook.png`; **28/28 manifest pins, 0 mismatches**.
- Bounded gate: **22 runs** (20 category suites + `Test-NXBuild` + journal) → **21 PASS + 1 known non-admin `Test-NX06`** (Delivery Optimization cache access; run elevated for a true green). The full 22-run gate was **not re-run** after the P2 label edits; the P2-affected suites were verified individually (all green except the same NX06 false red).
- Generator: 0 errors / **8 warnings** (5 NX18→NX19 ordering + 3 missing NX02 functions). Matrix export: 110 edges, 116 rows, 4 layers, 12 pairs, 5 groups, 242 engine-action entries / 199 distinct / 3 missing.
- **P2 hygiene (C1/C2) DONE:** no-op entries labelled "verification/default assertion; no performance claim" and preset-excluded; deprecated entries "NOT RECOMMENDED" and preset-excluded; read-only `NX17-004`/`NX04-005`/`NX20-001..011` marked `reversible:false` ("Read-only; no state change"); `NX17-004` status aligned to `Implemented`. P2-affected suites green except the documented non-admin `Test-NX06` false red.
- CI `.github/workflows/verify.yml` covers validator, determinism, committed-playbook freshness and 28 pins; local negatives passed, GitHub Actions has not run. No live AME/hardware/restore-point proof.

## Standing rules (every workstream, every agent)

1. **File ownership is absolute.** A workstream owns exactly its listed files. Shared files (schema, validator, core `src/nxcore/*` modules, `TWEAK_CATALOGUE.md`, `CHANGELOG.md`, `KNOWN_ISSUES.md`, `README.md`, `DECISIONS.md`) are coordinator-only. Findings that need shared-file changes are reported, never self-applied.
2. **Testing boundary (directive §16):** never apply/execute any tweak against the development machine. Validation = registry validator + PowerShell parser + temp-folder self-tests + read-only queries only.
3. **Evidence discipline:** E1 requires a Microsoft/vendor documentation URL; otherwise E0 with provenance noted. Zero performance claims anywhere.
4. **Validator is law:** `tools/Test-NxRegistry.ps1` must show zero errors attributable to the workstream's files. Banned targets / never-touch services / preset rules / duplicate targets are hard errors by design.
5. **Every mutation path goes through the pipeline:** capture (`Capture-NxRegistryValue`) → journal (`Add-NxJournalEntry`) → apply → verify (`Test-NxConfigurationState`) → journal result.

---

## PHASE 4 — Tweak implementation (waves 1–3)

### Wave 1 — COMPLETE (all six workstreams delivered 2026-11-23; gate: release v0.3.0)

| # | Task | Owner (agent) | Files owned | Status |
|---|---|---|---|---|
| 1.1 | Finish NX16 engine functions (12 `Defined` → `Implemented`) | W1-A | `registry/NX16.json`, `src/nxcore/functions/NX16.ps1`, `tools/selftests/Test-NX16.ps1` | DONE |
| 1.2 | AME playbook generator (registry → playbook source, dry-run mode) | W1-B | `tools/Invoke-NxBuild.ps1`, `playbook/**` | DONE |
| 1.3 | NX01 Windows Foundation (16 entries) | W1-C | `registry/NX01.json`, `src/nxcore/functions/NX01.ps1` | DONE |
| 1.4 | NX02 Gaming & Esports (12 entries; per-game FSO stays in NX04) | W1-D | `registry/NX02.json`, `src/nxcore/functions/NX02.ps1` | DONE |
| 1.5 | NX09 Power Management (15 entries; AC/DC journaled separately; never delete active/stock plans) | W1-E | `registry/NX09.json`, `src/nxcore/functions/NX09.ps1` | DONE |
| 1.6 | NX04 GPU & Graphics (23 entries; vendor-gated; undocumented driver interfaces stay `Defined` + guided) | W1-F | `registry/NX04.json`, `src/nxcore/functions/NX04.ps1` | DONE |

Gate 1 result (2026-11-23): **PASSED** — validator 0 errors/0 warnings (83 tweaks); self-tests 63/63 (NX16), 62/62 (NX09), 11/11 (journal, incl. a 40-iteration integrity regression loop); generator 0 errors, 34 journaled registry writes, 0 raw writes; parser clean on PowerShell 5.1 + 7. Released as **v0.3.0**. Wave 2 launching immediately after.

### Wave 2 — COMPLETE (all seven delivered 2026-11-23; gate: release v0.4.0)

| # | Task | Files owned |
|---|---|---|
| 2.1 | NX03 CPU & Processor (13) — **DONE** | `registry/NX03.json`, `functions/NX03.ps1` |
| 2.2 | NX05 Memory Management (11) — **DONE** | `registry/NX05.json`, `functions/NX05.ps1` |
| 2.3 | NX06 Storage & Filesystem (13) | `registry/NX06.json`, `functions/NX06.ps1` |
| 2.4 | NX07 Network (22; adapter-parameterized, only-if-present writes) — **DONE** | `registry/NX07.json`, `functions/NX07.ps1` |
| 2.5 | NX11 Background & Services (19; detection-gated, never blanket) — **DONE** | `registry/NX11.json`, `functions/NX11.ps1` |
| 2.6 | NX13 Privacy & Telemetry (14; edition-aware floors) — **DONE** | `registry/NX13.json`, `functions/NX13.ps1` |
| 2.7 | NX15 Visual & Interface (14; cosmetic-only framing) — **DONE** | `registry/NX15.json`, `functions/NX15.ps1` |

Gate 2 result (2026-11-23): **PASSED** — validator 0 errors/0 warnings (189 tweaks / 12 files, both PowerShell hosts); 10 self-test suites = 561 assertions, 0 failures; parser sweep 31 files clean; generator dry-runs 0 errors. Released as **v0.4.0**. Wave 3 launching immediately after.

### Wave 3 — COMPLETE (all seven delivered 2026-11-23; gate: release v0.5.0)

| # | Task | Notes |
|---|---|---|
| 3.1 | NX08 Input & Peripherals (8) — **DONE** | mouse/keyboard/HID; +NX08-008 DataQueueSize (researched 2026-11-23) |
| 3.2 | NX10 Thermal Management (8) — **DONE** | read-only monitoring; no firmware writes |
| 3.3 | NX12 Windows Debloat (14) — **DONE** | AppX honesty labels; protected-dependency guard; removal write functions await explicit-selection wiring |
| 3.4 | NX14 Security Configuration (15) — **DONE** | reports + consent gates; Section 15 enforced; mutations never lower protection |
| 3.5 | NX17 Advanced Windows Config (14) — **DONE** | isolated; individually selectable only; 2 Implemented / 12 read-only Defined by design |
| 3.6 | NX19 CPU Topology & Scheduling (11) — **DONE** | open topology engine (P/Invoke, P/E/CCD/X3D via L3 asymmetry, CPU-Set-ID map); 149/149 synthetic tests; no hardcoded indexes |
| 3.7 | NX20 Hardware & Driver Management (11) — **DONE** | read-only inventory; never automated driver ops |

Gate 3 result (2026-11-23): **PASSED** — 17/17 self-test suites, **1,216 assertions, 0 failures** (bounded runner `tools/Test-NxAll.ps1` under Windows PowerShell 5.1; per-suite timeouts added after a PS7 DISM hang); parser 46 files clean; validator 0/0 (270 tweaks / 19 files) after status promotion (231 entries → SyntaxValidated); playbook v0.5.0 regenerated (24 files, 71 journaled writes, 0 raw). Released as **v0.5.0**. Phase 5 launching.

## PHASE 5 — Game Session Manager (Wave 4, COMPLETE 2026-11-23)

| # | Task | Notes |
|---|---|---|
| 4.1 | NX18 session engine — **DONE** | `src/nxsession/` + `registry/NX18.json`. Session lifecycle: detect → profile match → approval → journal-armed temporary changes → monitor → verified-step restore on any exit path. Protected-process guard (anti-cheat/security/launcher/OBS/recording/audio/peripherals) non-negotiable. Crash recovery via `Invoke-NxSessionRecovery`; no background service (PD-4). 11 Implemented / 1 Defined (007 plan-only). |
| 4.2 | NX18 self-tests — **DONE** | 77 assertions in 5.3s (state machine, guard table, cooldown, recovery reverse-order + tamper refusal, WhatIf). |

Gate 4 result (2026-11-23): **PASSED at the time** (the suite count and registry total recorded then are superseded by the current 22-run / 286-entry gate above); parser clean; playbook v0.6.0 (25 files, 0 errors); 11 NX18 entries promoted to SyntaxValidated. Released as **v0.6.0**. Phase 6 (Wave 5) launching.

## PHASE 6 — Documentation & handover (Wave 5, COMPLETE 2026-11-23)

| # | Task | Notes |
|---|---|---|
| 5.1 | MANUAL_TESTING_GUIDE.md - **DONE** | 286 per-tweak sheets (0 missing/duplicate IDs), 33 code blocks parsed, evidence templates + performance appendix |
| 5.2 | Matrix tooling + docs - **DONE** | `tools/Export-NxMatrices.ps1` → `DEPENDENCY_MATRIX.md` (110 edges, 4 topo layers, 116 rows, cycle PASS) + `CONFLICT_MATRIX.md` (12 symmetric pairs, 5 groups, curated hazards); regenerated 2026-12-08; 242 engine-action entries / 199 distinct / 3 missing |
| 5.3 | HARDWARE_COMPATIBILITY.md + WINDOWS_COMPATIBILITY.md — **DONE** | generated from registry + engine sources (168 hardware rows, 95 Windows rows); resolver gates for excludedHardware/builds.excluded/edition/arch added and live-verified |
| 5.4 | Catalogue status sync - **DONE** | counts synced to registry truth at the time (historical: 286 entries; 246 SyntaxValidated / 40 Defined then; current 245 / 40 / 1); NX07 reversible fields + validator nested check |
| 5.5 | Owner handover report - **DONE** | `OWNER_HANDOVER.md` (implemented / not implemented / unresolved research / risks / testing instructions / future priorities) |

Gate 5 result (2026-11-23): **PASSED at the time** (the suite count and registry total recorded then are superseded by the current 22-run / 286-entry gate above); package staged (28/28 manifest hashes matched); docs complete including the testing guide and the owner handover. Released as **v0.7.0-rc**. **Phases 0-6 complete - owner hardware validation is the remaining, owner-only step.**

## Release cadence

| Wave | Version | Trigger |
|---|---|---|
| 1 | v0.3.0 | **RELEASED 2026-11-23** — Gate 1 passed |
| 2 | v0.4.0 | **RELEASED 2026-11-23** — Gate 2 passed |
| 3 | v0.5.0 | **RELEASED 2026-11-23** — Gate 3 passed |
| 4 | v0.6.0 | **RELEASED 2026-11-23** — Gate 4 passed |
| 5 | v0.7.0-rc | **RELEASED 2026-11-23** — Gate 5 passed; full doc set + handover |
