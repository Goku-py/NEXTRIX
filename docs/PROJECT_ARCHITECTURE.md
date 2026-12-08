# NEXTRIX — Project Architecture

**Status:** v0.2 DRAFT PROPOSAL - owner decisions ADR-002/003/006 recorded; Phase 1 research reconciled (2026-11-23). Revised through Phase C (2026-12-08): emission model, security hardening, matrix and CI gates. Pending: owner hardware validation of the catalogue.
**Engine (ADR-002/ADR-006):** AME Wizard playbook — **NxJournal/NxRollback is the sole rollback authority** (the platform provides no standardized uninstall). **Targets (ADR-003):** Windows 11 23H2 (22631), 24H2 (26100), 25H2 (26200), 26H2 (26300). Insider builds: experimental.
**Nothing in this document has been implemented or applied.**

---

## 1. Product goals and non-goals

**Goals**

1. Hardware-aware, workload-aware, individually selectable Windows configuration.
2. Exact original-state preservation and independent rollback for every modification.
3. Windows build compatibility through capability detection, not build-number assumption.
4. Transparent, documented, evidence-tagged configuration changes.
5. Maintainable modular architecture that survives future Windows builds.

**Non-goals**

- Being the tweak-count champion. No tweak without a purpose.
- Automatic application of everything eligible. Nothing applies without explicit selection and consent.
- Disguising functionality removal as performance optimization.
- Any performance claim without owner-supplied benchmark evidence.

## 2. High-level architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│  NEXTRIX authoring side (this repository)                               │
│                                                                         │
│  registry/NX01..NX20.json ──► tools/Test-NxRegistry.ps1                │
│  (single source of truth:      (schema, duplicate IDs/targets,          │
│   30-field tweak metadata)      dependency cycles, conflicts,           │
│                                build ranges, rollback declarations)    │
│              │                                                          │
│              ▼                                                          │
│  tools/Invoke-NxBuild.ps1 ──► playbook/ (AME Wizard playbook source:   │
│  (generate + verify)          modular features per category,           │
│                                conditional actions, declared builds)    │
│              │                                                          │
│              ▼                                                          │
│  playbook/ + src/nxcore/ + testing/  ──► packaged .apbx release         │
└─────────────────────────────────────────────────────────────────────────┘
              │  (owner installs via AME Wizard on target machine)
              ▼
┌─────────────────────────────────────────────────────────────────────────┐
│  Target machine runtime                                                  │
│                                                                          │
│  AME Wizard ── runs playbook features ── each feature:                   │
│    1. NXCore hardware/build/compatibility check (graceful skip + reason) │
│    2. NXCore state capture  ──► State Journal (exact original state)    │
│    3. Apply (registry / service / task / power / AppX action)            │
│    4. NXCore verification ──► journal updated (result, verification)     │
│                                                                          │
│  NXJournal (JSONL, append-only) + NXRollback engine:                     │
│    tweak / category / profile / full rollback scopes                     │
│                                                                          │
│  NXSession (NX18 companion, user-optional): temporary gaming configs    │
│    with session journal + crash/interruption recovery                     │
└─────────────────────────────────────────────────────────────────────────┘
```

**Design principle:** the AME Wizard playbook is the *delivery vehicle and user-selection surface*; NEXTRIX's own registry is the *source of truth*; NXCore bundled PowerShell is the *state, detection and verification brain* invoked by playbook actions. This keeps the playbook schema-simple and modular while carrying the differentiators the directive mandates (journaling, hardware awareness, conflict resolution, evidence metadata).

## 3. Component specifications

### 3.1 Tweak registry (single source of truth)

- One structured file per category: `registry/NX01.json` … `registry/NX20.json`.
- Every entry carries the 30-field metadata set from the master directive (ID, name, category, subcategory, description, objective, technical explanation, modification type, default state, proposed state, risk class, evidence class, profiles, workloads, required/excluded hardware, edition/build compatibility, dependencies, conflicts, privileges, restart, apply, verify, rollback, original-state method, side effects, approval requirements, documentation source, implementation status — plus registry version).
- Stable IDs `NXcc-nnn`; IDs never change even when names/categories move (renames keep the old ID with a redirect note).

### 3.2 Validation tooling (`tools/Test-NxRegistry.ps1`)

Native PowerShell, no external dependencies. Fails the build on:

1. Duplicate IDs anywhere; duplicate *modification targets* (same registry path+value, same service, same task) under different tweak names — the anti-tweak-inflation gate.
2. Missing or cyclic dependencies; undeclared conflicts (target overlap detected mechanically).
3. Build ranges outside ADR-003 scope; missing rollback declarations; missing verification procedure.
4. Registry entries referencing hardware capabilities that the detection schema cannot express.
5. Entries disabling any service/startup on the **never-touch list** (update stack, audio, security health, profile/state services, Store, networking core) — hard error (UltraOS validator pattern, `r4-synergy-ultraos.md`).
6. Entries matching the **reference-derived negative-results ledger** (e.g. RAM-blind global svchost-split forcing, blanket Enum power zeroing) — regression-tested anti-patterns (see `KNOWN_ISSUES.md`).

### 3.3 Playbook build (`tools/Invoke-NxBuild.ps1`)

Generates AME Wizard playbook source from the registry (modular per-category feature files, shared logic separated per directive Section 12), declares supported builds, and enforces the Section 15 preset exclusions **mechanically**: any tweak flagged `presetExcluded: true` cannot be emitted into a preset feature group — it can only exist as an individually selected, explained, consent-gated feature. Page/action schema follows the documented AME v0.8.4 feature model (`r6-hone-amewizard.md`). Every selectable entry is emitted: wizard-mapped entries as option-gated actions, the read-only `NX04-008` ungated, and CLI-only entries as non-executing comment blocks (§3.3.2).

#### 3.3.1 Approved selection surface (Phase B-I)

Five pages: one form-factor radio page and **four checkbox pages with fourteen checkboxes**. No `FeaturePage` emits `TopLine`/`BottomLine`: AME rejects a `CheckboxPage` carrying either when it has more than 3 options, and the form-factor line was clipped in the wizard pane. The page text is the wrapping `Description`; the `01`/`02`/`03` names are documentation labels. Every checkbox owns an explicit NEXTRIX id allowlist; category defaults are not used, so a new registry entry cannot join a checkbox silently. All checkboxes default to unchecked (`IsChecked="false"`) and every checkbox page emits `IsRequired="false"`, so the Minimal path can run with no checkbox selected (the form factor still applies its hardware tweaks). The four permission options are **opt-in and unchecked by default**: an unchecked option is never emitted, so nothing is written and Windows stays user-controlled — NEXTRIX never force-allows a capability. Page 5's description reads `Force-denies these permissions to packaged apps for all users; tick to block.` (77).

| Page | Description chars | Checkboxes (NEXTRIX ids) |
|---|---|---|
| 1 - Form factor | 73 (RadioPage) | Desktop (`ff-desktop`), Laptop (`ff-laptop`) |
| 2 - 01 Privacy & Data | 69 | Activity history (NX13-002/006); Telemetry & diagnostics (NX13-004/008/009); Advertising & tailored content (NX13-001/003/007); Block location access (NX13-005) |
| 3 - 02 Windows Experience | 62 | Suggested apps & tips (NX01-003); Visual effects (NX15-001/002/003) |
| 4 - 03 Background & Maintenance | 69 | Background apps (NX01-008); Windows services (NX11-008/009/016); Delivery Optimization (NX01-011); Storage Sense policy (NX06-004) |
| 5 - Permissions | 77 | Camera access (NX13-015); Microphone access (NX13-016); Contacts access (NX13-017); Calendar access (NX13-018) |

Overlap rules: Activity, Telemetry and Advertising targets are disjoint; `DiagTrack` is in no checkbox; Services owns WSearch/SysMain/Maps; indexing scope is report-only. IPv6, IPv4 preference and Teredo remain CLI-only and mutually exclusive. Notifications and Explorer views are excluded. Form-factor targets are never checkbox members. Each permission checkbox maps to exactly one capability id. NX07 (network) and NX08 (input/peripherals) have **no wizard option at all**: their generated task files are not referenced by `main.yml`, so every NX07/NX08 tweak is CLI-only.

Documented selection profiles (no interactive preset control): **Minimal** - form factor only (no checkboxes); **Balanced** - Activity history, Suggested apps & tips, Visual effects, Background apps, Delivery Optimization; **Privacy-focused** - Activity history, Telemetry & diagnostics, Advertising & tailored content, Block location access, Suggested apps & tips, Background apps, Windows services. No permission capability is preset.

The generator fails closed unless there are **exactly 14 checkboxes on 4 checkbox pages** (plus the form-factor radio, 5 wizard pages against the AME 8-page ceiling, layout 4/2/4/4), at most 4 options per page, every checkbox placed on exactly one page, no `CheckboxPage` carries `TopLine`/`BottomLine` with more than 3 options (an AME load-time rule asserted on the rendered XML), labels <= 40 characters, descriptions 50-85 characters, every permission option targets exactly one capability, **both form-factor profiles are pinned** (`ff-laptop` = NX09-005 + NX09-010, `ff-desktop` = NX09-002, which creates and activates the NEXTRIX Ultimate Performance plan; read-only diagnostics exempt), no banned mutating tweak (NX06-012, NX07-002, NX07-012, NX07-015, NX08-006, NX09-004) appears in any force-include or pre-check path, every mapped id exists and is emit-able, no id belongs to two checkboxes, and no form-factor target is also a checkbox member. Every service action must declare entry-level `serviceTargets` with concrete, duplicate-free names that pass the schema's never-touch list; an unresolved placeholder in an emitted entry fails generation; and `$UiAlwaysRun` may contain only entries that are read-only (`modificationType: none`) and not `presetExcluded`.

#### 3.3.2 Emission model

- **Wizard-mapped entries** are emitted as actions gated on their checkbox or form-factor option (`option: '...'`), so an unselected choice never runs.
- **`$UiAlwaysRun`** is a generator-owned set of entries emitted with no option. It currently contains only `NX04-008` (the read-only hybrid-graphics report, `Get-NxHybridGraphicsReport`), so the diagnostic runs for both Desktop and Laptop.
- **CLI-only entries** are still emitted into their category task file, but only as comments: the entry header, a `CLI:` invocation line for the bundled engine, and `CLI-only: not a wizard option, never executed by this playbook`. The block carries no `option` and no action, so the playbook never runs it. Generated headers state the split (for example NX13: 18 selectable = 13 playbook-visible + 5 CLI-only; NX15: 14 = 3 + 11; NX01: 15 = 3 + 12; NX02: 12 = 0 + 12; NX04: 23 = 1 + 22).
- **`serviceTargets`** is validated data, not prose: any entry whose actions touch a service declares its targets at entry level; the validator accepts concrete service names only, rejects duplicates, and enforces the never-touch list. `NX06-006` declares `wuauserv`, `UsoSvc`, `BITS` and is CLI-only, so it does not add to the pre-flight capture set.
- **Placeholders fail closed:** the generator throws on an unresolved placeholder in an emitted entry except the documented output-location placeholders, which resolve to the generator-owned report folder — a literal placeholder cannot become a runnable command.
- The build reports **8 emitted entries that write HKCU** under the elevated user (`NX13-003/006/007/008/009`, `NX15-001/002/003`); the apply and rollback engines refuse an HKCU write when the elevated user is not the interactive session owner, when no owner can be determined, or when the path names another user's `HKU\<sid>` (§3.6).

### 3.4 NXCore runtime helpers (`src/nxcore/`, bundled)

| Module | Responsibility |
|---|---|
| `NxHardware` | Hardware report: CPU (vendor, topology, hybrid P/E, SMT, CCD where exposed), GPU (vendor/model/driver), RAM, storage (SSD/HDD/NVMe), chassis class, power source. Uncertain or unavailable values are explicitly marked, never fabricated. |
| `NxBuild` | Edition, version, build, UBR, architecture, Insider detection; **capability checks** (registry path/policy availability, service/component existence, expected value types) — the primary applicability gate per directive Section 10. |
| `NxCompat` | Per-tweak eligibility evaluation → apply / skip-with-reason / conflict warnings, fed to the selection surface. |
| `NxJournal` | State journal writer/reader (below). |
| `NxVerify` | Post-apply verification (does the configuration now hold the intended state?) — configuration verification only, never performance claims. |
| `NxRollback` | Rollback engine: tweak/category/profile/full scopes, per-type restoration rules, verification of restoration. |
| `NxSession` | NX18 Game Session Manager companion (§7). |

All helpers: strict error handling, idempotent operations, meaningful exit codes, no external downloads, no hidden execution.

### 3.5 State journal (mandatory architecture element)

- Storage: `%ProgramData%\NEXTRIX\Journal\` (target machine), JSONL, append-only, entries sequenced and integrity-checksummed; ACL-tightened; contains **no secrets** — only configuration states and results.
- Per application of a tweak, one journal record: tweak ID + version, timestamp, user approval evidence, original state, modified state, application result, verification result, rollback status, error info.
- Original-state capture is *per modification type*:
  - **Registry:** key path, value name, type, original value, value-existed flag, key-existed flag.
  - **Services:** startup type, running state, config, dependency info where relevant.
  - **Scheduled tasks:** path, enabled state, registration info where relevant.
  - **Power:** original active scheme GUID + values, **AC and DC separately**.
  - **AppX removal:** package identity, user scope, provisioned state, restoration capability — with **honest reversibility labeling** (Store-reinstallable vs media-requiring; never claimed "fully reversible" when it is not).
- Rollback restores the *actual recorded original state*, never a guessed Windows default.
- **Restore is conditional (only-if-ours semantics):** a value is restored only if its current state still equals the journal-recorded modified state; a divergence (user or third-party change after apply) is flagged for explicit user resolution, never silently clobbered — a pattern validated independently by XOS (`r1`), FSOS-X (`r1`) and WinUtil's conditional service undo (`r5`).
- **Capture refuses dirty state:** journal initialization never treats an already-NEXTRIX-tweaked configuration as "original" (stacking detection, XOS `StockValueCapture` pattern); a verified full restore re-arms capture. Destructive steps refuse to run unless capture is Complete.
- Journal supports four scopes: individual tweak, category, profile, full NEXTRIX rollback.

**Power-plan lifecycle (NX09-002).** Activation is part of apply, not a separate option: the journal records the prior active scheme and the created (or attached) NEXTRIX plan GUID, then the function runs `powercfg /setactive`, re-reads the active scheme and verifies it. A failed activation falls back to the stock High Performance scheme when present, journals both attempts, and reports `Partial` (fallback verified) or `Failed` (neither verified) - never `Applied`. Rollback is only-if-ours: when the NEXTRIX plan, or a verified High Performance fallback, is the active scheme it restores the journaled prior-active scheme if it still exists (else High Performance), verifies the switch, and deletes only the recorded plan after it is no longer active. A plan that existed before the session is journaled `deleteOnRollback=false`: the active scheme is restored and the plan is kept. Stock schemes and the active plan are never deleted.

### 3.6 Apply pipeline (every modification, no exceptions)

1. Identify target configuration → 2. read current state → 3. record exact original value → 4. record type → 5. record value existence → 6. record key existence → 7. persist to journal → 8. apply → 9. verify → 10. update journal. A step failure produces a clear failure message and a safe stop/skip — never a silent continue. Before step 8, an HKCU write calls `Assert-NxHkcuHiveMatch`: if the elevated process user is not the owner of an interactive `explorer.exe` session, or no interactive owner can be resolved, the write is refused rather than landing in the wrong hive; an explicit `HKU\<other-sid>` path is refused too. The check runs before journaling, so a refusal leaves no stranded `InProgress` record. Consequence: HKCU writes are intentionally refused in headless/session-0 contexts (`KNOWN_ISSUES.md` 29). The NX09 report path refuses reparse-point components, and NX09 apply/rollback verify and restore only the AC/DC planes they touched.

### 3.7 Dependency and conflict resolution

- Declared in the registry, validated at build, evaluated at runtime by `NxCompat`.
- Conflict classes: target overlap, semantic opposition, profile-policy violation (e.g. Streamer profile vs background-recording removal), security policy (Section 15 list), hardware mismatch.
- Resolution order: identify → explain why → exclude incompatible recommendations → ask for explicit resolution when needed → **never silently override a user-selected requirement**.

### 3.8 Recommendation and selection

- Composable profiles (9, see `PROFILE_MATRIX.md`); one central registry, eligibility computed dynamically — no per-profile duplicate tweaks.
- Every recommendation is emitted with the directive's explanation format (reason, applicability, trade-off, recommendation level, action). Recommendation levels: recommended / conditional-review / advanced-opt-in / troubleshooting-only / excluded-from-presets.
- User flow: pick primary profile → add secondary workloads → declare preserved features → review eligible tweaks with explanations → select individually → dry-run plan → apply → export/import/compare configurations.

### 3.9 Safety architecture

- Section 15 exclusion list enforced in the build (§3.3).
- Consent gates: security reductions, BCD edits, driver-store operations, AppX removals, service changes each require explicit per-item approval and are journal-stamped with the approval.
- Pre-flight (NX16) ritual: journal initialization, reports and targeted registry/service/task backups, then an all-empty target declaration fails the gate **before** any restore mutation; with `-IncludeRestorePoint` it enables System Restore protection (NX16-001; `DisableSR`/`DisableConfig` removals journaled, enablement itself has no automated reverse path) and only then creates the restore point. The generated command throws when `allComplete=false`, so `errorAction: Halt` stops the playbook. Current declared capture surface: 13 registry paths, 3 services (`MapsBroker`/`SysMain`/`WSearch`), 0 scheduled tasks; 18 wizard-included function actions are opaque and journal at apply time. `captureTargets` and task-target representation remain unimplemented (`KNOWN_ISSUES.md` 26). HKCU writes are hive-guarded (§3.6).
- Journal-first: no mutation without a preceding journal record.

### 3.10 Verification, matrix and CI gates

- **Full gate:** 22 bounded runs (20 category suites + `Test-NXBuild` + journal), **21 PASS + 1 known non-admin `Test-NX06` fail** (Delivery Optimization cache access denied). It is not an all-pass run; a true NX06 green needs elevation.
- **Focused suites:** `NXBuild` 60/0, `NX09` 129/0, `NX11` 76/0, `NX04` 17/0, `NX01` 17/0, `NX02` 13/0, `NX19` 151/0.
- **Generator:** 24 files, 0 errors, **8 warnings** (5 NX18→NX19 cross-category ordering notices + 3 missing NX02 composition functions), no files written in a dry run.
- **Matrix export:** 20 registry files / 286 entries, 110 dependency edges, 116 rows with dependencies or dependents, 4 topological layers, 12 symmetric conflict pairs, 5 groups; 242 entries with an engine action, 199 distinct applied functions, 3 missing. `DEPENDENCY_MATRIX.md` and `CONFLICT_MATRIX.md` are generated from the registry; the NX11-009/NX05-004 hazard reads "SysMain Manual; apply NX05-004 first / keep SysMain Automatic".
- **CI (`.github/workflows/verify.yml`):** registry validator; two-run deterministic generation; committed-playbook freshness (regenerate at the version in `playbook/playbook.conf` and byte-compare `Configuration/`, `playbook.conf`, `playbook.png`); all 28 manifest pin hashes against a fresh checkout; bounded suite. Local negative checks passed; GitHub Actions has not run.
- **Not covered:** live AME load, hardware apply/rollback, restore-point/protection proof. See `KNOWN_ISSUES.md` 26–30.

## 4. Windows compatibility model

- Build matrix: 22631 / 26100 / 26200 / 26H2-TBD; Insider = experimental.
- **Capability detection is primary**: a tweak applies only when its registry path/policy/service/value-type/component actually exists on the machine; otherwise it skips gracefully with an explanation. Build numbers are recorded context, not proof.
- Never create unsupported keys to make a tweak "appear applied."

## 5. Hardware compatibility model

`NxHardware` emits a hardware report object consumed by `NxCompat`. Rules:

- Vendor-specific GPU sections (NVIDIA/AMD/Intel) gate on detected vendor — NVIDIA settings can never apply to AMD/Intel devices.
- CPU scheduling (NX19) derives logical processor indexes from detected topology — hardcoded core indexes are a build-validation failure.
- Adapter-level network changes are parameterized by the actual adapter instance and preserve original values.
- Laptop profile splits AC/DC everywhere power is touched.
- Unavailable or uncertain data is marked as such — never fabricated.

## 6. Directory layout

```
registry/     NX01.json … NX20.json          (source of truth)
playbook/     generated AME Wizard source    (per-category feature modules)
src/nxcore/   NxHardware, NxBuild, NxCompat, NxJournal, NxVerify, NxRollback, NxSession
tools/        Test-NxRegistry.ps1, Invoke-NxBuild.ps1, dry-run/plan tools
testing/      per-tweak manual validation sheets, owner checklists
docs/         ADRs, working notes
research/     Phase 1 sources + synthesized outputs
```

## 7. NX18 — Game Session Manager (separate subsystem)

A **runtime companion** (installed by the playbook, user-optional, explicit consent for any background component — PD-4), not an install-time action:

- Workflow per directive Section 11: detect game → identify executable/launcher/children → match game profile → check hardware/eligibility → present planned modifications → obtain approval → capture state → apply temporary modifications → monitor → restore on normal or abnormal exit → record session result.
- Its own **session journal** (same schema family, separate file) + a **manual** interrupted-session recovery check (`Invoke-NxSessionRecovery`); automatic boot-time recovery is plan-only and not shipped in this build (PD-4).
- Safeguards: protected-process classes (anti-cheat, security, launchers, OBS/ShadowPlay/AMD recording, audio, peripherals) are never touched; only user-allowlisted apps/services are managed; no process is terminated merely for consuming CPU/RAM; temporary changes never overwrite unrelated persistent settings.
- CPU Sets and affinity remain separate mechanisms (NX19) with topology-derived indexes.

## 8. Platform facts (Phase 1, confirmed) and residual items

**Confirmed from AME's official documentation (`r6-hone-amewizard.md`, accessed 2026-11-23):**

1. Authoring schema: `playbook.conf` XML + YAML task files; 14 typed actions (`!registryValue`, `!service`, `!scheduledTask`, `!cmd`, `!powerShell`, `!appx`, `!systemPackage`, `!download`, `!software`, `!status`, `!task`, `!run`, `!registryKey`, `!taskKill`); universal per-action parameters (`weight`, `status`, `errorAction: Ignore/Log/Notify/Halt`, `option`/`options`, `builds` with revision precision, `cpuArch`, `onUpgrade`, `iso`, `oobe`); feature pages (Checkbox/Radio/RadioImage with `DependsOn`, `IsRequired`); 12 requirement gates; `UpgradableFrom`/upgrade semantics; Git-release update channel (tag = version, one `.apbx` per release).
2. **Rollback: the platform guarantees nothing.** No standardized uninstall exists in v0.8.4; Privacy+ removal requires an ISO-based in-place upgrade; "universal reversibility" is pre-1.0 future work. → Division of labor is fixed by ADR-006: NxJournal/NxRollback carries 100% of rollback; the wizard is apply-and-select only.
3. Trust posture: unsigned beta; Defender exclusions documented as required; `.apbx` fixed-password encryption documented as AV-evasion; verification discretionary and lost on modification. → Disclosed to users; NEXTRIX artifacts hash-pinned; no bundled binaries.
4. Wizard version at access: AME Beta v0.8.4 (146 MB). Pinned for testing; docs changelog tracked for schema drift.

**Residual unknowns:** wizard EULA text is not published online (PD-2 residual); 24H2 (26100) is a reference-divergent build (skipped by XOS, supported by four others) → extra capability checks on 24H2-targeted tweaks; UltraOS's `research/ame-wizard-format-spec.md` (42 KB community spec) and `scripts/ame-dryrun.py` (engine-rule port) are flagged for a follow-up read in Phase 3 to harden the playbook build/dry-run tooling.

**ADR-006 compensations bind all Phase 3+ engineering** (see `DECISIONS.md`): journal-only rollback, `UseKernelDriver: false`, zero security-neutralization requirements, disclosed trust posture, pinned wizard version, hash-pinned artifacts.

## 9. Phase gates

- **Phase 3 (Foundation)** starts only after: owner approves this architecture + catalogue reconciled with research + R6 platform facts known.
- **Phase 4 (Implementation)** proceeds category by category, priority order: NX01, NX02, NX09, NX04, NX16, then the rest; advanced/experimental tweaks stay isolated.
- **Phase 5 (NX18)** after core categories are owner-validated.
- Every implemented tweak ships with: definition, apply, rollback, state preservation, compatibility checks, verification, manual test sheet. Statuses on the ladder in `TWEAK_CLASSIFICATION.md`; owner is the only promoter beyond configuration-validated.
