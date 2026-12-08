# NEXTRIX

**Adaptive System Engineering Framework — Engineered for precision.**

NEXTRIX is a Windows optimization and configuration playbook built as an **AME Wizard playbook**. It is not another generic debloating script. Its philosophy:

> "Every system has different hardware, workloads, requirements and limitations. Windows optimization should respect those differences."

NEXTRIX prioritizes hardware-aware configuration, workload-aware recommendations, individual tweak selection, Windows build compatibility, exact original-state preservation, and independent rollback for every modification.

---

## Current status (2026-12-08)

| Phase | State | Evidence |
|---|---|---|
| Phase 0 — Repository discovery | COMPLETE | Repo was empty (greenfield); nothing to preserve. `docs/DECISIONS.md` ADR-001 |
| Phase 1 — Research | **COMPLETE** | All 6 streams returned + read in full (`research/sources/r1–r6`); 6 synthesis deliverables in docs/; reconciliation in `docs/RESEARCH_RECONCILIATION.md`. Zero VERIFIED performance evidence exists anywhere in the references — none cited |
| Phase 2 - Architecture & catalogue proposal | **DELIVERED, RECONCILED (v0.2)** | ADR-002/003/006 recorded; 26H2 = 26300 resolved; registry research-confirmed (286 entries after the Phase B-I permission split and Phase C corrections); architecture compensated per ADR-006 |
| Phase 3 — Foundation | **IN PROGRESS — core delivered (v0.2.0)** | Rollback journal + engine (self-test 11/11 PASS), hardware/build detection, eligibility/verify/apply pipeline, registry schema + validator. Remaining: playbook generator, NX16 category functions |
| Phase 4 — Tweak implementation | **COMPLETE (v0.5.0), now 286 entries** | All 20 categories; the registry now holds 286 entries and the bounded runner enforces **22 runs** (20 category suites + `Test-NXBuild` + journal) |
| Phase 5 — Game Session Manager | **COMPLETE (v0.6.0)** | NX18: verified-step restore, protected guard, manual crash recovery; included in the 22-run gate |
| Phase 6 - Documentation & handover | **COMPLETE (v0.7.0-rc)** | Testing guide (286 sheets), matrices, compatibility docs, packaging tool, owner handover. Phase C docs refreshed 2026-12-08 |

**No NEXTRIX modification has been applied to any machine by the project.** The inventory is implemented at syntax/configuration level only: no entry is owner-validated, no live AME load has been recorded, and no performance claim is made.

## Critical operating rules

1. **The project owner performs all physical testing.** Nothing in this repository may claim FPS, latency, DPC-latency or frame-pacing improvements without owner-supplied benchmark evidence.
2. **No development-machine modifications.** Nothing in this repo, during engineering, changes the host registry, services, power settings, security or applications.
3. **Original state is never assumed.** Every modification records the *actual* pre-change state (value, type, existence) in a state journal before applying, and rollback restores that exact state.
4. **Security stays on by default.** Defender, Firewall, UAC, Secure Boot, TPM and mitigations are never disabled by presets; reductions are consent-gated, isolated and explained.
5. **No tweak inflation.** Every entry must represent one distinct, understood configuration change with a purpose, compatibility rules, dependencies and conflicts.

## Document index

| Document | Status |
|---|---|
| `README.md` | This file |
| `docs/PROJECT_ARCHITECTURE.md` | v0.2 — reconciled architecture (AME Wizard playbook engine; ADR-006 compensations binding) |
| `docs/TWEAK_CATALOGUE.md` | v0.5 - 286 registry entries across 20 categories (245 SyntaxValidated / 40 Defined / 1 Implemented); research-confirmed rejected list |
| `docs/TWEAK_CLASSIFICATION.md` | v0.1 — risk classes, evidence ladder, verification-status ladder, preset exclusions |
| `docs/PROFILE_MATRIX.md` | v0.1 — composable user profiles and eligibility rules |
| `docs/PROJECT_RESEARCH.md` | Phase 1 — per-project findings, all 14 references + AME platform + Hone |
| `docs/PLAYBOOK_COMPARISON.md` | Phase 1 — architecture/safety/quality matrices + NEXTRIX positioning |
| `docs/TWEAK_RESEARCH.md` | Phase 1 — per-family decisions, 16-entry negative-results ledger, owner-testing methodology |
| `docs/COMPATIBILITY_RESEARCH.md` | Phase 1 — build-guard matrix, capability patterns, incident catalog |
| `docs/LICENSING_REVIEW.md` | Phase 1 + live re-check 2026-12-08 — all license texts verified; reuse rules; platform terms; PD-6 resolved (MIT) |
| `docs/KNOWN_ISSUES.md` | Phase 1 - honest phase limitations, ecosystem issue knowledge, risk register |
| `docs/MANUAL_TESTING_GUIDE.md` | Owner testing handbook - 286 per-tweak sheets generated from the registry, evidence templates, performance methodology |
| `docs/OWNER_HANDOVER.md` | Phase 6 handover report - implemented / not implemented / risks / testing instructions / future priorities |
| `HARDWARE_COMPATIBILITY.md` · `WINDOWS_COMPATIBILITY.md` | Platform and build matrices traced to the registry and engine gates |
| `DEPENDENCY_MATRIX.md` · `CONFLICT_MATRIX.md` | Generated by `tools/Export-NxMatrices.ps1` (110 dependency edges; 116 rows; 4 layers; 12 symmetric conflict pairs; 5 groups; deterministic) |
| `docs/PACKAGING.md` | Release packaging walkthrough (staging, hashes, owner 7-Zip step, trust posture) |
| `docs/DECISIONS.md` | ADR-001…009 + pending decisions (PD-1, PD-2 residual, PD-4); PD-6 resolved (MIT) |
| `LICENSE` · `THIRD-PARTY-NOTICES.md` | MIT license text · third-party MIT notices and reference-only license table |
| `STATE_JOURNAL.md` / `ROLLBACK_DESIGN.md` / `SECURITY_POLICY.md` | v1.0 — implemented designs (journal self-tested; validator-enforced security rules) |
| `src/nxcore/` | Engine v0.1: NxJournal, NxBuild, NxHardware, NxCompat, NxVerify, NxRollback, NxApply (9/9 syntax-validated) |
| `registry/` | `schema.json` (32-field schema + banned targets + never-touch list) · `NX16.json` (17 entries, validator PASSED) |
| `tools/` | `Test-NxRegistry.ps1` (validator) · `Test-NxJournal.ps1` (self-test, 11/11 PASS) |
| `docs/RESEARCH_RECONCILIATION.md` | Six-stream reconciliation: adopt/reject registers, change queue, engine escalation record |
| `research/README.md` + `research/sources/r1–r6` | Methodology + full evidence base (all read by the coordinator) |
| `docs/CHANGELOG.md` | Current |

All Section 17 documents are delivered: the full research set, architecture, catalogue and classification, profiles, security policy, journal and rollback designs, hardware/Windows compatibility, dependency and conflict matrices, the manual testing guide, and the owner handover report.

## Repository layout (planned)

```
NEXTRIX/
├── README.md                                      (entry point)
├── docs/          (deliverable documentation, ADRs, packaging, testing guide)
├── research/     (Phase 1 sources r1–r6 + synthesized research outputs)
├── registry/     (single-source-of-truth tweak definitions, NX01–NX20)   [Phase 3]
├── playbook/     (generated AME Wizard playbook source)                  [Phase 3]
├── src/nxcore/   (bundled PowerShell helpers: journal, detection, verify) [Phase 3]
├── tools/        (registry validation / playbook build / dry-run tools)  [Phase 3]
└── testing/      (manual validation checklists, per-tweak test sheets)   [Phase 4+]
```

## Releases

NEXTRIX publishes version releases on GitHub (`Goku-py/NEXTRIX`, public). Each release carries a **short, easy-to-read changelog** specific to that version; the full detailed engineering history lives in [`docs/CHANGELOG.md`](docs/CHANGELOG.md). Release notes follow the same evidence discipline as everything else — no unverified performance claims.

Current release: **v0.10.3-beta — beta, unverified on the AME platform** (Desktop Ultimate Performance activation and the mandatory pre-flight hotfix; full history in `docs/CHANGELOG.md`). The working tree now targets **v0.11.1-beta** — Phase C: P1 value fixes, the `NX02-003` evidence correction, report-only `NX01-009`, never-stop update services, manual-only NX18 recovery, runtime-target refusals, the CLI-only comment-block emission model, `serviceTargets` validation, security hardening (HKCU fail-closed/headless and `HKU` refusal, NX09 reparse refusal and touched-plane restore, NX06 locale/BITS), the regenerated matrices, and the committed-playbook CI gate. Phase D P2 then applies the catalogue hygiene: no-op entries say "verification/default assertion; no performance claim", deprecated entries say "NOT RECOMMENDED", read-only entries carry "Read-only; no state change", all are preset-excluded, and the matrix export/manifest were refreshed. AME needs a plain numeric build argument (`-Version 0.11.1`); beta is the release label.

**Limitations of this build (read before installing).** Counts: 286 registry entries, 5 wizard pages (4 checkbox pages) with 14 checkboxes plus 2 form-factor options, **playbook 0.11.1**, 24 generated files plus `playbook.png`, **28/28 manifest pins, 0 mismatches**. Static checks pass (validator 286/0/0; generator 24 files / 0 errors / **8 warnings**); the full gate is **22 bounded runs, 21 PASS + 1 known non-admin `Test-NX06` fail** (Delivery Optimization cache access — run elevated for a true green). **No live AME Wizard load, no hardware apply/rollback and no real restore-point/protection test has been recorded, and GitHub Actions has not run.** The scheduler/`captureTargets` representation remains unimplemented, and CLI-only entries are documented comments that the installer never executes — they are reachable only through the bundled NXCore CLI with explicit approval.

**What the mandatory pre-flight does.** Before any selected tweak runs, the playbook journals state, writes hardware/build reports and exports targeted backups. If System Restore protection is off, it enables protection on the system drive first — removing the `DisableSR`/`DisableConfig` policy values and journaling them — and only then creates a restore point. Protection enablement is **not** automatically reversed by rollback, and NEXTRIX never deletes restore points. If protection cannot be enabled or the declared capture is incomplete, the pre-flight fails and the playbook halts before applying tweaks.

**What the HKCU guard does.** Per-user registry writes normally land in the elevated user's hive. Before an HKCU write, `Assert-NxHkcuHiveMatch` checks that the elevated process user owns an interactive `explorer.exe` session; if a different administrator elevated the process, if no interactive owner can be determined, or if the path names another user's `HKU\<sid>`, the write is refused rather than landing in the wrong profile. This means HKCU writes are refused in headless/session-0 contexts by design — run interactive installs from your own elevated session (`docs/KNOWN_ISSUES.md` 29). The guard runs before journaling, so a refusal leaves no stranded entry.

## Licensing & platform

- **License:** MIT (`LICENSE`). NEXTRIX is free and non-commercial; it is not sold, licensed per seat, or offered as a paid product. Third-party notices are in `THIRD-PARTY-NOTICES.md`.
- **Not affiliated with Ameliorated.** NEXTRIX is an independent AME Wizard playbook. It is not affiliated with, endorsed by, sponsored by, or reviewed for correctness by Ameliorated LLC or the AME project. Any defect is NEXTRIX's own; support is NEXTRIX-only (file an issue in this repository, not with the AME project).
- **Unverified on the platform.** AME playbook verification is discretionary and is voided by any modification. Unless NEXTRIX has explicitly been accepted through that process, the playbook ships unverified and beta-labelled — treat it as an untrusted third-party build.
- **Wizard EULA is unpublished.** AME Wizard displays a licence agreement at runtime; its text is not published online (checked 2026-12-08). Read and accept that agreement yourself before installing — NEXTRIX asserts no terms it cannot read, and installation is evidence of your acceptance.
- **`.apbx` container password.** The platform container uses the fixed public password `malte`. Its documented upstream purpose is to defeat AV scanning; it is a platform convention, not a NEXTRIX security control. NEXTRIX therefore publishes the complete, hash-pinned contents and obfuscates none of its own code.
- **AME Wizard is an unsigned beta.** It may be flagged as a "Trojan Script", and its official guidance is to add Defender exclusions. **NEXTRIX authors no AV exclusions and asks you to add none.** The upstream explanation is https://docs.amelabs.net/guides/security-exceptions.html — read it and decide for yourself.
- **Tested wizard version is recorded per release.** When a release has actually been loaded in AME Wizard, it names the AME build it was tested against; **0.8.4 is the last-known-good baseline**. v0.10.3-beta and the v0.11.1-beta working tree have **not** been load-tested, so no wizard build is claimed for them. The release gate in `docs/PACKAGING.md` §12 re-checks the latest official beta and falls back to 0.8.4 if the gate fails.
- **Release artifacts.** Every release publishes the source tree **and** `SHA256SUMS.txt` with the archive's own SHA-256. Verify before installing. Releases are cut manually from GitHub Releases; there is no auto-updater and no floating download at install time.

## Owner review checklist (what to review now)

1. `TWEAK_CATALOGUE.md` (v0.5) - review the 286-entry registry inventory, classifications, the Phase C relabels and the research-confirmed rejected list. The inventory is implemented at syntax/configuration level; **owner hardware validation** is the remaining promotion gate.
2. `PROJECT_ARCHITECTURE.md` (v0.2) — confirm the reconciled architecture and the binding ADR-006 compensations.
3. `docs/DECISIONS.md` — confirm ADR-006 as recorded; PD-6 (repository license) is resolved as MIT (`LICENSE`, `docs/LICENSING_REVIEW.md` §5) and PD-5 is resolved; act on PD-1 (selection interface model).
4. `PLAYBOOK_COMPARISON.md` §C — sanity-check the adopt/invert/exceed positioning against your own priorities.

**NEXTRIX — ENGINEERED FOR PRECISION.**
