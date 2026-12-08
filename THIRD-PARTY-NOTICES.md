# Third-Party Notices

**Status:** 2026-12-08. Applies to the NEXTRIX repository and to every release artifact.

NEXTRIX is MIT-licensed (`LICENSE`). This file records (1) the MIT-licensed third-party work whose code or documented patterns NEXTRIX references, with the notices those licenses require, and (2) reference-only projects that NEXTRIX studied but did not copy.

**NEXTRIX bundles no third-party binaries.** The release `.apbx` contains only NEXTRIX-authored YAML, PowerShell and images, plus the AME Wizard playbook manifest. No `.exe`, `.dll`, `.sys`, ISO, installer or vendor payload is redistributed, and no third-party binary is downloaded at build or install time. The AME Wizard itself is a separate product obtained by the user from its own publisher; NEXTRIX does not redistribute it.

---

## 1. MIT components referenced (notices required)

| Component | Copyright | What NEXTRIX uses |
|---|---|---|
| `trusted-uninstaller-cli` (AME engine) | © Ameliorated LLC | Behavioural reference only: playbook execution model and journal-first ordering. No source vendored. |
| `appfetch` (AME org) | © Ameliorated LLC | Behavioural reference only (package acquisition semantics). No source vendored. |
| `jumper` (AME org) | © Ameliorated LLC | Behavioural reference only (app inventory/detection semantics). No source vendored. |
| Chris Titus WinUtil | © 2022 CT Tech Group LLC | Documented tweak semantics and rejected-pattern lessons (e.g. never `New-Item -Force` an existing key, `/ResetBase` excluded). No scripts vendored. |
| Sophia Script | © 2023 farag2 | Documented patterns only (verify-and-auto-rollback, condition checks). No scripts vendored. |

MIT license text governing the components above:

```text
MIT License

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

The individual projects' own copyright lines apply in place of the generic line above; the holders are listed in the table.

## 2. Reference-only projects (no code copied)

These projects were read during research (`research/sources/r1–r6`) to understand behaviour and failure modes. **No code, YAML, task definitions, branding, profiles or other copyrightable expression from them is present in NEXTRIX.** Findings are recorded as facts and reimplemented independently.

| Project | License (verified) | Constraint honoured |
|---|---|---|
| AtlasOS | GPL-3.0 | Patterns reimplemented only; no copying (GPL copyleft not triggered) |
| SynToolkit | GPL-3.0 (plus documented MIT-licensed material) | Patterns reimplemented only |
| UltraOS | GPL-3.0 + `NOTICE` | Patterns reimplemented only; its NOTICE chain is cited as the model practice |
| SapphireOS / -Playbook | GPL-3.0 declared over bundled proprietary binaries, no third-party notices | Reference for hygiene failure only; nothing reused |
| XOS Playbook + Toolkit | CC BY-NC-ND 4.0 | Reference only: no code, YAML, branding or profile copying; non-commercial clause respected |
| ReviOS | CC BY-SA 4.0 | Ideas only; no content reuse (would force share-alike) |
| SynergyOS | No license (none in tree; API `license: null`) | Facts only; zero code/YAML reuse |
| Vain Playbook | Proprietary, all rights reserved | Reference only; no reverse engineering; no reuse |
| FSOS-X | Polyform Non-Commercial | No copying; no commercial use; contents never extracted |
| Hone | Restrictive ToS (AuraSide, Inc.) | Citation-only: URL and short quotation; no screenshots, no redistribution |

**Compliance statements:**

- **No GPL-licensed code was copied into NEXTRIX**, and no GPL-derived expression was translated into NEXTRIX source or documentation. GPL projects are cited as behavioural evidence only.
- **No CC-licensed content was copied.** XOS (BY-NC-ND) and ReviOS (BY-SA) content is not reproduced; NEXTRIX does not inherit their share-alike or non-commercial terms.
- **No third-party binaries are bundled or redistributed**, so no binary-level license obligation (including SapphireOS's bundled-component situation) applies to NEXTRIX.
- Registry data (registry paths, value names, value types, documented Windows defaults) consists of facts and is not attributed as third-party authorship; NEXTRIX's schema, descriptions, code and documentation are original.

## 3. Container convention

The `.apbx` container uses the AME platform's fixed public password (`malte`). This is the platform's packaging convention, not a NEXTRIX security control, and no third-party content is added through it. See `docs/PACKAGING.md` §7 and `docs/LICENSING_REVIEW.md` §2.

## 4. Maintenance

- Adding any third-party code, script, binary or asset requires an entry in §1 (with its license text) **before** the change is merged, and a re-run of the release gate in `docs/PACKAGING.md` §12.
- License terms were re-verified on 2026-12-08; evidence and URLs are recorded in `docs/LICENSING_REVIEW.md` §6.
