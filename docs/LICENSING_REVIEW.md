# NEXTRIX — Licensing Review

**Status:** Phase 1 deliverable · generated 2026-11-23 from license texts actually fetched and read (`research/sources/r1–r6`; every LICENSE file cited there). Live re-check 2026-12-08 in §5–§6. Governs what NEXTRIX may reuse, reference, or redistribute.

---

## 1. Reference-project license table

| Project | License (verified from source) | Reuse rule for NEXTRIX |
|---|---|---|
| Chris Titus WinUtil | MIT (© 2022 CT Tech Group LLC — full text read) | Reuse permitted with attribution |
| Sophia Script | MIT (© 2023 farag2 — full text read; no extra clauses) | Reuse permitted with attribution; maintainer's anti-wrapper stance is community policy, not license — respected as such |
| trusted-uninstaller-cli (AME engine) | MIT (© Ameliorated LLC — full text read; re-confirmed in the 2026-12-08 live check) | Permitted with notice; not currently needed |
| appfetch / jumper (AME org) | MIT (re-confirmed 2026-12-08) | Permitted with notice |
| ame-assassin, privacy_plus, AME-10, ame-sfc-interface, ame-settings-legacy, ame-settings-cli (AME org) | **No license file** (re-verified 2026-12-08) — default copyright applies | **Facts only; no code/YAML reuse** |
| AtlasOS | GPL-3.0 | **Reimplement patterns only — no code copying** (GPL contagion) |
| SynToolkit | GPL-3.0 (+ retained MIT-licensed material documented in-repo) | Reimplement patterns only |
| UltraOS | GPL-3.0 + `NOTICE` (full attribution chain incl. Atlas GPL, ReviOS CC BY-SA values, winutil MIT) | Reimplement patterns only; NOTICE is the model practice if attribution is ever needed |
| SapphireOS / -Playbook | GPL-3.0 declared globally over bundled proprietary binaries with **no third-party notices** | Reference only; a hygiene failure, not a pattern to copy |
| XOS Playbook + Toolkit | **CC BY-NC-ND 4.0** | **Reference-only** — no copying of code, YAML, branding, `.nip` profiles; non-commercial clause also applies |
| ReviOS | CC BY-SA 4.0 (changed from CC BY-NC-SA in 25.10) | Ideas only; content reuse would force share-alike |
| SynergyOS | **No license at all** (verified: no LICENSE in tree; API `license: null`) | **Facts only; zero code/YAML reuse** (registry paths and value semantics are facts; scripts are not) |
| Vain Playbook | Custom all-rights-reserved (third-party file properly quarantined as MIT: PS-SFTA, RunAsTI) | Reference only |
| FSOS-X | Polyform Non-Commercial, "source available" = password-protected commercial archive | No copying; no commercial use |
| Hone | Restrictive ToS (AuraSide, Inc.) | **Citation-only**: no redistribution, no public/commercial display of content *including screenshots* without written permission; mandatory arbitration/class waiver noted. NEXTRIX references Hone only by URL and short quotation for research |

## 2. Platform terms (AME Wizard — binding on NEXTRIX releases per ADR-006)

1. **Wizard GUI source is not published.** The `Ameliorated-LLC` GitHub organisation has 9 public repositories, all of them tooling or playbook content; **no public wizard-GUI repository exists** (verified 2026-11-23, re-verified 2026-12-08). The engine (`trusted-uninstaller-cli`) is MIT; the GUI the user actually runs is closed.
2. **The platform's public MIT claim is "most", not "all".** `ameliorated.io` (redirecting to `amelabs.net`) states "Most of our software is released under the MIT license"; 6 of the 9 public repositories carry no license file at all. NEXTRIX therefore checks each component individually and does not treat the AME organisation as uniformly MIT.
3. **Official playbooks ship without LICENSE files** (Privacy+ / `privacy_plus`, AME 10 / `AME-10` — both contain only `.gitea/` and `src/`, no `LICENSE` or `README`; verified 2026-11-23 and 2026-12-08). Default copyright applies: no permission to modify/redistribute their playbook content. NEXTRIX does not copy any playbook task code.
4. **Wizard EULA text is not published online** (residual unknown, PD-2). `ameliorated.io/terms`, `/eula` and `/privacy` return 404, and `docs.amelabs.net/sitemap.xml` is empty (checked 2026-12-08). The wizard displays a license agreement at runtime; NEXTRIX documentation must note this to users rather than assert terms we cannot read.
5. **Verification is centralized and discretionary** (`@actrons`, `@styris_ame` on Discord/Telegram per `docs.amelabs.net/developers/verification.html`), reserved for well-known playbooks with a good reputation, requires a `ProductCode`, and is lost on any modification. A NEXTRIX playbook ships permanently unverified on the platform; docs must disclose this.
6. **`.apbx` packaging uses a fixed public password (`malte`) whose documented upstream purpose is AV-scanning evasion.** NEXTRIX discloses this honestly and compensates with hash-pinned, contents-published artifacts (ADR-006 compensation 5). AME's own security-exceptions page notes the beta is unsigned (code signing in progress) and that AV products may flag a "Trojan Script". NEXTRIX authors no exclusions.
7. ReviOS's docs require "removing their product code before modification" of their playbook — the ecosystem norm is fork-hostile; NEXTRIX authoring is fully original.

## 3. Distribution-model cautions recorded

- **Discord-gated distribution** (SapphireOS) makes binaries unauditable and left an unresolved malware accusation in the public tracker — NEXTRIX distributes via public, hash-pinned artifacts only.
- **Third-party file hosts** (ReviOS via modsfire) weaken the supply chain even with SHA-256 published — NEXTRIX releases attach artifacts with `SHA256SUMS` (UltraOS release-hygiene model).
- **Floating downloads at install time** (Vain updater; Sapphire .NET/vcpp fetches; XOS Toolkit components) — unpinned, unhashed. NEXTRIX: zero floating downloads (global constraint + ADR-006).
- **Bundled binaries** (Sapphire/Synergy/SynToolkit ship .exe/.sys blobs incl. a kernel driver) — NEXTRIX target is zero bundled binaries; if ever unavoidable, per-component licenses + `THIRD-PARTY-NOTICES.md` are mandatory (UltraOS/Vain- notices practices).

## 4. Research-time compliance (already honored, recorded for audit)

- All research snippets across `research/sources/` are under 10 lines, each labeled with source URL and license (GPL-3.0, CC BY-NC-ND 4.0, MIT, custom — as applicable).
- No proprietary or licensed implementation was copied into NEXTRIX documents; findings describe behavior and record facts.
- Closed/licensed products (FSOS-X, Hone, Vain tools) were never downloaded, extracted, decompiled or reverse-engineered; Vain's license forbids RE and this was respected as a hard research limit.

## 5. NEXTRIX's own licensing (PD-6 — **RESOLVED: MIT**, 2026-12-08)

The repository is licensed **MIT** (`LICENSE`, "Copyright (c) 2026 NEXTRIX contributors"). NEXTRIX is free and non-commercial: it is not sold, licensed per seat, or offered as a paid product.

Rationale, replacing the previously open options:

- **MIT over Apache-2.0** — no patent or NOTICE machinery is needed for a playbook of YAML, PowerShell and documentation, and MIT matches the licenses of the components it actually references.
- **MIT over GPL-3.0** — no copyleft obligation is inherited by anything NEXTRIX ships. Patterns adopted from GPL projects (Atlas, SynToolkit, UltraOS) are **reimplemented, never copied**, so GPL does not compel a license choice; choosing GPL would only bind downstream users without adding protection here.
- The tweak *registry data* (paths, value names, types, defaults) are facts and not copyrightable; NEXTRIX's original descriptions, schema, code and documentation are the protected/authored layers and are covered by the MIT notice.

Third-party MIT notices and the reference-only license table are published in `THIRD-PARTY-NOTICES.md`. `docs/DECISIONS.md` PD-6 is resolved by this section and the license file.

## 6. Live re-check — 2026-12-08

Platform claims were re-verified in a browser (not from cached research) before the first public release.

| # | Check | Result | URL |
|---|---|---|---|
| 1 | Old platform domain | `ameliorated.io` redirects to `amelabs.net`; the site states "Most of our software is released under the MIT license" — **most, not all** | https://ameliorated.io → https://amelabs.net |
| 2 | Organisation repository inventory | 9 public repositories. MIT: `trusted-uninstaller-cli`, `appfetch`, `jumper`. **No license file:** `privacy_plus`, `AME-10`, `ame-assassin`, `ame-sfc-interface`, `ame-settings-legacy`, `ame-settings-cli`. **No public wizard-GUI repository exists.** | https://github.com/Ameliorated-LLC |
| 3 | Official playbook repositories | `privacy_plus` and `AME-10` contain only `.gitea/` and `src/`; no `LICENSE`, no `README` — default copyright | https://github.com/Ameliorated-LLC/privacy_plus · https://github.com/Ameliorated-LLC/AME-10 |
| 4 | Platform terms / EULA / privacy | `ameliorated.io/terms`, `/eula`, `/privacy` all return **404**; `docs.amelabs.net/sitemap.xml` is empty. The runtime EULA remains unpublished | https://ameliorated.io/terms · https://ameliorated.io/eula · https://ameliorated.io/privacy · https://docs.amelabs.net/sitemap.xml |
| 5 | Verification process | Discretionary, for well-known playbooks with good reputation; add `ProductCode`; submit to `@actrons` / `@styris_ame`; any change requires re-verification | https://docs.amelabs.net/developers/verification.html |
| 6 | Security exceptions | AME Beta is unsigned (code signing in progress); AV may flag "Trojan Script"; AME instructs Defender exclusions; third-party builds are untrusted | https://docs.amelabs.net/guides/security-exceptions.html |
| 7 | `.apbx` container | Fixed platform password `malte`; documented upstream purpose is AV-scanning evasion; no further evasion added by NEXTRIX | Disclosed in `docs/PACKAGING.md` §4, §7 |

Consequences carried into the release gate (`docs/PACKAGING.md` §12): the same checks are repeated before every public release, because the platform can publish, remove or relicense content at any time and the 404/EULA state is an open risk rather than a settled fact. `ProductCode` is omitted from the hotfix build and would be added only if verification is actually submitted.

