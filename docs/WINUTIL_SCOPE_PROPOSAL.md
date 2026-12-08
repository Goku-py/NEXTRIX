# WinUtil Scope Reconciliation and Prompt 2 Proposal

**Status:** approved by the owner on 2026-12-06 and implemented in v0.10.0; the AME TopLine load fix shipped in v0.10.1 and the page-copy refinement in v0.10.2. **Updated 2026-12-08 (Phase B-I):** the shipped surface is five pages / fourteen checkboxes; §3, §4 rule 6, §5 and §6 are annotated, and the 2026-12-06 ten-checkbox approval is retained as history. This document remains the scope-reconciliation record.
**Date:** 2026-12-06
**Source of identifiers:** Chris Titus WinUtil release `26.11.13`, `config/tweaks.json`
(MIT). Only the 40 `WPFTweaks*` entries are considered; `WPFToggle*`, applications,
features and scripts outside that object are out of scope.
**NEXTRIX snapshot (historical):** v0.9.4 registry (282 entries at that time, `registry/NX01..NX20.json`; the current registry holds 286 entries).

The Phase 1 audit text supplied for review is not present in this session or the
repository, so this document reconstructs the 35-entry working set and the
ten-checkbox surface from the pinned WinUtil data and the existing registry.
Every assumption is marked. The owner must approve or correct this before code
is changed.

---

## 1. Boundary and reconciliation counts

WinUtil 26.11.13 contains 40 `WPFTweaks*` entries. The proposed 35-entry working
set removes five identifiers that are outside the owner's stated scope:

| Removed from the 35 | Reason |
|---|---|
| `WPFTweaksRemoveEdge` | Rejected in research: dummy-exe uninstall breaks WebView/Edge repair |
| `WPFTweaksBlockAdobeNet` | Rejected: downloads and appends a third-party hosts list |
| `WPFTweaksDiskCleanup` | Rejected: `DISM /ResetBase` is irreversible |
| `WPFTweaksDisableNotifications` | Owner decision: Notifications are outside scope |
| `WPFTweaksDisableExplorerAutoDiscovery` | Owner decision: Explorer views are outside scope |

The 35 remaining identifiers are classified exactly once:

| Primary classification | Count |
|---|---|
| Implemented and applicable | 11 |
| Defined but not applicable | 3 |
| Missing registry implementation | 8 |
| Rejected or policy-excluded | 13 |
| **Total** | **35** |

These counts are the reconciliation baseline. Any category table that does not
sum to 35 or to these four groups is wrong.

---

## 2. 35-entry classification matrix

Legend: **Impl** = Implemented and applicable; **Def** = Defined but not
applicable; **Miss** = Missing registry implementation; **Rej** = Rejected or
policy-excluded. WinUtil category: E = Essential Tweaks, A = Advanced Tweaks.

| # | WPFTweaks identifier | Cat | Primary | NEXTRIX mapping | Note |
|---|---|---|---|---|---|
| 1 | Activity | E | Impl | NX13-002, NX13-006 | Activity values and app-launch tracking; no service change |
| 2 | Hiber | E | Impl | NX09-008 | Implemented but deferred from the ten-checkbox surface |
| 3 | Widget | E | Miss | - | AppX removal, not a registry setting; not ported |
| 4 | RevertStartMenu | E | Rej | - | Dead since KB5089573; capability-gated research reject |
| 5 | DisableStoreSearch | E | Miss | - | Store database ACL hack; not ported |
| 6 | Location | E | Impl | NX13-005 (location), NX13-015..018 (camera/microphone/contacts/calendar) | Originally one option writing five AppPrivacy defaults; Phase B-I split it into five single-capability entries, so WinUtil's single Location tweak maps to five NEXTRIX entries |
| 7 | Services | E | Impl | NX11-008, NX11-009, NX11-016 | NEXTRIX-owned set (WSearch, SysMain, MapsBroker), not WinUtil's full list; DiagTrack excluded to avoid Telemetry overlap |
| 8 | SvcHostSplitting | A | Rej | - | RAM-derived threshold; documented Xbox service breakage |
| 9 | BraveDebloat | A | Rej | - | Third-party browser policy; outside Windows configuration scope |
| 10 | DisableWarningForUnsignedRdp | A | Rej | - | Weakens a security warning |
| 11 | EdgeDebloat | A | Rej | - | Third-party browser policy; outside scope |
| 12 | ConsumerFeatures | E | Impl | NX01-003 | Exact `DisableWindowsConsumerFeatures` target |
| 13 | Telemetry | E | Impl | NX13-004, NX13-008, NX13-009 | Diagnostic level, feedback and inking/typing personalization; no Defender submission change |
| 14 | DeliveryOptimization | E | Impl | NX01-011 | Exact `DODownloadMode=0` target |
| 15 | DisableBitLocker | E | Rej | - | Security-sensitive; CLI-only |
| 16 | UTC | A | Def | - | Dual-boot edge case; NEXTRIX does not manage the real-time clock |
| 17 | RemoveOneDrive | A | Rej | - | App removal; irreversible side effects |
| 18 | RemoveHomeAndGallery | A | Rej | - | Explorer views excluded by owner decision |
| 19 | Display | A | Impl | NX15-001, NX15-002, NX15-003 | Animations, transparency, menu delay; Explorer view values excluded |
| 20 | ReservedStorage | A | Miss | - | DISM operation, not a registry entry |
| 21 | RestorePoint | E | Def | - | NxJournal/NxRollback is the recovery mechanism |
| 22 | EndTaskOnTaskbar | E | Miss | - | No NEXTRIX entry |
| 23 | Storage | A | Impl | NX06-004 | NEXTRIX configures the documented policy (enable + Settings lockdown), not WinUtil's disable; counted as Impl for the policy surface |
| 24 | WindowsAI | A | Miss | - | NX12-006 removes Copilot only; full AI package removal not ported |
| 25 | WPBT | E | Miss | - | No NEXTRIX entry |
| 26 | PreventDeviceMetadataFromNetwork | E | Miss | - | No NEXTRIX entry |
| 27 | RazerBlock | A | Rej | - | Vendor-specific ACL block |
| 28 | LogiBlock | A | Rej | - | Vendor-specific ACL block |
| 29 | RightClickMenu | A | Miss | - | Explorer view; outside scope |
| 30 | DeleteTempFiles | E | Def | - | NX06-005 is an on-demand, explicit-consent operation |
| 31 | IPv46 | A | Rej | - | Mutually exclusive network policy; CLI-only |
| 32 | Teredo | A | Rej | - | Mutually exclusive network policy; CLI-only |
| 33 | DisableSearchIndexing | A | Impl | NX01-009, NX11-008 | Implemented but deferred; service target owned by the Services bundle |
| 34 | DisableIPv6 | A | Rej | - | Mutually exclusive network policy; CLI-only |
| 35 | DisableBGapps | A | Impl | NX01-008 | Global per-user background-app toggle |

No identifier appears in more than one primary classification. The four
headline counts in section 1 are derived from this table.

---

## 3. Recommended surface — ten checkboxes approved, fourteen shipped

**Updated 2026-12-08 (Phase B-I).** The ten-checkbox surface below is the 2026-12-06 approval and is kept as history. Phase B-I split the combined permission option and added a fifth page: the shipped surface is **5 pages / 14 checkboxes plus the 2 form-factor radio options**. Differing rows are annotated inline.

All labels are <= 40 characters and all descriptions are 50-85 characters
(measured, not estimated). Page 1 is the existing Desktop/Laptop radio page and
is not counted among the checkboxes.

Page 1 description (shipped from Phase B-II): `Desktop: activates Ultimate Performance. Laptop: USB power, lid-close.` (70)

### Page 2 - 01 Privacy & Data (4 options)

Page description: `Limits what Windows collects, personalizes and shares with Microsoft.` (69)

| # | Option label | Description | NEXTRIX IDs | Source identifier |
|---|---|---|---|---|
| 1 | Activity history | Stops activity history and app launch tracking for this profile. | NX13-002, NX13-006 | Activity |
| 2 | Telemetry & diagnostics | Lowers diagnostics, stops feedback prompts and typing personalization. | NX13-004, NX13-008, NX13-009 | Telemetry |
| 3 | Advertising & tailored content | Turns off the advertising ID, tailored experiences and ad personalization. | NX13-001, NX13-003, NX13-007 | Telemetry (ad subset) |
| 4 | Block location access | Denies location to packaged apps for every user; camera, microphone, contacts and calendar are separate opt-in options on page 5. | NX13-005 | Location |

`Block location access` is the Phase B-I replacement for `Location & app permissions`,
which force-denied all five capabilities from one tick. The shipped entry writes
location only; each other capability has its own entry and its own checkbox.

### Page 3 - 02 Windows Experience (2 options)

Page description: `Turns off promoted app suggestions and reduces visual effects.` (62)

| # | Option label | Description | NEXTRIX IDs | Source identifier |
|---|---|---|---|---|
| 5 | Suggested apps & tips | Stops promoted app installs and Microsoft Store app suggestions. | NX01-003 | ConsumerFeatures |
| 6 | Visual effects | Disables animations, transparency and menu delays for a faster shell. | NX15-001, NX15-002, NX15-003 | Display |

Page 3 has two options, which is permitted by the "maximum four per page" rule.
Notifications and Explorer views are deliberately absent.

### Page 4 - 03 Background & Maintenance (4 options)

Page description: `Limits background apps, services, update sharing and storage cleanup.` (69)

| # | Option label | Description | NEXTRIX IDs | Source identifier |
|---|---|---|---|---|
| 7 | Background apps | Stops Store apps from running in the background for the current user. | NX01-008 | DisableBGapps |
| 8 | Windows services | Sets Windows Search, SysMain and Maps services to manual or disabled. | NX11-008, NX11-009, NX11-016 | Services |
| 9 | Delivery Optimization | Turns off Delivery Optimization peer uploads, including LAN sharing. | NX01-011 | DeliveryOptimization |
| 10 | Storage Sense policy | Configures Storage Sense policy and locks its Settings toggle until rollback. | NX06-004 | Storage |

Post-approval correction (2026-12-06): `Storage Sense` maps to NX06-004's
documented **policy configuration**, which enables the policy and removes the
user's ability to switch it off in Settings until rollback. It is not a
WinUtil-style disable. The option name is unchanged; the intent text above was
corrected before release so the checkbox cannot misdescribe its effect.

Deferred from this surface (implemented, CLI-only in this phase): Hibernation
(NX09-008) and Search indexing (NX01-009). This keeps every checkbox
single-purpose and within the option budget.

### Page 5 - Permissions (4 options) - added 2026-12-08 (Phase B-I)

Page description: `Force-denies these permissions to packaged apps for all users; tick to block.` (77)

| # | Option label | Description | NEXTRIX IDs | Source identifier |
|---|---|---|---|---|
| 11 | Camera access | Force-denies camera access to packaged apps; unticked writes nothing. | NX13-015 | Location (split) |
| 12 | Microphone access | Force-denies microphone access to packaged apps; unticked writes nothing. | NX13-016 | Location (split) |
| 13 | Contacts access | Force-denies contacts access to packaged apps; unticked writes nothing. | NX13-017 | Location (split) |
| 14 | Calendar access | Force-denies calendar access to packaged apps; unticked writes nothing. | NX13-018 | Location (split) |

The page is **opt-in**: all four options are unchecked by default, an unchecked
option is never emitted, and no option force-allows a capability. Denying is
machine-wide policy (`HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy`),
which is why each capability is a separate, clearly labelled choice.

---

## 4. Mapping verification and overlap resolution

Rules the generator will enforce mechanically:

1. Every NEXTRIX ID in section 3 appears in exactly one checkbox. The proposed
   mapping has no duplicates.
2. Activity values (`NX13-002`, `NX13-006`) belong only to Activity. Telemetry
   does not include them, even though WinUtil's Telemetry entry also writes
   `PublishUserActivities`.
3. Advertising values (`NX13-001`, `NX13-003`, `NX13-007`) belong only to
   Advertising. Telemetry does not include them.
4. Diagnostic/feedback values (`NX13-004`, `NX13-008`, `NX13-009`) belong only
   to Telemetry. The `DiagTrack` service is not in any checkbox, so Telemetry
   cannot overlap Services.
5. Services owns `NX11-008`, `NX11-009`, `NX11-016`. `NX01-009` (indexing scope)
   is deferred, so the WSearch service has one owner.
6. **Form factor (Phase B-I):** the automatic laptop profile is exactly
   `NX09-005` (USB selective suspend) and `NX09-010` (lid close) as mutating
   tweaks. The four read-only reports (`NX04-008`, `NX09-011`, `NX09-015`,
   `NX10-007`) stay mapped to the laptop option and remain available. The six
   power/network mutations (`NX06-012`, `NX07-002`, `NX07-012`, `NX07-015`,
   `NX08-006`, `NX09-004`) are CLI-only and never automatic; generation fails if
   any of them is force-included. `NX09-002` (Ultimate Performance) stays the
   desktop option; Phase B-II makes it create **and activate** the plan, with a
   stock High Performance fallback if activation fails.
7. Notifications (`NX15-011`, `NX15-012`, `NX01-007`) and Explorer views
   (`NX15-006..010`) are excluded and must not be pulled in by a category
   default.
8. `presetExcluded` entries remain CLI-only; no checkbox may emit one.
9. NX07 (network) and NX08 (input) have **no wizard task reference**: their
   generated task files are not referenced by `main.yml`, so no entry in either
   category applies from the installer.

### IPv6, IPv4 preference and Teredo

`WPFTweaksIPv46`, `WPFTweaksTeredo` and `WPFTweaksDisableIPv6` all target
`Tcpip6\Parameters\DisabledComponents` with different values. They are
mutually exclusive by data. They stay CLI-only and are never checkboxes; no
new registry entries are added for them. The existing entries remain the only
way to apply them, one at a time, with explicit consent.

---

## 5. Defaults and presets

- Every checkbox is **unchecked** by default. The current v0.9.4 model checks
  `q-health` by default; that default is removed.
- The Desktop/Laptop radio keeps its current default (`ff-desktop`) because a
  radio page must have a value.
- Presets are documentation only; no interactive preset control is added:
  - **Minimal:** form factor only.
  - **Balanced:** Activity history, Suggested apps & tips, Visual effects,
    Background apps, Delivery Optimization.
  - **Privacy-focused:** Activity history, Telemetry & diagnostics,
    Advertising & tailored content, Block location access,
    Suggested apps & tips, Background apps, Windows services.
- **Permissions are never preset:** camera, microphone, contacts and calendar
  (page 5, NX13-015..018) are opt-in and unchecked in every profile, Balanced
  and Privacy-focused included.

---

## 6. Implementation plan after approval

The v0.10.0 implementation changed only the wizard UI model. **Phase B-I
(2026-12-08) additionally changed the registry** (permission split, five value
corrections) **and the generator guards**; `docs/CHANGELOG.md` records both.

1. Replace `$UiCategoryDefault` / `$UiIdOverrides` with an explicit
   `$UiBundleIds` allowlist per checkbox. Category defaults are removed so a
   future registry entry cannot silently join a checkbox.
2. Replace the 12-bundle model with the ten checkboxes and 4/2/4 page layout
   (Phase B-I later added a fourth checkbox page: layout 4/2/4/4, five wizard
   pages in total).
3. Remove `$UiDefaultChecked` (all unchecked).
4. Add generation-time validation: 4 checkbox pages, 14 checkboxes, <=4 per
   page, one capability per permission option, label <=40, description 50-85,
   every mapped ID exists, no ID in two bundles, the laptop profile matching
   `NX09-005`/`NX09-010` only, banned mutations absent from every pre-check
   path, every non-presetExcluded selectable ID either mapped once, a
   form-factor target, or explicitly excluded with a reason. Fail generation on
   any violation.
5. Keep page 1 exactly as it is; keep rollback CLI-only.
6. Update `docs/PROJECT_ARCHITECTURE.md`, `CHANGELOG.md`, `OWNER_HANDOVER.md`
   and add the preset table where the wizard model is documented.
7. Verify: registry validator, full self-test suite, dry run, two consecutive
   generations compared byte-for-byte, package staging, `playbook.conf`
   inspection, and no `.apbx` creation by NEXTRIX.

Do not modify `NxApply`, `NxRollback`, `NxJournal` or `NxVerify`. Do not add
registry entries. Do not hand-edit generated playbook files.

---

## 7. Owner decisions (resolved 2026-12-06)

The owner approved the reconstruction with these answers:

| Decision | Resolution |
|---|---|
| 35-entry boundary | Approved as proposed (five removals in section 1) |
| Services mapping | NEXTRIX set: NX11-008 WSearch, NX11-009 SysMain, NX11-016 Maps; DiagTrack stays out |
| Location scope | Originally all five AppPrivacy defaults in one option; **superseded 2026-12-08 (Phase B-I)** — `NX13-005` is location only, camera/microphone/contacts/calendar are four separate opt-in options (`NX13-015..018`) |
| Deferred options | Both Hibernation (NX09-008) and Search indexing (NX01-009) remain CLI-only |
| Page 3 size | Two options approved; four is a ceiling, not a minimum |
| Preset profiles | Minimal (none), Balanced (5), Privacy-focused (7) approved as listed |

Implementation proceeds only within this approved scope. Any mapping that cannot be verified against an existing registry entry is deferred, not invented. The implementation record is in `docs/CHANGELOG.md` (v0.10.0, fixed in v0.10.1 and refined in v0.10.2) and `docs/PROJECT_ARCHITECTURE.md` section 3.3.1.
