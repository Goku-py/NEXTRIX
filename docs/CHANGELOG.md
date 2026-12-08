# Changelog

All notable changes to the NEXTRIX repository. Dates are ISO. Statuses follow the verification ladder in `TWEAK_CLASSIFICATION.md`.

## 2026-12-08 - v0.11.1-beta (Unreleased)

Phase D P2 catalogue hygiene on top of the v0.11.0-beta working tree. Labels and metadata only; no apply logic or performance claim changed. **No live AME Wizard load, hardware apply/rollback, real restore-point test or GitHub Actions run was performed for this build.**

- **No-op entries labelled and preset-excluded.** `NX01-007`, `NX02-001`, `NX03-002/003/008/009`, `NX05-009`, `NX06-002/003`, `NX08-002` and `NX14-003/004/008` now say "verification/default assertion; no performance claim" and carry `presetExcluded: true`.
- **Deprecated entries labelled and preset-excluded.** `NX05-002/007/008/010` and `NX06-008/009` say "NOT RECOMMENDED — …" and are preset-excluded; IDs are retained until v0.12.0.
- **Read-only entries marked irreversible.** `NX17-004`, `NX04-005` and `NX20-001..011` are `reversible:false` with "Read-only; no state change".
- **Status alignment.** `NX17-004` is `Implemented` (matches the code). Registry remains **286 entries**: 245 SyntaxValidated / 40 Defined / 1 Implemented.
- **Text corrections.** `NX13-005` records the Home-edition caveat (Policy CSP editions row omits Home; the value is still written/verified as configuration); the `Get-NxGameFsoState` prose is corrected.
- **Verification (2026-12-08, working tree).** Registry validator: `286 tweak(s)`, 0 errors, 0 warnings. P2-affected suites green: `NX01` 18/0, `NX02` 14/0, `NX03` 75/0, `NX04` 18/0, `NX05` 34/0, `NX07` 77/0, `NX08` 59/0, `NX14` 153/0, `NX17` 44/0, `NX20` 74/0, `NXBuild` 60/0. `Test-NX06` remains the documented non-admin **false red** (Delivery Optimization cache access denied), not a regression. **Not run:** GitHub Actions, a live AME Wizard load, apply/rollback on hardware, and a real restore-point/protection test. Records must not describe this build as load-tested.

## 2026-12-08 - v0.11.0-beta (Unreleased)

Phase C catalogue/emission corrections on top of commit `a52a06a` (tag `v0.10.3-beta`). Values and claims below match the working-tree registry, generator and engine. **No live AME Wizard load, hardware apply/rollback or real restore-point test was run for this build**, so it stays beta and unverified. Counts are unchanged: **286 registry entries**, 5 wizard pages (4 checkbox pages) with **14 checkboxes** plus 2 form-factor options, 24 generated files plus `playbook.png`, 28 engine manifest pins.

- **A4 value corrections (registry values now match the documented intent).** `NX03-001` minimum processor state AC 100 → **10** (DC stays 5). `NX05-004` memory compression `enabled` false → **true** (still gated on 16 GB+ and the declared action; the disabling path remains documented). `NX08-008` data-queue size 16 → **100**. `NX11-009` SysMain startup `Disabled` → **Manual** (never stopped). `NX11-008` Windows Search startup `Manual` → **Automatic**. `NX15-006` Explorer `SeparateProcess` 1 → **0** (folder windows stay in the same process). `NX09-006` display timeout AC 0 → **600 s** (DC 300). `NX09-007` sleep AC 0 → **1800 s** (DC 900). `NX17-011` device installation policy `Excluded` → **Default** (the exclusion remains an explicit opt-in). Every changed entry records the exact prior state before mutation.
- **NX02-003 evidence corrected (E1 → E0).** The `AllowGameDVR` Policy CSP entry is a Windows 10 desktop-era policy; the documentation does not establish that Windows 11 honors it. The entry no longer claims a machine-wide Windows 11 DVR block: the real Windows 11 effect is the two per-user values (current user only), and the policy leg is written best-effort as legacy compatibility. Description, proposed state, side effects and technical explanation were updated to match.
- **NX01-009 is report-only.** `modificationType: none`, zero apply actions: the apply pipeline calls no function and journals no execution step; `Get-NxSearchCrawlScopeInventory` only reports current scope/policy state. The entry stays `Defined` with a stated reason.
- **NX06-006 never stops update services.** The Windows Update cache cleanup keeps `wuauserv`, `UsoSvc` and `BITS` on the never-touch list: it refuses to run while Windows Update is busy (pending reboot, servicing process or running update service) instead of pausing or stopping anything, and never changes a StartType. Only age-gated files under `SoftwareDistribution\Download` are removed, with an irreversible label.
- **NX18-010 recovery is manual only.** The only shipped recovery entry point is the manual `Invoke-NxSessionRecovery` command; automatic boot-time recovery is plan-only and not implemented in this build (PD-4 remains an owner decision). The category note and technical explanation now say so.
- **Runtime-selected targets are refused when empty.** `NX19-005` ships no literal process name and refuses an empty name or a name with no running match; `NX07-022` ships no literal `appPath` and refuses an empty, missing or non-`.exe` target. Neither action can run against a placeholder.
- **NX04-008 is emitted ungated.** The read-only hybrid-graphics report (`Get-NxHybridGraphicsReport`, `modificationType: none`) is in the generator's `$UiAlwaysRun` list, so it runs for both form factors without a checkbox; the generator validates that every always-run entry is read-only and not `presetExcluded`.
- **Emission model: every entry is emitted, CLI-only entries are comments.** Wizard-mapped entries are emitted as option-gated actions. Every remaining selectable tweak is now emitted into its category task file as a documented comment block with a `CLI:` invocation line and `CLI-only: not a wizard option, never executed by this playbook`; comment blocks carry no `option` and never execute. Previously these entries were dropped. Example counts in the generated files: NX13 18 selectable → 13 playbook-visible + 5 CLI-only; NX15 14 → 3 + 11; NX01 15 → 3 + 12; NX02 12 → 0 + 12; NX04 23 → 1 + 22.
- **`serviceTargets` is validated data.** The registry validator now requires entry-level `serviceTargets` for any entry whose actions touch a service, accepts concrete service names only, rejects duplicates, and enforces the schema's never-touch list against the declared targets. `NX06-006` declares `wuauserv`, `UsoSvc`, `BITS`; it is CLI-only, so it does not expand the pre-flight capture set.
- **Placeholders fail closed.** The generator fails generation when an emitted entry still contains an unresolved placeholder, so a literal placeholder can never become a runnable command (output-location placeholders resolve to the generator-owned report folder instead). At runtime, `NX19-005` and `NX07-022` additionally refuse an empty target.
- **HKCU wrong-hive guard fails closed.** `NxApply`/`NxRollback` call `Assert-NxHkcuHiveMatch` before an HKCU write. When the elevated process user is not the owner of an interactive `explorer.exe` session (for example a standard user elevating with an administrator's credentials), the write is refused instead of landing in the administrator's hive. It now also **fails closed when no interactive owner can be determined**, refuses an explicit `HKU\<other-sid>` path, and therefore refuses HKCU writes in headless/session-0 contexts by design. The guard runs **before** journaling, so a refusal leaves no stranded `InProgress` entry. The generator reports the 8 emitted HKCU entries (`NX13-003/006/007/008/009`, `NX15-001/002/003`); the headless and `NX09-013` residuals are listed in `KNOWN_ISSUES.md`.
- **Catalogue labels.** `NX05-002`, `NX05-007`, `NX05-008`, `NX05-010`, `NX06-008` and `NX06-009` are labelled "NOT RECOMMENDED" (CLI/legacy/troubleshooting only); `NX01-013` is "EXAMPLE ONLY - opt-in" and preset-excluded; `NX13-011`, `NX13-012` and `NX15-011` carry "WARNING - opt-in only"; the `NX07` rows are labelled "latency/throughput experiment - not an optimization", "resolver choice - not a latency/throughput optimization" or "troubleshooting - not an optimization". Evidence changed for `NX01-004` (E0 → E1), `NX03-006` (E1 → E0) and `NX04-003` (E1 → E0); `NX01-010` no longer lists Home; `NX09-014` privilege corrected to User and `NX18-008` to Admin.
- **Security hardening.** The NX09 report path refuses reparse-point components before reading or writing. NX09 apply/rollback now verify and restore **only the planes they touched** (AC/DC), so an untouched plane is neither read as original nor written during rollback. NX06 returns an uncertainty result when the localized `S0` state cannot be parsed, and `BITS` being busy blocks cleanup through the same idle gate rather than being stopped.
- **Tests added.** New `Test-NX01`, `Test-NX02`, `Test-NX04` and `Test-NXBuild` suites; `Test-NX06` gains an S0 negative gate (an all-empty/invalid selection does not report success); `Test-NX09` covers AC/DC plane separation; `Test-NX08` asserts queue 100 and `Test-NX17` asserts the Default driver policy. `Test-NxAll.ps1` now enforces **22 bounded runs**: 20 category suites + `Test-NXBuild` + the journal suite.
- **CI gate added.** `.github/workflows/verify.yml` runs the registry validator, two-run deterministic generation, a **committed-playbook freshness** check (regenerate at the version in `playbook/playbook.conf` and byte-compare `Configuration/`, `playbook.conf` and `playbook.png`), all **28 manifest pin** hashes against a fresh checkout, and the bounded suite. Local negative checks passed (stale playbook and bad pin both fail); **GitHub Actions itself has not been run**.
- **Matrix export after the curated-token fix.** 20 registry files / 286 entries, **110 dependency edges**, **116 rows** with dependencies or dependents, **4 topological layers**, **12 symmetric conflict pairs**, **5 groups**, **242 entries with an engine-action**, **199 distinct applied functions**, **3 missing functions** (the NX02 composition functions). `DEPENDENCY_MATRIX.md` and `CONFLICT_MATRIX.md` were regenerated; the NX11-009/NX05-004 row now says SysMain defaults to **Manual** with "apply NX05-004 first / keep SysMain Automatic".
- **Verification (2026-12-08, working tree).** Registry validator: `286 tweak(s) validated`, 0 errors, 0 warnings. Generator dry run at `-Version 0.11.0`: 24 files, 0 errors, **8 warnings** (5 NX18→NX19 ordering notices + 3 missing NX02 functions), no files written. Full gate: **22 bounded runs, 21 PASS + 1 known non-admin `Test-NX06` fail** (Delivery Optimization cache access denied) — not an all-pass run. Focused: `Test-NXBuild` 60/0, `Test-NX09` 129/0, `Test-NX11` 76/0, `Test-NX04` 17/0, `Test-NX01` 17/0, `Test-NX02` 13/0, `Test-NX19` 151/0. **Not run:** GitHub Actions, a live AME Wizard load, apply/rollback on hardware, and a real restore-point/protection test. Records must not describe this build as load-tested.

## 2026-12-08 - v0.10.3-beta hotfix (Unreleased)

Desktop power activation and the mandatory pre-flight are corrected. This section describes the working tree on top of the committed Phase B-I surface: **no live AME load, apply or rollback was recorded**, and no NEXTRIX modification has been applied to any machine.

- **NX09-002 creates and activates the plan (audit P0-3).** The wizard radio text is now exactly `Desktop: activates Ultimate Performance. Laptop: USB power, lid-close.` (70 characters). After the documented template is duplicated under the fixed NEXTRIX GUID and named `NEXTRIX Ultimate Performance`, the function runs `powercfg /setactive`, re-reads `powercfg /getactivescheme`, and verifies that the reported active GUID equals the NEXTRIX GUID. It never claims Applied without that verification: success is `Applied`, a verified stock High Performance fallback is `Partial`, and neither verifying is `Failed`. Stock schemes are never modified.
- **Activation rerun is idempotent.** An existing NEXTRIX-named plan that is not active is activated through the same shared `/setactive` → verify → High Performance fallback ritual and returns `Applied`/`Partial`/`Failed`; `AlreadyAtState` is returned only when the plan is already active. A non-NEXTRIX plan occupying the destination GUID is still refused untouched.
- **Rollback is only-if-ours.** When the NEXTRIX plan is active, rollback restores the journaled prior-active scheme if it still exists (else stock High Performance), verifies the switch, and deletes only the recorded plan after it is no longer active. A verified High Performance fallback is treated as ours for this purpose. Stock schemes and the active plan are never deleted. A plan that existed before the session journals `deleteOnRollback=false`, so rollback restores the active scheme but keeps the pre-existing plan.
- **Pre-flight enables protection before checkpointing (P0-4).** The mandatory pre-flight could pass vacuously and did not repair System Restore protection before creating a point. It now gates an all-empty target declaration **before** any protection/checkpoint mutation, enables System Restore protection through NX16-001 when `-IncludeRestorePoint` is passed, and creates the restore point only after protection succeeds. The `DisableSR`/`DisableConfig` removals are journaled; enablement itself has no automated reverse path. If protection cannot be enabled, the restore-point step is `Failed` and no checkpoint is attempted.
- **The gate now halts.** The generated pre-flight command throws when `allComplete=false`, so the task's `errorAction: Halt` actually stops the playbook. Declared capture targets are 13 registry paths, 3 services (`MapsBroker`, `SysMain`, `WSearch`) and 0 scheduled tasks; 18 wizard-included function actions are opaque and journal their own original state at apply time. `captureTargets` and scheduled-task target representation remain Phase C follow-ups.
- **NX16-001 claims corrected.** Removed the "sane disk allocation" claim (the entry does not change allocation) and the nonexistent automated rollback. The entry now reports success only when the policy removals and `Enable-ComputerRestore` complete without error, and labels protection enablement as not automatically reversible.
- **Surface unchanged.** 286 registry entries; 5 wizard pages / 14 checkboxes plus 2 form-factor options; 24 generated files plus `playbook.png`; 28 engine manifest pins.
- **Focused verification (2026-12-08, working tree).** Registry validator 286 tweaks / 0 errors / 0 warnings; `Test-NX09` 121 passed / 0 failed; `Test-NX16` 86 / 0; `Test-NXBuild` 49 / 0; generator dry run 24 files / 0 errors / 9 warnings; all 28 manifest SHA-256 pins matched. **Full gate: 18 PASS / 1 FAIL** — the only failure is the known non-admin `Test-NX06` (`Get-Disk`/`Get-PhysicalDisk` returned empty; Delivery Optimization cache access denied); `Test-NX08` 54/0. One transient `Test-NXBuild` child-process crash (`0xC0000005`) occurred and did not reproduce on rerun. **Not run:** a live AME Wizard load, apply/rollback on hardware, and a real restore-point/protection test.

## 2026-12-08 - Phase B-I (Unreleased)

Registry 282 → **286 entries**; wizard surface 5 pages / 14 checkboxes. No NEXTRIX modification has been applied to any machine.

- **Permission split (audit P0-1).** `NX13-005` now writes location only; camera (`NX13-015`), microphone (`NX13-016`), contacts (`NX13-017`) and calendar (`NX13-018`) are four separate opt-in options on a new page 5 ("Permissions", 78-char description). Each option maps to exactly one capability, is unchecked by default, and writes nothing when unticked. The generator fails if a permission option targets more than one id.
- **Laptop map reduced (audit P0-2).** The automatic laptop profile forces only USB selective suspend (`NX09-005`) and lid close (`NX09-010`). `NX06-012`, `NX07-002`, `NX07-012`, `NX07-015`, `NX08-006` and `NX09-004` are CLI-only and banned from every force-include/pre-check path (fail-closed).
- **Registry value corrections.** `NX06-012` storage D3 `PreventD3` → `AllowD3`; `NX07-012` roaming aggressiveness `Lowest` → `Medium`; `NX07-015` transmit power default `Highest` → `DriverDefault` (no-op: no adapter probe, no registry write, outcome `Skipped`, nothing journaled); `NX08-006` Bluetooth remote wake `Disabled` → `Enabled`; `NX09-004` PCIe ASPM DC `0` → `2` (off on AC, maximum savings on battery).
- **NX07/NX08 have no wizard option.** Their generated task files remain but are unreferenced by `main.yml`; every network and input tweak is CLI-only.
- **Generator guards.** `Invoke-NxBuild.ps1` fails closed on: not exactly 14 checkboxes; not exactly 4 checkbox pages; more than 4 options per page; a checkbox placed on two pages; a permission option not mapping to exactly one capability; the laptop profile not matching `NX09-005`/`NX09-010`; any banned mutation in a force-include/pre-check path; plus the existing label/length/`TopLine` rules.
- **Tests.** New `tools/selftests/Test-NXBuild.ps1`; NX06, NX07, NX08, NX09 and NX13 suites updated for the new surface and values. No test result is recorded in this entry.

## 2026-12-08 - Compliance baseline (Unreleased)

Documentation and licensing only. No code, registry entry, generated playbook file or tooling was modified, and no build or test was run for this entry.

- **Repository licence resolved (PD-6):** MIT, `Copyright (c) 2026 NEXTRIX contributors`. NEXTRIX is free and non-commercial.
- **`THIRD-PARTY-NOTICES.md` created:** MIT notices for the AME components NEXTRIX references (`trusted-uninstaller-cli`, `appfetch`, `jumper`) plus WinUtil and Sophia Script, and a reference-only table for AtlasOS, SynToolkit, UltraOS, SapphireOS, XOS, ReviOS, SynergyOS, Vain, FSOS-X and Hone. States that no GPL/CC code was copied and no third-party binary is bundled.
- **`README.md` gains a "Licensing & platform" section:** MIT, not affiliated with or endorsed by Ameliorated, unverified unless accepted, runtime EULA unpublished and accepted by the user, `.apbx` fixed-password convention, AME unsigned beta with the official security-exceptions link, NEXTRIX authors no AV exclusions, NEXTRIX-only support, tested AME version recorded per release (0.8.4 last-known-good), and source + `SHA256SUMS` published per release.
- **`docs/LICENSING_REVIEW.md`:** §1 corrected — only 3 of 9 public AME repositories are MIT; the six others carry no licence. §2 now says the platform's public claim is "most, not all", records the absent wizard-GUI repository and the 404 EULA/terms pages, and §5 resolves PD-6 as MIT. New §6 logs the dated 2026-12-08 live re-check with URLs.
- **`docs/PACKAGING.md`:** new §12 release gate (terms/404 checks, verification rules, security-exceptions page, licence inventory, latest official beta + SHA-256, no-AME-binary scan, AME load test, proceed/pause/fallback decision, ProductCode timing, artifact publication, support boundary). The pinned 0.8.4 wording becomes "latest tested beta; 0.8.4 last-known-good, fall back if the gate fails".
- **`docs/KNOWN_ISSUES.md`:** items 19–23 added — unpublished EULA/ToS, unverified platform status and the absent GUI repository, latest-beta regression risk, `Test-NX06` requiring elevation (non-admin gives a false red), and the absence of CI before Phase A.

## 2026-12-06 - Clearer page copy, no clipped lines (v0.10.2)

- **Page descriptions rewritten to state the effect, not a heading.** Form factor: `Desktop gets Ultimate Performance; Laptop gets battery and thermal tweaks.` (74). Privacy: `Limits what Windows collects, personalizes and shares with Microsoft.` (69). Experience: `Turns off promoted app suggestions and reduces visual effects.` (62). Background: `Limits background apps, services, update sharing and storage cleanup.` (69).
- **Removed the form-factor `TopLine`.** In the wizard pane it was clipped ("Desktop: Ultimate Performance. Laptop: battery, lid,..."), so the specific Desktop/Laptop effects now live in the wrapping description instead.
- **No `TopLine` or `BottomLine` remains in any `FeaturePage`.** The three checkbox pages already dropped theirs in v0.10.1 to satisfy AME's 3-option limit; the radio page has 2 options but its line was removed for layout.
- Layout is unchanged: 4 pages, 10 checkboxes (4/2/4), all unchecked, `IsRequired="false"`. No registry or engine change.
- Verification: registry validator passes; 18/18 self-test suites pass; generation is deterministic; the generated `playbook.conf` has 0 `TopLine` nodes; package and APBX SHA256 verified.

## 2026-12-06 - AME runtime fix: remove CheckboxPage TopLine headings (v0.10.1)

- **AME runtime constraint discovered during load.** AME rejects a `CheckboxPage` carrying `TopLine` or `BottomLine` when it has more than **3** options. v0.10.0 emitted `TopLine` on the 4-option Privacy and Background pages, so the playbook failed to load.
- **Fix:** removed `TopLine` from all three checkbox pages. The approved 4/2/4 layout, four-page budget, 10 checkboxes, all-unchecked defaults and `IsRequired="false"` are unchanged. The `01`/`02`/`03` names remain documentation labels only; the RadioPage retains its `TopLine` (2 options, within the AME limit).
- **v0.10.0 is superseded by v0.10.1.** Regenerated and repackaged as `build/package/NEXTRIX-v0.10.1`; the owner publishes the v0.10.1 APBX (documented 7-Zip step in `docs/PACKAGING.md`) over the broken v0.10.0 asset.

- Verification: registry validator passes; generation is byte-identical across runs; the generated `playbook.conf` has no CheckboxPage `TopLine`/`BottomLine`; 4 pages / 10 checkboxes / 39 option-gated actions cross-checked against the AME page rules; staged package SHA256SUMS verified.

## 2026-12-06 - Approved selection surface: 4 pages / 10 checkboxes (v0.10.0)

- **Scope reconciled against WinUtil 26.11.13.** The 40 `WPFTweaks*` entries were reduced to the approved 35-entry working set and classified once each: 11 implemented and applicable, 3 defined but not applicable, 8 missing registry implementation, 13 rejected or policy-excluded. Removed from the boundary: RemoveEdge, BlockAdobeNet, DiskCleanup, DisableNotifications, DisableExplorerAutoDiscovery. Full matrix: `docs/WINUTIL_SCOPE_PROPOSAL.md`.
- **Wizard surface rebuilt to the approved layout.** Page 1 Desktop/Laptop; Page 2 `01 - Privacy & Data` (Activity history, Telemetry & diagnostics, Advertising & tailored content, Location & app permissions); Page 3 `02 - Windows Experience` (Suggested apps & tips, Visual effects); Page 4 `03 - Background & Maintenance` (Background apps, Windows services, Delivery Optimization, Storage Sense policy). Four pages, ten checkboxes (4/2/4), every label at most 30 characters and every page description inside the AME 50-85 character limit. The three checkbox pages initially carried their `01`/`02`/`03` headings in `TopLine`; v0.10.1 removes them because AME rejects a `CheckboxPage` with `TopLine`/`BottomLine` and more than 3 options.
- **Explicit id allowlists replace category defaults.** Each checkbox maps to named NEXTRIX ids only; a future registry entry cannot silently join a checkbox. Activity, Telemetry and Advertising targets are disjoint; `DiagTrack` is in no checkbox; Services owns WSearch, SysMain and Maps; Search indexing stays CLI-only. IPv6, IPv4 preference and Teredo remain CLI-only and mutually exclusive.
- **All checkboxes default unchecked**, and checkbox pages emit `IsRequired="false"` so the Minimal (select nothing) path is runnable. The previous `q-health` default is removed.
- **Presets are documented, not interactive:** Minimal (form factor only; no checkboxes), Balanced (5 options), Privacy-focused (7 options).
- **Fail-closed generator validation** now refuses a build unless there are exactly 10 checkboxes on 3 checkbox pages, at most 4 options per page, valid label/description lengths, every mapped id exists and is emit-able, no id belongs to two checkboxes, and no form-factor target is also a checkbox member.
- Verification: registry validator passes; full bounded self-test suite passes; two consecutive generations are byte-identical (25 files, 0 differing hashes); 39 option-gated actions from 19 mapped tweaks; package staging and SHA256SUMS verified; no NEXTRIX modification applied to any machine.

## 2026-11-24 - QoL choice surface (v0.9.4)

- **The wizard no longer shows technical tweak names.** The 12 checkboxes are quality-of-life choices: cleaner Start/notifications; files, Explorer and storage; animations/transparency; healthy Windows/reports; less tracking/ads; fewer background apps; remove apps; network/DNS; Game Mode/recording; graphics smoothness; mouse/keyboard feel; performance/battery.
- **Visual QoL is split three ways** (NX15 re-gated): animations/transparency, Explorer/file extensions, and Start/taskbar/notifications/lock screen. These person-to-person preferences no longer sit inside one opaque visual bundle.
- **4 pages total** (Desktop/Laptop + 3 QoL pages); descriptions 67/69/64 chars, labels <= 36 chars, 231 journaled actions preserved.
- Underlying per-tweak journaling is unchanged; presetExcluded/advanced entries stay CLI-only.
- **No NEXTRIX modification applied to any machine.**

## 2026-11-24 - Form factor page + page copy rewrite (v0.9.3)

- **First page is now Desktop or Laptop** (`RadioPage`, default Desktop). The radio guarantees exactly one form factor: Laptop re-gates 12 hardware-specific tweaks (hybrid graphics, Modern Standby storage D3, adapter/Wi-Fi/Bluetooth power, PCIe ASPM, USB selective suspend, lid close, battery reports, AC/DC thermal); Desktop gates Ultimate Performance provisioning. Selecting a form factor applies its hardware-specific tweaks independently of the bundle pages.
- **Page text rewritten inside the AME 50-85 char limit and now names the tweaks**: Gaming 66, Everyday 71, Privacy 73, form factor 67 chars; every option label <= 40 chars.
- **Quieter progress:** per-category status lines were removed from `main.yml` and every category task file. The progress stream now shows the pre-flight, the selected actions and completion - it no longer announces "applying selected tweaks" for categories the user did not select.
- **Info page shortened** to a ~50-word summary; it no longer narrates the pre-flight/apply process.
- **4 wizard pages total** (form factor + 3 use-case pages); the hard 4-page budget and 4-options/page limits are still enforced by the generator.
- Underlying per-tweak journaling is unchanged; presetExcluded entries stay CLI-only.
- **No NEXTRIX modification applied to any machine.**

## 2026-11-24 - Use-case selection, 3 pages, no undo page (v0.9.2)

- **The Undo page is gone from the installer.** Rollback was never an install-time choice; it is a post-install CLI action (`Invoke-NxRollback` from the bundled NxCore). The playbook no longer emits a rollback page or `Tasks/rollback.yml`.
- **Selection rebuilt around use cases: 3 pages / 12 checkboxes.** Page 1 Gaming: Game Mode & Game Bar, GPU & display tuning, CPU/power/memory, Input & USB. Page 2 Everyday: Windows cleanup, Storage & filesystem, Network & DNS, Maintenance & recovery (pre-selected). Page 3 Privacy & reporting: Privacy & telemetry, Startup & background apps, Optional app removal (plans), Security & hardware reports.
- **Hard 4-page budget** (3 selection pages + the playbook info screen), max 4 options/page, Description 50-85 chars, labels <= 40 chars. The generator fails the build on any violation.
- Underlying tweaks are unchanged: every action is still journaled per tweak by NxCore; only the selection surface is bundled. presetExcluded (advanced/troubleshooting) entries remain CLI-only with explicit consent.
- **No NEXTRIX modification applied to any machine.**

## 2026-11-24 - Upgrade support (v0.9.1)

- **AME upgrades are now allowed:** `playbook.conf` declares `UpgradableFrom: any`, so installing v0.9.1 over an older NEXTRIX playbook no longer shows "NEXTRIX does not allow upgrades".
- **Existing journals are reused, never reinitialized**, on upgrade/re-run: `Invoke-NxPreFlight` treats a present NEXTRIX journal as Complete with `journalReused=true`; the stock originals from the first session stay authoritative for rollback (stacking detection preserved).
- **Idempotent registry writes:** `Invoke-NxRegistryTweak` now detects an already-at-target state, journals a `skip` (AlreadyAtState) and writes nothing - upgrades cannot overwrite first-session originals.
- Tests updated: NX16 63/63 (second-run reuse + gate-open assertions), journal 11/11, registry 282 clean.
- **No NEXTRIX modification applied to any machine.**

## 2026-11-24 - Bundle selection UI (v0.9.0)

- **Wizard selection reduced to 2 pages of bundles + the Undo page** (3 pages, 12 options total): Windows cleanup, Gaming & performance, Privacy & app cleanup, Maintenance (pre-selected), plus optional Network & DNS, Input & USB, GPU guidance (read-only), Storage & memory maintenance.
- **Bundle options apply their journaled tweak groups.** The underlying tweaks keep identical per-tweak journaling and rollback; only the selection surface is bundled. presetExcluded (advanced/troubleshooting) entries remain CLI-only with explicit consent.
- **Less detail during install:** per-tweak `!status` lines were removed from the progress stream (one category-level line remains); the playbook intro and Details were trimmed to essentials (no category dump).
- AME limits still enforced by the generator (Description 50-85 chars, labels <= 40 chars, <= 4 options/page, <= 8 pages) - build fails on violation.
- **No NEXTRIX modification applied to any machine.**

## 2026-11-23 - Wizard UX redesign (v0.8.0)

- **Selection UI rebuilt to match the platform, not the registry:** the AME wizard now exposes **7 pages / 23 curated groups** instead of 76 per-tweak pages. Research basis: AME docs (CheckboxPage Description 50-85 chars, short option text, max 4 options/page) and the established playbooks (ReviOS/XOS/Sapphire/UltraOS: 4-8 pages, 16-25 options; documented in the release notes of this version).
- **AME UI rules enforced by the generator** (fails the build on violation): Description 50-85 characters; option Text <= 40 chars; <= 4 options per page; <= 8 pages. The previous per-tweak labels (tweak ID + full name, way over the limit) caused the text overflow in the wizard UI.
- **Groups map to tweak sets** (e.g. `g-suggestions` = tips/promos; `g-vendor` = read-only GPU guidance; `g-cpu` = processor + scheduling reports); per-action YAML gating now uses the group option, so selecting a group applies its journaled members.
- **presetExcluded entries are no longer wizard options** (advanced/troubleshooting/pending functions): they remain individually selectable through the NXCore CLI with explicit consent (TWEAK_CLASSIFICATION Section 5). NX17 is tooling-only; NX18 session controls are runtime/CLI by design.
- Defaults: Maintenance & recovery plus Hardware & driver reports checked; all other groups unchecked.
- Validation: generator throws on any Description/label/page violation; structural check: 7 pages, 27 options (23 groups + 4 rollback scopes), every YAML option name resolves to a page.
- **No NEXTRIX modification applied to any machine.**

## 2026-11-23 - Phase 6 Documentation & Handover (v0.7.0-rc)

- **Docs delivered:** `MANUAL_TESTING_GUIDE.md` (282 per-tweak sheets, generation-verified: 0 missing/duplicate IDs, 33 code blocks parsed), `HARDWARE_COMPATIBILITY.md` + `WINDOWS_COMPATIBILITY.md` (registry/engine-traced matrices), `DEPENDENCY_MATRIX.md` + `CONFLICT_MATRIX.md` (generated: 109 edges, 12 symmetric pairs, 5 groups, cycle PASS), `PACKAGING.md`, `OWNER_HANDOVER.md`.
- **Resolver hardening from the compatibility audit:** `excludedHardware` evaluated; `builds.excluded` honoured; edition gate (Home/Pro/Enterprise/Education mapping, unknown-edition = warning) and x64 architecture gate added and live-verified; null-element hardening for synthetic inputs.
- **Two engine defects found by the testing-guide audit and fixed:** `NxVerify` null `ExpectedValue` binding (rollback of never-existed values could throw) and journal re-arm after a verified restore now archives the old entries file instead of losing audit history (`Initialize-NxJournal` semantics updated).
- **Data/schema completeness:** `rollback.reversible` added to the 18 NX07 entries and required by the validator; NX18-006 declares its NX19-002 dependency; README/classification/catalogue counts synced (282 entries; 242 SyntaxValidated / 40 Defined).
- **Packaging verified:** staging 56 files, 28/28 manifest hashes matched (NX18 pinned), 55 `SHA256SUMS`; bootstrap loader proven in a clean PowerShell 5.1 process; owner 7-Zip step documented.
- **Gate 5:** 18/18 suites, **1,293 assertions, 0 failures**; validator 0/0 (282 tweaks / 20 files). Final release candidate **v0.7.0-rc**. **Phases 0-6 complete; owner hardware validation remains owner-only.**
- **No NEXTRIX modification applied to any machine.**

## 2026-11-23 - Phase 5 NX18 Game Session Manager (v0.6.0)

- **NX18 subsystem delivered** (`src/nxsession/NX18.ps1`, 12 registry entries): game/launcher detection (read-only, never launches), user-authored profile store, plan-first start with `-Approved`, journaled apply, 2 s monitor with heartbeat, **verified-step restore** (failed steps are never restored - FSOS-X R11 lesson), cooldown against rapid re-sessions, manual stop, integrity-gated crash recovery (`Invoke-NxSessionRecovery`) with journal-root restriction (session records treated as untrusted data), and the hard-coded **protected-process guard** across anti-cheat/security/recording/audio/peripherals/launchers with no override parameter.
- **11 Implemented / 1 Defined**: NX18-007 service suspension is plan-only by design (no journaled service-state engine exists yet); it classifies never-touch services and touches none.
- **Playbook actions for NX18 are read-only capability probes** - the playbook never starts a session. Runtime packaging of `src/nxsession/NX18.ps1` belongs to the Phase 6 packaging step (KNOWN_ISSUES 16).
- **Gate 4:** 18/18 suites, **1,293 assertions, 0 failures**; validator 0/0 (282 tweaks / 20 files); parser clean; playbook v0.6.0 (25 files, 0 errors); 11 NX18 entries promoted to SyntaxValidated; four suite status assertions updated to accept the CI tier.
- **No NEXTRIX modification applied to any machine.**

## 2026-11-23 - Phase 4 Wave 3 (v0.5.0)

- **NX08 Input & Peripherals** (8) - incl. researched **NX08-008 DataQueueSize** (mouclass/kbdclass queue depth; default 100; community floor 16 enforced in code; placebo contradiction and click-loss-at-1 recorded; no performance claim). 53 assertions.
- **NX10 Thermal Management** (8) - read-only monitoring with hard uncertainty discipline (disagreeing temperature sources reported as Uncertain-SourceDisagreement, never averaged). 130 assertions.
- **NX12 Windows Debloating** (14) - three-layer protected-dependency guard enforced inside the removal engines; journaled identity/scope before removal; honest Success-Irreversible labels; playbook actions are plan-first (removal write functions await explicit-selection wiring - KNOWN_ISSUES 13). 57 assertions.
- **NX14 Security Configuration** (15) - read-only reports plus mutation surfaces that can never lower a protection; banned-target code guard mirrors the schema and is stricter; ExplicitConsent gates. 152 assertions.
- **NX17 Advanced Windows Configuration** (14) - 2 Implemented / 12 read-only Defined by design (BCD writes, device MSI/affinity, Driver Verifier, timer/HPET forcing deliberately withheld). 41 assertions.
- **NX19 CPU Topology & Scheduling** (11) - open P/Invoke engine: GetLogicalProcessorInformationEx tiers, dies/CCD, X3D via >2x per-die L3 asymmetry, LP-to-CPU-Set-ID map; synthetic coverage for Intel hybrid/two- and three-tier, AMD dual-CCD/X3D/boundary cases, bit 63, multi-group; no hardcoded indexes (audited). 149 assertions.
- **NX20 Hardware & Driver Management** (11) - read-only inventory reusing NxHardware; found and drove the fix of an NX16 null-date truncation (driver inventory 26 to 164 rows).
- **Engine** - Import-NxCore function removed (function scoping defect; dot-source src/nxcore/Import-NxCore.ps1); bounded test runner tools/Test-NxAll.ps1 (per-suite timeouts, Windows PowerShell 5.1) after a PS7 DISM enumeration hang was diagnosed.
- **Validations:** 1,216 assertions across 17 suites, 0 failures; validator 0/0 (270 tweaks / 19 files); parser 46 files clean; playbook 24 files, 0 errors, 71 journaled writes, 0 raw; status promotion 231 entries to SyntaxValidated.
- **No NEXTRIX modification applied to any machine.**

## 2026-11-23 - Phase 4 Wave 2 (v0.4.0)

- **Seven categories delivered:** NX03 CPU (13), NX05 Memory (11), NX06 Storage (13), NX07 Network (22), NX11 Services (19), NX13 Privacy (14), NX15 Visual (14) - 106 new tweaks, all validator-clean at the gate.
- **Highlights:** processor power settings with AC/DC journaled separately; pagefile exact-state capture as the restore anchor; DNS with mandatory proof-and-rollback; never-touch service enforcement (Print Spooler report-only); edition-aware telemetry floor with placebo guard (Home/Pro value kept but reported honestly); UCPD policy fallbacks for taskbar values.
- **Engine:** function dispatcher wired into Invoke-NxApply; steps-list fix; rollback category delegation (Invoke-Nx09Rollback); journal integrity fix (integer timestamps, v1.1); validator 5.1 PSScriptRoot fix; NX02-005 migrated to the shared DirectX composer (key-path correction).
- **Validations:** 561 assertions across 10 suites; validator 0/0 (189 tweaks / 12 files); parser 31 files; playbook 17 files, 0 errors, 71 journaled writes at that point.
- **No NEXTRIX modification applied to any machine.**

## 2026-11-23 - Phase 4 Wave 1 (v0.3.0)

- **NX01 Windows Foundation** — 16 entries (15 Implemented, 1 honest Defined); Microsoft documentation verified for policy evidence; CDM registry families E0 with provenance.
- **NX02 Gaming & Esports** — 12 entries (9 Implemented, 3 composition Defines); Streamer-profile exclusions verified programmatically; no global FSO/IFEO patterns.
- **NX04 GPU & Graphics** — 23 entries (5 Implemented, 18 honesty-driven Defined): vendor driver-profile settings are guided-only because no documented OS write path exists; vendor gating demonstrated live (Intel gate refused on an AMD+NVIDIA host).
- **NX09 Power Management** — 15/15 Implemented; AC/DC journaled separately; powercfg parser fails closed; never-delete-active/stock-plan enforced and self-tested (62 assertions).
- **NX16 Maintenance & Recovery** — all 17 entries Implemented; 63-assertion self-test (throttle-keep logic, identifier scrubber, secret-leak checks, capture gate).
- **AME playbook generator** (`tools/Invoke-NxBuild.ps1`) — registry → playbook source, deterministic; 82 options, preflight-first ordering, presetExcluded mechanically unchecked, rollback surface emitted, NxCore manifest SHA256-pinned.
- **Engine hardening** — function dispatcher with signature-aware context, `JournalPath` mapping, `$steps` summary fix, rollback category delegation (`Invoke-Nx09Rollback`), rollback filter fix, **journaled registry writer `Invoke-NxRegistryTweak`** so no configuration change can bypass the journal; validator 5.1 `$PSScriptRoot` fix; NX02-005 migrated to the shared DirectX composer (key-path correction).
- **Journal integrity fix (found via flake investigation):** entry timestamps are now integers (`tsUtcUnixMs`, journal v1.1) because JSON date-like strings are auto-converted by `ConvertFrom-Json` and re-serialize lossily (~1 in 10 writes produced a phantom integrity mismatch that would have blocked rollback). Verified with a 40-iteration regression loop and 3× self-test runs. Read path also retries a fresh, permissively-shared read once so transient I/O can never be misreported as tampering.
- **Validations:** registry validator 0 errors / 0 warnings (83 tweaks); parser 17 files clean; self-tests 63/63 (NX16), 62/62 (NX09), 11/11 (journal). No NEXTRIX modification applied to any machine.

## 2026-11-23 — Phase 3 Foundation (v0.2.0)

- **Rollback engine implemented and self-tested:** state journal (`src/nxcore/NxJournal.ps1`) with capture-refusal (stacking detection), SHA-256 integrity chain, only-if-ours restore semantics, tamper detection — `tools/Test-NxJournal.ps1` **11/11 PASS**.
- **Detection layer:** `NxBuild.ps1` (edition/build/UBR/scope/Insider + registry/service capability probes with Failed/Uncertain sentinels) and `NxHardware.ps1` (CPU/GPU/RAM/storage/chassis, PCI-VID vendor gating, qwMemorySize VRAM fix, junk-SMBIOS sanitization — strictly read-only, uncertain values marked, never guessed).
- **Pipeline:** `NxCompat.ps1` (eligibility with graceful skip + reasons), `NxVerify.ps1` (configuration verification only), `NxRollback.ps1` (four scopes, reverse-order, divergence-reporting), `NxApply.ps1` (the 10-step protocol with Plan mode and an explicit approval gate).
- **Registry:** `registry/schema.json` (32-field tweak schema; banned targets; never-touch services; preset rules) + **first category populated: NX16 Maintenance & Recovery, 17 entries at full metadata depth** (5 Implemented, 12 Defined pending their category functions).
- **Validator:** `tools/Test-NxRegistry.ps1` — duplicate IDs/targets, dependency cycles, conflict symmetry, build ranges, banned targets, never-touch enforcement. **PASSED: 17 tweaks, 0 errors.**
- **Syntax validation:** 9/9 PowerShell files parse clean (5.1-compatible).
- **Design docs delivered:** `STATE_JOURNAL.md`, `ROLLBACK_DESIGN.md`, `SECURITY_POLICY.md`.
- **Not yet done (honest):** playbook generator (`tools/Invoke-NxBuild.ps1`), NX16's remaining engine functions, all other categories — queued next.
- **No NEXTRIX modification applied to any machine:** validation was static, syntax-level, and temp-folder self-tests only.

## 2026-11-23

- **Phase 0 complete:** repository discovery — empty greenfield repository confirmed; nothing to preserve (ADR-001).
- **Owner decisions recorded:** ADR-002 (primary engine: AME Wizard playbook), ADR-003 (Windows 11 only targets).
- **Phase 1 launched:** six research agents (r1–r6) covering all 14 primary reference projects plus the AME Wizard platform; notes to `research/sources/`.
- **Phase 2 proposals drafted (v0.1, none implemented):**
  - `README.md` — project identity, status, operating rules.
  - `PROJECT_ARCHITECTURE.md` — proposed architecture: registry → validation → playbook build → AME Wizard delivery; NXCore helpers; state journal; rollback scopes.
  - `TWEAK_CATALOGUE.md` — proposed inventory: 20 categories, ~270 candidate tweaks, initial risk/evidence classes, rejected & excluded lists.
  - `TWEAK_CLASSIFICATION.md` — risk classes, evidence ladder, verification-status ladder, promotion rules.
  - `PROFILE_MATRIX.md` — 9 composable user profiles, eligibility and conflict-resolution rules.
  - `DECISIONS.md` — ADR log with pending decisions.
  - `research/README.md` — Phase 1 methodology and synthesis plan.

No NEXTRIX modifications have been applied to any machine. No performance claims are made.

### Research progress (same day)

- **R3 complete** (`research/sources/r3-sapphire-vain.md`, 63 KB): source-level research on SapphireOS, SapphireOS-Playbook, Vain. Headline: both references disable the OS's own recovery substrate (System Restore/VSS/WinRE/event logs) — NEXTRIX inverts this by design; Vain's scheduling engine is closed-source with hardcoded game lists, so NX19's open topology derivation is confirmed as the only compliant route.
- **R1 complete** (`research/sources/r1-fsosx-xos.md`, 75.5 KB): FSOS-X (closed-source, claims-only), XOS Playbook (CC BY-NC-ND — reference only), XOS Toolkit (open Rust topology engine: P/E tiers, CCD/X3D via L3 asymmetry, LP→CPU-Set-ID mapping — approach validated, code not copyable).
- **Reconciliation log created** (`RESEARCH_RECONCILIATION.md`): ADOPT/ADAPT/REJECT registers, licensing constraints, catalogue change queue (2 candidate additions, rejected-list strengthening, evidence confirmations), consolidated-pass checklist.
- All six research streams complete (`research/sources/r1–r6`, all read in full by the coordinator); reconciliation log finalized (`RESEARCH_RECONCILIATION.md`).

### Phase 1 complete + consolidated pass (same day)

- **All streams returned and inspected:** R2 (AtlasOS, ReviOS), R4 (SynergyOS, SynToolkit, UltraOS), R5 (WinUtil, Sophia), R6 (Hone, AME Wizard platform) joined R1/R3. **Global verdict: zero independently verified performance evidence exists across all 14 references; no reference number may be cited as proof.**
- **ADR-006 recorded (owner decision):** AME Wizard engine **reaffirmed with eyes open** after re-escalation with R6's platform evidence (no standardized uninstall; unsigned beta + Defender-exclusion instructions; AV-evasion packaging rationale; discretionary verification). Binding compensations: journal-only rollback, `UseKernelDriver: false`, zero security-neutralization requirements, disclosed trust posture, pinned wizard version (v0.8.4), hash-pinned artifacts.
- **PD-3 resolved:** Windows 11 26H2 = build 26300 (four independent code sources); ADR-003 amended. PD-2 partially resolved (wizard EULA text remains unpublished). PD-6 added (repository license decision).
- **Six synthesis deliverables generated:** `PROJECT_RESEARCH.md`, `PLAYBOOK_COMPARISON.md`, `TWEAK_RESEARCH.md` (incl. 16-entry negative-results ledger + owner-testing methodology), `COMPATIBILITY_RESEARCH.md` (build matrix, capability patterns, incident catalog), `LICENSING_REVIEW.md` (all 16 license texts verified; reuse rules; platform terms), `KNOWN_ISSUES.md` (honest phase limitations + risk register).
- **Catalogue change queue applied (v0.2):** +`NX07-022` per-game QoS/DSCP (CONDITIONAL, E0); +`NX16-017` owner support-bundle export (CORE, E0); rejected list expanded from 10 to 17 research-confirmed items; all desk evidence assignments confirmed with **no E-level raises**. 272 candidates total; every entry still CANDIDATE.
- **Architecture reconciled (v0.2):** journal gains only-if-ours restore + capture-refusal semantics; validator gains never-touch service list + anti-pattern regression tests; §8 records confirmed platform facts + ADR-006 compensations; Phase 3 follow-up flagged (UltraOS AME format spec + dry-run harness read for tooling hardening).

No NEXTRIX modifications have been applied to any machine. No performance claims are made anywhere in the repository.

### Repository & distribution (2026-11-23)

- Official GitHub remote connected: `Goku-py/NEXTRIX` (private). Previous repository content (the GGOS project: branch history, 5 tags, releases) removed at owner instruction; **full mirror backup taken locally before deletion** (ADR-007).
- Release policy set (ADR-007): every version release = commits pushed + GitHub Release with short, easy-to-understand notes specific to that release; the detailed engineering log remains here.
- First release published: **v0.1.0 — Foundation** (this commit).
- Owner confirmed the old-content backup was not needed; the local mirror backup was deleted at owner instruction (ADR-007 execution note updated).
