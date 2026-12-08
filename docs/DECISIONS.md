# NEXTRIX — Architecture Decision Records

Owner-approved and pending decisions. Each ADR records context, decision, owner and consequences. Genuinely consequential or destructive decisions are escalated to the project owner before implementation — never taken silently.

---

## ADR-001 — Greenfield baseline (Phase 0)

- **Date:** 2026-11-23
- **Status:** Accepted (fact record)
- **Context:** Phase 0 inspection of `D:\College\Me\Projects\Tweaks\NEXTRIX` found **zero files** — no existing playbook, scripts, backups or compatibility checks.
- **Decision:** Record greenfield status. No working functionality exists to preserve; no duplicate-implementation risk from prior work. Git initialization is recommended before Phase 3 implementation begins (owner action).
- **Consequences:** The implementation-format choice (ADR-002) is fully open rather than constrained by an existing format.

## ADR-002 — Primary engine: AME Wizard playbook

- **Date:** 2026-11-23
- **Decision by:** Project owner (presented by coordinator with a PowerShell-engine recommendation; owner selected AME Wizard).
- **Context:** Empty repository; directive Section 12 permits AME Wizard, PowerShell or data-driven formats. Many primary reference projects (ReviOS, AtlasOS, XOS, SapphireOS, Vain, UltraOS) ship as AME Wizard playbooks.
- **Decision:** NEXTRIX is authored as an **AME Wizard playbook**, following the platform's current documented schema, with modular feature declarations, conditional actions, declared supported builds and explicit dependencies.
- **Consequences & implications (engineering position):**
  1. NEXTRIX's mandatory differentiators — exact original-state journaling, hardware-aware eligibility, dependency/conflict resolution, evidence-tagged metadata — must be carried by **bundled helper logic invoked from playbook actions** and by the **registry→playbook build pipeline**, to the extent the platform schema supports them. R6's platform research verifies exactly what the schema and its undo architecture can and cannot carry; architecture will be reconciled against it.
  2. The single source of truth remains the NEXTRIX tweak registry (structured files); a build step emits/validates playbook source from it, so the 30-field metadata, duplicate-ID checks, dependency cycles and conflict declarations are enforced at build time, not by hand-authoring discipline.
  3. Distribution/licensing constraints of the AME Wizard platform apply to NEXTRIX releases — recorded in `LICENSING_REVIEW.md` once R6 reports.
  4. NX18 (Game Session Manager) is a runtime subsystem, not an install-time action; it is delivered as a bundled companion component installed by the playbook (design in `PROJECT_ARCHITECTURE.md` §7).

## ADR-003 — Windows target scope: Windows 11 only

- **Date:** 2026-11-23
- **Decision by:** Project owner.
- **Decision:** Supported targets are Windows 11 23H2 (build 22631), 24H2 (26100), 25H2 (26200) and 26H2 (build **26300** — confirmed in code by four independent reference projects: Atlas `atlas.json`, ReviOS `playbook.conf`, Sophia `supported_windows_builds.json` (UBR ≥ 9974), UltraOS `playbook.conf`; accessed 2026-11-23; see `RESEARCH_RECONCILIATION.md`). Insider builds are treated as experimental. Windows 10 is out of scope.
- **Consequences:** Build gates target Win11 23H2+; capability detection remains the primary applicability mechanism per directive Section 10 (build number alone never implies a feature exists).

## ADR-004 — Phase gating: no mass implementation before catalogue approval

- **Date:** 2026-11-23
- **Status:** Accepted (directive-conformant)
- **Decision:** This cycle delivers Phase 0 + Phase 1 (research) + Phase 2 proposals only. No tweak implementations are written until the owner reviews `TWEAK_CATALOGUE.md` and the Phase 1 research is reconciled into it.
- **Rationale:** Directive final instruction: establish the foundation first; do not immediately implement hundreds of modifications.

## ADR-005 — Evidence discipline

- **Date:** 2026-11-23
- **Status:** Accepted (directive-conformant)
- **Decision:** No performance claims without owner-supplied benchmark evidence. Initial evidence levels in the catalogue are desk assignments (E0/E1 only). Only the owner can promote verification status beyond configuration-validated.

## ADR-006 — Engine decision reaffirmed: AME Wizard, with eyes open

- **Date:** 2026-11-23
- **Decision by:** Project owner (re-escalated by the coordinator with R6 platform evidence; owner reaffirmed ADR-002 after hearing it).
- **Context (all [DOCUMENTED] from AME's official docs, `research/sources/r6-hone-amewizard.md`):** the platform has no standardized playbook uninstall (Privacy+ removal requires a Windows ISO in-place upgrade; "universal reversibility" is explicitly future pre-1.0 work, absent from v0.8.4); the beta wizard is unsigned and its official instructions require Defender exclusions and allowing a "Trojan Script" detection; `.apbx` fixed-password encryption has AV-scanning evasion as its documented purpose; playbook verification is discretionary (Discord/Telegram), centralized, and lost on any modification; and AtlasOS left the platform the same week (v0.6.0, 2026-11-22) for its own manager + TrustedInstaller-brokered PowerShell.
- **Decision:** NEXTRIX remains an AME Wizard playbook. ADR-002 stands.
- **Mandatory compensations (binding engineering commitments for Phase 3+):**
  1. **NxJournal/NxRollback is the sole rollback authority.** No reliance on wizard undo, which does not exist; every mutation is journaled and reversible by NEXTRIX's own bundled tooling.
  2. `UseKernelDriver: false` always; **no `DefenderDisabled`/`UCPDDisabled` requirements**; NEXTRIX follows the UltraOS model of a playbook whose requirement set needs zero security neutralization wherever the selected tweaks permit.
  3. The wizard's trust posture (unsigned beta, required exclusions, permanently-unverified status) is **disclosed honestly** in user-facing documentation.
  4. The wizard build tested against is **pinned** in testing records (AME Beta v0.8.4 at 2026-11-23); schema drift tracked via the official docs changelog; playbook schema generation is validated against the documented 14-action vocabulary.
  5. Hash-pinned release artifacts; zero floating downloads at install time; `THIRD-PARTY-NOTICES.md` if anything is ever bundled (target remains zero bundled third-party binaries — UltraOS proves a pure-YAML+PowerShell playbook of 166 KB is possible).
  6. This ADR is **re-opened** if AME ≥ 1.0 ships universal reversibility, or if platform changes block any compensation above.

## ADR-007 — Official GitHub remote and release policy

- **Date:** 2026-11-23
- **Decision by:** Project owner (repository instruction).
- **Decision:** `https://github.com/Goku-py/NEXTRIX` (private) is NEXTRIX's official remote repository. The pre-existing repository content — the GGOS Windows-playbook project (branch history, tags 0.3.2 / 0.4.0 / v0.5.0 / v0.6.1 / v1.1.0 and its releases) — was removed at the owner's explicit instruction on 2026-11-23. **A full mirror backup of the removed state was taken before any deletion** and retained locally (execution note below); the backup is not published.
- **Release policy (owner instruction, binding for every release):**
  1. Every version release = commits pushed + version tagged + GitHub Release created/updated.
  2. Release notes are **short, easy-to-understand changelogs specific to that release** — plain language, not the detailed engineering log.
  3. The detailed engineering history remains `CHANGELOG.md` in the repository; GitHub Release notes are the summary layer.
  4. Evidence discipline applies to release notes: no performance claims without owner-supplied results.
- **Versioning:** NEXTRIX starts at **v0.1.0** (Phase 0–2 foundation). The old GGOS tags were deleted with the old content; the version namespace is fresh.
- **Consequences:** PD-5 resolved by execution. Release notes and `CHANGELOG.md` serve different audiences but must not diverge in substance — notes summarize, `CHANGELOG.md` details.

**Execution note (2026-11-23, updated same day):** a full mirror backup of the removed repository state was taken before any deletion, as a safety measure. The owner later confirmed the backup was not needed and instructed its deletion; it has been removed. No copy of the old GGOS content is retained by NEXTRIX.

## ADR-008 — Protection-before-checkpoint and only-if-ours plan activation

- **Date:** 2026-12-08
- **Status:** Accepted (implemented in the v0.10.3-beta working tree; release pending)
- **Context:** The mandatory pre-flight could certify capture completeness with no declared targets and did not repair System Restore protection before creating a checkpoint, so the "no mutation without verified prior state" gate could pass vacuously. Separately, NX09-002 provisioned the Ultimate Performance plan without activating it, and its rollback could not distinguish a plan created by the session from one that already existed.
- **Decision:**
  1. The pre-flight fails an all-empty target declaration **before** any restore mutation, enables System Restore protection (journaling the `DisableSR`/`DisableConfig` removals) before creating a restore point, and does not attempt the checkpoint when protection is not verified. Protection enablement is additive and has **no automated reverse path**; that limitation is disclosed rather than papered over. The generated command throws when `allComplete=false`, making `errorAction: Halt` effective.
  2. NX09-002 creates **and activates** its plan and verifies the active scheme. A failed activation falls back to stock High Performance when present and reports `Partial`; a verified fallback is treated as ours for rollback. Rollback restores the journaled prior-active scheme, verifies the switch, and deletes only a plan this session created and only once it is not active. A plan that existed before the session is kept (`deleteOnRollback=false`). Stock schemes and the active plan are never deleted.
- **Consequences:** Declared capture remains 13 registry paths / 3 services / 0 tasks with 18 opaque function actions; `captureTargets` and scheduled-task representation remain open after Phase C. No live AME load or hardware apply exists for either decision yet.

## ADR-009 — Emitted CLI-only entries, HKCU hive refusal, and validated service targets

- **Date:** 2026-12-08
- **Status:** Accepted (implemented in the v0.11.0-beta working tree; release pending)
- **Context:** Phase C had to make the generated playbook truthful without widening the wizard surface. Four gaps: (1) entries outside the wizard were silently dropped from their category task files, so the generated source did not describe the full catalogue; (2) an HKCU write in an elevated token can resolve to a different user's hive when a standard user elevates with an administrator's credentials, and a headless context has no interactive owner to compare against; (3) service mutations had no validated, machine-readable target declaration, so the never-touch list could only be enforced by prose review; (4) the committed `playbook/` could silently drift from the generator and the 28 manifest pins could break without CI noticing.
- **Decision:**
  1. **Emit every selectable entry.** Wizard-mapped entries stay option-gated; the read-only `NX04-008` is emitted ungated through `$UiAlwaysRun`; every other entry is emitted as a comment block with its `CLI:` invocation and `CLI-only: not a wizard option, never executed by this playbook`. Comment blocks carry no `option` and no action. Rejected alternatives: dropping CLI-only entries (the previous silent-incompleteness behavior); inventing an AME "unknown option" gate (the platform schema defines no such gate, and a mis-declared option could execute); adding a second CLI-only checkbox page (breaks the approved 5-page / 14-checkbox surface and would expose entries deliberately kept out of the wizard).
  2. **Refuse wrong-hive HKCU writes, fail-closed.** `Assert-NxHkcuHiveMatch` compares the elevated process SID with the owners of interactive `explorer.exe` sessions. If the current user owns no interactive session, **or no interactive owner can be determined**, the write throws before journaling; an explicit `HKU\<other-sid>` path is refused. Rejected alternatives: comparing against a SID recorded at capture (the guard must run before an HKCU write and must not depend on a prior mutation); running the check after journaling (leaves a stranded `InProgress`); always blocking HKCU under elevation (breaks the normal single-user elevated run); per-user impersonation (new privileged surface, out of scope); skipping when the owner is unknown (the previous behaviour, which could write into the wrong hive in headless contexts).
  3. **`serviceTargets` is validated data.** Any entry whose actions touch a service declares concrete target names at entry level; the validator rejects duplicates and any never-touch service from the schema. Rejected alternatives: free-text target prose (unvalidated); deriving targets from action payloads at build (the action shapes differ and would bypass the never-touch list); a separate services manifest (duplicate source of truth).
  4. **CI verifies committed-playbook freshness and pins.** `.github/workflows/verify.yml` regenerates at the version in the committed `playbook.conf` and byte-compares `Configuration/`, `playbook.conf` and `playbook.png`, then verifies all 28 manifest pin hashes against a fresh checkout, in addition to determinism and the bounded suite. Rejected alternatives: trusting a manual regeneration step (the drift this prevents); generating once and only hashing the output (does not catch a stale committed tree); pinning only the engine files (misses `playbook.conf`/`playbook.png` drift).
- **Consequences:**
  - The generated task files now describe every selectable entry, so a reader can see CLI-only capability without the installer exposing it. The wizard remains the approved selection surface.
  - `NX04-008` runs for both form factors; the generator rejects any `$UiAlwaysRun` entry that is not read-only and not `presetExcluded`.
  - A mismatched HKCU write fails closed before journaling instead of corrupting another profile. Residual/limitation: an HKCU write from a headless, session-0 or otherwise owner-less context is refused **by design**; interactive installs must run from the user's own elevated session (`KNOWN_ISSUES.md` 29).
  - The NX09 report path refuses reparse-point components, and apply/rollback verify and restore only the planes they touched. Residual: `NX09-013`'s explicit `.pow` export still creates its caller-supplied parent without the reparse helper (`KNOWN_ISSUES.md` 30).
  - CI now catches stale committed playbooks and broken pins; GitHub Actions itself has not run yet, so the local negative checks are the current evidence.
  - `serviceTargets` gives the validator a concrete never-touch check and gives the pre-flight a future data source. `NX06-006` is CLI-only, so its declared targets do not expand the current pre-flight set.
  - CLI comment blocks can drift from the engine's real CLI syntax; they are documentation, not executable coverage, and must be reviewed when a function signature changes.

## Pending decisions (escalated, not yet taken)

| ID | Question | Status / Needed by |
|---|---|---|
| PD-1 | Interface model for tweak selection (wizard-only UX vs wizard + companion selection tool exporting a chosen-tweak configuration) | Phase 3 design |
| PD-2 | AME Wizard platform facts | **Partially resolved by R6** (schema, undo absence, verification, distribution documented in `research/sources/r6-hone-amewizard.md`); residual: wizard EULA text is not published online — treat as unknown; note in SECURITY_POLICY.md |
| PD-3 | Official 26H2 build number | **RESOLVED** — 26H2 = build 26300 (four independent code sources, 2026-11-23); ADR-003 amended |
| PD-4 | NX18 companion component delivery + auto-start model (owner consent required for any background component) | Phase 5 |
| PD-5 | Git initialization and repo hygiene | **RESOLVED** — git initialized; official remote connected; old content removed after local mirror backup (ADR-007) |
| PD-6 | NEXTRIX repository's own license (owner decision; note GPL-3.0 reference projects cannot be copied regardless — patterns are reimplemented, not reused) | **RESOLVED (2026-12-08)** — repository license is **MIT** (`LICENSE`): maximal reuse and consistent with the project's transparency posture; GPL/CC reference code was reimplemented, never copied, so no copyleft is inherited. See `docs/LICENSING_REVIEW.md` §5 |
