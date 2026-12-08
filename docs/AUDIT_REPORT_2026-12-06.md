# NEXTRIX — Full Tweak Audit & Fix Report

**Date:** 2026-12-06  
**Scope:** all 282 registry entries across 20 categories, the shipped AME wizard surface, and the engine functions that apply them.  
**Method:** registry validator + static analysis of every `apply` action, function parameter and hard-coded value; cross-check of the generated YAML; review against the documented behaviour of each Windows setting.  
**No registry changes were made for this report** — it is a findings list.

**Status update 2026-12-08 (Phase D P2 hygiene, working tree):** the P2 no-op/deprecated labelling and the status/read-only corrections are implemented on top of Phase C and target **v0.11.0-beta**; this note is additive and the dated findings below stay as written.

- **P2 no-ops labelled and preset-excluded.** `NX01-007`, `NX02-001`, `NX03-002/003/008/009`, `NX05-009`, `NX06-002/003`, `NX08-002` and `NX14-003/004/008` now say "verification/default assertion; no performance claim" and are `presetExcluded: true`. None is presented as a performance tweak.
- **Deprecated entries labelled and preset-excluded.** `NX05-002/007/008/010` and `NX06-008/009` say "NOT RECOMMENDED — …" and stay preset-excluded. IDs are retained so references do not break until v0.12.0.
- **Status/read-only corrections.** `NX17-004` is `Implemented` (matches the code); `NX17-004`, `NX04-005` and `NX20-001..011` are `reversible:false` with "Read-only; no state change". `NX08-002` is E0 and `NX08-004` is E1; `NX13-005` records the Home-edition caveat; the `Get-NxGameFsoState` prose is corrected. `playbook/Executables/nxcore-manifest.json` is refreshed and the generated playbook files are byte-identical.
- **Evidence (2026-12-08, Phase D P2):** validator 286/0/0; generator dry run 0 errors / 8 warnings; a temp-directory generation matched all 25 committed playbook files byte-for-byte; `Export-NxMatrices.ps1` re-emitted 286 entries / 110 edges / 116 rows / 4 layers / 12 conflict pairs / 5 groups / 0 asymmetric / 0 warnings. **Not run after the P2 edits:** the full bounded suite, live AME load, hardware apply/rollback, real restore-point proof, and GitHub Actions.

**Status update 2026-12-08 (Phase C hardening + CI, working tree):** additive to the Phase C block below; the dated findings stay as written.

- **Security hardening landed.** `Assert-NxHkcuHiveMatch` now fails closed when the interactive owner cannot be determined, refuses an explicit `HKU\<other-sid>` path, and refuses HKCU writes in headless/session-0 contexts by design; it runs before journaling, so a refusal leaves no stranded `InProgress`. NX09 refuses reparse-point components and verifies/restores only the AC/DC planes it touched. NX06 treats a localized `S0` result as uncertainty and lets a busy `BITS` service block cleanup through the idle gate. Residual: `NX09-013`'s explicit `.pow` export still creates its caller-supplied parent without the reparse helper (`KNOWN_ISSUES.md` 30).
- **CI gate added.** `.github/workflows/verify.yml` runs the validator, two-run deterministic generation, committed-playbook freshness at the committed `playbook.conf` version, all **28 manifest pins**, and the bounded suite. Local negative checks passed (stale playbook and bad pin both fail); GitHub Actions has not run.
- **Matrix regenerated after the curated-token fix.** 20 files / 286 entries, 110 edges, 116 rows, 4 layers, 12 conflict pairs, 5 groups; 242 engine-action entries, 199 distinct, 3 missing. The NX11-009/NX05-004 row now says SysMain defaults to Manual with "apply NX05-004 first / keep SysMain Automatic".
- **Evidence:** validator 286/0/0; generator 24 files / 0 errors / **8 warnings**; full gate **22 bounded runs, 21 PASS + 1 known non-admin `Test-NX06`** (Delivery Optimization cache access); focused NXBuild 60/0, NX09 129/0, NX11 76/0, NX04 17/0, NX01 17/0, NX02 13/0, NX19 151/0. No live AME load, hardware apply/rollback or restore-point proof.

**Status update 2026-12-08 (Phase C, working tree):** the P1 value corrections and claim corrections below are implemented on top of B-II and target **v0.11.0-beta**. This note is additive; the dated findings stay as written.

- **P1 values now shipped.** `NX03-001` AC 100 → 10; `NX05-004` compression enabled; `NX08-008` queue 100; `NX11-009` SysMain Manual; `NX11-008` WSearch Automatic; `NX15-006` `SeparateProcess` 0; `NX09-006` AC 600 s; `NX09-007` AC 1800 s; `NX17-011` default driver delivery. `NX01-013` is example-only and preset-excluded.
- **Claims corrected.** `NX02-003` drops to E0: the `AllowGameDVR` CSP is a Windows 10-era policy and the entry no longer claims a machine-wide Windows 11 block (per-user values only; policy leg legacy/best-effort). `NX01-009` is report-only (`modificationType: none`, zero apply actions). `NX01-004` is E1; `NX03-006` and `NX04-003` are E0.
- **P1 relabels instead of deletions.** `NX05-002/007/008/010`, `NX06-008/009` are "NOT RECOMMENDED"; `NX07-003/004/006/007/010/011/016/018` are "latency/throughput experiment", "resolver choice" or "troubleshooting", not optimizations; `NX13-011/012`, `NX15-011` carry opt-in warnings. Entries were not removed, so IDs and references stay stable until v0.12.0.
- **Supporting changes.** Every selectable entry is emitted — wizard-mapped entries option-gated, CLI-only entries as non-executing comment blocks; `serviceTargets` is validated (concrete names, no duplicates, never-touch enforced); unresolved placeholders fail generation; `NX04-008` runs ungated for both form factors; HKCU writes are refused when the elevated user is not the interactive session owner. See `CHANGELOG.md` v0.11.0-beta.
- **Still open from this audit:** P2 no-op labelling is implemented in the Phase D working tree (see the Phase D block above); `NX03-005`, `NX03-007` and the `NX01-008` option-text warning are still unchanged; structural gaps 1, 2, 4, 5, 6 and 7 (no gaming page, no GPU page, no debloat action, NX19 plan-only, 40 `Defined` entries, three composition functions) are unstarted; `captureTargets`/scheduled-task targets are still unrepresentable; the non-admin `Test-NX06` false red and the unrun GitHub Actions job remain.
- **Evidence (2026-12-08, Phase C):** validator `286 tweak(s)` / 0 errors / 0 warnings; generator dry run at `-Version 0.11.0` produced 24 files with 0 errors and **8 warnings**, no files written; full gate **22 bounded runs, 21 PASS + 1 known non-admin `Test-NX06`**. No live AME load, hardware apply/rollback or real restore-point test was run, and GitHub Actions has not run.

**Status update 2026-12-08 (Phase B-I):** P0-1 and P0-2 are implemented and awaiting release. This note covers those two only; the dated findings below are unchanged.

- **P0-1 — permission split.** `q-location` now targets location only (`NX13-005`); camera, microphone, contacts and calendar are four separate opt-in checkboxes (`NX13-015`…`NX13-018`) on a fifth wizard page. Every permission option must target exactly one capability or generation fails, and an unticked option writes nothing.
- **P0-2 — laptop map and values.** The automatic laptop map is reduced to USB selective suspend (`NX09-005`) and lid close (`NX09-010`). The six flagged mutations (`NX06-012`, `NX07-002`, `NX07-012`, `NX07-015`, `NX08-006`, `NX09-004`) are out of the force-include path and CLI-only, with the transmit-power default now `DriverDefault` (a documented no-op that writes nothing). NX07 and NX08 now have no wizard task reference.
- **Surface:** 5 wizard pages / 14 checkboxes plus the 2 form-factor radio options, generated by a fail-closed guard (exactly 14 checkboxes on 4 checkbox pages, one capability per permission option, banned mutations absent from every pre-check path).

**Status update 2026-12-08 (Phase B-II, working tree):** P0-3 and P0-4 are implemented on top of the committed B-I surface and await release as **v0.10.3-beta**. With this, all four P0s are addressed in code; none has live AME or hardware evidence.

- **P0-3 — activation.** `NX09-002` now creates **and activates** the NEXTRIX Ultimate Performance plan (`/setactive` → re-read → verify), falls back to stock High Performance when activation cannot be verified, reports `Applied`/`Partial`/`Failed`, and activates an already-provisioned inactive plan on rerun. Rollback restores the journaled prior-active scheme, treats a verified High Performance fallback as ours, never deletes stock schemes or the active plan, and keeps a plan that existed before the session (`deleteOnRollback=false`). The wizard radio text is exactly `Desktop: activates Ultimate Performance. Laptop: USB power, lid-close.` (70).
- **P0-4 — pre-flight gate (identified after this audit).** The pre-flight now fails an all-empty target declaration **before** any protection/checkpoint mutation, enables System Restore protection first (policy removals journaled; enablement has no automated reverse path), creates the restore point only after protection succeeds, and throws when `allComplete=false` so `errorAction: Halt` is effective. Declared targets: 13 registry paths + 3 services, 0 tasks; 18 wizard-included function actions are opaque and journal at apply time.
- **Still open at B-II time (superseded by the Phase C and Phase D status blocks above):** the P1/P2 findings below (P1 implemented in Phase C; P2 implemented in Phase D), `captureTargets`/scheduled-task target representation (still open), no live AME load for 0.10.3-beta, no hardware apply/rollback, no recorded CI run, and the non-admin `Test-NX06` false-red (`KNOWN_ISSUES.md` 22, 23, 26, 27).
- **Evidence (2026-12-08):** validator 286/0/0; `Test-NX09` 121/0; `Test-NX16` 86/0; `Test-NXBuild` 49/0; generator 24 files/0 errors/9 warnings; manifest 28/28 hashes; full gate **18 PASS / 1 FAIL** (only the known non-admin `Test-NX06`: empty `Get-Disk`/`Get-PhysicalDisk`, Delivery Optimization cache access denied; `Test-NX08` 54/0). One transient `Test-NXBuild` child-process crash (`0xC0000005`) did not reproduce. A live AME load and hardware apply/rollback were not run.

---

## 0. Verdict first

- The registry **passes validation**: 282 entries, 0 errors, 0 warnings. Generation is deterministic, the package verifies, and the 18 self-test suites pass.
- But **“validated” here means schema/metadata validation only**: 242 entries are `SyntaxValidated`, 40 are `Defined` (report/plan only), and **zero** are `OwnerFunctionallyValidated`. Evidence is 84 × E0 and 198 × E1; there is no E2+ runtime evidence.
- The shipped wizard surface at audit time was **32 tweak IDs / 39 actions**: 19 tweak IDs behind 10 checkboxes plus 13 form-factor IDs. Four of the 32 were read-only reports. **Current surface (Phase B-I): 5 pages / 14 checkboxes plus 2 form-factor options** over 286 entries.
- It is **safe by omission, not yet all-in-one**: there is no gaming page, no GPU page and no startup/debloat removal, and 40 entries are plan-only. (NX09-002 now activates the power plan; P0-3 fixed in B-II.)
- There are **3 release-blocking issues** at audit time (one breaks camera/microphone for anyone who ticks “Location”; six laptop tweaks are auto-applied and make battery/connectivity worse; the Desktop “Ultimate Performance” plan was created but never activated). All three are addressed: P0-1/P0-2 in Phase B-I, P0-3 in B-II.
- **Mid-high FPS is not achievable through these registry tweaks.** Safe tweaks are worth roughly 0–5%; the big FPS levers are GPU/game settings, drivers, thermals and (with a security trade-off) VBS/HVCI. See section 6.

---

## 1. What the playbook actually applies

### 1.1 The audit-time ten checkboxes (all unchecked by default)

| Checkbox | Bound tweak IDs | What is actually written/applied |
|---|---|---|
| Activity history | NX13-002, NX13-006 | Three activity-feed policies = 0; `NoInstrumentation` = 1 |
| Telemetry & diagnostics | NX13-004, NX13-008, NX13-009 | Edition-aware `AllowTelemetry` floor + dump/log limits; feedback prompts off; inking/typing collection restricted |
| Advertising & tailored content | NX13-001, NX13-003, NX13-007 | Ad ID off; tailored experiences off; Spotlight-on-settings off; language opt-out |
| Location & app permissions | **NX13-005** | **Force-denies location, camera, microphone, contacts and calendar for all users** (see P0-1) |
| Suggested apps & tips | NX01-003 | `DisableWindowsConsumerFeatures` = 1 |
| Visual effects | NX15-001, NX15-002, NX15-003 | Animations policy off; transparency off; `MenuShowDelay` = 0 |
| Background apps | NX01-008 | Per-user `GlobalUserDisabled` = 1 (all UWP background execution off) |
| Windows services | NX11-008, NX11-009, NX11-016 | WSearch = Manual; **SysMain = Disabled**; MapsBroker = Manual |
| Delivery Optimization | NX01-011 | `DODownloadMode` = 0 (HTTP only, no LAN peering) |
| Storage Sense policy | NX06-004 | `AllowStorageSenseGlobal` = 1 (cadence left alone) |

### 1.2 The form-factor page (applied automatically)

| Choice | Bound tweak IDs | What is applied |
|---|---|---|
| Desktop | NX09-002 | Creates **and activates** “NEXTRIX Ultimate Performance”; stock High Performance fallback (P0-3 fixed in B-II) |
| Laptop | NX04-008, NX06-012, NX07-002, NX07-012, NX07-015, NX08-006, NX09-004, NX09-005, NX09-010, NX09-011, NX09-015, NX10-007 | Six questionable power/network mutations plus two sensible ones and four reports (P0-2) |

---

## 2. P0 — fix before shipping to other people

### P0-1. `q-location` denies camera and microphone, not just location

- **Where:** bundle map [Invoke-NxBuild.ps1](tools/Invoke-NxBuild.ps1#L613) → [NX13.json](registry/NX13.json#L119); generated at [nx13.yml](playbook/Configuration/Tasks/nx13.yml#L109).
- **Current value:**
  `Set-NxAppPermissionDefaults -Permissions 'location','camera','microphone','contacts','calendar' -Mode 'Deny'`
- **Why it is critical:** the policy is machine-wide (`HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy`, force-deny = 2). Anyone who ticks “Location & app permissions” loses the Camera app, microphone in packaged communication apps (e.g. Teams Store app, WhatsApp), and calendar/contact access for **every user**. The checkbox label does not disclose this.
- **Fix:** apply **location only** for this checkbox (`-Permissions 'location'`), and expose camera/microphone/contacts/calendar as separate explicit-consent entries — or leave them to per-app permissions (NX11-002). Rename the checkbox to “Location access” if only location is bundled.
- **Add a regression check:** fail generation if `q-location` ever contains `camera` or `microphone`.

### P0-2. The automatic laptop pack hurts battery, Wi-Fi and wake behaviour

These are applied to **every laptop**, independent of the checkbox page. Six of the eight mutations are wrong for a battery device:

| ID | Current | Why it is a problem on a laptop | Recommended |
|---|---|---|---|
| NX06-012 | `PreventD3` | Keeps storage out of its deepest idle state in Modern Standby → more standby power/heat | `AllowD3` (or remove from the auto map) |
| NX07-002 | SelectiveSuspend, DeviceSleepOnDisconnect, D0PacketCoalescing, WakeOnPattern, WakeOnMagicPacket all `Disabled` | Disables every NIC power saving; higher idle power; breaks Wake-on-LAN; can keep a link powered while unplugged | Leave driver defaults; keep this CLI-only |
| NX07-012 | Roaming aggressiveness `Lowest` | Device clings to a weak AP instead of roaming → worse Wi-Fi in mesh/office/home | `Medium` (default) or remove |
| NX07-015 | Transmit power `Highest` | Maximum radio power/heat/battery drain; no throughput guarantee | Driver default / `Medium`, or AC-only |
| NX08-006 | `RemoteWake Disabled` | A Bluetooth keyboard/mouse can no longer wake the laptop | `Enabled` or remove |
| NX09-004 | PCIe ASPM `0 / 0` (off on AC **and** battery) | Disables PCIe link power saving on battery; higher idle power/heat | `0 / 2` (off on AC, maximum savings on battery) |
| NX09-005 | USB selective suspend `0 / 1` | Sensible (off on AC, on on battery) | Keep |
| NX09-010 | Lid close `0 / 1` | Sensible (do nothing on AC, sleep on battery) | Keep |

- **Where:** [Invoke-NxBuild.ps1](tools/Invoke-NxBuild.ps1#L642) form-factor map; generated in [nx06.yml](playbook/Configuration/Tasks/nx06.yml#L27), [nx07.yml](playbook/Configuration/Tasks/nx07.yml#L15), [nx08.yml](playbook/Configuration/Tasks/nx08.yml#L15), [nx09.yml](playbook/Configuration/Tasks/nx09.yml#L27).
- **Fix:** remove the six bad entries from the `$UiFormFactor` map. Keep them as CLI-only for the owner. If a laptop “performance on AC” mode is wanted, apply only on AC (per-plane values), not on battery.

### P0-3. Desktop “Ultimate Performance” never becomes active

- **Where:** [NX09.json](registry/NX09.json#L36), [NX09.ps1](src/nxcore/functions/NX09.ps1#L739), form-factor map [Invoke-NxBuild.ps1](tools/Invoke-NxBuild.ps1#L654).
- **Current behaviour:** `Add-NxUltimatePerformancePlan` duplicates the Ultimate Performance template into a NEXTRIX GUID and verifies that the plan exists — **it never calls `powercfg /setactive`**. Desktop users stay on Balanced; the wizard’s “Desktop: Ultimate Performance” TopLine is therefore false advertising.
- **Fix (preferred):** after successful provisioning, activate the created GUID, journal the prior active GUID, and restore it on rollback.
- **Fix (simpler):** map `ff-desktop` to NX09-001 (High Performance) instead, or relabel the TopLine to “provisions the Ultimate Performance plan (select it in Power Options)”.
- **Test:** `powercfg /getactivescheme` must show the NEXTRIX GUID after applying Desktop.

---

## 3. P1 — value fixes that hurt performance, safety or support

### 3.1 CPU / power

| ID | Current | Problem | Recommended |
|---|---|---|---|
| NX03-001 | Min processor state AC **100**, DC 5 | Pins the CPU at maximum non-turbo state on AC: more heat, fan noise and idle power, no meaningful FPS gain on modern CPUs | AC **10** (or 5 = default), DC 5 |
| NX03-005 | Core parking min **100** on AC | Disables parking entirely; more heat/power, only niche latency benefit | Leave OS default, or 25–50 |
| NX03-007 | `SystemResponsiveness` **10** | Mild change from stock (20) but often sold as a big win; can affect background audio | Keep 10 only as an explicit “MMCSS” option; do not count it as FPS |
| NX09-006 | Display timeout AC **0** (never) | Screen never turns off on AC: power waste, burn-in risk | AC 600 s |
| NX09-007 | Sleep timeout AC **0** (never) | Desktop never sleeps: power waste | AC 1800 s |
| NX09-002 | Created plan, did not activate (fixed in B-II) | See P0-3 | Activate + rollback prior plan (implemented) |

### 3.2 Memory / pagefile

| ID | Current | Problem | Recommended |
|---|---|---|---|
| NX05-007 | `LargeSystemCache` = **1** | Server/file-server cache bias; on a client it trades process working set for file cache; no gaming benefit | 0 / remove from catalogue |
| NX05-008 | `ClearPageFileAtShutdown` = **1** | Zeroes the pagefile on every clean shutdown: longer shutdown, no performance benefit; security benefit is limited on modern encrypted/SSD systems | 0 / remove |
| NX05-004 | Memory compression **disabled** (16 GB gate) | Compression reduces pagefile I/O under pressure; disabling can increase hard faults and stutter on 16 GB systems | Leave enabled; if disabling, require 32 GB+ |
| NX05-002 | Custom pagefile **1024 / 8192 MB** | 8 GB max can be too small for heavy commit (browsers, VMs, creative apps) on 16–32 GB machines | System-managed (NX05-001) or initial ≈ RAM/2, max ≈ 2× RAM |
| NX05-010 | `PoolUsageMaximum` **60** | XP-era paged-pool limiter; can cause allocation failures under load | Remove (troubleshooting-only at most) |

### 3.3 Storage / network

| ID | Current | Problem | Recommended |
|---|---|---|---|
| NX08-008 | Input queue **16** (default 100) | Reduces the driver input queue 6×; under load this risks dropped mouse/keyboard input — the opposite of “snappier” | Remove, or 100 |
| NX06-009 | 8.3 short names **Disabled** | Can break old installers/apps; negligible performance benefit | Leave default; optional only |
| NX06-008 | Last access updates **Disabled** | Often already the default; restart required; no real performance win | Report-only, or leave default |
| NX07-003 | Energy Efficient Ethernet **off** | Higher power, no meaningful latency win | Leave default |
| NX07-004 | Interrupt moderation **off** | More CPU per interrupt; can reduce throughput | Leave default unless a specific latency problem is measured |
| NX07-006 | Receive Segment Coalescing **off** | More receive CPU; lower throughput | Leave default |
| NX07-007 | Large Send Offload **off** | More CPU per send; lower throughput | Leave default |
| NX07-010 | Jumbo frames **9014** | Breaks any path that does not support 9K MTU | Do not set by default |
| NX07-011 | RX/TX buffers **2048** | May exceed adapter limits; no universal benefit | Leave driver default |
| NX07-016 | DNS **1.1.1.1 / 1.0.0.1**, DoH off | Can be blocked or slower than ISP/DHCP DNS; hard-coded resolver is not universally better; plaintext DNS | Leave DHCP, or make it a user choice with DoH on |
| NX07-018 | MTU **1400** | Can break VPN/PMTU; troubleshooting only | Keep troubleshooting-only |

### 3.4 Services / UI

| ID | Current | Problem | Recommended |
|---|---|---|---|
| NX11-009 | SysMain **Disabled** | On 16 GB+ SSD it reduces service overhead but can slow app launch and hurts HDD/low-RAM machines; the function only gates <16 GB/HDD | **Manual** (or leave Automatic); keep Disabled as explicit CLI |
| NX11-008 | WSearch **Manual** | Can delay the first Start-menu/web search; default is Automatic (Delayed) | Automatic (Delayed) or leave |
| NX15-006 | Explorer `SeparateProcess` = **1** | Runs Explorer in a separate process: more RAM, contradicts “lower resources” | 0 |
| NX01-008 | Global background apps **off** | Stops tile/notification updates and background mail/voicemail sync; the checkbox label does not warn | Keep opt-in, but add the warning to the option text; prefer per-app NX11-002 |
| NX01-013 | Active hours **08:00–17:00** hard-coded | Night/shift workers get update restarts outside their day | Remove the tweak, or make the window configurable |
| NX13-011 | Clipboard history **off** | Breaks Win+V history | Explicit warning; opt-in only |
| NX13-012 | Cross-device experiences **off** | Breaks Phone Link / continue-on-PC | Explicit warning; opt-in only |
| NX15-011 | Notification Center **disabled** | Hides Action Center/notifications | Explicit warning; opt-in only |

### 3.5 Security / maintenance

| ID | Current | Problem | Recommended |
|---|---|---|---|
| NX17-011 | Driver updates **Excluded** | New hardware may arrive without a driver after a clean install; manual install/OEM updater still work | Default (0) unless the user explicitly wants it |
| NX01-011 | Delivery Optimization **0** | No LAN peering; fine for one PC, slower for multi-PC homes | Keep, but disclose |
| NX06-004 | Storage Sense **enabled** | Policy prevents the user turning Storage Sense off; no cleanup thresholds written | Keep, but disclose |

---

## 4. P2 — no-ops and placebos (stop calling them optimizations)

**Status 2026-12-08 (Phase D P2): implemented.** Every row below is relabelled "verification/default assertion; no performance claim" and is preset-excluded; IDs are retained until v0.12.0. The table stays as the audit-time finding and no row is claimed as a performance change.

These write the OS default or a value that is behaviourally identical. They are not harmful, but they inflate the “tweaked” count and create false confidence.

| ID | Current | Why it is effectively a no-op |
|---|---|---|
| NX03-002 | Max processor state **100 / 100** | Windows default is already 100/100 |
| NX03-003 | Boost mode **1 / 1** | 1 = “Enabled”, the normal default |
| NX03-008 | `Win32PrioritySeparation` = **2** | 2 is the client default boost level; the function itself says it “re-asserts” the class default |
| NX03-009 | Increase/decrease policies **0 / 0** | 0 = “Ideal”, the normal default |
| NX08-002 | Mouse sensitivity **10** | 10 is the documented default (1–20 scale) |
| NX05-009 | Crash dump **Automatic** | Windows 11 default is already Automatic |
| NX06-002 | TRIM **Enable** | TRIM is enabled by default on supported SSDs |
| NX06-003 | Optimize Drives **Weekly** | Windows default schedule is weekly |
| NX01-007 | `ToastEnabled` = **1** | 1 is the default (notifications on) |
| NX02-001 | Game Mode **on** | Windows 11 default is on |
| NX14-003 | UAC level **Default** | No change by design |
| NX14-004 | SmartScreen **Warn** | Default |
| NX14-008 | Memory Integrity **Enable** | Usually already enabled on clean Windows 11; this is a security assertion, not a performance tweak |

**Recommendation (implemented in Phase D P2):** keep these as read-only verification/report entries, or remove them from the “performance” narrative. Do not count them toward an FPS/resource claim. In this build they remain selectable CLI entries but are labelled and preset-excluded; deletion is deferred to v0.12.0.

---

## 5. Structural gaps — why this is not yet “all-in-one”

1. **No gaming tweaks in the wizard.** NX02 (Game Mode, Game DVR, Game Bar, windowed optimizations, Xbox services) is entirely CLI-only. The wizard's 14 checkboxes draw on NX01/NX06/NX11/NX13/NX15 only. The easy, safe FPS wins (Game DVR/background recording off) are not exposed.
2. **No GPU tweaks in the wizard.** NX04 HAGS, VRR, per-app GPU preference are CLI-only; 18 NX04 entries are `Defined` report/guide only, including the 15 vendor-profile entries NX04-009…023. The playbook cannot tune a GPU.
3. **Active power-plan change (fixed in B-II).** NX09-002 now creates **and activates** the NEXTRIX Ultimate Performance plan, with a verified stock High Performance fallback. NX09-001 (activate High Performance as a checkbox) remains CLI-only, and no NX02 gaming power option is exposed.
4. **No startup/debloat action.** NX11-001/002/006 are inventory/report; NX12 removals are plan-only (`Get-Nx12RemovalPlan`), so the playbook removes nothing.
5. **Scheduling is plan-only.** NX19-006…009 call `New-NxSchedulingPlan`, which explicitly “nothing is applied and no process or registry state is touched”.
6. **40 entries are `Defined`** (report/plan only): NX04 ×18, NX17 ×12, NX03 ×3, NX02 ×3, NX01/NX11/NX15/NX18 ×1 each.
7. **Four functions are missing at generation time** (generator warnings): `Set-NxSearchIndexingScope` (NX01-009), `Invoke-NxPerGameDriverGraphics` (NX02-009), `Invoke-NxGameLaunchConfiguration` (NX02-010), `Invoke-NxGameBackgroundHandling` (NX02-011). Those entries cannot run if selected.
8. **No “recommended” default.** Every checkbox is unchecked, so a first-time user gets only the form-factor changes. For an all-in-one playbook, a safe default set (Game DVR off, visual effects, Edge background/startup off, Delivery Optimization) would deliver visible value while leaving privacy/services opt-in.
9. **The 4-page / 10-checkbox budget was self-imposed.** AME has no documented 4-page limit; Phase B-I already relaxed the surface to **5 pages / 14 checkboxes**, so a further "Gaming & Performance" page is a scope decision, not a platform limit.

---

## 6. FPS reality — what actually moves frame rate

| Lever | Realistic effect | Risk |
|---|---|---|
| Safe registry/UI/service cleanup in this playbook | ~0–3% | Low |
| Game DVR / background recording / overlays off | 0–5%, mostly 1% lows | Low |
| HAGS (`HwSchMode=2`) | −2% to +5%, GPU/driver-dependent | Medium (stutter on some GPUs) |
| Active High/Ultimate power plan + thermals | 0–10% on throttled laptops | Medium (heat/battery) |
| VBS / HVCI off | 5–15% in CPU-bound titles | **High** — security reduction, anti-cheat/driver risk; not supported by NEXTRIX |
| GPU driver clean install, ReBAR, XMP/EXPO | 5–20% | Medium |
| DLSS/FSR/XeSS, frame generation, in-game settings | 20–100%+ | Low–medium |
| GPU overclock/undervolt | 5–20% | High (stability) |

**Conclusion:** a safe playbook can plausibly deliver **0–8%** in games, not “mid-high”. Do not put a “mid-high FPS” claim in the README or wizard. If the goal is maximum FPS, add an **optional, explicitly consented “Advanced gaming”** page (HAGS, VBS-off guidance, core parking, per-game profiles) with per-item warnings, and keep the default page safe.

**Recommended new page (5th page, 4 options):**
1. **Game DVR & background recording off** — NX02-003 + NX02-004 (safe, small win).
2. **HAGS** — NX04-001 (warn: can help or hurt; per-GPU).
3. **Windowed optimizations + VRR** — NX02-005 + NX04-003 (safe on supported displays).
4. **Activate high-performance plan** — NX09-002/001 (activate + rollback).

This still will not reach “mid-high” on its own; it removes overhead and lets the GPU/driver do the real work.

---

## 7. Validation performed / still required

**Performed**

- `Test-NxRegistry.ps1`: **PASS** — 282 tweaks, 0 errors, 0 warnings.
- Generator: **PASS** — 24 files, 0 errors, 9 known warnings (4 missing functions, 5 cross-category ordering notices).
- Determinism: regeneration byte-identical.
- Package: 56 files, 28 engine hashes matched, SHA256SUMS verified.
- APBX: built and password-tested; contains the fixed `playbook.conf`.
- Full self-test suite: **18 PASS, 0 FAIL/TIMEOUT**.

**Not performed (must be done before calling it “best” or “safe for others”)**

- No runtime apply/rollback test on a clean Windows 11 VM for each shipped tweak.
- No hardware matrix (Intel/AMD, NVIDIA/AMD/Intel, laptop/desktop, 8/16/32 GB, SSD/HDD, Wi-Fi/Ethernet).
- No FPS measurement (PresentMon/CapFrameX) before/after; no 1% low data.
- No anti-cheat test (Vanguard/EAC/BattlEye) for HAGS/overlay/service changes.
- No test of Windows Update / driver-update paths after NX17-011.

**Suggested release gate:** clean 23H2 + 24H2 VM, one laptop + one desktop, apply every checkbox individually, verify journal + rollback, measure 3 games with PresentMon. Do not promote beyond `ConfigurationValidated` without that evidence.

---

## 8. Patch order (smallest safe sequence)

1. **P0-1:** change NX13-005 apply permissions to `['location']`; rename/describe the checkbox honestly; add a generation guard against camera/microphone in `q-location`.
2. **P0-2:** remove NX06-012, NX07-002, NX07-012, NX07-015, NX08-006, NX09-004 from the `$UiFormFactor` map; keep NX09-005/010.
3. **P0-3:** activate the created Ultimate plan (journal prior active GUID) or relabel Desktop.
4. **P1 values:** NX03-001 → 10 AC; NX08-008 → 100/remove; NX11-009 → Manual; NX11-008 → Automatic; NX05-007/008 → 0/remove; NX05-004 → enabled; NX05-002 → system-managed; NX15-006 → 0; NX09-006/007 → 600/1800; NX17-011 → Default; NX07-016 → DHCP; NX01-013 → remove/configurable.
5. **P1 network removals:** NX07-003/004/006/007/010/011/018 stay CLI-only/troubleshooting, not “performance”.
6. **P2:** relabel the no-op entries as verification/report; stop counting them as tweaks. **Done in Phase D P2** (labels + preset exclusion; IDs retained until v0.12.0).
7. **Structural:** add the Gaming & Performance page (Game DVR, HAGS, VRR/windowed, active plan); add Edge background/startup + WER as safe resource options; consider a safe default selection.
8. **Regenerate + re-run:** validator, generator, tests, package, APBX; re-audit the new wizard surface for the 3-options-with-TopLine rule.

---

## Appendix — registry statistics at audit time (2026-12-06, 282 entries; current counts are in `OWNER_HANDOVER.md`, `KNOWN_ISSUES.md` item 1 and the generated matrices)

| Metric | Value |
|---|---|
| Entries | 282 |
| Categories | 20 |
| Risk | CORE 78, CONDITIONAL 147, ADVANCED 41, EXPERIMENTAL 4, TROUBLESHOOTING 12 |
| Status | SyntaxValidated 242, Defined 40 |
| Evidence | E0 84, E1 198, E2+ 0 |
| Preset-excluded | 72 |
| Registry actions | 71 |
| Function actions | 105 |
| Shipped wizard IDs / actions | 32 / 39 |
| Validator | PASS, 0 errors, 0 warnings |
| Self-tests | 18 suites PASS |

**Files referenced:** [registry/NX13.json](registry/NX13.json#L119), [registry/NX09.json](registry/NX09.json#L36), [registry/NX07.json](registry/NX07.json#L84), [registry/NX08.json](registry/NX08.json#L403), [registry/NX05.json](registry/NX05.json#L191), [tools/Invoke-NxBuild.ps1](tools/Invoke-NxBuild.ps1#L613), [src/nxcore/functions/NX09.ps1](src/nxcore/functions/NX09.ps1#L739), [src/nxcore/functions/NX13.ps1](src/nxcore/functions/NX13.ps1#L357).
